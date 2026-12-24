import Foundation

struct AchievementProgress: Codable, Equatable {
    var bestStreak: Int
    var bestDayCount: Int
    var currentDayStart: Date?
    var currentDayCount: Int

    static let none = AchievementProgress(bestStreak: 0, bestDayCount: 0, currentDayStart: nil, currentDayCount: 0)

    func recordingCorrect(streak: Int, now: Date, calendar: Calendar) -> AchievementProgress {
        let continuesCurrentDay = currentDayStart.map { calendar.isDate($0, inSameDayAs: now) } ?? false
        let dayCount = (continuesCurrentDay ? currentDayCount : 0) + 1
        return AchievementProgress(
            bestStreak: max(bestStreak, streak),
            bestDayCount: max(bestDayCount, dayCount),
            currentDayStart: calendar.startOfDay(for: now),
            currentDayCount: dayCount
        )
    }
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let systemImage: String
    let goal: Int
    let measure: (AchievementProgress) -> Int

    func reached(in progress: AchievementProgress) -> Int {
        min(measure(progress), goal)
    }

    func isEarned(in progress: AchievementProgress) -> Bool {
        measure(progress) >= goal
    }
}

enum Achievements {
    static let hundredInADay = Achievement(
        id: "hundred-in-a-day",
        title: "100 in a day",
        detail: "Answer 100 notes correctly in one day",
        systemImage: "checkmark.seal.fill",
        goal: 100,
        measure: \.bestDayCount
    )

    static let fiftyStreak = Achievement(
        id: "fifty-streak",
        title: "50 streak",
        detail: "Answer 50 notes in a row, each within \(Int(DrillTuning.fastReactionSeconds)) seconds",
        systemImage: "flame.fill",
        goal: 50,
        measure: \.bestStreak
    )

    static let all = [hundredInADay, fiftyStreak]
}
