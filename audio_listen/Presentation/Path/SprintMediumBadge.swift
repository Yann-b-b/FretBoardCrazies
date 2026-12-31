import SwiftUI

struct SprintMediumBadge: View {
    let medium: SprintMedium

    static let size: CGFloat = 16
    private static let iconScale: CGFloat = 0.55
    private static let rimWidth: CGFloat = 1.5

    private static let instrumentGlyphReadableAtBadgeSize = "music.note"

    private static func glyph(for medium: SprintMedium) -> String {
        medium == .instrument ? instrumentGlyphReadableAtBadgeSize : medium.systemImage
    }

    var body: some View {
        Image(systemName: Self.glyph(for: medium))
            .font(.system(size: Self.size * Self.iconScale, weight: .bold))
            .foregroundStyle(Palette.paper)
            .frame(width: Self.size, height: Self.size)
            .background(Palette.accent, in: .circle)
            .overlay { Circle().strokeBorder(Palette.paper, lineWidth: Self.rimWidth) }
    }
}

enum PathStageSign {
    static func asset(for status: PathStageStatus) -> String {
        switch status {
        case .complete: "path-stage-done"
        case .current: "path-stage-current"
        case .open: "path-stage-open"
        case .locked: "path-stage-locked"
        }
    }

    static func asset(forMediumWithStars stars: Int, onStageWith status: PathStageStatus) -> String {
        if stars > 0 { return asset(for: .complete) }
        return asset(for: status == .complete ? .current : status)
    }
}

struct SprintMediumGhostSign: View {
    let medium: SprintMedium
    let stageStatus: PathStageStatus
    let stars: Int
    var badgeSide = HorizontalAlignment.trailing

    static let signSize: CGFloat = 22
    static let starSize: CGFloat = 6
    static let height = signSize + gapAboveStars + starSize
    private static let gapAboveStars: CGFloat = 2
    private static let haze = 0.55

    var body: some View {
        VStack(spacing: Self.gapAboveStars) {
            Image(decorative: PathStageSign.asset(forMediumWithStars: stars, onStageWith: stageStatus))
                .resizable()
                .scaledToFit()
                .frame(width: Self.signSize, height: Self.signSize)
                .opacity(Self.haze)
                .overlay(alignment: Alignment(horizontal: badgeSide, vertical: .center)) {
                    SprintMediumBadge(medium: medium)
                        .offset(x: (badgeSide == .leading ? -1 : 1) * SprintMediumBadge.size * 0.6)
                }
            PathStarRow(earned: stars, size: Self.starSize)
                .opacity(Self.haze)
                .frame(height: Self.starSize)
        }
    }
}
