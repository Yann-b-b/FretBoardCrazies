import Combine
import Foundation

@MainActor
final class DrillViewModel: ObservableObject {
    @Published private(set) var state: DrillState = .idle
    @Published private(set) var detectedNote: Note?
    @Published private(set) var todayCount: Int = 0
    @Published private(set) var dayStreak: Int = 0
    @Published private(set) var comboCount: Int = 0
    @Published private(set) var beltRank: BeltRank
    @Published var errorMessage: String?
    @Published private(set) var lastWrongPosition: FretPosition?
    @Published private(set) var isMicrophoneAccessDenied = false
    @Published private(set) var upcomingPrompt: DrillPrompt?
    @Published private(set) var announcement: DrillAnnouncement?
    @Published private(set) var questBoard: DailyQuestBoard
    @Published private(set) var isSpeaking = false
    @Published private(set) var speedMeter: SpeedMeter

    private let listener: DrillInputListener
    private let microphonePermission: MicrophonePermissionRequesting?
    private let touchSubmit: ((FretPosition) -> Void)?
    private var hasCountedWrongTap = false
    private let selectNextPrompt: SelectNextPromptUseCase
    private let validateNote: ValidateNoteUseCase
    private let stateMachine: DrillStateMachine
    private let progressRepository: DrillProgressRepositoryProtocol
    private let recordAnswer: RecordAnswerUseCase
    private let clock: Clock
    private let scheduler: DrillScheduler
    private let allowedStrings: () -> Set<Int>
    private let allowedNoteNames: () -> Set<NoteName>
    private let fretRange: () -> ClosedRange<Int>
    private let pacing: DrillPacing
    private let randomUnit: () -> Double
    private let startingCombo: Int
    private let startingComboOfLaterRuns: Int?
    private var hasEndedARun = false
    private let startingFastAnswers: Int
    private let speedPace: SpeedPace
    private let instrument: Instrument
    private let focusItems: Set<DrillItemKey>?
    let openStringDrill: OpenStringDrill?
    private var lastTappedPosition: FretPosition?
    private var promptSequence: PromptSequence?
    private let sprintClock: SprintClock
    private let handsFree: HandsFreeTurns
    private let notePlayer: NotePlaying
    private let playsNotesOnTap: () -> Bool

    private var countdownToken: AnyCancellable?
    private var autoAdvanceToken: AnyCancellable?
    private var sprintChanges: AnyCancellable?
    private var countdownRemaining = 0

    init(
        input: NoteInputSource,
        microphonePermission: MicrophonePermissionRequesting? = nil,
        touchSubmit: ((FretPosition) -> Void)? = nil,
        selectNextPrompt: SelectNextPromptUseCase,
        validateNote: ValidateNoteUseCase,
        stateMachine: DrillStateMachine,
        progressRepository: DrillProgressRepositoryProtocol,
        recordAnswer: RecordAnswerUseCase,
        clock: Clock,
        scheduler: DrillScheduler,
        allowedStrings: @escaping () -> Set<Int>,
        allowedNoteNames: @escaping () -> Set<NoteName>,
        fretRange: @escaping () -> ClosedRange<Int>,
        pacing: DrillPacing,
        randomUnit: @escaping () -> Double,
        startingCombo: Int = 0,
        startingComboOfLaterRuns: Int? = nil,
        startingFastAnswers: Int = 0,
        instrument: Instrument = Instruments.guitar,
        focusItems: Set<DrillItemKey>? = nil,
        promptSequence: PromptSequence? = nil,
        sprint: SprintProgress? = nil,
        handsFree: HandsFreeCoordinator? = nil,
        notePlayer: NotePlaying = SilentNotePlayer(),
        playsNotesOnTap: @escaping () -> Bool = { true },
        answerCuePlayer: AnswerCuePlaying = SilentAnswerCuePlayer()
    ) {
        listener = DrillInputListener(input: input)
        self.microphonePermission = microphonePermission
        self.touchSubmit = touchSubmit
        self.selectNextPrompt = selectNextPrompt
        self.validateNote = validateNote
        self.stateMachine = stateMachine
        self.progressRepository = progressRepository
        self.recordAnswer = recordAnswer
        self.clock = clock
        self.scheduler = scheduler
        self.allowedStrings = allowedStrings
        self.allowedNoteNames = allowedNoteNames
        self.fretRange = fretRange
        self.pacing = pacing
        self.randomUnit = randomUnit
        self.startingCombo = startingCombo
        self.startingComboOfLaterRuns = startingComboOfLaterRuns
        self.startingFastAnswers = startingFastAnswers
        let speedPace = touchSubmit == nil ? SpeedPace.microphone : SpeedPace.touch
        self.speedPace = speedPace
        self.speedMeter = SpeedMeter(pace: speedPace)
        self.instrument = instrument
        self.focusItems = focusItems
        openStringDrill = OpenStringDrill(items: focusItems, instrument: instrument)
        self.promptSequence = promptSequence
        sprintClock = SprintClock(sprint: sprint, clock: clock, scheduler: scheduler)
        self.handsFree = HandsFreeTurns(coordinator: handsFree, cuePlayer: answerCuePlayer, scheduler: scheduler, clock: clock)
        self.notePlayer = notePlayer
        self.playsNotesOnTap = playsNotesOnTap
        sprint?.finishIfOver(now: clock.now())
        let standing = recordAnswer.standing(now: clock.now())
        self.questBoard = standing.questBoard
        self.todayCount = standing.todayCount
        self.dayStreak = standing.dayStreak
        self.beltRank = standing.beltRank

        stateMachine.onStateChange = { [weak self] newState in
            self?.state = newState
        }
        sprintChanges = sprint?.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }
        self.handsFree.tellWhenSpeakingChanges { [weak self] isSpeaking in self?.isSpeaking = isSpeaking }
    }

    var sprint: SprintProgress? { sprintClock.sprint }

    var coversASingleFreePracticeString: Bool { focusItems == nil && allowedStrings().count == 1 }

    func stringMention(for prompt: DrillPrompt) -> PromptStringMention {
        if let openStringDrill {
            return openStringDrill.register(of: prompt.targetNote).map(PromptStringMention.register) ?? .none
        }
        return coversASingleFreePracticeString ? .none : .number(prompt.string)
    }

    var isHandsFree: Bool { handsFree.isOn }

    private var answeringMedium: SprintMedium {
        if touchSubmit != nil { return .touch }
        return isHandsFree ? .handsFree : .instrument
    }

    var playsComboSounds: Bool { !isHandsFree }

    func start() {
        guard !sprintClock.isFinished else { return }
        handsFree.stopSpeaking()
        countdownToken = nil
        autoAdvanceToken = nil
        if state == .idle {
            comboCount = hasEndedARun ? startingComboOfLaterRuns ?? startingCombo : startingCombo
            speedMeter = .primed(pace: speedPace, fastAnswers: startingFastAnswers, at: clock.now())
        }
        upcomingPrompt = nil
        announcement = nil
        lastWrongPosition = nil
        errorMessage = nil
        isMicrophoneAccessDenied = false
        guard let prompt = nextPrompt(excluding: promptOnScreen?.itemKey) else {
            errorMessage = DrillScopeCopy.nothingToPractise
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
        guard beginSprint() else { return }
        if pacing.countsDownBeforeFirstPrompt {
            beginCountdown(prompt: prompt)
        } else {
            beginPlaying(prompt: prompt)
        }
    }

    private func beginSprint() -> Bool {
        sprintClock.begin { [weak self] in self?.endSprintIfOver() }
    }

    @discardableResult
    private func endSprintIfOver() -> Bool {
        guard sprintClock.finishIfOver() else { return false }
        halt()
        return true
    }

    func stop() {
        sprintClock.finish()
        halt()
    }

    func handsFreeWasSwitched() {
        guard !handsFree.isOn, handsFree.isSpeaking else { return }
        handsFree.stopSpeaking()
        guard case .playing(_, let prompt) = state else { return }
        listen(afterSaying: prompt)
    }

    func leaveHandsFreeDrill() {
        guard isHandsFree, state != .idle else { return }
        halt()
    }

    func leaveDrill() {
        leaveHandsFreeDrill()
        notePlayer.stop()
        guard listener.isEngineRunning else { return }
        listener.forgetTheEngine()
        guard touchSubmit == nil else { return }
        if state != .idle { halt() }
        listener.stopTheSource()
    }

    private func halt() {
        handsFree.stopSpeaking()
        countdownToken = nil
        autoAdvanceToken = nil
        sprintClock.stopTicking()
        stopListening()
        stateMachine.transition(to: .idle)
        detectedNote = nil
        upcomingPrompt = nil
        comboCount = 0
        hasEndedARun = true
    }

    func submitTouch(_ position: FretPosition) {
        guard case .playing(_, let prompt) = state else { return }
        guard openStringDrill != nil || position.string == prompt.string else { return }
        lastTappedPosition = position
        touchSubmit?(position)
    }

    private func nextPrompt(excluding excludedKey: DrillItemKey? = nil) -> DrillPrompt? {
        let frets = fretRange()
        let prompt = promptSequence?.next().flatMap { selectNextPrompt.prompt(toFind: $0, frets: frets) } ?? selectNextPrompt.next(
            allowedStrings: allowedStrings(),
            allowedNoteNames: allowedNoteNames(),
            maxFretInclusive: frets.upperBound,
            minFretInclusive: frets.lowerBound,
            excluding: excludedKey,
            onlyItems: focusItems,
            stats: progressRepository.loadAll(for: instrument),
            randomUnit: randomUnit
        )
        return prompt.map(handsFree.askedAloud)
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
        guard handsFree.isOn else {
            startListening()
            return
        }
        stopListening()
        guard startInput() else { return }
        handsFree.say(prompt, mentioning: stringMention(for: prompt)) { [weak self] in self?.listen(afterSaying: prompt) }
    }

    private func listen(afterSaying prompt: DrillPrompt) {
        guard case .playing(_, prompt) = state else { return }
        stateMachine.transition(to: .playing(startTime: clock.now(), prompt: prompt))
        startListening()
        handsFree.afterAnUnansweredWait { [weak self] in self?.sayAgain(prompt) }
    }

    private func sayAgain(_ prompt: DrillPrompt) {
        guard handsFree.isOn, case .playing(_, prompt) = state else { return }
        stopListening()
        handsFree.say(prompt, mentioning: stringMention(for: prompt)) { [weak self] in self?.resumeListening(to: prompt) }
    }

    private func resumeListening(to prompt: DrillPrompt) {
        guard case .playing(_, prompt) = state else { return }
        startListening()
    }

    private func prepareUpcomingPrompt(after prompt: DrillPrompt) {
        let playerIsFast = comboCount >= DrillTuning.upcomingPromptPreviewStreak
        upcomingPrompt = playerIsFast ? nextPrompt(excluding: prompt.itemKey) : nil
    }

    private func advance() {
        handsFree.stopSpeaking()
        countdownToken = nil
        autoAdvanceToken = nil
        lastWrongPosition = nil
        hasCountedWrongTap = false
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
        guard startInput() else { return }
        subscribeToInput()
    }

    private func subscribeToInput() {
        handsFree.listeningResumed()
        listener.hear { [weak self] note in self?.handle(note) }
    }

    private func startInput() -> Bool {
        do {
            if try listener.startEngineIfNeeded() {
                prepareNotePlayer()
            }
            return true
        } catch {
            errorMessage = "Could not start input: \(error.localizedDescription)"
            return false
        }
    }

    private func stopListening() {
        listener.stopHearing()
        handsFree.forgetWhatWasWaitingToHappen()
    }

    private func soundCue(_ cue: AnswerCue, whileAnswering prompt: DrillPrompt) {
        handsFree.sound(cue, holdingListening: listener.stopHearing) { [weak self] in
            self?.listenAgain(afterCueFor: prompt)
        }
    }

    private func listenAgain(afterCueFor prompt: DrillPrompt) {
        guard case .playing(_, prompt) = state, !handsFree.isSpeaking else { return }
        subscribeToInput()
    }

    private func prepareNotePlayer() {
        guard touchSubmit != nil, playsNotesOnTap() else { return }
        notePlayer.prepare()
    }

    private func soundTappedNote(_ note: Note) {
        guard touchSubmit != nil, playsNotesOnTap() else { return }
        notePlayer.play(note, on: instrument)
    }

    private func wrongPosition(of note: Note, whileAnswering prompt: DrillPrompt) -> FretPosition? {
        if openStringDrill != nil, touchSubmit != nil { return lastTappedPosition }
        return instrument.positions(for: note, maxFretInclusive: 12).first { $0.string == prompt.string }
    }

    private func countWrongTapOncePerPrompt() {
        guard touchSubmit != nil, !hasCountedWrongTap else { return }
        hasCountedWrongTap = true
        comboCount = 0
        recordAnswer.recordWrongTap(now: clock.now())
    }

    private func handle(_ note: Note) {
        detectedNote = note
        guard case .playing(let startTime, let prompt) = state, !endSprintIfOver() else { return }
        guard validateNote.execute(detected: note, prompt: prompt, instrument: instrument) else {
            lastWrongPosition = wrongPosition(of: note, whileAnswering: prompt)
            countWrongTapOncePerPrompt()
            if handsFree.wrongNoteDeservesCue(note) {
                soundCue(.wrong, whileAnswering: prompt)
            }
            return
        }
        lastWrongPosition = nil
        stopListening()
        soundTappedNote(note)
        let now = clock.now()
        handsFree.heardRightNote(note, at: now)
        soundCue(.right, whileAnswering: prompt)
        let reaction = now.timeIntervalSince(startTime)
        if !hasCountedWrongTap { speedMeter.recordCorrect(reactionTime: reaction, at: now) }
        show(recordAnswer.recordCorrect(for: prompt, reactionTime: reaction, comboBefore: comboCount, afterAWrongTap: hasCountedWrongTap, answeredBy: answeringMedium, now: now))
        stateMachine.transition(to: .success(reactionTime: reaction, prompt: prompt))
        let holdSeconds = pacing.holdSeconds(showingAnnouncement: announcement != nil)
        guard holdSeconds > 0 else {
            advance()
            return
        }
        autoAdvanceToken = scheduler.scheduleAfter(holdSeconds) { [weak self] in self?.advance() }
    }

    private func show(_ outcome: CorrectAnswerOutcome) {
        comboCount = outcome.combo
        beltRank = outcome.standing.beltRank
        todayCount = outcome.standing.todayCount
        dayStreak = outcome.standing.dayStreak
        announcement = DrillAnnouncement.mostImportant(recorded: outcome.recorded)
        questBoard = outcome.standing.questBoard
    }
}
