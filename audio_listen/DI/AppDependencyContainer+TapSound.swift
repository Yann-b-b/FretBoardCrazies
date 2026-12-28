import Foundation

extension AppDependencyContainer {
    private static let pluckedNotePlayer = PluckedNotePlayer()

    func makeNotePlayer() -> NotePlaying {
        let isAvailable = TapSound.isAvailable(
            inputMode: selectedInputMode,
            soundEffectsEnabled: LaunchOverrides.current.soundEffectsEnabled
        )
        return isAvailable ? Self.pluckedNotePlayer : SilentNotePlayer()
    }
}
