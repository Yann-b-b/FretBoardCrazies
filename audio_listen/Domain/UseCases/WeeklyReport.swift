import Foundation

struct WeekSummary: Equatable {
    let notes: Int
    let daysPractised: Int
    let averageReaction: TimeInterval?

    init(records: [DailyRecord]) {
        notes = records.reduce(0) { $0 + $1.reps }
        daysPractised = records.count { $0.reps > 0 }
        let reactionCount = records.reduce(0) { $0 + $1.reactionCount }
        averageReaction = reactionCount == 0 ? nil : records.reduce(0) { $0 + $1.reactionSum } / Double(reactionCount)
    }
}

struct WeeklyReport: Equatable {
    static let daysPerWeek = 7

    let thisWeek: WeekSummary
    let lastWeek: WeekSummary
    let newlyMastered: Int

    init(history: [DailyRecord], now: Date, calendar: Calendar) {
        let today = calendar.startOfDay(for: now)
        let thisWeekStart = calendar.date(byAdding: .day, value: 1 - Self.daysPerWeek, to: today) ?? today
        let lastWeekStart = calendar.date(byAdding: .day, value: -Self.daysPerWeek, to: thisWeekStart) ?? thisWeekStart
        let ordered = history.sorted { $0.dayStart < $1.dayStart }
        let current = ordered.filter { $0.dayStart >= thisWeekStart && $0.dayStart <= today }
        let previous = ordered.filter { $0.dayStart >= lastWeekStart && $0.dayStart < thisWeekStart }
        let masteredBefore = ordered.last { $0.dayStart < thisWeekStart }?.masteredSnapshot ?? 0
        thisWeek = WeekSummary(records: current)
        lastWeek = WeekSummary(records: previous)
        newlyMastered = current.last.map { $0.masteredSnapshot - masteredBefore } ?? 0
    }

    var notesChange: Int { thisWeek.notes - lastWeek.notes }

    var reactionChange: TimeInterval? {
        guard let current = thisWeek.averageReaction, let previous = lastWeek.averageReaction else { return nil }
        return current - previous
    }
}
