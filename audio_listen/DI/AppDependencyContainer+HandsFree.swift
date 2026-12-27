import Foundation

extension AppDependencyContainer {
    private static let promptSpeaker: PromptSpeaking = LaunchOverrides.current.soundEffectsEnabled ? SpeechPromptSpeaker() : SilentPromptSpeaker()

    @MainActor
    func makeHandsFreeCoordinator(for focusedDrill: FocusedDrill?) -> HandsFreeCoordinator? {
        guard selectedInputMode == .instrument else { return nil }
        let store = HandsFreeSettingsStore()
        let playsByEar = focusedDrill?.playsByEar == true
        let notation = notationSettings
        return HandsFreeCoordinator(
            speaker: Self.promptSpeaker,
            settings: {
                let stored = store.load()
                return HandsFreeSettings(isEnabled: stored.isEnabled || playsByEar, rate: stored.rate)
            },
            notationStyle: { notation.style }
        )
    }
}
