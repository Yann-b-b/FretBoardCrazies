import Foundation

enum ReviewSchedule {
    static let daysUntilDueByBox = [0, 0, 1, 3, 7]
    private static let secondsPerDay: TimeInterval = 24 * 60 * 60

    static func secondsOverdue(_ stats: ItemStats, now: Date) -> TimeInterval? {
        guard stats.attempts > 0 else { return nil }
        let box = min(max(stats.box, 0), daysUntilDueByBox.count - 1)
        let overdue = now.timeIntervalSince(stats.lastSeenAt) - Double(daysUntilDueByBox[box]) * secondsPerDay
        return overdue >= 0 ? overdue : nil
    }

    static func dueItems(stats: [DrillItemKey: ItemStats], universe: [DrillItemKey], now: Date, limit: Int? = nil) -> [DrillItemKey] {
        let due = universe.enumerated().compactMap { order, key -> (key: DrillItemKey, order: Int, overdue: TimeInterval)? in
            guard let itemStats = stats[key], let overdue = secondsOverdue(itemStats, now: now) else { return nil }
            return (key, order, overdue)
        }
        let ranked = due.sorted { first, second in
            first.overdue != second.overdue ? first.overdue > second.overdue : first.order < second.order
        }
        return ranked.prefix(limit ?? ranked.count).map(\.key)
    }
}
