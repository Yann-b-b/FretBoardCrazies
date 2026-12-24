import SwiftUI

struct StickerButtonStyle: ButtonStyle {
    enum Role {
        case primary
        case quiet
        case destructive
    }

    var role: Role = .primary
    var fillsWidth = false

    func makeBody(configuration: Configuration) -> some View {
        StickerFace(configuration: configuration, role: role, fillsWidth: fillsWidth)
    }
}

private struct StickerFace: View {
    let configuration: ButtonStyleConfiguration
    let role: StickerButtonStyle.Role
    let fillsWidth: Bool

    @Environment(\.isEnabled) private var isEnabled

    private static let disabledSaturation = 0.2
    private static let disabledOpacity = 0.6

    var body: some View {
        let depth = configuration.isPressed ? Sizing.pressedCutDepth : Sizing.cutDepth
        configuration.label
            .font(Typeface.control)
            .foregroundStyle(foreground)
            .lineLimit(1)
            .padding(.horizontal, Spacing.xLarge)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            .frame(minWidth: Sizing.tapTarget, minHeight: Sizing.controlHeight)
            .background(fill, in: .capsule)
            .overlay {
                Capsule().strokeBorder(border, lineWidth: Sizing.stickerBorder)
            }
            .cutShadow(depth: depth)
            .offset(y: Sizing.cutDepth - depth)
            .saturation(isEnabled ? 1 : Self.disabledSaturation)
            .opacity(isEnabled ? 1 : Self.disabledOpacity)
            .contentShape(.capsule)
            .animation(Motion.press, value: configuration.isPressed)
    }

    private var fill: Color {
        switch role {
        case .primary: Palette.accent
        case .quiet, .destructive: Palette.paper
        }
    }

    private var foreground: Color {
        switch role {
        case .primary: Palette.onAccent
        case .quiet: Palette.ink
        case .destructive: Palette.accent
        }
    }

    private var border: Color {
        switch role {
        case .primary: Palette.onAccent
        case .quiet, .destructive: Palette.inkFaint
        }
    }
}

extension ButtonStyle where Self == StickerButtonStyle {
    static var sticker: StickerButtonStyle { StickerButtonStyle() }

    static func sticker(_ role: StickerButtonStyle.Role, fillsWidth: Bool = false) -> StickerButtonStyle {
        StickerButtonStyle(role: role, fillsWidth: fillsWidth)
    }
}
