import Foundation

extension AppDependencyContainer {
    private static let pluckedNotePlayer = PluckedNotePlayer()

    func makeNotePlayer(for focusedDrill: FocusedDrill?) -> NotePlaying {
        makeNotePlayer(soundingFor: inputMode(for: focusedDrill))
    }

    func makeNotePlayer(soundingFor inputMode: InputMode) -> NotePlaying {
        let isAvailable = TapSound.isAvailable(inputMode: inputMode, soundEffectsEnabled: LaunchOverrides.current.soundEffectsEnabled)
        return isAvailable ? Self.pluckedNotePlayer : SilentNotePlayer()
    }

    func makeEarNotePlayer() -> NotePlaying {
        LaunchOverrides.current.soundEffectsEnabled ? Self.pluckedNotePlayer : SilentNotePlayer()
    }
}
