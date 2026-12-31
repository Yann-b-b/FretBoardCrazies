import Combine
import Foundation
import Testing
@testable import audio_listen

private final class SprintNoteSource: NoteInputSource {
    let subject = PassthroughSubject<Note, Never>()
    var notes: AnyPublisher<Note, Never> { subject.eraseToAnyPublisher() }
    func start() throws {}
    func stop() {}
}

private final class SprintBestsSpy: SprintBestKeeping {
    private(set) var recorded: [Int] = []
    var stored = 0

    func bests(forStage stageID: Int, instrument: Instrument) -> [SprintMedium: Int] { [.touch: stored] }

    func record(score: Int, forStage stageID: Int, medium: SprintMedium, instrument: Instrument) -> Bool {
        recorded.append(score)
        guard score > stored else { return false }
        stored = score
        return true
    }

    func totalStars() -> Int { PathStars.stars(forBest: stored, in: .touch) }
}

private struct GrantedMicrophone: MicrophonePermissionRequesting {
    let status = MicrophonePermissionStatus.granted
    func request() async -> MicrophonePermissionStatus { status }
}

private final class SilentPitchDetector: PitchDetectorProtocol {
    var currentPitch: AnyPublisher<DetectedPitch, Never> { Empty().eraseToAnyPublisher() }
    func start() throws {}
    func stop() {}
}

@MainActor
private struct SprintDrill {
    let source = SprintNoteSource()
    let clock = FakeClock()
    let scheduler = FakeScheduler()
    let bests = SprintBestsSpy()
    let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    let sprint: SprintProgress
    let viewModel: DrillViewModel

    init(pacing: DrillPacing = .sprint) {
        let sprint = SprintProgress(stageID: 1, instrument: Instruments.guitar, bests: bests, run: nil)
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        self.sprint = sprint
        viewModel = DrillViewModel(
            input: source,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0.0),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: repository,
            recordAnswer: RecordAnswerUseCase(
                instrument: Instruments.guitar,
                updateStats: UpdateItemStatsUseCase(),
                progressRepository: repository,
                dailyHistory: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                questsForDay: { _ in [] },
                sprint: sprint,
                path: .learningOnly
            ),
            clock: clock,
            scheduler: scheduler,
            allowedStrings: { Set([6]) },
            allowedNoteNames: { [.e, .a] },
            fretRange: { 0...11 },
            pacing: pacing,
            randomUnit: { 0.0 },
            sprint: sprint
        )
    }

    var promptOnScreen: DrillPrompt? {
        if case .playing(_, let prompt) = viewModel.state { return prompt }
        return nil
    }

    func answerCorrectly() async {
        guard let prompt = promptOnScreen else { return }
        source.subject.send(prompt.targetNote)
        await drainMainQueue()
    }
}

@MainActor
private func drainMainQueue() async {
    await withCheckedContinuation { continuation in
        DispatchQueue.main.async { continuation.resume() }
    }
}

@MainActor
struct SprintDrillViewModelTests {
    @Test func sprintShowsItsFirstPromptAtOnceAndStartsTheClockThere() {
        let drill = SprintDrill()
        #expect(drill.sprint.run == nil)
        drill.viewModel.start()
        #expect(drill.promptOnScreen != nil)
        #expect(drill.sprint.run?.startedAt == drill.clock.now())
    }

    @Test func correctAnswerMovesToTheNextPromptWithoutAHold() async {
        let drill = SprintDrill()
        drill.viewModel.start()
        let first = drill.promptOnScreen
        await drill.answerCorrectly()
        #expect(drill.promptOnScreen != nil)
        #expect(drill.promptOnScreen != first)
        #expect(drill.scheduler.requestedDelays.isEmpty)
        #expect(drill.sprint.correctCount == 1)
        #expect(drill.viewModel.comboCount == 1)
        #expect(drill.viewModel.todayCount == 1)
    }

    @Test func wrongNoteCostsNothingButTime() async {
        let drill = SprintDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.source.subject.send(Note(.c, octave: 5))
        await drainMainQueue()
        #expect(drill.promptOnScreen == prompt)
        #expect(drill.sprint.correctCount == 0)
        #expect(drill.sprint.result == nil)
    }

    @Test func timeUpStopsTheDrillAndReportsTheResult() async {
        let drill = SprintDrill()
        drill.viewModel.start()
        await drill.answerCorrectly()
        await drill.answerCorrectly()
        drill.clock.advance(by: 30)
        drill.scheduler.fireRepeatingTick()
        #expect(drill.sprint.secondsLeft == 30)
        #expect(drill.promptOnScreen != nil)
        drill.clock.advance(by: 30)
        drill.scheduler.fireRepeatingTick()
        #expect(drill.viewModel.state == .idle)
        #expect(drill.sprint.result == SprintResult(score: 2, best: 2, isNewBest: true, reachedTarget: false, endedEarly: false, totalStarsBefore: 0, totalStars: 0))
        #expect(drill.bests.recorded == [2])
    }

    @Test func answerArrivingAfterTimeUpIsNotCountedAnywhere() async {
        let drill = SprintDrill()
        drill.viewModel.start()
        drill.clock.advance(by: 61)
        await drill.answerCorrectly()
        #expect(drill.viewModel.state == .idle)
        #expect(drill.sprint.result?.score == 0)
        #expect(drill.viewModel.todayCount == 0)
    }

    @Test func endingEarlyFinishesTheSprintWithTheScoreSoFar() async {
        let drill = SprintDrill()
        drill.viewModel.start()
        await drill.answerCorrectly()
        drill.viewModel.stop()
        #expect(drill.viewModel.state == .idle)
        #expect(drill.sprint.result?.score == 1)
        #expect(drill.sprint.result?.endedEarly == true)
        drill.viewModel.start()
        #expect(drill.viewModel.state == .idle)
    }

    @Test func sprintThatRanOutWhileAwayIsFinishedWhenTheDrillOpens() {
        let bests = SprintBestsSpy()
        let clock = FakeClock()
        let sprint = SprintProgress(
            stageID: 1,
            instrument: Instruments.guitar,
            bests: bests,
            run: SprintRun(startedAt: clock.now().addingTimeInterval(-90), correctCount: 12)
        )
        let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        _ = DrillViewModel(
            input: SprintNoteSource(),
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0.0),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: repository,
            recordAnswer: RecordAnswerUseCase(
                instrument: Instruments.guitar,
                updateStats: UpdateItemStatsUseCase(),
                progressRepository: repository,
                dailyHistory: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                questsForDay: { _ in [] },
                sprint: sprint,
                path: .learningOnly
            ),
            clock: clock,
            scheduler: FakeScheduler(),
            allowedStrings: { Set([6]) },
            allowedNoteNames: { [.e, .a] },
            fretRange: { 0...11 },
            pacing: .sprint,
            randomUnit: { 0.0 },
            sprint: sprint
        )
        #expect(sprint.result?.score == 12)
    }
}

struct DrillPacingTests {
    @Test func sessionHoldsACorrectAnswerAndLongerForAnAnnouncement() {
        let pacing = DrillPacing.session(countdownEnabled: true)
        #expect(pacing.countsDownBeforeFirstPrompt)
        #expect(pacing.holdSeconds(showingAnnouncement: false) == 1.0)
        #expect(pacing.holdSeconds(showingAnnouncement: true) == DrillTuning.announcementHoldSeconds)
    }

    @Test func sprintNeverCountsDownOrHolds() {
        #expect(!DrillPacing.sprint.countsDownBeforeFirstPrompt)
        #expect(DrillPacing.sprint.holdSeconds(showingAnnouncement: false) == 0)
        #expect(DrillPacing.sprint.holdSeconds(showingAnnouncement: true) == 0)
    }
}

struct RecordAnswerInASprintTests {
    private let now = Date(timeIntervalSince1970: 1_780_000_000)
    private let prompt = DrillPrompt(direction: .findPosition, targetNote: Note(.e, octave: 2), string: 6)

    @Test func correctAnswerCountsInTheSprintAndTowardsTheDay() {
        let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        let sprint = SprintProgress(stageID: 1, instrument: Instruments.guitar, bests: SprintBestsSpy(), run: nil)
        sprint.begin(now: now)
        let useCase = RecordAnswerUseCase(
            instrument: Instruments.guitar,
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
            dailyHistory: DailyHistoryStore(defaults: defaults, calendar: .current),
            playerRecord: PlayerRecordStore(defaults: defaults, calendar: .current),
            questsForDay: { _ in [] },
            sprint: sprint,
            path: .learningOnly
        )
        let outcome = useCase.recordCorrect(for: prompt, reactionTime: 1, comboBefore: 0, afterAWrongTap: false, answeredBy: .touch, now: now)
        #expect(sprint.correctCount == 1)
        #expect(outcome.standing.todayCount == 1)
        let afterAWrongTap = useCase.recordCorrect(for: prompt, reactionTime: 1, comboBefore: 1, afterAWrongTap: true, answeredBy: .touch, now: now)
        #expect(sprint.correctCount == 1)
        #expect(afterAWrongTap.standing.todayCount == 2)
    }
}

struct DrillInputFactoryTests {
    private let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!

    private func makeFactory(nameNoteProbability: Double? = nil) -> DrillInputFactory {
        DrillInputFactory(
            overrides: LaunchOverrides(
                nameNoteProbability: nameNoteProbability,
                microphonePermission: GrantedMicrophone(),
                makePitchDetector: { SilentPitchDetector() }
            ),
            allowedStringsStore: GameAllowedStringsStore(defaults: defaults),
            allowedNoteNames: UserDefaultsAllowedNoteNamesProvider(store: GameAllowedNoteNamesStore(defaults: defaults)),
            fretRangeStore: FretRangeStore(defaults: defaults)
        )
    }

    @Test func tappingNeedsNoMicrophoneAndNeverAsksToNameANote() {
        let input = makeFactory().makeInput(mode: .tapping, instrument: Instruments.guitar)
        #expect(input.microphonePermission == nil)
        #expect(input.touchSubmit != nil)
        #expect(input.nameNoteProbability == 0)
    }

    @Test func tappedPositionArrivesAsItsNote() {
        let input = makeFactory().makeInput(mode: .tapping, instrument: Instruments.guitar)
        var heard: [Note] = []
        let subscription = input.source.notes.sink { heard.append($0) }
        input.touchSubmit?(FretPosition(string: 6, fret: 0))
        subscription.cancel()
        #expect(heard == [Note(.e, octave: 2)])
    }

    @Test func playingListensThroughTheMicrophoneAndSometimesAsksToNameANote() {
        let input = makeFactory().makeInput(mode: .instrument, instrument: Instruments.guitar)
        #expect(input.microphonePermission != nil)
        #expect(input.touchSubmit == nil)
        #expect(input.nameNoteProbability == DrillInputFactory.nameNoteProbabilityWhenPlaying)
    }

    @Test func launchOverrideReplacesTheNameNoteProbabilityWhenPlaying() {
        let input = makeFactory(nameNoteProbability: 1).makeInput(mode: .instrument, instrument: Instruments.guitar)
        #expect(input.nameNoteProbability == 1)
    }

    @Test func focusedScopeAsksOnlyTheFocusedNotesAcrossTheWholeNeck() {
        FretRangeStore(defaults: defaults).save(.upperHalf)
        let item = DrillItemKey(noteName: .c, string: 5)
        let scope = makeFactory().makeScope(focusItems: [item], instrument: Instruments.guitar)
        #expect(scope.focusItems == [item])
        #expect(scope.allowedStrings() == Set(1...6))
        #expect(scope.allowedNoteNames() == Set(NoteName.allCases))
        #expect(scope.fretRange() == FretRange.firstTwelve.frets)
    }

    @Test func freeScopeFollowsThePlayersChoices() {
        GameAllowedStringsStore(defaults: defaults).save([5, 6], for: Instruments.guitar)
        GameAllowedNoteNamesStore(defaults: defaults).save([.c, .d])
        FretRangeStore(defaults: defaults).save(.upperHalf)
        let scope = makeFactory().makeScope(focusItems: nil, instrument: Instruments.guitar)
        #expect(scope.focusItems == nil)
        #expect(scope.allowedStrings() == [5, 6])
        #expect(scope.allowedNoteNames() == [.c, .d])
        #expect(scope.fretRange() == FretRange.upperHalf.frets)
    }
}
