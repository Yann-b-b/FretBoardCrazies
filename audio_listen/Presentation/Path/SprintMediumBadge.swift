import SwiftUI

struct SprintMediumBadge: View {
    enum Role {
        case chosen
        case alternative
    }

    let medium: SprintMedium
    let role: Role

    static let chosenSize: CGFloat = 20
    static let alternativeSize: CGFloat = 20
    private static let iconScale: CGFloat = 0.55
    private static let rimWidth: CGFloat = 1.5

    private var size: CGFloat { role == .chosen ? Self.chosenSize : Self.alternativeSize }

    var body: some View {
        Image(systemName: medium.systemImage)
            .font(.system(size: size * Self.iconScale, weight: .bold))
            .foregroundStyle(role == .chosen ? Palette.paper : Palette.accent)
            .frame(width: size, height: size)
            .background(role == .chosen ? Palette.accent : Palette.paper, in: .circle)
            .overlay {
                Circle().strokeBorder(role == .chosen ? Palette.paper : Palette.accent, lineWidth: Self.rimWidth)
            }
    }
}
