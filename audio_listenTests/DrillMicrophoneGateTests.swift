import Combine
import Foundation
import Testing
@testable import audio_listen

private struct InputUnavailable: Error {}

private final class GateInputSource: NoteInputSource {
    let subject = PassthroughSubject<Note, Never>()
    private(set) var startCount = 0
    var startError: Error?

    var notes: AnyPublisher<Note, Never> { subject.eraseToAnyPublisher() }

    func start() throws {
        if let startError { throw startError }
        startCount += 1
    }

    func stop() {}
}

private final class GateMicrophonePermission: MicrophonePermissionRequesting, @unchecked Sendable {
    private(set) var requestCount = 0
    private var current: MicrophonePermissionStatus
    private let resolvesTo: MicrophonePermissionStatus

    init(status: MicrophonePermissionStatus, resolvesTo: MicrophonePermissionStatus = .denied) {
        self.current = status
        self.resolvesTo = resolvesTo
    }

    var status: MicrophonePermissionStatus { current }

    func request() async -> MicrophonePermissionStatus {
        requestCount += 1
        current = resolvesTo
        return resolvesTo
    }
}

@MainActor
private func waitUntil(_ condition: () -> Bool) async {
    var remainingPolls = 400
    while !condition(), remainingPolls > 0 {
        remainingPolls -= 1
        try? await Task.sleep(for: .milliseconds(5))
    }
}

@MainActor
struct DrillMicrophoneGateTests {
    private let source = GateInputSource()

    private func makeViewModel(
        permission: GateMicrophonePermission?,
        allowedStrings: Set<Int> = [6],
        countdownEnabled: Bool = false
    ) -> DrillViewModel {
        let defaults = UserDefaults(suiteName: "DrillMicrophoneGateTests-\(UUID().uuidString)")!
        return DrillViewModel(
            input: source,
            microphonePermission: permission,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0.0),
            updateStats: UpdateItemStatsUseCase(),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
            dailyHistoryStore: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
            achievementStore: AchievementProgressStore(defaults: defaults),
            inputMode: .instrument,
            clock: FakeClock(),
            scheduler: FakeScheduler(),
            allowedStrings: { allowedStrings },
            allowedNoteNames: { [.e] },
            fretRange: { 0...11 },
            countdownEnabled: countdownEnabled,
            randomUnit: { 0.0 }
        )
    }

    private func isPlaying(_ viewModel: DrillViewModel) -> Bool {
        if case .playing = viewModel.state { return true }
        return false
    }

    @Test func grantedMicrophoneStartsThePromptAndTheInput() async {
        let viewModel = makeViewModel(permission: GateMicrophonePermission(status: .granted))
        viewModel.start()
        await waitUntil { isPlaying(viewModel) }
        #expect(isPlaying(viewModel))
        #expect(source.startCount == 1)
        #expect(viewModel.errorMessage == nil)
        #expect(!viewModel.isMicrophoneAccessDenied)
    }

    @Test func undeterminedMicrophoneIsRequestedOnceBeforePlaying() async {
        let permission = GateMicrophonePermission(status: .undetermined, resolvesTo: .granted)
        let viewModel = makeViewModel(permission: permission)
        viewModel.start()
        await waitUntil { isPlaying(viewModel) }
        #expect(isPlaying(viewModel))
        #expect(permission.requestCount == 1)
    }

    @Test func grantedMicrophoneWithCountdownStartsCounting() async {
        let viewModel = makeViewModel(permission: GateMicrophonePermission(status: .granted), countdownEnabled: true)
        viewModel.start()
        await waitUntil { viewModel.state != .idle }
        guard case .countdown = viewModel.state else {
            Issue.record("Expected a countdown, got \(viewModel.state)")
            return
        }
        #expect(source.startCount == 0)
    }

    @Test func deniedMicrophoneShowsTheNoticeAndStaysIdle() async {
        let viewModel = makeViewModel(permission: GateMicrophonePermission(status: .denied))
        viewModel.start()
        await waitUntil { viewModel.isMicrophoneAccessDenied }
        #expect(viewModel.isMicrophoneAccessDenied)
        #expect(viewModel.errorMessage == MicrophonePermissionCopy.denied)
        #expect(viewModel.state == .idle)
        #expect(source.startCount == 0)
    }

    @Test func startingAgainAfterADenialClearsTheNoticeWhileAsking() async {
        let viewModel = makeViewModel(permission: GateMicrophonePermission(status: .denied))
        viewModel.start()
        await waitUntil { viewModel.isMicrophoneAccessDenied }
        viewModel.start()
        #expect(!viewModel.isMicrophoneAccessDenied)
        #expect(viewModel.errorMessage == nil)
        await waitUntil { viewModel.isMicrophoneAccessDenied }
        #expect(viewModel.isMicrophoneAccessDenied)
    }

    @Test func nothingToPracticeIsReportedBeforeTheMicrophoneIsAsked() async {
        let permission = GateMicrophonePermission(status: .undetermined, resolvesTo: .granted)
        let viewModel = makeViewModel(permission: permission, allowedStrings: [])
        viewModel.start()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(viewModel.errorMessage == "Select at least one string and note to practice.")
        #expect(viewModel.state == .idle)
        #expect(permission.requestCount == 0)
    }

    @Test func withoutAMicrophoneGateThePromptStartsImmediately() {
        let viewModel = makeViewModel(permission: nil)
        viewModel.start()
        #expect(isPlaying(viewModel))
        #expect(source.startCount == 1)
    }

    @Test func anInputThatCannotStartIsReported() {
        source.startError = InputUnavailable()
        let viewModel = makeViewModel(permission: nil)
        viewModel.start()
        #expect(viewModel.errorMessage?.hasPrefix("Could not start input") == true)
        #expect(source.startCount == 0)
    }

    @Test func aNoteHeardAfterTheGateOpensAnswersThePrompt() async {
        let viewModel = makeViewModel(permission: GateMicrophonePermission(status: .granted))
        viewModel.start()
        await waitUntil { isPlaying(viewModel) }
        guard case .playing(_, let prompt) = viewModel.state else {
            Issue.record("Expected a playing prompt")
            return
        }
        source.subject.send(prompt.targetNote)
        await waitUntil { !isPlaying(viewModel) }
        guard case .success(_, let answered) = viewModel.state else {
            Issue.record("Expected success, got \(viewModel.state)")
            return
        }
        #expect(answered == prompt)
        #expect(viewModel.todayCount == 1)
    }
}
