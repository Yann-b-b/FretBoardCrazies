import Combine
import Foundation

@MainActor
final class DrillViewModel: ObservableObject {
    @Published private(set) var state: DrillState = .idle
    @Published private(set) var detectedNote: Note?
    @Published private(set) var todayCount: Int = 0
    @Published private(set) var comboCount: Int = 0
    @Published private(set) var beltRank: BeltRank
    @Published var errorMessage: String?
    @Published private(set) var lastWrongPosition: FretPosition?
    @Published private(set) var isMicrophoneAccessDenied = false
    @Published private(set) var upcomingPrompt: DrillPrompt?
    @Published private(set) var announcement: DrillAnnouncement?
    @Published private(set) var sessionTally: SessionTally?
    @Published private(set) var questBoard: DailyQuestBoard

    private let input: NoteInputSource
    private let microphonePermission: MicrophonePermissionRequesting?
    private let touchSubmit: ((FretPosition) -> Void)?
    private let selectNextPrompt: SelectNextPromptUseCase
    private let updateStats: UpdateItemStatsUseCase
    private let validateNote: ValidateNoteUseCase
    private let stateMachine: DrillStateMachine
    private let progressRepository: DrillProgressRepositoryProtocol
    private let dailyHistoryStore: DailyHistoryStore
    private let playerRecordStore: PlayerRecordStore
    private let questsForDay: (Date) -> [Quest]
    private let clock: Clock
    private let scheduler: DrillScheduler
    private let allowedStrings: () -> Set<Int>
    private let allowedNoteNames: () -> Set<NoteName>
    private let fretRange: () -> ClosedRange<Int>
    private let countdownEnabled: Bool
    private let randomUnit: () -> Double
    private let startingCombo: Int
    private let successHoldSeconds: TimeInterval
    private let instrument: Instrument
    private let focusItems: Set<DrillItemKey>?
    private let session: SessionProgress?

    private var inputSubscription: AnyCancellable?
    private var countdownToken: AnyCancellable?
    private var autoAdvanceToken: AnyCancellable?
    private var engineStarted = false
    private var countdownRemaining = 0

    init(
        input: NoteInputSource,
        microphonePermission: MicrophonePermissionRequesting? = nil,
        touchSubmit: ((FretPosition) -> Void)? = nil,
        selectNextPrompt: SelectNextPromptUseCase,
        updateStats: UpdateItemStatsUseCase,
        validateNote: ValidateNoteUseCase,
        stateMachine: DrillStateMachine,
        progressRepository: DrillProgressRepositoryProtocol,
        dailyHistoryStore: DailyHistoryStore,
        playerRecordStore: PlayerRecordStore,
        questsForDay: @escaping (Date) -> [Quest],
        clock: Clock,
        scheduler: DrillScheduler,
        allowedStrings: @escaping () -> Set<Int>,
        allowedNoteNames: @escaping () -> Set<NoteName>,
        fretRange: @escaping () -> ClosedRange<Int>,
        countdownEnabled: Bool,
        randomUnit: @escaping () -> Double,
        startingCombo: Int = 0,
        successHoldSeconds: TimeInterval = 1.0,
        instrument: Instrument = Instruments.guitar,
        focusItems: Set<DrillItemKey>? = nil,
        session: SessionProgress? = nil
    ) {
        self.input = input
        self.microphonePermission = microphonePermission
        self.touchSubmit = touchSubmit
        self.selectNextPrompt = selectNextPrompt
        self.updateStats = updateStats
        self.validateNote = validateNote
        self.stateMachine = stateMachine
        self.progressRepository = progressRepository
        self.dailyHistoryStore = dailyHistoryStore
        self.playerRecordStore = playerRecordStore
        self.questsForDay = questsForDay
        self.clock = clock
        self.scheduler = scheduler
        self.allowedStrings = allowedStrings
        self.allowedNoteNames = allowedNoteNames
        self.fretRange = fretRange
        self.countdownEnabled = countdownEnabled
        self.randomUnit = randomUnit
        self.startingCombo = startingCombo
        self.successHoldSeconds = successHoldSeconds
        self.instrument = instrument
        self.focusItems = focusItems
        self.session = session
        self.sessionTally = session?.tally
        self.questBoard = playerRecordStore.questBoard(quests: questsForDay(clock.now()), now: clock.now())
        self.todayCount = playerRecordStore.todayCount(now: clock.now())
        self.beltRank = BeltRank.from(stats: progressRepository.loadAll(for: instrument), maxBox: DrillTuning.maxBox, universeSize: DrillTuning.universeSize(for: instrument))

        stateMachine.onStateChange = { [weak self] newState in
            self?.state = newState
        }
    }

    func start() {
        countdownToken = nil
        autoAdvanceToken = nil
        comboCount = startingCombo
        upcomingPrompt = nil
        announcement = nil
        lastWrongPosition = nil
        errorMessage = nil
        isMicrophoneAccessDenied = false
        guard let prompt = nextPrompt(excluding: promptOnScreen?.itemKey) else {
            errorMessage = "Select at least one string and note to practice."
            return
        }
        guard let microphonePermission else {
            begin(prompt: prompt)
            return
        }
        Task {
            guard await microphonePermission.statusRequestingIfNeeded() == .granted else {
                isMicrophoneAccessDenied = true
                errorMessage = MicrophonePermissionCopy.denied
                return
            }
            begin(prompt: prompt)
        }
    }

    private func begin(prompt: DrillPrompt) {
        if countdownEnabled {
            beginCountdown(prompt: prompt)
        } else {
            beginPlaying(prompt: prompt)
        }
    }

    func stop() {
        countdownToken = nil
        autoAdvanceToken = nil
        stopListening()
        stateMachine.transition(to: .idle)
        detectedNote = nil
        upcomingPrompt = nil
        comboCount = 0
    }

    func skip() {
        comboCount = 0
        if case .playing(_, let prompt) = state {
            recordMiss(for: prompt)
        }
        advance()
    }

    func submitTouch(_ position: FretPosition) {
        guard case .playing(_, let prompt) = state else { return }
        guard position.string == prompt.string else { return }
        touchSubmit?(position)
    }

    private func nextPrompt(excluding excludedKey: DrillItemKey? = nil) -> DrillPrompt? {
        let frets = fretRange()
        return selectNextPrompt.next(
            allowedStrings: allowedStrings(),
            allowedNoteNames: allowedNoteNames(),
            maxFretInclusive: frets.upperBound,
            minFretInclusive: frets.lowerBound,
            excluding: excludedKey,
            onlyItems: focusItems,
            stats: progressRepository.loadAll(for: instrument),
            now: clock.now(),
            randomUnit: randomUnit
        )
    }

    private func beginCountdown(prompt: DrillPrompt) {
        countdownRemaining = 3
        stateMachine.transition(to: .countdown(remaining: countdownRemaining, prompt: prompt))
        countdownToken = scheduler.scheduleRepeating(every: 1) { [weak self] in
            guard let self else { return }
            self.countdownRemaining -= 1
            if self.countdownRemaining > 0 {
                self.stateMachine.transition(to: .countdown(remaining: self.countdownRemaining, prompt: prompt))
            } else {
                self.countdownToken = nil
                self.beginPlaying(prompt: prompt)
            }
        }
    }

    private func beginPlaying(prompt: DrillPrompt) {
        stateMachine.transition(to: .playing(startTime: clock.now(), prompt: prompt))
        prepareUpcomingPrompt(after: prompt)
        startListening()
    }

    private func prepareUpcomingPrompt(after prompt: DrillPrompt) {
        let playerIsFast = comboCount >= DrillTuning.upcomingPromptPreviewStreak
        upcomingPrompt = playerIsFast ? nextPrompt(excluding: prompt.itemKey) : nil
    }

    private func advance() {
        countdownToken = nil
        autoAdvanceToken = nil
        lastWrongPosition = nil
        announcement = nil
        guard let prompt = upcomingPrompt ?? nextPrompt(excluding: promptOnScreen?.itemKey) else {
            stop()
            return
        }
        beginPlaying(prompt: prompt)
    }

    private var promptOnScreen: DrillPrompt? {
        switch state {
        case .idle: nil
        case .countdown(_, let prompt), .playing(_, let prompt), .success(_, let prompt): prompt
        }
    }

    private func startListening() {
        detectedNote = nil
        do {
            if !engineStarted {
                try input.start()
                engineStarted = true
            }
            inputSubscription = input.notes
                .receive(on: DispatchQueue.main)
                .sink { [weak self] note in self?.handle(note) }
        } catch {
            errorMessage = "Could not start input: \(error.localizedDescription)"
        }
    }

    private func stopListening() {
        inputSubscription?.cancel()
        inputSubscription = nil
    }

    private func handle(_ note: Note) {
        detectedNote = note
        guard case .playing(let startTime, let prompt) = state else { return }
        guard validateNote.execute(detected: note, target: prompt.targetNote) else {
            lastWrongPosition = instrument.positions(for: note, maxFretInclusive: 12).first { $0.string == prompt.string }
            return
        }
        lastWrongPosition = nil
        stopListening()
        let reaction = clock.now().timeIntervalSince(startTime)
        let isFast = reaction <= DrillTuning.fastReactionSeconds
        comboCount = isFast ? comboCount + 1 : 0
        recordCorrect(for: prompt, reactionTime: reaction, isFast: isFast)
        stateMachine.transition(to: .success(reactionTime: reaction, prompt: prompt))
        let holdSeconds = announcement == nil ? successHoldSeconds : DrillTuning.announcementHoldSeconds
        autoAdvanceToken = scheduler.scheduleAfter(holdSeconds) { [weak self] in self?.advance() }
    }

    private func recordCorrect(for prompt: DrillPrompt, reactionTime: TimeInterval, isFast: Bool) {
        var all = progressRepository.loadAll(for: instrument)
        let current = all[prompt.itemKey] ?? ItemStats.unseen(at: clock.now())
        all[prompt.itemKey] = updateStats.applyCorrect(to: current, reactionTime: reactionTime, now: clock.now())
        progressRepository.save(all, for: instrument)
        let mastered = all.values.count { $0.box >= DrillTuning.maxBox }
        dailyHistoryStore.recordCorrect(for: instrument, now: clock.now(), reactionTime: reactionTime, masteredCount: mastered)
        beltRank = BeltRank.from(stats: all, maxBox: DrillTuning.maxBox, universeSize: DrillTuning.universeSize(for: instrument))
        let answer = CorrectAnswer(
            key: prompt.itemKey,
            combo: comboCount,
            isFast: isFast,
            standing: InstrumentStanding.from(stats: all, instrument: instrument)
        )
        let quests = questsForDay(clock.now())
        let recorded = playerRecordStore.recordCorrect(answer, quests: quests, now: clock.now())
        let reachedSessionGoal = session.flatMap { $0.recordCorrect() ? $0.tally.goal : nil }
        sessionTally = session?.tally
        todayCount = recorded.record.todayCount(on: clock.now(), calendar: .current)
        announcement = DrillAnnouncement.mostImportant(reachedSessionGoal: reachedSessionGoal, recorded: recorded)
        questBoard = playerRecordStore.questBoard(quests: quests, now: clock.now())
    }

    private func recordMiss(for prompt: DrillPrompt) {
        var all = progressRepository.loadAll(for: instrument)
        let current = all[prompt.itemKey] ?? ItemStats.unseen(at: clock.now())
        all[prompt.itemKey] = updateStats.applyMiss(to: current, now: clock.now())
        progressRepository.save(all, for: instrument)
    }
}
