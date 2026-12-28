import Foundation
import Testing
@testable import audio_listen

struct PlayerRecordHabitTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let morning = Date(timeIntervalSince1970: 1_700_000_000)

    private func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: morning)!
    }

    private func answer(reactionTime: TimeInterval = 1) -> CorrectAnswer {
        CorrectAnswer(
            key: DrillItemKey(noteName: .c, string: 6),
            combo: 1,
            isFast: true,
            standing: InstrumentStanding(instrumentID: "guitar", belt: .white, masteredNoteCount: 0, masteredStringCount: 0, hasFinishedPath: false),
            reactionTime: reactionTime
        )
    }

    private func emptyDefaults() -> UserDefaults {
        let suiteName = "PlayerRecordHabitTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    private func recording(on days: [Date], from record: PlayerRecord = .none) -> PlayerRecord {
        days.reduce(record) { $0.recording(answer(), quests: [], now: $1, calendar: calendar).record }
    }

    @Test func eachPractisedDayIsKeptOnce() {
        let record = recording(on: [morning, morning.addingTimeInterval(60), day(1)])
        #expect(record.practisedDayStarts == [calendar.startOfDay(for: morning), calendar.startOfDay(for: day(1))])
    }

    @Test func streakGrowsOverConsecutiveDaysAndEndsAfterAMissedOne() {
        let record = recording(on: [morning, day(1), day(2)])
        #expect(record.dayStreak(on: day(2), calendar: calendar) == 3)
        #expect(record.dayStreak(on: day(3), calendar: calendar) == 3)
        #expect(record.dayStreak(on: day(4), calendar: calendar) == 0)
    }

    @Test func theDayRunIsStatedInWordsAndNotAtAllWithoutOne() {
        #expect(DayStreak.statement(forLength: 0, practisedToday: false) == nil)
        #expect(DayStreak.statement(forLength: 0, practisedToday: true) == nil)
        #expect(DayStreak.statement(forLength: 1, practisedToday: true) == "Day 1 of a new run")
        #expect(DayStreak.statement(forLength: 12, practisedToday: true) == "Day 12 in a row")
        #expect(DayStreak.statement(forLength: 1, practisedToday: false) == "1 day in a row. Today makes 2.")
        #expect(DayStreak.statement(forLength: 11, practisedToday: false) == "11 days in a row. Today makes 12.")
    }

    @Test func onlyTheMostRecentPractisedDaysAreKept() {
        let days = (0..<PlayerRecord.keptPractisedDays + 5).map(day)
        let record = recording(on: days)
        #expect(record.practisedDayStarts.count == PlayerRecord.keptPractisedDays)
        #expect(record.practisedDayStarts.last == calendar.startOfDay(for: days[days.count - 1]))
        #expect(record.practiceDayCount == days.count)
    }

    @Test func aCorrectAnswerAddsToThePracticeTally() {
        let record = recording(on: [morning])
        #expect(record.practice == PracticeTally(correct: 1, wrong: 0, secondsPractised: 1, answerSeconds: 1, lastAnswerAt: morning))
    }

    @Test func aMissCountsAsWrongAndLeavesTheDayAlone() {
        let record = PlayerRecord.none.recordingMiss(now: morning)
        #expect(record.practice.wrong == 1)
        #expect(record.totalCorrect == 0)
        #expect(record.practisedDayStarts.isEmpty)
        #expect(record.todayCount(on: morning, calendar: calendar) == 0)
    }

    @Test func aRecordSavedBeforeTheHabitFieldsStillDecodes() throws {
        let stored = Data(#"{"totalCorrect":40,"bestCombo":7,"practiceDayCount":3}"#.utf8)
        let record = try JSONDecoder().decode(PlayerRecord.self, from: stored)
        #expect(record.totalCorrect == 40)
        #expect(record.practisedDayStarts.isEmpty)
        #expect(record.practice == PracticeTally())
    }

    @Test func habitFieldsSurviveSavingAndLoading() {
        let store = PlayerRecordStore(defaults: emptyDefaults(), calendar: calendar)
        _ = store.recordCorrect(answer(reactionTime: 2), quests: [], now: morning)
        store.recordMiss(now: morning.addingTimeInterval(3))
        let loaded = store.load()
        #expect(loaded.practisedDayStarts == [calendar.startOfDay(for: morning)])
        #expect(loaded.practice == PracticeTally(correct: 1, wrong: 1, secondsPractised: 5, answerSeconds: 2, lastAnswerAt: morning.addingTimeInterval(3)))
        #expect(store.dayStreak(now: morning) == 1)
    }

    @Test func aRecordRebuiltFromHistoryKeepsItsPractisedDays() {
        let today = calendar.startOfDay(for: morning)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let history = [
            DailyRecord(dayStart: today, reps: 4, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0),
            DailyRecord(dayStart: yesterday, reps: 9, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0)
        ]
        let record = PlayerRecord.rebuilt(fromHistories: [history], bestCombo: 0, now: morning, calendar: calendar)
        #expect(record.practisedDayStarts == [yesterday, today])
        #expect(record.dayStreak(on: morning, calendar: calendar) == 2)
    }
}
