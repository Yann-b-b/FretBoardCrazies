import Foundation

struct PaceScale: Equatable {
    static let tapping = PaceScale(hotSeconds: 1, coldSeconds: 3)
    static let instrument = PaceScale(hotSeconds: 2, coldSeconds: 4)

    static let newestAnswerWeight = 0.3
    static let slowestAnswerCountedSeconds: TimeInterval = 6
    static let missCountsAsSeconds: TimeInterval = 4

    let hotSeconds: TimeInterval
    let coldSeconds: TimeInterval

    static func scale(for mode: InputMode) -> PaceScale {
        switch mode {
        case .tapping: tapping
        case .instrument: instrument
        }
    }

    static func smoothed(earlier: TimeInterval?, answerSeconds: TimeInterval) -> TimeInterval {
        let counted = min(max(answerSeconds, 0), slowestAnswerCountedSeconds)
        guard let earlier else { return counted }
        return earlier + (counted - earlier) * newestAnswerWeight
    }

    func pace(forSeconds seconds: TimeInterval) -> Double {
        let coldness = (seconds - hotSeconds) / (coldSeconds - hotSeconds)
        return 1 - min(max(coldness, 0), 1)
    }

    func pace(of stats: ItemStats?) -> Double? {
        guard let stats, stats.attempts > 0 else { return nil }
        return stats.recentReactionTime.map(pace(forSeconds:)) ?? 0
    }

    func paces(of universe: [DrillItemKey], stats: [DrillItemKey: ItemStats]) -> [DrillItemKey: Double] {
        Dictionary(uniqueKeysWithValues: universe.compactMap { key in pace(of: stats[key]).map { (key, $0) } })
    }
}
