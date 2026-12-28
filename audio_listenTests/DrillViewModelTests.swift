import Combine
import Foundation
import Testing
@testable import audio_listen

struct DrillStateMachineTests {
    let prompt = DrillPrompt(direction: .findPosition, targetNote: Note(.c, octave: 3), string: 5)

    @Test func acceptsValidTransitionAndFiresCallback() {
        let sm = DrillStateMachine()
        var observed: [DrillState] = []
        sm.onStateChange = { observed.append($0) }
        let ok = sm.transition(to: .countdown(remaining: 3, prompt: prompt))
        #expect(ok)
        #expect(sm.state == .countdown(remaining: 3, prompt: prompt))
        #expect(observed.count == 1)
    }

    @Test func movesFromOnePromptStraightToTheNext() {
        let sm = DrillStateMachine()
        let nextPrompt = DrillPrompt(direction: .findPosition, targetNote: Note(.d, octave: 3), string: 4)
        sm.transition(to: .playing(startTime: Date(timeIntervalSince1970: 0), prompt: prompt))
        let ok = sm.transition(to: .playing(startTime: Date(timeIntervalSince1970: 1), prompt: nextPrompt))
        #expect(ok)
        #expect(sm.state == .playing(startTime: Date(timeIntervalSince1970: 1), prompt: nextPrompt))
    }

    @Test func countsDownThroughEachNumber() {
        let sm = DrillStateMachine()
        sm.transition(to: .countdown(remaining: 3, prompt: prompt))
        let ok = sm.transition(to: .countdown(remaining: 2, prompt: prompt))
        #expect(ok)
        #expect(sm.state == .countdown(remaining: 2, prompt: prompt))
    }

    @Test func rejectsInvalidTransition() {
        let sm = DrillStateMachine()
        let ok = sm.transition(to: .success(reactionTime: 1, prompt: prompt))
        #expect(!ok)
        #expect(sm.state == .idle)
    }
}

private final class StubNoteInputSource: NoteInputSource {
    let subject = PassthroughSubject<Note, Never>()
    var notes: AnyPublisher<Note, Never> { subject.eraseToAnyPublisher() }
    private(set) var startCalled = false
    private(set) var stopCount = 0
    func start() throws { startCalled = true }
    func stop() { stopCount += 1 }
}

@MainActor
private func makeViewModel(
    source: StubNoteInputSource,
    clock: FakeClock,
    scheduler: FakeScheduler,
    countdownEnabled: Bool
) -> (DrillViewModel, DrillProgressRepositoryProtocol) {
    let suite = "test.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    let repo = UserDefaultsDrillProgressRepository(defaults: defaults)
    let vm = DrillViewModel(
        input: source,
        selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0.0),
        validateNote: ValidateNoteUseCase(),
        stateMachine: DrillStateMachine(),
        progressRepository: repo,
        recordAnswer: RecordAnswerUseCase(
            instrument: Instruments.guitar,
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: repo,
            dailyHistory: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
            playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
            questsForDay: { _ in [] },
            session: nil,
            path: .learningOnly
        ),
        clock: clock,
        scheduler: scheduler,
        allowedStrings: { Set([6]) },
        allowedNoteNames: { [.e] },
        fretRange: { 0...11 },
        pacing: .session(countdownEnabled: countdownEnabled),
        randomUnit: { 0.0 }
    )
    return (vm, repo)
}

private final class TouchSubmitSpy {
    var submitted: [FretPosition] = []
}

@MainActor
private func makeTouchViewModel() -> (DrillViewModel, TouchSubmitSpy) {
    let spy = TouchSubmitSpy()
    let suite = "test.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    let repo = UserDefaultsDrillProgressRepository(defaults: defaults)
    let vm = DrillViewModel(
        input: StubNoteInputSource(),
        touchSubmit: { spy.submitted.append($0) },
        selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0.0),
        validateNote: ValidateNoteUseCase(),
        stateMachine: DrillStateMachine(),
        progressRepository: repo,
        recordAnswer: RecordAnswerUseCase(
            instrument: Instruments.guitar,
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: repo,
            dailyHistory: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
            playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
            questsForDay: { _ in [] },
            session: nil,
            path: .learningOnly
        ),
        clock: FakeClock(),
        scheduler: FakeScheduler(),
        allowedStrings: { Set([6]) },
        allowedNoteNames: { [.e] },
        fretRange: { 0...11 },
        pacing: .session(countdownEnabled: false),
        randomUnit: { 0.0 }
    )
    return (vm, spy)
}

struct DrillViewModelTests {
    @Test @MainActor func startWithoutCountdownEntersPlaying() {
        let source = StubNoteInputSource()
        let (vm, _) = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        if case .playing(_, let prompt) = vm.state {
            #expect(prompt.string == 6)
            #expect(prompt.targetNote.name == .e)
        } else {
            Issue.record("Expected playing state, got \(vm.state)")
        }
        #expect(source.startCalled)
    }

    @Test @MainActor func emptyAllowedSetsShowsError() {
        let source = StubNoteInputSource()
        let suite = "test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let vm = DrillViewModel(
            input: source,
            selectNextPrompt: SelectNextPromptUseCase(),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
            recordAnswer: RecordAnswerUseCase(
                instrument: Instruments.guitar,
                updateStats: UpdateItemStatsUseCase(),
                progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
                dailyHistory: DailyHistoryStore(defaults: defaults),
                playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                questsForDay: { _ in [] },
                session: nil,
                path: .learningOnly
            ),
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            allowedStrings: { [] },
            allowedNoteNames: { [.e] },
            fretRange: { 0...11 },
            pacing: .session(countdownEnabled: false),
            randomUnit: { 0.0 }
        )
        vm.start()
        #expect(vm.errorMessage != nil)
        #expect(vm.state == .idle)
    }

    @Test @MainActor func correctNoteTransitionsToSuccessAndRecordsReaction() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, repo) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 2.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        if case .success(let reaction, _) = vm.state {
            #expect(reaction == 2.0)
        } else {
            Issue.record("Expected success state, got \(vm.state)")
        }
        #expect(vm.todayCount == 1)
        let key = DrillItemKey(noteName: .e, string: 6)
        #expect(repo.loadAll(for: Instruments.guitar)[key]?.correct == 1)
    }

    @Test @MainActor func countdownTicksThenPlays() {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let (vm, _) = makeViewModel(source: source, clock: FakeClock(), scheduler: scheduler, countdownEnabled: true)
        vm.start()
        if case .countdown(let r, _) = vm.state { #expect(r == 3) } else { Issue.record("expected countdown") }
        scheduler.fireRepeatingTick()
        if case .countdown(let r, _) = vm.state { #expect(r == 2) } else { Issue.record("expected countdown at 2, got \(vm.state)") }
        scheduler.fireRepeatingTick()
        if case .countdown(let r, _) = vm.state { #expect(r == 1) } else { Issue.record("expected countdown at 1, got \(vm.state)") }
        scheduler.fireRepeatingTick()
        if case .playing = vm.state {} else { Issue.record("expected playing after 3 ticks, got \(vm.state)") }
    }

    @Test @MainActor func skipAppliesMiss() {
        let source = StubNoteInputSource()
        let (vm, repo) = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        vm.skip()
        let key = DrillItemKey(noteName: .e, string: 6)
        #expect(repo.loadAll(for: Instruments.guitar)[key]?.attempts == 1)
        #expect(repo.loadAll(for: Instruments.guitar)[key]?.correct == 0)
    }

    @Test @MainActor func skipDuringCountdownCancelsCountdown() {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let (vm, _) = makeViewModel(source: source, clock: FakeClock(), scheduler: scheduler, countdownEnabled: true)
        vm.start()
        vm.skip()
        guard case .playing = vm.state else { Issue.record("expected playing after skip from countdown, got \(vm.state)"); return }
        scheduler.fireRepeatingTick()
        guard case .playing = vm.state else { Issue.record("stale countdown tick mutated state after skip"); return }
    }

    @Test @MainActor func skipDuringSuccessDoesNotRecordMiss() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, repo) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        let key = DrillItemKey(noteName: .e, string: 6)
        let beforeAttempts = repo.loadAll(for: Instruments.guitar)[key]?.attempts ?? 0
        #expect(beforeAttempts == 1)
        vm.skip()
        let afterAttempts = repo.loadAll(for: Instruments.guitar)[key]?.attempts ?? 0
        #expect(afterAttempts == beforeAttempts)
    }

    @Test @MainActor func manualStartDuringSuccessCancelsStaleAutoAdvance() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let scheduler = FakeScheduler()
        let (vm, _) = makeViewModel(source: source, clock: clock, scheduler: scheduler, countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        vm.start()
        guard case .playing = vm.state else { Issue.record("expected playing after manual start, got \(vm.state)"); return }
        scheduler.firePendingAfter()
        guard case .playing = vm.state else { Issue.record("stale auto-advance fired after manual start"); return }
    }

    @Test @MainActor func correctAnswerRecordsDailyHistory() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let suite = "test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let history = DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian))
        let vm = DrillViewModel(
            input: source,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0.0),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
            recordAnswer: RecordAnswerUseCase(
                instrument: Instruments.guitar,
                updateStats: UpdateItemStatsUseCase(),
                progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
                dailyHistory: history,
                playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                questsForDay: { _ in [] },
                session: nil,
                path: .learningOnly
            ),
            clock: clock,
            scheduler: FakeScheduler(),
            allowedStrings: { Set([6]) },
            allowedNoteNames: { [.e] },
            fretRange: { 0...11 },
            pacing: .session(countdownEnabled: false),
            randomUnit: { 0.0 }
        )
        vm.start()
        clock.advance(by: 1.5)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.todayCount == 1)
        #expect(history.todayReps(for: Instruments.guitar, now: clock.now()) == 1)
    }

    @Test @MainActor func comboIncrementsOnFastCorrect() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, _) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.comboCount == 1)
    }

    @Test @MainActor func comboResetsOnSlowCorrect() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, _) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.comboCount == 1)
        vm.start()
        clock.advance(by: 5.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.comboCount == 0)
    }

    @Test @MainActor func comboResetsOnSkip() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, _) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.comboCount == 1)
        vm.skip()
        #expect(vm.comboCount == 0)
    }

    @Test @MainActor func nextKeepsTheComboAndRecordsNoMiss() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, repo) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.comboCount == 1)
        vm.start()
        guard case .playing = vm.state else { Issue.record("expected the next prompt after Next, got \(vm.state)"); return }
        vm.start()
        #expect(vm.comboCount == 1)
        let attempts = repo.loadAll(for: Instruments.guitar).values.reduce(0) { $0 + $1.attempts }
        #expect(attempts == 1)
    }

    @Test @MainActor func aDrillStartedAfterEndBeginsFromTheStartingCombo() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, _) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        vm.stop()
        vm.start()
        #expect(vm.comboCount == 0)
    }

    @Test @MainActor func comboResetsWhenTheDrillEnds() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, _) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.comboCount == 1)
        vm.stop()
        #expect(vm.comboCount == 0)
    }

    @Test @MainActor func beltRankStartsWhite() {
        let source = StubNoteInputSource()
        let (vm, _) = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), countdownEnabled: false)
        #expect(vm.beltRank.belt == .white)
        #expect(vm.beltRank.fraction == 0)
    }

    @Test @MainActor func wrongNoteSetsLastWrongPositionOnPromptString() async {
        let source = StubNoteInputSource()
        let (vm, _) = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        source.subject.send(Note(.f, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.lastWrongPosition == FretPosition(string: 6, fret: 1))
        if case .playing = vm.state {} else { Issue.record("should stay playing after a wrong answer") }
    }

    @Test @MainActor func touchOnAskedStringIsForwarded() {
        let (vm, spy) = makeTouchViewModel()
        vm.start()
        guard case .playing(_, let prompt) = vm.state else { Issue.record("expected playing"); return }
        #expect(prompt.string == 6)
        let tap = FretPosition(string: 6, fret: 3)
        vm.submitTouch(tap)
        #expect(spy.submitted == [tap])
    }

    @Test @MainActor func touchOnWrongStringIsIgnored() {
        let (vm, spy) = makeTouchViewModel()
        vm.start()
        vm.submitTouch(FretPosition(string: 2, fret: 5))
        #expect(spy.submitted.isEmpty)
        #expect(vm.lastWrongPosition == nil)
        if case .playing = vm.state {} else { Issue.record("off-string tap must not change state, got \(vm.state)") }
    }

    @Test @MainActor func touchIgnoredWhenNotPlaying() {
        let (vm, spy) = makeTouchViewModel()
        vm.submitTouch(FretPosition(string: 6, fret: 0))
        #expect(spy.submitted.isEmpty)
    }

    @Test @MainActor func correctNoteClearsLastWrongPosition() async {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let (vm, _) = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        source.subject.send(Note(.f, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.lastWrongPosition != nil)
        clock.advance(by: 1.0)
        source.subject.send(Note(.e, octave: 2))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(vm.lastWrongPosition == nil)
    }

    @Test @MainActor func leavingAMicrophoneDrillEndsItAndReleasesTheInputSoAToolCanTakeTheAudioSession() {
        let source = StubNoteInputSource()
        let (vm, _) = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), countdownEnabled: false)
        vm.start()
        #expect(source.startCalled)
        vm.leaveDrill()
        #expect(vm.state == .idle)
        #expect(source.stopCount == 1)
        vm.leaveDrill()
        #expect(source.stopCount == 1)
    }

    @Test @MainActor func leavingADrillThatNeverListenedOrIsPlayedByTouchLeavesTheInputAlone() {
        let source = StubNoteInputSource()
        let (idle, _) = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), countdownEnabled: false)
        idle.leaveDrill()
        #expect(source.stopCount == 0)
        let (touch, _) = makeTouchViewModel()
        touch.start()
        let stateBefore = touch.state
        touch.leaveDrill()
        #expect(touch.state == stateBefore)
    }
}

struct DrillViewModelUpcomingPromptTests {
    @MainActor
    private func makeViewModel(
        source: StubNoteInputSource,
        clock: FakeClock,
        scheduler: FakeScheduler,
        startingCombo: Int,
        startingComboOfLaterRuns: Int? = nil,
        playerRecordStore: PlayerRecordStore,
        quests: [Quest] = [],
        focusItems: Set<DrillItemKey>? = nil,
        session: SessionProgress? = nil,
        randomUnit: @escaping () -> Double = { 0.0 }
    ) -> DrillViewModel {
        let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        return DrillViewModel(
            input: source,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0.0),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
            recordAnswer: RecordAnswerUseCase(
                instrument: Instruments.guitar,
                updateStats: UpdateItemStatsUseCase(),
                progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
                dailyHistory: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                playerRecord: playerRecordStore,
                questsForDay: { _ in quests },
                session: session.map(DrillSession.count),
                path: .learningOnly
            ),
            clock: clock,
            scheduler: scheduler,
            allowedStrings: { Set([6]) },
            allowedNoteNames: { [.e, .a] },
            fretRange: { 0...11 },
            pacing: .session(countdownEnabled: false),
            randomUnit: randomUnit,
            startingCombo: startingCombo,
            startingComboOfLaterRuns: startingComboOfLaterRuns,
            focusItems: focusItems
        )
    }

    private func isolatedRecordStore() -> PlayerRecordStore {
        PlayerRecordStore(defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!, calendar: Calendar(identifier: .gregorian))
    }

    @MainActor
    private func currentPrompt(of viewModel: DrillViewModel) -> DrillPrompt? {
        if case .playing(_, let prompt) = viewModel.state { return prompt }
        return nil
    }

    @Test @MainActor func aSecondRunCanBeGivenItsOwnStartingCombo() {
        let viewModel = makeViewModel(
            source: StubNoteInputSource(),
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            startingCombo: 95,
            startingComboOfLaterRuns: 1994,
            playerRecordStore: isolatedRecordStore()
        )
        viewModel.start()
        #expect(viewModel.comboCount == 95)
        viewModel.stop()
        viewModel.start()
        #expect(viewModel.comboCount == 1994)
    }

    @Test @MainActor func noUpcomingPromptBelowThePreviewStreak() {
        let viewModel = makeViewModel(
            source: StubNoteInputSource(),
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            startingCombo: DrillTuning.upcomingPromptPreviewStreak - 1,
            playerRecordStore: isolatedRecordStore()
        )
        viewModel.start()
        #expect(viewModel.upcomingPrompt == nil)
    }

    @Test @MainActor func upcomingPromptAppearsAtThePreviewStreakAndDiffersFromTheCurrentOne() throws {
        let viewModel = makeViewModel(
            source: StubNoteInputSource(),
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            startingCombo: DrillTuning.upcomingPromptPreviewStreak,
            playerRecordStore: isolatedRecordStore()
        )
        viewModel.start()
        let current = try #require(currentPrompt(of: viewModel))
        let upcoming = try #require(viewModel.upcomingPrompt)
        #expect(upcoming.itemKey != current.itemKey)
    }

    @Test @MainActor func previewedPromptIsTheOnePlayedNext() async throws {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let viewModel = makeViewModel(
            source: source,
            clock: FakeClock(),
            scheduler: scheduler,
            startingCombo: DrillTuning.upcomingPromptPreviewStreak,
            playerRecordStore: isolatedRecordStore()
        )
        viewModel.start()
        let current = try #require(currentPrompt(of: viewModel))
        let previewed = try #require(viewModel.upcomingPrompt)
        source.subject.send(current.targetNote)
        try? await Task.sleep(for: .milliseconds(50))
        scheduler.firePendingAfter()
        #expect(currentPrompt(of: viewModel) == previewed)
    }

    @Test @MainActor func promptAfterACorrectAnswerIsNeverTheSameItemAgain() async throws {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let rollThatFavoursTheLightestItem = 0.99
        let viewModel = makeViewModel(
            source: source,
            clock: FakeClock(),
            scheduler: scheduler,
            startingCombo: 0,
            playerRecordStore: isolatedRecordStore(),
            randomUnit: { rollThatFavoursTheLightestItem }
        )
        viewModel.start()
        let answered = try #require(currentPrompt(of: viewModel))
        source.subject.send(answered.targetNote)
        try? await Task.sleep(for: .milliseconds(50))
        scheduler.firePendingAfter()
        let following = try #require(currentPrompt(of: viewModel))
        #expect(following.itemKey != answered.itemKey)
    }

    @Test @MainActor func promptAfterPressingNextIsNeverTheSameItemAgain() throws {
        let rollThatFavoursTheLightestItem = 0.99
        let viewModel = makeViewModel(
            source: StubNoteInputSource(),
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            startingCombo: 0,
            playerRecordStore: isolatedRecordStore(),
            randomUnit: { rollThatFavoursTheLightestItem }
        )
        viewModel.start()
        let abandoned = try #require(currentPrompt(of: viewModel))
        viewModel.start()
        let following = try #require(currentPrompt(of: viewModel))
        #expect(following.itemKey != abandoned.itemKey)
    }

    @Test @MainActor func promptAfterASkipIsNeverTheSameItemAgain() throws {
        let rollThatFavoursTheLightestItem = 0.99
        let viewModel = makeViewModel(
            source: StubNoteInputSource(),
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            startingCombo: 0,
            playerRecordStore: isolatedRecordStore(),
            randomUnit: { rollThatFavoursTheLightestItem }
        )
        viewModel.start()
        let skipped = try #require(currentPrompt(of: viewModel))
        viewModel.skip()
        let following = try #require(currentPrompt(of: viewModel))
        #expect(following.itemKey != skipped.itemKey)
    }

    @Test @MainActor func stoppingClearsTheUpcomingPrompt() {
        let viewModel = makeViewModel(
            source: StubNoteInputSource(),
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            startingCombo: DrillTuning.upcomingPromptPreviewStreak,
            playerRecordStore: isolatedRecordStore()
        )
        viewModel.start()
        viewModel.stop()
        #expect(viewModel.upcomingPrompt == nil)
    }

    @Test @MainActor func correctAnswerCountsTowardsThePlayerRecord() async throws {
        let source = StubNoteInputSource()
        let clock = FakeClock()
        let recordStore = isolatedRecordStore()
        let viewModel = makeViewModel(source: source, clock: clock, scheduler: FakeScheduler(), startingCombo: 0, playerRecordStore: recordStore)
        viewModel.start()
        let current = try #require(currentPrompt(of: viewModel))
        clock.advance(by: 1.0)
        source.subject.send(current.targetNote)
        try? await Task.sleep(for: .milliseconds(50))
        let recorded = recordStore.load()
        #expect(recorded.totalCorrect == 1)
        #expect(recorded.bestCombo == 1)
        #expect(recorded.bestDayCount == 1)
        #expect(recorded.practiceDayCount == 1)
    }

    @Test @MainActor func finishingAQuestIsAnnouncedUntilTheNextPrompt() async throws {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let quest = Quest(id: "one-note", title: "One note", detail: "Get 1 note right", goal: 1, measure: .correctAnswers)
        let viewModel = makeViewModel(
            source: source,
            clock: FakeClock(),
            scheduler: scheduler,
            startingCombo: 0,
            playerRecordStore: isolatedRecordStore(),
            quests: [quest]
        )
        #expect(viewModel.questBoard.statuses.map(\.progress) == [0])
        viewModel.start()
        let current = try #require(currentPrompt(of: viewModel))
        source.subject.send(current.targetNote)
        try? await Task.sleep(for: .milliseconds(50))
        #expect(viewModel.announcement == .questDone(quest))
        #expect(viewModel.questBoard.completedCount == 1)
        scheduler.firePendingAfter()
        #expect(viewModel.announcement == nil)
    }

    @Test @MainActor func anAnnouncementHoldsTheAnswerLongerThanAPlainCorrectAnswer() async throws {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let quest = Quest(id: "two-notes", title: "Two notes", detail: "Get 2 notes right", goal: 2, measure: .correctAnswers)
        let viewModel = makeViewModel(
            source: source,
            clock: FakeClock(),
            scheduler: scheduler,
            startingCombo: 0,
            playerRecordStore: isolatedRecordStore(),
            quests: [quest]
        )
        viewModel.start()
        for _ in 0..<2 {
            let current = try #require(currentPrompt(of: viewModel))
            source.subject.send(current.targetNote)
            try? await Task.sleep(for: .milliseconds(50))
            scheduler.firePendingAfter()
        }
        #expect(scheduler.requestedDelays == [1.0, DrillTuning.announcementHoldSeconds])
        #expect(DrillTuning.announcementHoldSeconds > 1.0)
    }

    @Test @MainActor func reachingTheSessionGoalIsAnnouncedOnceAndPlayGoesOn() async throws {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let session = SessionProgress(tally: SessionTally(goal: 2))
        let viewModel = makeViewModel(
            source: source,
            clock: FakeClock(),
            scheduler: scheduler,
            startingCombo: 0,
            playerRecordStore: isolatedRecordStore(),
            session: session
        )
        viewModel.start()
        var announcements: [DrillAnnouncement?] = []
        for _ in 0..<3 {
            let current = try #require(currentPrompt(of: viewModel))
            source.subject.send(current.targetNote)
            try? await Task.sleep(for: .milliseconds(50))
            announcements.append(viewModel.announcement)
            scheduler.firePendingAfter()
        }
        #expect(announcements == [nil, .sessionGoalReached(goal: 2), nil])
        #expect(viewModel.sessionTally?.correctCount == 3)
        #expect(currentPrompt(of: viewModel) != nil)
    }

    @Test @MainActor func aSessionKeepsItsCountWhenTheDrillScreenIsOpenedAgain() async throws {
        let source = StubNoteInputSource()
        let session = SessionProgress(tally: SessionTally(goal: 30))
        let recordStore = isolatedRecordStore()
        let first = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), startingCombo: 0, playerRecordStore: recordStore, session: session)
        first.start()
        let current = try #require(currentPrompt(of: first))
        source.subject.send(current.targetNote)
        try? await Task.sleep(for: .milliseconds(50))
        first.stop()
        let reopened = makeViewModel(source: StubNoteInputSource(), clock: FakeClock(), scheduler: FakeScheduler(), startingCombo: 0, playerRecordStore: recordStore, session: session)
        #expect(reopened.sessionTally?.correctCount == 1)
        reopened.start()
        #expect(reopened.sessionTally?.correctCount == 1)
    }

    @Test @MainActor func todayCountsEveryCorrectAnswerOfTheDayWhateverTheDrill() async throws {
        let source = StubNoteInputSource()
        let recordStore = isolatedRecordStore()
        let session = SessionProgress(tally: SessionTally(goal: 30))
        let pathDrill = makeViewModel(source: source, clock: FakeClock(), scheduler: FakeScheduler(), startingCombo: 0, playerRecordStore: recordStore, session: session)
        pathDrill.start()
        let current = try #require(currentPrompt(of: pathDrill))
        source.subject.send(current.targetNote)
        try? await Task.sleep(for: .milliseconds(50))
        pathDrill.stop()
        let freePractice = makeViewModel(source: StubNoteInputSource(), clock: FakeClock(), scheduler: FakeScheduler(), startingCombo: 0, playerRecordStore: recordStore)
        #expect(freePractice.todayCount == 1)
        #expect(recordStore.todayCount(now: FakeClock().now()) == 1)
    }

    @Test @MainActor func focusedDrillAsksOnlyItsFocusItems() async throws {
        let source = StubNoteInputSource()
        let scheduler = FakeScheduler()
        let focus = DrillItemKey(noteName: .a, string: 6)
        let viewModel = makeViewModel(
            source: source,
            clock: FakeClock(),
            scheduler: scheduler,
            startingCombo: 0,
            playerRecordStore: isolatedRecordStore(),
            focusItems: [focus]
        )
        viewModel.start()
        for _ in 0..<3 {
            let current = try #require(currentPrompt(of: viewModel))
            #expect(current.itemKey == focus)
            source.subject.send(current.targetNote)
            try? await Task.sleep(for: .milliseconds(50))
            scheduler.firePendingAfter()
        }
    }
}
