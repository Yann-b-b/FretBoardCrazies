import Foundation

extension AppDependencyContainer {
    private static let promptSpeaker: PromptSpeaking = LaunchOverrides.current.soundEffectsEnabled ? SpeechPromptSpeaker() : SilentPromptSpeaker()
    private static let answerCuePlayer: AnswerCuePlaying = LaunchOverrides.current.soundEffectsEnabled ? BundledAnswerCuePlayer() : SilentAnswerCuePlayer()

    func makeAnswerCuePlayer() -> AnswerCuePlaying {
        Self.answerCuePlayer
    }

    @MainActor
    func makeHandsFreeCoordinator(for focusedDrill: FocusedDrill?) -> HandsFreeCoordinator? {
        guard inputMode(for: focusedDrill) == .instrument else { return nil }
        let sprintAsksAloud = focusedDrill?.sprint?.medium.asksAloud
        let store = HandsFreeSettingsStore()
        let playsByEar = focusedDrill?.playsByEar == true
        let notation = notationSettings
        return HandsFreeCoordinator(
            speaker: Self.promptSpeaker,
            settings: {
                let stored = store.load()
                return HandsFreeSettings(isEnabled: sprintAsksAloud ?? (stored.isEnabled || playsByEar), rate: stored.rate)
            },
            notationStyle: { notation.style }
        )
    }
}
