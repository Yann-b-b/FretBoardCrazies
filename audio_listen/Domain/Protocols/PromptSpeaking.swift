import Foundation

protocol PromptSpeaking: AnyObject {
    func speak(_ text: String, rate: SpeechRate, whenFinished: @escaping () -> Void)
    func stop()
}

enum SpeechRate: String, CaseIterable {
    case slow, normal, fast
}
