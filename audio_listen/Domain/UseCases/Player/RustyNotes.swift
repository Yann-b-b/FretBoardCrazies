import Foundation

enum RustyNotes {
    static let limit = 8
    static let staleAfterDays = 7

    static func items(
        stats: [DrillItemKey: ItemStats],
        universe: [DrillItemKey],
        now: Date,
        calendar: Calendar,
        limit: Int = limit
    ) -> [DrillItemKey] {
        guard let staleBefore = calendar.date(byAdding: .day, value: -staleAfterDays, to: now) else { return [] }
        let stale = universe.enumerated().compactMap { order, key -> (key: DrillItemKey, order: Int, lastSeenAt: Date)? in
            guard let itemStats = stats[key], itemStats.attempts > 0, itemStats.lastSeenAt <= staleBefore else { return nil }
            return (key, order, itemStats.lastSeenAt)
        }
        let oldestFirst = stale.sorted { first, second in
            first.lastSeenAt != second.lastSeenAt ? first.lastSeenAt < second.lastSeenAt : first.order < second.order
        }
        return oldestFirst.prefix(limit).map(\.key)
    }
}
