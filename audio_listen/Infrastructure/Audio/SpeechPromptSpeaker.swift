import AVFoundation

final class SpeechPromptSpeaker: NSObject, PromptSpeaking, AVSpeechSynthesizerDelegate {
    private static let voiceLanguage = "en-US"

    private let synthesizer = AVSpeechSynthesizer()
    private var utteranceBeingSpoken: AVSpeechUtterance?
    private var whenUtteranceFinishes: (() -> Void)?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, rate: SpeechRate, whenFinished: @escaping () -> Void) {
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = Self.utteranceRate(for: rate)
        utterance.voice = AVSpeechSynthesisVoice(language: Self.voiceLanguage)
        utteranceBeingSpoken = utterance
        whenUtteranceFinishes = whenFinished
        synthesizer.speak(utterance)
    }

    func stop() {
        utteranceBeingSpoken = nil
        whenUtteranceFinishes = nil
        synthesizer.stopSpeaking(at: .immediate)
    }

    static func utteranceRate(for rate: SpeechRate) -> Float {
        switch rate {
        case .slow: AVSpeechUtteranceDefaultSpeechRate * 0.8
        case .normal: AVSpeechUtteranceDefaultSpeechRate
        case .fast: AVSpeechUtteranceDefaultSpeechRate * 1.15
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.utteranceBeingSpoken === utterance else { return }
            let whenFinished = self.whenUtteranceFinishes
            self.utteranceBeingSpoken = nil
            self.whenUtteranceFinishes = nil
            whenFinished?()
        }
    }
}
