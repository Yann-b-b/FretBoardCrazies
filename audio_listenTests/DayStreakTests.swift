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

    @Test func daysPractisedInParisStillCountAfterFlyingToNewYork() throws {
        var paris = Calendar(identifier: .gregorian)
        paris.timeZone = try #require(TimeZone(identifier: "Europe/Paris"))
        var newYork = Calendar(identifier: .gregorian)
        newYork.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        let parisDays = [2, 1, 0].map { paris.date(byAdding: .day, value: -$0, to: paris.startOfDay(for: today))! }
        let sameDayInNewYork = newYork.startOfDay(for: today)
        #expect(DayStreak.length(practisedDayStarts: parisDays + [sameDayInNewYork], today: today, calendar: newYork) == 3)
        let nextDayInNewYork = try #require(newYork.date(byAdding: .day, value: 1, to: today))
        #expect(DayStreak.length(practisedDayStarts: parisDays + [sameDayInNewYork, newYork.startOfDay(for: nextDayInNewYork)], today: nextDayInNewYork, calendar: newYork) == 4)
    }

    @Test func aDayThatStartsAtOneAfterTheClocksChangeKeepsTheStreak() throws {
        var santiago = Calendar(identifier: .gregorian)
        santiago.timeZone = try #require(TimeZone(identifier: "America/Santiago"))
        let dayOfTheChange = try #require(santiago.date(from: DateComponents(year: 2026, month: 9, day: 6, hour: 12)))
        let days = [-2, -1, 0, 1].map { santiago.startOfDay(for: santiago.date(byAdding: .day, value: $0, to: dayOfTheChange)!) }
        let dayAfter = try #require(santiago.date(byAdding: .day, value: 1, to: dayOfTheChange))
        #expect(DayStreak.length(practisedDayStarts: days, today: dayAfter, calendar: santiago) == 4)
    }

    @Test func aDayListedTwiceOrLaterInTheDayCountsOnce() {
        let laterToday = calendar.startOfDay(for: today).addingTimeInterval(3600)
        let days = [dayStart(daysAgo: 1), dayStart(daysAgo: 0), laterToday]
        #expect(DayStreak.length(practisedDayStarts: days, today: today, calendar: calendar) == 2)
    }
}
