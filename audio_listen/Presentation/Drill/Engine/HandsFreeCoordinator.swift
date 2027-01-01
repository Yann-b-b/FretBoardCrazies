import Foundation

@MainActor
final class HandsFreeCoordinator {
    private let speaker: PromptSpeaking
    private let settings: () -> HandsFreeSettings
    private let notationStyle: () -> NotationStyle
    private var utteranceNumber = 0
    private(set) var isSpeaking = false {
        didSet {
            guard isSpeaking != oldValue else { return }
            onSpeakingChange?(isSpeaking)
        }
    }

    var onSpeakingChange: ((Bool) -> Void)?

    init(speaker: PromptSpeaking, settings: @escaping () -> HandsFreeSettings, notationStyle: @escaping () -> NotationStyle) {
        self.speaker = speaker
        self.settings = settings
        self.notationStyle = notationStyle
    }

    var isOn: Bool { settings().isEnabled }

    func askedAloud(_ prompt: DrillPrompt) -> DrillPrompt {
        DrillPrompt(direction: .findPosition, targetNote: prompt.targetNote, string: prompt.string)
    }

    func sayPrompt(_ prompt: DrillPrompt, mentioning mention: PromptStringMention, whenFinished: @escaping () -> Void) {
        say(SpokenPrompt.text(for: prompt, style: notationStyle(), mentioning: mention), whenFinished: whenFinished)
    }

    func stop() {
        utteranceNumber += 1
        isSpeaking = false
        speaker.stop()
    }

    private func say(_ text: String, whenFinished: @escaping () -> Void) {
        utteranceNumber += 1
        let number = utteranceNumber
        isSpeaking = true
        speaker.speak(text, rate: settings().rate) { [weak self] in
            guard let self, self.utteranceNumber == number else { return }
            self.isSpeaking = false
            whenFinished()
        }
    }
}
