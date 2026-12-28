enum TapSound {
    static func isAvailable(inputMode: InputMode, soundEffectsEnabled: Bool) -> Bool {
        inputMode == .tapping && soundEffectsEnabled
    }
}
