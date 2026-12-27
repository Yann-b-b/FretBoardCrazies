import Foundation

enum DayStreak {
    static func length(practisedDayStarts: [Date], today: Date, calendar: Calendar) -> Int {
        let practisedDays = Set(practisedDayStarts.map { calendar.startOfDay(for: $0) })
        let todayStart = calendar.startOfDay(for: today)
        let latestDaysThatKeepAStreak = [todayStart, dayBefore(todayStart, calendar: calendar)].compactMap(\.self)
        guard let latestPractisedDay = latestDaysThatKeepAStreak.first(where: practisedDays.contains) else { return 0 }
        return sequence(first: latestPractisedDay) { dayBefore($0, calendar: calendar) }
            .prefix { practisedDays.contains($0) }
            .count
    }

    private static func dayBefore(_ dayStart: Date, calendar: Calendar) -> Date? {
        calendar.date(byAdding: .day, value: -1, to: dayStart)
    }
}
