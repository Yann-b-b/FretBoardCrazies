//
//  TunerViewModel.swift
//  audio_listen
//
//  ViewModel for the standalone tuner view.
//

import Combine
import Foundation

@MainActor
final class TunerViewModel: ObservableObject {
    @Published private(set) var currentNote: Note?
    @Published private(set) var frequency: Double = 0
    @Published private(set) var amplitude: Float = 0
    @Published private(set) var centsFromNote: Double = 0
    @Published private(set) var isListening = false
    @Published var errorMessage: String?
    @Published private(set) var isMicrophoneAccessDenied = false
    @Published private(set) var targetString: Int?

    let retunedInstrument: Instrument?

    private let pitchDetector: PitchDetectorProtocol
    private let microphonePermission: MicrophonePermissionRequesting
    private var cancellables = Set<AnyCancellable>()

    init(pitchDetector: PitchDetectorProtocol, microphonePermission: MicrophonePermissionRequesting, retunedInstrument: Instrument?) {
        self.pitchDetector = pitchDetector
        self.microphonePermission = microphonePermission
        self.retunedInstrument = retunedInstrument
    }

    func startListening() {
        guard !isListening else { return }
        errorMessage = nil
        isMicrophoneAccessDenied = false
        Task { await beginListening() }
    }

    private func beginListening() async {
        guard await microphonePermission.statusRequestingIfNeeded() == .granted else {
            isMicrophoneAccessDenied = true
            errorMessage = MicrophonePermissionCopy.denied
            return
        }
        guard !isListening else { return }
        do {
            pitchDetector.currentPitch
                .receive(on: DispatchQueue.main)
                .sink { [weak self] pitch in self?.show(pitch) }
                .store(in: &cancellables)
            try pitchDetector.start()
            isListening = true
        } catch {
            errorMessage = "Could not start microphone: \(error.localizedDescription)"
        }
    }

    private func show(_ pitch: DetectedPitch) {
        frequency = pitch.frequency
        amplitude = pitch.amplitude
        guard let retunedInstrument, let reading = StringTuner.reading(frequency: pitch.frequency, instrument: retunedInstrument) else {
            currentNote = pitch.note
            centsFromNote = pitch.centsFromNote
            return
        }
        currentNote = reading.note
        centsFromNote = reading.cents
        targetString = reading.string
    }

    func stopListening() {
        guard isListening else { return }
        pitchDetector.stop()
        cancellables.removeAll()
        isListening = false
        currentNote = nil
        targetString = nil
        frequency = 0
        amplitude = 0
        centsFromNote = 0
    }
}
