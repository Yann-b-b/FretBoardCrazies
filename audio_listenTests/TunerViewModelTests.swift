import Combine
import Foundation
import Testing
@testable import audio_listen

private struct MicrophoneUnavailable: Error {}

private final class RecordingPitchDetector: PitchDetectorProtocol {
    let subject = PassthroughSubject<DetectedPitch, Never>()
    private(set) var startCount = 0
    private(set) var stopCount = 0
    var startError: Error?

    var currentPitch: AnyPublisher<DetectedPitch, Never> { subject.eraseToAnyPublisher() }

    func start() throws {
        if let startError { throw startError }
        startCount += 1
    }

    func stop() { stopCount += 1 }
}

private final class ScriptedMicrophonePermission: MicrophonePermissionRequesting, @unchecked Sendable {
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
struct TunerViewModelTests {
    private let detector = RecordingPitchDetector()

    private func makeViewModel(_ permission: ScriptedMicrophonePermission) -> TunerViewModel {
        TunerViewModel(pitchDetector: detector, microphonePermission: permission)
    }

    private func listeningViewModel() async -> TunerViewModel {
        let viewModel = makeViewModel(ScriptedMicrophonePermission(status: .granted))
        viewModel.startListening()
        await waitUntil { viewModel.isListening }
        return viewModel
    }

    @Test func startsIdleWithEmptyReadouts() {
        let viewModel = makeViewModel(ScriptedMicrophonePermission(status: .granted))
        #expect(!viewModel.isListening)
        #expect(viewModel.currentNote == nil)
        #expect(viewModel.frequency == 0)
        #expect(viewModel.amplitude == 0)
        #expect(viewModel.errorMessage == nil)
        #expect(!viewModel.isMicrophoneAccessDenied)
    }

    @Test func grantedMicrophoneStartsTheDetector() async {
        let viewModel = await listeningViewModel()
        #expect(viewModel.isListening)
        #expect(detector.startCount == 1)
        #expect(viewModel.errorMessage == nil)
        #expect(!viewModel.isMicrophoneAccessDenied)
    }

    @Test func undeterminedMicrophoneIsRequestedOnceThenListens() async {
        let permission = ScriptedMicrophonePermission(status: .undetermined, resolvesTo: .granted)
        let viewModel = makeViewModel(permission)
        viewModel.startListening()
        await waitUntil { viewModel.isListening }
        #expect(viewModel.isListening)
        #expect(permission.requestCount == 1)
    }

    @Test func deniedMicrophoneShowsTheNoticeAndNeverStartsTheDetector() async {
        let viewModel = makeViewModel(ScriptedMicrophonePermission(status: .denied))
        viewModel.startListening()
        await waitUntil { viewModel.isMicrophoneAccessDenied }
        #expect(viewModel.isMicrophoneAccessDenied)
        #expect(viewModel.errorMessage == MicrophonePermissionCopy.denied)
        #expect(!viewModel.isListening)
        #expect(detector.startCount == 0)
    }

    @Test func startingAgainAfterADenialClearsTheOldNoticeFirst() async {
        let permission = ScriptedMicrophonePermission(status: .undetermined, resolvesTo: .denied)
        let viewModel = makeViewModel(permission)
        viewModel.startListening()
        await waitUntil { viewModel.isMicrophoneAccessDenied }
        viewModel.startListening()
        #expect(!viewModel.isMicrophoneAccessDenied)
        #expect(viewModel.errorMessage == nil)
        await waitUntil { viewModel.isMicrophoneAccessDenied }
        #expect(viewModel.isMicrophoneAccessDenied)
    }

    @Test func detectorFailureIsReportedAndLeavesTheTunerStopped() async {
        detector.startError = MicrophoneUnavailable()
        let viewModel = makeViewModel(ScriptedMicrophonePermission(status: .granted))
        viewModel.startListening()
        await waitUntil { viewModel.errorMessage != nil }
        #expect(viewModel.errorMessage?.hasPrefix("Could not start microphone") == true)
        #expect(!viewModel.isListening)
        #expect(!viewModel.isMicrophoneAccessDenied)
    }

    @Test func detectedPitchFillsEveryReadout() async {
        let viewModel = await listeningViewModel()
        let a2 = Note(.a, octave: 2)
        let flatByEighteenCents = a2.frequency * pow(2, -18.0 / 1200)
        detector.subject.send(DetectedPitch(note: a2, frequency: flatByEighteenCents, amplitude: 0.3))
        await waitUntil { viewModel.currentNote != nil }
        #expect(viewModel.currentNote == a2)
        #expect(abs(viewModel.frequency - flatByEighteenCents) < 0.0001)
        #expect(viewModel.amplitude == 0.3)
        #expect(abs(viewModel.centsFromNote - -18) < 0.001)
    }

    @Test func aLaterPitchReplacesTheEarlierOne() async {
        let viewModel = await listeningViewModel()
        let e2 = Note(.e, octave: 2)
        let g3 = Note(.g, octave: 3)
        detector.subject.send(DetectedPitch(note: e2, frequency: e2.frequency, amplitude: 0.1))
        detector.subject.send(DetectedPitch(note: g3, frequency: g3.frequency, amplitude: 0.2))
        await waitUntil { viewModel.currentNote == g3 }
        #expect(viewModel.currentNote == g3)
        #expect(abs(viewModel.centsFromNote) < 0.001)
    }

    @Test func stoppingStopsTheDetectorAndClearsTheReadouts() async {
        let viewModel = await listeningViewModel()
        let a2 = Note(.a, octave: 2)
        detector.subject.send(DetectedPitch(note: a2, frequency: 112, amplitude: 0.3))
        await waitUntil { viewModel.currentNote != nil }
        viewModel.stopListening()
        #expect(!viewModel.isListening)
        #expect(detector.stopCount == 1)
        #expect(viewModel.currentNote == nil)
        #expect(viewModel.frequency == 0)
        #expect(viewModel.amplitude == 0)
        #expect(viewModel.centsFromNote == 0)
    }

    @Test func pitchesArrivingAfterStopAreIgnored() async {
        let viewModel = await listeningViewModel()
        viewModel.stopListening()
        let a2 = Note(.a, octave: 2)
        detector.subject.send(DetectedPitch(note: a2, frequency: a2.frequency, amplitude: 0.3))
        try? await Task.sleep(for: .milliseconds(50))
        #expect(viewModel.currentNote == nil)
        #expect(viewModel.frequency == 0)
    }

    @Test func startingWhileListeningDoesNotStartTheDetectorTwice() async {
        let viewModel = await listeningViewModel()
        viewModel.startListening()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(detector.startCount == 1)
    }

    @Test func stoppingWhenNotListeningLeavesTheDetectorAlone() {
        let viewModel = makeViewModel(ScriptedMicrophonePermission(status: .granted))
        viewModel.stopListening()
        #expect(detector.stopCount == 0)
    }

    @Test func theTunerCanBeRestartedAfterStopping() async {
        let viewModel = await listeningViewModel()
        viewModel.stopListening()
        viewModel.startListening()
        await waitUntil { viewModel.isListening }
        #expect(viewModel.isListening)
        #expect(detector.startCount == 2)
    }
}
