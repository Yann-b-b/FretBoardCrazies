import SwiftUI

struct ComboBadge: View {
    let comboCount: Int

    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    static let firstShownCombo = 2
    private static let maxScale = 1.25
    private static let rainbow = AngularGradient(colors: [.red, .orange, .yellow, .green, .blue, .purple, .red], center: .center)

    private var flameHeight: CGFloat { verticalSizeClass == .compact ? 34 : 60 }

    var body: some View {
        let visual = ComboEscalation.visual(for: comboCount)
        let scale = min(1.0 + Double(comboCount) * 0.05, Self.maxScale)
        return HStack(spacing: Spacing.xSmall) {
            Image(decorative: activeStyle.flame.assetName(for: visual.flameSize))
                .resizable()
                .scaledToFit()
                .frame(height: flameHeight)
            Text("\(comboCount) combo")
                .font(Typeface.stat)
                .foregroundStyle(visual.rainbow ? AnyShapeStyle(Self.rainbow) : AnyShapeStyle(Palette.accent))
                .contentTransition(.numericText())
                .animation(Motion.settle, value: comboCount)
        }
        .padding(.horizontal, Spacing.medium)
        .frame(height: flameHeight)
        .paperPanel(cornerRadius: flameHeight / 2)
        .scaleEffect(scale)
    }
}
