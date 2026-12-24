import Foundation

enum FretRange: String, CaseIterable, Codable {
    case lowerHalf
    case upperHalf
    case firstTwelve
    case wholeNeck

    private static let lastFretOfLowerHalf = 5

    var title: String {
        switch self {
        case .lowerHalf: "0–\(Self.lastFretOfLowerHalf)"
        case .upperHalf: "\(Self.lastFretOfLowerHalf + 1)–\(GameTargetFretBounds.limitedMaxFretInclusive)"
        case .firstTwelve: "0–\(GameTargetFretBounds.limitedMaxFretInclusive)"
        case .wholeNeck: "All"
        }
    }

    func frets(on instrument: Instrument) -> ClosedRange<Int> {
        switch self {
        case .lowerHalf: 0...Self.lastFretOfLowerHalf
        case .upperHalf: (Self.lastFretOfLowerHalf + 1)...GameTargetFretBounds.limitedMaxFretInclusive
        case .firstTwelve: 0...GameTargetFretBounds.limitedMaxFretInclusive
        case .wholeNeck: 0...instrument.fretCount
        }
    }
}
