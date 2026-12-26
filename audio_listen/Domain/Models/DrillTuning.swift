import Foundation

enum DrillTuning {
    static let maxBox = 4
    static let fastReactionSeconds: TimeInterval = 3.0
    static let announcementHoldSeconds: TimeInterval = 3.0
    static let upcomingPromptPreviewStreak = 5

    static func universeSize(for instrument: Instrument) -> Int {
        (1...instrument.stringCount).reduce(0) { total, string in
            let reachableNames = Set(
                (0...GameTargetFretBounds.limitedMaxFretInclusive).compactMap { instrument.note(at: string, fret: $0)?.name }
            )
            return total + reachableNames.count
        }
    }
}
