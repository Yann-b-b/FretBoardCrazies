import AVFoundation
import Combine
import os
import Speech

enum SpeechNoteListenerError: Error, LocalizedError {
    case recognitionUnavailableOnThisDevice
    case noMicrophoneInput

    var errorDescription: String? {
        switch self {
        case .recognitionUnavailableOnThisDevice:
            return "This device cannot recognise speech without the internet, so answers by voice are off."
        case .noMicrophoneInput:
            return "No microphone input is available."
        }
    }
}

final class SpeechNoteListener: SpokenNoteListening {
    static let secondsATranscriptRestsBeforeItCounts: TimeInterval = 0.45
    private static let recognitionLocale = Locale(identifier: "en-US")
    private static let tapBufferSize: AVAudioFrameCount = 1024
    private static let secondsARecognitionMustLastToCountAsWorking: TimeInterval = 1
    private static let failedRecognitionsBeforeGivingUp = 3

    private let microphonePermission: MicrophonePermissionRequesting
    private let notationStyle: () -> NotationStyle
    private let recognizer = SFSpeechRecognizer(locale: SpeechNoteListener.recognitionLocale)
    private let engine = AVAudioEngine()
    private let currentRequest = OSAllocatedUnfairLock<SFSpeechAudioBufferRecognitionRequest?>(uncheckedState: nil)
    private let subject = PassthroughSubject<NoteName, Never>()
    private let problemSubject = PassthroughSubject<String, Never>()
    private let logger = Logger(subsystem: "com.yannbaglinbunod.fretboardmastery", category: "SpeechNoteListener")
    private var task: SFSpeechRecognitionTask?
    private var pendingAnswer: DispatchWorkItem?
    private var lastTranscript = ""
    private var isRunning = false
    private var recognitionBeganAtUptime: TimeInterval = 0
    private var failedRecognitionsInARow = 0
    private var interruptionObserver: NSObjectProtocol?

    init(microphonePermission: MicrophonePermissionRequesting, notationStyle: @escaping () -> NotationStyle) {
        self.microphonePermission = microphonePermission
        self.notationStyle = notationStyle
    }

    var noteNames: AnyPublisher<NoteName, Never> { subject.eraseToAnyPublisher() }
    var problems: AnyPublisher<String, Never> { problemSubject.eraseToAnyPublisher() }

    func requestAccess() async -> Bool {
        guard await Self.speechRecognitionIsAuthorized() else { return false }
        return await microphonePermission.statusRequestingIfNeeded() == .granted
    }

    func start() throws {
        guard !isRunning else { return }
        guard let recognizer, recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
            throw SpeechNoteListenerError.recognitionUnavailableOnThisDevice
        }
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothHFP])
        try session.setActive(true)
        #endif
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            throw SpeechNoteListenerError.noMicrophoneInput
        }
        let currentRequest = currentRequest
        input.installTap(onBus: 0, bufferSize: Self.tapBufferSize, format: format) { buffer, _ in
            currentRequest.withLockUnchecked { $0?.append(buffer) }
        }
        engine.prepare()
        do {
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            throw error
        }
        isRunning = true
        failedRecognitionsInARow = 0
        stopWhenTheMicrophoneIsTakenAway()
        beginRecognition(with: recognizer)
    }

    func forgetWhatWasSaid() {
        guard isRunning, let recognizer else { return }
        endRecognition()
        beginRecognition(with: recognizer)
    }

    func stop() {
        guard isRunning else { return }
        isRunning = false
        if let interruptionObserver {
            NotificationCenter.default.removeObserver(interruptionObserver)
        }
        interruptionObserver = nil
        endRecognition()
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
    }

    private static func speechRecognitionIsAuthorized() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    private func beginRecognition(with recognizer: SFSpeechRecognizer) {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = true
        request.contextualStrings = SpokenNoteName.vocabulary(style: notationStyle())
        currentRequest.withLockUnchecked { $0 = request }
        lastTranscript = ""
        recognitionBeganAtUptime = ProcessInfo.processInfo.systemUptime
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            let transcript = result?.bestTranscription.formattedString
            let hasEnded = result?.isFinal == true || error != nil
            let failure = error?.localizedDescription
            DispatchQueue.main.async {
                self?.heard(transcript, from: request, hasEnded: hasEnded, failure: failure)
            }
        }
    }

    private func stopWhenTheMicrophoneIsTakenAway() {
        #if os(iOS)
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard rawType == AVAudioSession.InterruptionType.began.rawValue else { return }
            self?.giveUp()
        }
        #endif
    }

    private func giveUp() {
        guard isRunning else { return }
        stop()
        problemSubject.send(SpokenAnswerCopy.stoppedListening)
    }

    private func endRecognition() {
        pendingAnswer?.cancel()
        pendingAnswer = nil
        currentRequest.withLockUnchecked { request in
            request?.endAudio()
            request = nil
        }
        task?.cancel()
        task = nil
    }

    private func heard(_ transcript: String?, from request: SFSpeechAudioBufferRecognitionRequest, hasEnded: Bool, failure: String?) {
        guard isRunning, currentRequest.withLockUnchecked({ $0 === request }) else { return }
        if let transcript, transcript != lastTranscript {
            lastTranscript = transcript
            answerOnceTheTranscriptRests(transcript)
        }
        guard hasEnded, let recognizer else { return }
        if let failure {
            logger.error("Recognition ended with an error: \(failure, privacy: .public)")
        }
        let lastedSeconds = ProcessInfo.processInfo.systemUptime - recognitionBeganAtUptime
        let failedAtOnce = lastTranscript.isEmpty && lastedSeconds < Self.secondsARecognitionMustLastToCountAsWorking
        failedRecognitionsInARow = failedAtOnce ? failedRecognitionsInARow + 1 : 0
        guard failedRecognitionsInARow < Self.failedRecognitionsBeforeGivingUp else {
            giveUp()
            return
        }
        let answer = pendingAnswer
        pendingAnswer = nil
        answer?.perform()
        answer?.cancel()
        endRecognition()
        beginRecognition(with: recognizer)
    }

    private func answerOnceTheTranscriptRests(_ transcript: String) {
        pendingAnswer?.cancel()
        guard let name = SpokenNoteName.lastNoteName(in: transcript, style: notationStyle()) else {
            pendingAnswer = nil
            return
        }
        let answer = DispatchWorkItem { [weak self] in self?.subject.send(name) }
        pendingAnswer = answer
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.secondsATranscriptRestsBeforeItCounts, execute: answer)
    }
}
