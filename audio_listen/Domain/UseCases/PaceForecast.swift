import Foundation

struct PaceForecast: Equatable {
    let notesPerWeek: Double
    let weeksToMasterEverything: Int?
}

enum Pace {
    static let windowDays = 14
    private static let daysPerWeek = 7.0

    static func forecast(history: [DailyRecord], masteredNow: Int, universeSize: Int, now: Date, calendar: Calendar) -> PaceForecast? {
        let today = calendar.startOfDay(for: now)
        guard let windowStart = calendar.date(byAdding: .day, value: -windowDays, to: today) else { return nil }
        let earliestInWindow = history.filter { $0.dayStart >= windowStart && $0.dayStart < today }.min { $0.dayStart < $1.dayStart }
        guard let earliestInWindow,
              let daysCovered = calendar.dateComponents([.day], from: earliestInWindow.dayStart, to: today).day,
              daysCovered > 0 else { return nil }
        let gained = max(0, masteredNow - earliestInWindow.masteredSnapshot)
        let notesPerWeek = Double(gained) / Double(daysCovered) * daysPerWeek
        let remaining = max(0, universeSize - masteredNow)
        guard remaining > 0 else { return PaceForecast(notesPerWeek: notesPerWeek, weeksToMasterEverything: 0) }
        guard notesPerWeek > 0 else { return PaceForecast(notesPerWeek: 0, weeksToMasterEverything: nil) }
        return PaceForecast(notesPerWeek: notesPerWeek, weeksToMasterEverything: Int((Double(remaining) / notesPerWeek).rounded(.up)))
    }
}
