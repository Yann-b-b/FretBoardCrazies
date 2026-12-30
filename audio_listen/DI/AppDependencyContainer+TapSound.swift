import Foundation

extension AppDependencyContainer {
    private static let pluckedNotePlayer = PluckedNotePlayer()

    func makeNotePlayer(for focusedDrill: FocusedDrill?) -> NotePlaying {
        let isAvailable = TapSound.isAvailable(
            inputMode: inputMode(for: focusedDrill),
            soundEffectsEnabled: LaunchOverrides.current.soundEffectsEnabled
        )
        return isAvailable ? Self.pluckedNotePlayer : SilentNotePlayer()
    }
}
