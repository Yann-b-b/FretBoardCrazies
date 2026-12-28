import SwiftUI

extension EnvironmentValues {
    @Entry var jigglingCombo = 0
}

private struct ComboJiggleEffect: ViewModifier {
    let leansFirstTowards: UnitPoint

    @Environment(\.jigglingCombo) private var combo
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let swingCount = 5.0
    private static let swingSeconds = ComboJiggle.seconds / swingCount

    func body(content: Content) -> some View {
        if ambientMotionEnabled && !reduceMotion {
            content.keyframeAnimator(initialValue: CGSize.zero, trigger: combo) { view, offset in
                view.offset(offset)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(swing(by: 1), duration: Self.swingSeconds)
                    LinearKeyframe(swing(by: -0.8), duration: Self.swingSeconds)
                    LinearKeyframe(swing(by: 0.5), duration: Self.swingSeconds)
                    LinearKeyframe(swing(by: -0.25), duration: Self.swingSeconds)
                    LinearKeyframe(CGSize.zero, duration: Self.swingSeconds)
                }
            }
        } else {
            content
        }
    }

    private func swing(by share: Double) -> CGSize {
        let reach = ComboJiggle.reachInPoints(forCombo: combo) * share
        return CGSize(width: reach * (leansFirstTowards.x - 0.5) * 2, height: reach * (leansFirstTowards.y - 0.5) * 2)
    }
}

extension View {
    func jigglesAtVeryHighCombos(leaningFirstTowards corner: UnitPoint) -> some View {
        modifier(ComboJiggleEffect(leansFirstTowards: corner))
    }
}
