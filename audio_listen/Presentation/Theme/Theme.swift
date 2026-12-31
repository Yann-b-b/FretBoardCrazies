import SwiftUI

enum Palette {
    static let accent = Color.accentColor
    static let onAccent = Color(red: 1.0, green: 0.97, blue: 0.92)
    static let ink = Color("Ink")
    static let inkSoft = ink.opacity(0.66)
    static let inkFaint = ink.opacity(0.14)
    static let paper = Color("Paper")
    static let jade = Color("Jade")
    static let amber = Color(red: 0.96, green: 0.65, blue: 0.20)
    static let ember = Color(red: 0.80, green: 0.36, blue: 0.06)
    static let miss = Color(red: 1.0, green: 0.42, blue: 0.42)
    static let gold = Color(red: 1.0, green: 0.80, blue: 0.27)
    static let cutShadow = Color("CutShadow")

    static let rosewoodLight = Color(red: 0.27, green: 0.16, blue: 0.11)
    static let rosewoodDark = Color(red: 0.15, green: 0.08, blue: 0.05)
    static let brass = Color(red: 0.80, green: 0.66, blue: 0.42)
    static let bone = Color(red: 0.95, green: 0.90, blue: 0.79)
    static let steel = Color(red: 0.86, green: 0.83, blue: 0.77)
    static let pearl = Color(red: 0.92, green: 0.87, blue: 0.78)
    static let fog = Color(red: 0.66, green: 0.63, blue: 0.60)

    static let shelfWood = Color(red: 0.66, green: 0.42, blue: 0.24)
    static let shelfWoodDeep = Color(red: 0.47, green: 0.27, blue: 0.14)
    static let dust = ink.opacity(0.2)
    static let stickerShadow = Color(red: 0.23, green: 0.14, blue: 0.08).opacity(0.28)
}

enum Spacing {
    static let hairline: CGFloat = 2
    static let xSmall: CGFloat = 4
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let xLarge: CGFloat = 24
    static let xxLarge: CGFloat = 40
}

enum Radius {
    static let panel: CGFloat = 20
    static let fretboard: CGFloat = 16
}

enum Sizing {
    static let tapTarget: CGFloat = 44
    static let controlHeight: CGFloat = 46
    static let cutDepth: CGFloat = 3
    static let pressedCutDepth: CGFloat = 1
    static let stickerBorder: CGFloat = 2.5
    static let panelBorder: CGFloat = 1.5
}

enum Typeface {
    static let wordmarkCompact = Font.system(size: 40, weight: .black, design: .rounded)
    static let wordmarkRegular = Font.system(size: 56, weight: .black, design: .rounded)
    static let screenTitle = Font.system(.title2, design: .rounded, weight: .heavy)
    static let sectionTitle = Font.system(.headline, design: .rounded, weight: .bold)
    static let control = Font.system(.headline, design: .rounded, weight: .bold)
    static let eyebrow = Font.system(.caption2, design: .rounded, weight: .heavy)
    static let stat = Font.system(.title3, design: .rounded, weight: .heavy)
    static let body = Font.system(.subheadline, design: .rounded, weight: .medium)
    static let caption = Font.system(.caption, design: .rounded, weight: .semibold)

    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black, design: .rounded)
    }

    static let eyebrowTracking: CGFloat = 1.2
    static let tightFitScale = 0.7
}

enum Motion {
    static let bouncy = Animation.bouncy(duration: 0.4, extraBounce: 0.15)
    static let press = Animation.spring(response: 0.22, dampingFraction: 0.6)
    static let settle = Animation.smooth(duration: 0.35)
}

extension View {
    func eyebrowStyle() -> some View {
        font(Typeface.eyebrow)
            .tracking(Typeface.eyebrowTracking)
            .textCase(.uppercase)
            .foregroundStyle(Palette.inkSoft)
    }

    func screenTitleStyle() -> some View {
        font(Typeface.screenTitle)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .frame(height: Sizing.tapTarget)
            .accessibilityAddTraits(.isHeader)
    }

    func cutShadow(depth: CGFloat = Sizing.cutDepth) -> some View {
        compositingGroup()
            .shadow(color: Palette.cutShadow, radius: 0, x: 0, y: depth)
    }
}
