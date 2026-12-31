import Foundation

enum DayStreak {
    static func length(practisedDayStarts: [Date], today: Date, calendar: Calendar) -> Int {
        let practisedDays = Set(practisedDayStarts.map { calendar.localDay(ofStoredDayStart: $0) })
        let todayStart = calendar.startOfDay(for: today)
        let latestDaysThatKeepAStreak = [todayStart, dayBefore(todayStart, calendar: calendar)].compactMap(\.self)
        guard let latestPractisedDay = latestDaysThatKeepAStreak.first(where: practisedDays.contains) else { return 0 }
        return sequence(first: latestPractisedDay) { dayBefore($0, calendar: calendar) }
            .prefix { practisedDays.contains($0) }
            .count
    }

    static func statement(forLength length: Int, practisedToday: Bool) -> String? {
        guard length > 0 else { return nil }
        guard practisedToday else {
            return "\(length) \(length == 1 ? "day" : "days") in a row. Today makes \(length + 1)."
        }
        return length == 1 ? "Day 1 of a new run" : "Day \(length) in a row"
    }

    private static func dayBefore(_ dayStart: Date, calendar: Calendar) -> Date? {
        calendar.date(byAdding: .day, value: -1, to: dayStart).map(calendar.startOfDay)
    }
}
