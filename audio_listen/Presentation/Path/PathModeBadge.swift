import SwiftUI

struct PathModeBadge: View {
    let systemImage: String
    let colour: Color

    static let size: CGFloat = 16
    private static let iconScale: CGFloat = 0.55
    private static let rimWidth: CGFloat = 1.5

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: Self.size * Self.iconScale, weight: .bold))
            .foregroundStyle(Palette.paper)
            .frame(width: Self.size, height: Self.size)
            .background(colour, in: .circle)
            .overlay { Circle().strokeBorder(Palette.paper, lineWidth: Self.rimWidth) }
    }
}

extension PathModeBadge {
    private static let instrumentGlyphReadableAtBadgeSize = "music.note"

    init(medium: SprintMedium) {
        self.init(systemImage: medium == .instrument ? Self.instrumentGlyphReadableAtBadgeSize : medium.systemImage, colour: Palette.accent)
    }

    init(bonusMode: PathBonusMode) {
        self.init(systemImage: bonusMode.systemImage, colour: Palette.ember)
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

    static func asset(forBonusStopWithStars stars: Int, isOpen: Bool) -> String {
        if stars > 0 { return asset(for: .complete) }
        return asset(for: isOpen ? .current : .locked)
    }
}

struct PathGhostSign: View {
    let asset: String
    let badge: PathModeBadge
    let stars: Int
    let starKind: PathStarKind
    var badgeSide = HorizontalAlignment.trailing

    static let signSize: CGFloat = 22
    static let starSize: CGFloat = 6
    static let height = signSize + gapAboveStars + starSize
    private static let gapAboveStars: CGFloat = 2
    private static let haze = 0.55

    var body: some View {
        VStack(spacing: Self.gapAboveStars) {
            Image(decorative: asset)
                .resizable()
                .scaledToFit()
                .frame(width: Self.signSize, height: Self.signSize)
                .opacity(Self.haze)
                .overlay(alignment: Alignment(horizontal: badgeSide, vertical: .center)) {
                    badge
                        .offset(x: (badgeSide == .leading ? -1 : 1) * PathModeBadge.size * 0.6)
                }
            PathStarRow(earned: stars, size: Self.starSize, kind: starKind)
                .opacity(Self.haze)
                .frame(height: Self.starSize)
        }
    }
}

extension PathGhostSign {
    init(medium: SprintMedium, stageStatus: PathStageStatus, stars: Int, badgeSide: HorizontalAlignment = .trailing) {
        self.init(
            asset: PathStageSign.asset(forMediumWithStars: stars, onStageWith: stageStatus),
            badge: PathModeBadge(medium: medium),
            stars: stars,
            starKind: .sprint,
            badgeSide: badgeSide
        )
    }

    init(bonusMode: PathBonusMode, isOpen: Bool, stars: Int, badgeSide: HorizontalAlignment = .trailing) {
        self.init(
            asset: PathStageSign.asset(forBonusStopWithStars: stars, isOpen: isOpen),
            badge: PathModeBadge(bonusMode: bonusMode),
            stars: stars,
            starKind: .bonus,
            badgeSide: badgeSide
        )
    }
}
