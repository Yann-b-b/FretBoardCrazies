import Foundation

enum FretRange: String, CaseIterable, Codable {
    case lowerHalf
    case upperHalf
    case firstTwelve

    private static let lastFretOfLowerHalf = 5

    var title: String {
        switch self {
        case .lowerHalf: "0–\(Self.lastFretOfLowerHalf)"
        case .upperHalf: "\(Self.lastFretOfLowerHalf + 1)–\(GameTargetFretBounds.limitedMaxFretInclusive)"
        case .firstTwelve: "0–\(GameTargetFretBounds.limitedMaxFretInclusive)"
        }
    }

    var frets: ClosedRange<Int> {
        switch self {
        case .lowerHalf: 0...Self.lastFretOfLowerHalf
        case .upperHalf: (Self.lastFretOfLowerHalf + 1)...GameTargetFretBounds.limitedMaxFretInclusive
        case .firstTwelve: 0...GameTargetFretBounds.limitedMaxFretInclusive
        }
    }
}
