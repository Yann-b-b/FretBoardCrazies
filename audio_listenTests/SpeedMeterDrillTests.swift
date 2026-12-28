import Combine
import Foundation
import Testing
@testable import audio_listen

private final class ScriptedNoteSource: NoteInputSource {
    let subject = PassthroughSubject<Note, Never>()
    var notes: AnyPublisher<Note, Never> { subject.eraseToAnyPublisher() }
    func start() throws {}
    func stop() {}
}

struct SpeedMeterDrillTests {
    private let source = ScriptedNoteSource()
    private let clock = FakeClock()

    @MainActor
    private func makeViewModel(tapping: Bool, startingFastAnswers: Int = 0) -> DrillViewModel {
        let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        return DrillViewModel(
            input: source,
            touchSubmit: tapping ? { _ in } : nil,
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
                session: nil,
                path: .learningOnly
            ),
            clock: clock,
            scheduler: FakeScheduler(),
            allowedStrings: { Set([6]) },
            allowedNoteNames: { [.e, .a] },
            fretRange: { 0...11 },
            pacing: .session(countdownEnabled: false),
            randomUnit: { 0.0 },
            startingFastAnswers: startingFastAnswers
        )
    }

    @MainActor
    private func answerCorrectly(_ viewModel: DrillViewModel, after reaction: TimeInterval) async throws {
        guard case .playing(_, let prompt) = viewModel.state else {
            Issue.record("Expected a prompt to answer, got \(viewModel.state)")
            return
        }
        clock.advance(by: reaction)
        source.subject.send(prompt.targetNote)
        try await Task.sleep(for: .milliseconds(50))
    }

    @Test @MainActor func tappingIsMeasuredAgainstOneSecond() {
        #expect(makeViewModel(tapping: true).speedMeter.pace == .touch)
    }

    @Test @MainActor func playingAnInstrumentIsMeasuredAgainstTwoSeconds() {
        #expect(makeViewModel(tapping: false).speedMeter.pace == .microphone)
    }

    @Test @MainActor func aFastTapRaisesTheBar() async throws {
        let viewModel = makeViewModel(tapping: true)
        viewModel.start()
        try await answerCorrectly(viewModel, after: 0.6)
        #expect(viewModel.speedMeter.level(at: clock.now()) == SpeedMeter.gainPerFastAnswer)
    }

    @Test @MainActor func aTapSlowerThanOneSecondDoesNotRaiseTheBar() async throws {
        let viewModel = makeViewModel(tapping: true)
        viewModel.start()
        try await answerCorrectly(viewModel, after: 1.5)
        #expect(viewModel.comboCount == 1)
        #expect(viewModel.speedMeter.level(at: clock.now()) == 0)
    }

    @Test @MainActor func aPlayedNoteUnderTwoSecondsRaisesTheBar() async throws {
        let viewModel = makeViewModel(tapping: false)
        viewModel.start()
        try await answerCorrectly(viewModel, after: 1.5)
        #expect(viewModel.speedMeter.level(at: clock.now()) == SpeedMeter.gainPerFastAnswer)
    }

    @Test @MainActor func pressingNextKeepsTheBar() async throws {
        let viewModel = makeViewModel(tapping: true)
        viewModel.start()
        try await answerCorrectly(viewModel, after: 0.6)
        viewModel.start()
        #expect(viewModel.speedMeter.level(at: clock.now()) == SpeedMeter.gainPerFastAnswer)
    }

    @Test @MainActor func aNewRunStartsWithAnEmptyBar() async throws {
        let viewModel = makeViewModel(tapping: true)
        viewModel.start()
        try await answerCorrectly(viewModel, after: 0.6)
        viewModel.stop()
        viewModel.start()
        #expect(viewModel.speedMeter.level(at: clock.now()) == 0)
    }

    @Test @MainActor func aFixtureCanStartTheRunWithFastAnswersAlreadyGiven() {
        let viewModel = makeViewModel(tapping: true, startingFastAnswers: 8)
        #expect(viewModel.speedMeter.level(at: clock.now()) == 0)
        viewModel.start()
        #expect(viewModel.speedMeter.isRainbow(at: clock.now()))
    }
}
