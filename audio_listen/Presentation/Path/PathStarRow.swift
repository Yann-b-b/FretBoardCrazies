import SwiftUI

struct PathStarRow: View {
    let earned: Int
    let size: CGFloat
    var isMuted = false

    private static let mutedOpacity = 0.45

    var body: some View {
        HStack(spacing: size / 8) {
            ForEach(PathStars.scores.indices, id: \.self) { index in
                Image(systemName: index < earned ? "star.fill" : "star")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(index < earned ? Palette.amber : Palette.inkSoft)
            }
        }
        .opacity(isMuted ? Self.mutedOpacity : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spoken(earned))
    }

    static func spoken(_ earned: Int) -> String {
        "\(earned) of \(PathStars.scores.count) sprint stars"
    }
}

extension PathStars {
    static func scoreForNextStar(afterBest best: Int) -> Int? {
        scores.first { best < $0 }
    }
}
