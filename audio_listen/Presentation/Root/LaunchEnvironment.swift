import SwiftUI

extension EnvironmentValues {
    @Entry var ambientMotionEnabled = true
    @Entry var soundEffectsEnabled = true
    @Entry var clock: Clock = SystemClock()
    @Entry var scrollRestGrid: Double?
    @Entry var handedness = Handedness.right
}

private struct HandednessFromSettings: ViewModifier {
    @AppStorage(GameSettingsKeys.leftHanded) private var isLeftHanded = false

    func body(content: Content) -> some View {
        content.environment(\.handedness, isLeftHanded ? .left : .right)
    }
}

extension View {
    func handednessFromSettings() -> some View {
        modifier(HandednessFromSettings())
    }
}
