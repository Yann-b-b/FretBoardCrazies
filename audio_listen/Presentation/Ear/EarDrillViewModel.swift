import Combine
import Foundation

enum EarDrillState: Equatable {
    case idle
    case asked(DrillPrompt, since: Date)
    case success(DrillPrompt, reactionTime: TimeInterval)

    var prompt: DrillPrompt? {
        switch self {
        case .idle: nil
        case .asked(let prompt, _), .success(let prompt, _): prompt
        }
    }
}

@MainActor
final class EarDrillViewModel: ObservableObject {
    static let secondsASuccessIsHeld: TimeInterval = 1.5

    @Published private(set) var state = EarDrillState.idle
    @Published private(set) var wrongAnswers: Set<NoteName> = []
    @Published private(set) var streak = 0
    @Published private(set) var errorMessage: String?
    @Published private(set) var isHearingSpokenAnswers = false
    @Published private(set) var spokenAnswerProblem: String?

    let instrument: Instrument
    let standing: PlayerStanding

    private let selectNextPrompt: SelectNextPromptUseCase
    private let updateStats: UpdateItemStatsUseCase
    private let progressRepository: DrillProgressRepositoryProtocol
    private let clock: Clock
    private let scheduler: DrillScheduler
    private let allowedStrings: () -> Set<Int>
    private let allowedNoteNames: () -> Set<NoteName>
    private let fretRange: () -> ClosedRange<Int>
    private let randomUnit: () -> Double
    private let notePlayer: NotePlaying
    private let spokenNotes: SpokenNoteListening
    private let questionSound: QuestionSoundSession
    private let spokenAnswerStore: SpokenAnswerStore

    private var spokenSubscriptions: Set<AnyCancellable> = []
    private var advanceToken: AnyCancellable?

    init(
        instrument: Instrument,
        standing: PlayerStanding,
        selectNextPrompt: SelectNextPromptUseCase,
        updateStats: UpdateItemStatsUseCase,
        progressRepository: DrillProgressRepositoryProtocol,
        clock: Clock,
        scheduler: DrillScheduler,
        scope: DrillScope,
        randomUnit: @escaping () -> Double,
        notePlayer: NotePlaying,
        spokenNotes: SpokenNoteListening,
        questionSound: QuestionSoundSession,
        spokenAnswerStore: SpokenAnswerStore
    ) {
        self.instrument = instrument
        self.standing = standing
        self.selectNextPrompt = selectNextPrompt
        self.updateStats = updateStats
        self.progressRepository = progressRepository
        self.clock = clock
        self.scheduler = scheduler
        allowedStrings = scope.allowedStrings
        allowedNoteNames = scope.allowedNoteNames
        fretRange = scope.fretRange
        self.randomUnit = randomUnit
        self.notePlayer = notePlayer
        self.spokenNotes = spokenNotes
        self.questionSound = questionSound
        self.spokenAnswerStore = spokenAnswerStore
    }

    func start() async {
        errorMessage = nil
        spokenAnswerProblem = nil
        questionSound.soundEvenWhenSilenced()
        notePlayer.prepare()
        askNext()
        if state != .idle, spokenAnswerStore.load() {
            await hearSpokenAnswers()
        }
    }

    func toggleSpokenAnswers() async {
        guard isHearingSpokenAnswers else {
            await hearSpokenAnswers()
            return
        }
        stopHearingSpokenAnswers()
        spokenAnswerStore.save(false)
    }

    func skip() {
        if case .asked(let prompt, _) = state {
            record(prompt) { updateStats.applyMiss(to: $0, now: clock.now()) }
            streak = 0
        }
        askNext()
    }

    func next() {
        askNext()
    }

    func hearAgain() {
        guard case .asked(let prompt, _) = state else { return }
        notePlayer.play(prompt.targetNote, on: instrument)
    }

    func answer(_ name: NoteName) {
        guard case .asked(let prompt, let since) = state else { return }
        guard name == prompt.targetNote.name else {
            wrongAnswers.insert(name)
            streak = 0
            return
        }
        let now = clock.now()
        let reactionTime = now.timeIntervalSince(since)
        record(prompt) { updateStats.applyCorrect(to: $0, reactionTime: reactionTime, now: now) }
        streak += 1
        state = .success(prompt, reactionTime: reactionTime)
        advanceToken = scheduler.scheduleAfter(Self.secondsASuccessIsHeld) { [weak self] in self?.askNext() }
    }

    func stop() {
        advanceToken = nil
        notePlayer.stop()
        wrongAnswers = []
        streak = 0
        state = .idle
        stopHearingSpokenAnswers()
        questionSound.followTheSilentSwitch()
    }

    private func askNext() {
        advanceToken = nil
        wrongAnswers = []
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
        spokenNotes.forgetWhatWasSaid()
        state = .asked(prompt, since: clock.now())
        notePlayer.play(prompt.targetNote, on: instrument)
    }

    private func hearSpokenAnswers() async {
        spokenAnswerProblem = nil
        guard await spokenNotes.requestAccess() else {
            spokenAnswerProblem = SpokenAnswerCopy.denied
            spokenAnswerStore.save(false)
            return
        }
        guard state != .idle else { return }
        do {
            try spokenNotes.start()
        } catch {
            spokenAnswerProblem = error.localizedDescription
            spokenAnswerStore.save(false)
            questionSound.soundEvenWhenSilenced()
            return
        }
        spokenNotes.noteNames
            .sink { [weak self] name in self?.answer(name) }
            .store(in: &spokenSubscriptions)
        spokenNotes.problems
            .sink { [weak self] problem in self?.stopHearingSpokenAnswers(because: problem) }
            .store(in: &spokenSubscriptions)
        isHearingSpokenAnswers = true
        spokenAnswerStore.save(true)
    }

    private func stopHearingSpokenAnswers(because problem: String? = nil) {
        spokenSubscriptions.removeAll()
        spokenNotes.stop()
        isHearingSpokenAnswers = false
        spokenAnswerProblem = problem
        if state != .idle {
            questionSound.soundEvenWhenSilenced()
        }
    }

    private func record(_ prompt: DrillPrompt, _ update: (ItemStats) -> ItemStats) {
        var all = progressRepository.loadAll(for: instrument)
        all[prompt.itemKey] = update(all[prompt.itemKey] ?? ItemStats.unseen(at: clock.now()))
        progressRepository.save(all, for: instrument)
    }
}
