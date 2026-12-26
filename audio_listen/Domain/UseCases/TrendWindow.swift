import Foundation

enum TrendWindow {
    static let freeDays = 7

    static func visible(_ history: [DailyRecord], isSubscribed: Bool, now: Date, calendar: Calendar) -> [DailyRecord] {
        guard !isSubscribed else { return history }
        let today = calendar.startOfDay(for: now)
        guard let firstFreeDay = calendar.date(byAdding: .day, value: 1 - freeDays, to: today) else { return history }
        return history.filter { $0.dayStart >= firstFreeDay }
    }

    static func hiddenDayCount(_ history: [DailyRecord], isSubscribed: Bool, now: Date, calendar: Calendar) -> Int {
        history.count - visible(history, isSubscribed: isSubscribed, now: now, calendar: calendar).count
    }
}
