import SwiftUI

struct ComboBadge: View {
    let comboCount: Int

    @State private var wigglePhase = false
    @State private var rainbowPhase = 0.0
    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private static let maxScale = 1.25

    private var flameHeight: CGFloat { verticalSizeClass == .compact ? 34 : 60 }

    var body: some View {
        let showing = comboCount >= 2
        let visual = ComboEscalation.visual(for: comboCount)
        let scale = min(1.0 + Double(comboCount) * 0.05, Self.maxScale)
        return HStack(spacing: Spacing.xSmall) {
            Image(decorative: activeStyle.flame.assetName(for: visual.flameSize))
                .resizable()
                .scaledToFit()
                .frame(height: flameHeight)
                .hueRotation(.degrees(visual.rainbow ? rainbowPhase : 0))
                .offset(x: wigglePhase ? visual.wiggleAmplitude : -visual.wiggleAmplitude)
                .padding(.horizontal, visual.wiggleAmplitude)
                .animation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true), value: wigglePhase)
            Text("\(comboCount) combo")
                .font(Typeface.stat)
                .foregroundStyle(visual.rainbow ? AnyShapeStyle(rainbowGradient) : AnyShapeStyle(Palette.accent))
                .hueRotation(.degrees(visual.rainbow ? rainbowPhase : 0))
                .contentTransition(.numericText())
        }
        .padding(.horizontal, Spacing.medium)
        .frame(height: flameHeight)
        .paperPanel(cornerRadius: flameHeight / 2)
        .scaleEffect(scale)
        .opacity(showing ? 1 : 0)
        .frame(height: flameHeight)
        .animation(.spring(response: 0.25, dampingFraction: 0.5), value: comboCount)
        .onAppear {
            guard ambientMotionEnabled else { return }
            wigglePhase = true
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rainbowPhase = 360
            }
        }
    }

    private var rainbowGradient: AngularGradient {
        AngularGradient(colors: [.red, .orange, .yellow, .green, .blue, .purple, .red], center: .center)
    }
}
