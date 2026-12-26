import Foundation

enum WeakSpots {
    static let limit = 8

    static func items(stats: [DrillItemKey: ItemStats], universe: [DrillItemKey], maxBox: Int, limit: Int = limit) -> [DrillItemKey] {
        let struggling = universe.enumerated().compactMap { order, key -> (key: DrillItemKey, order: Int, box: Int, reaction: TimeInterval)? in
            guard let itemStats = stats[key], itemStats.attempts > 0, itemStats.box < maxBox else { return nil }
            return (key, order, itemStats.box, itemStats.lastReactionTime ?? .infinity)
        }
        let ranked = struggling.sorted { first, second in
            if first.box != second.box { return first.box < second.box }
            if first.reaction != second.reaction { return first.reaction > second.reaction }
            return first.order < second.order
        }
        return ranked.prefix(limit).map(\.key)
    }
}
