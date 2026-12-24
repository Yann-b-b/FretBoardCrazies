import Foundation
import Testing
@testable import audio_listen

struct AchievementTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let morning = Date(timeIntervalSince1970: 1_700_000_000)
    private var nextDay: Date { morning.addingTimeInterval(24 * 60 * 60) }

    private func emptyDefaults() -> UserDefaults {
        let suiteName = "AchievementTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func answersOnTheSameDayAddUp() {
        let progress = AchievementProgress.none
            .recordingCorrect(streak: 1, now: morning, calendar: calendar)
            .recordingCorrect(streak: 2, now: morning.addingTimeInterval(60), calendar: calendar)
        #expect(progress.currentDayCount == 2)
        #expect(progress.bestDayCount == 2)
        #expect(progress.bestStreak == 2)
    }

    @Test func newDayRestartsTheCountButKeepsTheBest() {
        let progress = AchievementProgress.none
            .recordingCorrect(streak: 1, now: morning, calendar: calendar)
            .recordingCorrect(streak: 2, now: morning, calendar: calendar)
            .recordingCorrect(streak: 0, now: nextDay, calendar: calendar)
        #expect(progress.currentDayCount == 1)
        #expect(progress.bestDayCount == 2)
        #expect(progress.bestStreak == 2)
    }

    @Test func achievementIsEarnedAtItsGoalAndStaysCappedThere() {
        let short = AchievementProgress(bestStreak: 49, bestDayCount: 99, currentDayStart: nil, currentDayCount: 0)
        let past = AchievementProgress(bestStreak: 63, bestDayCount: 140, currentDayStart: nil, currentDayCount: 0)
        #expect(!Achievements.fiftyStreak.isEarned(in: short))
        #expect(!Achievements.hundredInADay.isEarned(in: short))
        #expect(Achievements.fiftyStreak.isEarned(in: past))
        #expect(Achievements.hundredInADay.isEarned(in: past))
        #expect(Achievements.fiftyStreak.reached(in: past) == 50)
        #expect(Achievements.hundredInADay.reached(in: short) == 99)
    }

    @Test func catalogueStartsWithTheTwoRequestedAchievements() {
        #expect(Achievements.all.map(\.id) == ["hundred-in-a-day", "fifty-streak"])
    }

    @Test func progressIsKeptApartForEachModeAndInstrument() {
        let store = AchievementProgressStore(defaults: emptyDefaults(), calendar: calendar)
        store.recordCorrect(for: Instruments.guitar, mode: .tapping, streak: 7, now: morning)
        #expect(store.load(for: Instruments.guitar, mode: .tapping).bestStreak == 7)
        #expect(store.load(for: Instruments.guitar, mode: .instrument) == .none)
        #expect(store.load(for: Instruments.bass, mode: .tapping) == .none)
    }

    @Test func unreadableStoredProgressReadsAsNone() {
        let defaults = emptyDefaults()
        defaults.set(Data("not json".utf8), forKey: AchievementProgressStore.userDefaultsKey(for: Instruments.guitar, mode: .tapping))
        #expect(AchievementProgressStore(defaults: defaults).load(for: Instruments.guitar, mode: .tapping) == .none)
    }
}
