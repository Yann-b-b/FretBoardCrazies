import SwiftUI

enum PathStarKind {
    case sprint
    case bonus

    var colour: Color {
        switch self {
        case .sprint: Palette.amber
        case .bonus: Palette.ember
        }
    }

    var noun: String {
        switch self {
        case .sprint: "sprint stars"
        case .bonus: "bonus stars"
        }
    }
}

struct PathStarRow: View {
    let earned: Int
    let size: CGFloat
    var isMuted = false
    var kind = PathStarKind.sprint

    private static let mutedOpacity = 0.45

    var body: some View {
        HStack(spacing: size / 8) {
            ForEach(0..<PathStars.perSprint, id: \.self) { index in
                Image(systemName: index < earned ? "star.fill" : "star")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(index < earned ? kind.colour : Palette.inkSoft)
            }
        }
        .opacity(isMuted ? Self.mutedOpacity : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spoken(earned, kind: kind))
    }

    static func spoken(_ earned: Int, kind: PathStarKind = .sprint) -> String {
        "\(earned) of \(PathStars.perSprint) \(kind.noun)"
    }

    static func nextStarNote(afterBest best: Int, in medium: SprintMedium) -> String {
        guard let nextScore = PathStars.scoreForNextStar(afterBest: best, in: medium) else {
            return "All \(PathStars.perSprint) stars"
        }
        return "\(nextScore) for \(starCountInWords(PathStars.stars(forBest: nextScore, in: medium)))"
    }

    private static func starCountInWords(_ count: Int) -> String {
        switch count {
        case 1: "one star"
        case 2: "two stars"
        case 3: "three stars"
        default: "\(count) stars"
        }
    }
}
