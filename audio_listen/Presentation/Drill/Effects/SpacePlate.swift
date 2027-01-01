import SwiftUI

extension EnvironmentValues {
    @Entry var spacePlateOpacity = 0.0
}

private struct SpacePlate: ViewModifier {
    @Environment(\.spacePlateOpacity) private var opacity
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled

    private static let reachSideways = Spacing.medium
    private static let reachUpAndDown = Spacing.xSmall

    func body(content: Content) -> some View {
        content.background {
            Capsule()
                .fill(Palette.paper)
                .padding(.horizontal, -Self.reachSideways)
                .padding(.vertical, -Self.reachUpAndDown)
                .opacity(opacity)
                .animation(ambientMotionEnabled ? .easeInOut(duration: SpaceBackdrop.fadeSeconds) : nil, value: opacity)
        }
    }
}

extension View {
    func spacePlate() -> some View {
        modifier(SpacePlate())
    }
}
