import Foundation

@MainActor
final class HandsFreeCoordinator {
    private let speaker: PromptSpeaking
    private let settings: () -> HandsFreeSettings
    private let notationStyle: () -> NotationStyle
    private var utteranceNumber = 0
    private(set) var hasSaidWrongNoteForPrompt = false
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

    func sayPrompt(_ prompt: DrillPrompt, whenFinished: @escaping () -> Void) {
        hasSaidWrongNoteForPrompt = false
        say(SpokenPrompt.text(for: prompt, style: notationStyle()), whenFinished: whenFinished)
    }

    func sayWrongNote(_ note: Note, whenFinished: @escaping () -> Void) {
        hasSaidWrongNoteForPrompt = true
        say(SpokenPrompt.wrongNote(note, style: notationStyle()), whenFinished: whenFinished)
    }

    func sayRight(announcement: DrillAnnouncement?, whenFinished: @escaping () -> Void) {
        say(SpokenPrompt.right(followedBy: announcement?.spokenText), whenFinished: whenFinished)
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

extension DrillAnnouncement {
    var spokenText: String {
        switch self {
        case .sessionGoalReached(let goal): "Goal of \(goal) reached"
        case .giftOpened: "Gift opened"
        case .farGoalReached: "Far goal reached"
        case .trophyEarned: "Trophy earned"
        case .questDone: "Quest done"
        }
    }
}
