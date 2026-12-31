import SwiftUI

struct SprintMediumBadge: View {
    let medium: SprintMedium

    static let size: CGFloat = 16
    private static let iconScale: CGFloat = 0.55
    private static let rimWidth: CGFloat = 1.5

    var body: some View {
        Image(systemName: medium.systemImage)
            .font(.system(size: Self.size * Self.iconScale, weight: .bold))
            .foregroundStyle(Palette.paper)
            .frame(width: Self.size, height: Self.size)
            .background(Palette.accent, in: .circle)
            .overlay { Circle().strokeBorder(Palette.paper, lineWidth: Self.rimWidth) }
    }
}

struct SprintMediumGhostSign: View {
    let medium: SprintMedium
    let signAsset: String

    static let size: CGFloat = 30
    private static let haze = 0.45

    var body: some View {
        Image(decorative: signAsset)
            .resizable()
            .scaledToFit()
            .frame(width: Self.size, height: Self.size)
            .opacity(Self.haze)
            .overlay(alignment: .bottomTrailing) {
                SprintMediumBadge(medium: medium)
                    .offset(x: SprintMediumBadge.size / 4)
            }
    }
}
