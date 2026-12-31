import Combine
import Foundation

enum EarDrillState: Equatable {
    case idle
    case listening(DrillPrompt, since: Date)
    case success(DrillPrompt, reactionTime: TimeInterval)

    var prompt: DrillPrompt? {
        switch self {
        case .idle: nil
        case .listening(let prompt, _), .success(let prompt, _): prompt
        }
    }
}

@MainActor
final class EarDrillViewModel: ObservableObject {
    static let secondsTheNoteSoundsBeforeListening: TimeInterval = 1.2
    static let secondsASuccessIsHeld: TimeInterval = 1.5

    @Published private(set) var state = EarDrillState.idle
    @Published private(set) var lastWrongPosition: FretPosition?
    @Published private(set) var detectedNote: Note?
    @Published private(set) var streak = 0
    @Published private(set) var errorMessage: String?
    @Published private(set) var isMicrophoneAccessDenied = false

    let instrument: Instrument
    let standing: PlayerStanding
    var answersByTapping: Bool { touchSubmit != nil }

    private let input: NoteInputSource
    private let microphonePermission: MicrophonePermissionRequesting?
    private let touchSubmit: ((FretPosition) -> Void)?
    private let selectNextPrompt: SelectNextPromptUseCase
    private let validateNote: ValidateNoteUseCase
    private let updateStats: UpdateItemStatsUseCase
    private let progressRepository: DrillProgressRepositoryProtocol
    private let clock: Clock
    private let scheduler: DrillScheduler
    private let allowedStrings: () -> Set<Int>
    private let allowedNoteNames: () -> Set<NoteName>
    private let fretRange: () -> ClosedRange<Int>
    private let randomUnit: () -> Double
    private let notePlayer: NotePlaying

    private var inputSubscription: AnyCancellable?
    private var listenToken: AnyCancellable?
    private var advanceToken: AnyCancellable?
    private var inputStarted = false
    private var lastTappedPosition: FretPosition?

    init(
        instrument: Instrument,
        standing: PlayerStanding,
        input: DrillInput,
        selectNextPrompt: SelectNextPromptUseCase,
        validateNote: ValidateNoteUseCase,
        updateStats: UpdateItemStatsUseCase,
        progressRepository: DrillProgressRepositoryProtocol,
        clock: Clock,
        scheduler: DrillScheduler,
        scope: DrillScope,
        randomUnit: @escaping () -> Double,
        notePlayer: NotePlaying
    ) {
        self.instrument = instrument
        self.standing = standing
        self.input = input.source
        microphonePermission = input.microphonePermission
        touchSubmit = input.touchSubmit
        self.selectNextPrompt = selectNextPrompt
        self.validateNote = validateNote
        self.updateStats = updateStats
        self.progressRepository = progressRepository
        self.clock = clock
        self.scheduler = scheduler
        allowedStrings = scope.allowedStrings
        allowedNoteNames = scope.allowedNoteNames
        fretRange = scope.fretRange
        self.randomUnit = randomUnit
        self.notePlayer = notePlayer
    }

    func start() {
        errorMessage = nil
        isMicrophoneAccessDenied = false
        guard let microphonePermission else {
            askNext()
            return
        }
        Task {
            guard await microphonePermission.statusRequestingIfNeeded() == .granted else {
                isMicrophoneAccessDenied = true
                errorMessage = MicrophonePermissionCopy.denied
                return
            }
            askNext()
        }
    }

    func skip() {
        if case .listening(let prompt, _) = state {
            record(prompt) { updateStats.applyMiss(to: $0, now: clock.now()) }
        }
        streak = 0
        askNext()
    }

    func next() {
        askNext()
    }

    func hearAgain() {
        guard case .listening(let prompt, _) = state else { return }
        sound(prompt)
    }

    func tap(_ position: FretPosition) {
        guard case .listening(let prompt, _) = state, position.string == prompt.string else { return }
        lastTappedPosition = position
        touchSubmit?(position)
    }

    func stop() {
        stopListening()
        advanceToken = nil
        notePlayer.stop()
        if inputStarted {
            input.stop()
            inputStarted = false
        }
        lastWrongPosition = nil
        detectedNote = nil
        streak = 0
        state = .idle
    }

    private func askNext() {
        advanceToken = nil
        lastWrongPosition = nil
        detectedNote = nil
        let frets = fretRange()
        let prompt = selectNextPrompt.next(
            allowedStrings: allowedStrings(),
            allowedNoteNames: allowedNoteNames(),
            maxFretInclusive: frets.upperBound,
            minFretInclusive: frets.lowerBound,
            excluding: state.prompt?.itemKey,
            onlyItems: nil,
            stats: progressRepository.loadAll(for: instrument),
            now: clock.now(),
            randomUnit: randomUnit
        )
        guard let prompt else {
            errorMessage = "Select at least one string and note to practice."
            stop()
            return
        }
        guard startInput() else { return }
        state = .listening(prompt, since: clock.now())
        sound(prompt)
    }

    private func sound(_ prompt: DrillPrompt) {
        stopListening()
        notePlayer.play(prompt.targetNote, on: instrument)
        guard !answersByTapping else {
            listen(to: prompt)
            return
        }
        listenToken = scheduler.scheduleAfter(Self.secondsTheNoteSoundsBeforeListening) { [weak self] in
            self?.listen(to: prompt)
        }
    }

    private func listen(to prompt: DrillPrompt) {
        listenToken = nil
        guard case .listening(prompt, _) = state else { return }
        state = .listening(prompt, since: clock.now())
        inputSubscription = input.notes
            .receive(on: DispatchQueue.main)
            .sink { [weak self] note in self?.handle(note) }
    }

    private func stopListening() {
        inputSubscription?.cancel()
        inputSubscription = nil
        listenToken = nil
    }

    private func startInput() -> Bool {
        guard !inputStarted else { return true }
        do {
            try input.start()
            inputStarted = true
            notePlayer.prepare()
            return true
        } catch {
            errorMessage = "Could not start input: \(error.localizedDescription)"
            return false
        }
    }

    private func handle(_ note: Note) {
        detectedNote = note
        guard case .listening(let prompt, let since) = state else { return }
        guard validateNote.execute(detected: note, target: prompt.targetNote) else {
            lastWrongPosition = wrongPosition(of: note, on: prompt.string)
            streak = 0
            return
        }
        stopListening()
        lastWrongPosition = nil
        let now = clock.now()
        let reactionTime = now.timeIntervalSince(since)
        record(prompt) { updateStats.applyCorrect(to: $0, reactionTime: reactionTime, now: now) }
        streak += 1
        state = .success(prompt, reactionTime: reactionTime)
        advanceToken = scheduler.scheduleAfter(Self.secondsASuccessIsHeld) { [weak self] in self?.askNext() }
    }

    private func wrongPosition(of note: Note, on string: Int) -> FretPosition? {
        if answersByTapping { return lastTappedPosition }
        return instrument.positions(for: note, maxFretInclusive: instrument.fretCount).first { $0.string == string }
    }

    private func record(_ prompt: DrillPrompt, _ update: (ItemStats) -> ItemStats) {
        var all = progressRepository.loadAll(for: instrument)
        all[prompt.itemKey] = update(all[prompt.itemKey] ?? ItemStats.unseen(at: clock.now()))
        progressRepository.save(all, for: instrument)
    }
}
