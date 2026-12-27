import Foundation
import Testing
@testable import audio_listen

struct DayStreakTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let today = Date(timeIntervalSince1970: 1_700_000_000)

    private func dayStart(daysAgo: Int) -> Date {
        calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: today))!
    }

    private func streak(daysAgo: [Int]) -> Int {
        DayStreak.length(practisedDayStarts: daysAgo.map(dayStart), today: today, calendar: calendar)
    }

    @Test func noPractisedDayIsNoStreak() {
        #expect(streak(daysAgo: []) == 0)
    }

    @Test func streakCountsBackFromTodayOverConsecutiveDays() {
        #expect(streak(daysAgo: [0]) == 1)
        #expect(streak(daysAgo: [2, 1, 0]) == 3)
    }

    @Test func streakStillStandsWhenTodayIsNotYetPractised() {
        #expect(streak(daysAgo: [3, 2, 1]) == 3)
    }

    @Test func streakIsZeroAfterAMissedDay() {
        #expect(streak(daysAgo: [4, 3, 2]) == 0)
    }

    @Test func streakStopsAtTheFirstGap() {
        #expect(streak(daysAgo: [6, 5, 3, 1, 0]) == 2)
    }

    @Test func aDayListedTwiceOrLaterInTheDayCountsOnce() {
        let laterToday = calendar.startOfDay(for: today).addingTimeInterval(3600)
        let days = [dayStart(daysAgo: 1), dayStart(daysAgo: 0), laterToday]
        #expect(DayStreak.length(practisedDayStarts: days, today: today, calendar: calendar) == 2)
    }
}
