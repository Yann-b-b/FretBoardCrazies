import Foundation

final class SilentPromptSpeaker: PromptSpeaking {
    func speak(_ text: String, rate: SpeechRate, whenFinished: @escaping () -> Void) {
        whenFinished()
    }

    func stop() {}
}
