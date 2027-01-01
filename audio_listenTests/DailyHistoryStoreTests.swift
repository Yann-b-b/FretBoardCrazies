import Foundation
import Testing
@testable import audio_listen

struct DailyHistoryStoreTests {
    private func makeStore() -> (DailyHistoryStore, UserDefaults, String) {
        let suite = "test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        return (DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)), defaults, suite)
    }
    let day1 = Date(timeIntervalSince1970: 1_700_000_000)

    @Test func missingIsEmpty() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.history(for: Instruments.guitar).isEmpty)
        #expect(store.todayReps(for: Instruments.guitar, now: day1) == 0)
    }

    @Test func firstRecordThenIncrementSameDay() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        store.recordCorrect(for: Instruments.guitar, now: day1, reactionTime: 2.0, masteredCount: 1)
        #expect(store.todayReps(for: Instruments.guitar, now: day1) == 1)
        store.recordCorrect(for: Instruments.guitar, now: day1.addingTimeInterval(60), reactionTime: 4.0, masteredCount: 2)
        #expect(store.todayReps(for: Instruments.guitar, now: day1) == 2)
        let today = store.history(for: Instruments.guitar).first { Calendar(identifier: .gregorian).isDate($0.dayStart, inSameDayAs: day1) }!
        #expect(today.reps == 2)
        #expect(today.averageReaction == 3.0)
        #expect(today.masteredSnapshot == 2)
    }

    @Test func newDayStartsFreshRecord() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        store.recordCorrect(for: Instruments.guitar, now: day1, reactionTime: 2.0, masteredCount: 1)
        let day2 = day1.addingTimeInterval(60 * 60 * 24 + 60)
        #expect(store.todayReps(for: Instruments.guitar, now: day2) == 0)
        store.recordCorrect(for: Instruments.guitar, now: day2, reactionTime: 1.0, masteredCount: 3)
        #expect(store.todayReps(for: Instruments.guitar, now: day2) == 1)
        #expect(store.history(for: Instruments.guitar).count == 2)
    }

    @Test func historySortedAscending() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let day2 = day1.addingTimeInterval(60 * 60 * 24 + 60)
        store.recordCorrect(for: Instruments.guitar, now: day2, reactionTime: 1.0, masteredCount: 1)
        store.recordCorrect(for: Instruments.guitar, now: day1, reactionTime: 1.0, masteredCount: 1)
        let h = store.history(for: Instruments.guitar)
        #expect(h.count == 2)
        #expect(h[0].dayStart < h[1].dayStart)
    }

    @Test func corruptDataIsEmpty() {
        let (_, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data("nope".utf8), forKey: DailyHistoryStore.userDefaultsKey(for: Instruments.guitar))
        let store = DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian))
        #expect(store.history(for: Instruments.guitar).isEmpty)
        #expect(defaults.data(forKey: DailyHistoryStore.userDefaultsKey(for: Instruments.guitar) + StoredJSON.unreadableSuffix) == Data("nope".utf8))
    }

    @Test func historySavedByAnEarlierBuildStillLoads() {
        let (_, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let saved = #"[{"dayStart":721692800,"reps":12,"reactionSum":18.5,"reactionCount":12,"masteredSnapshot":3}]"#
        defaults.set(Data(saved.utf8), forKey: DailyHistoryStore.userDefaultsKey(for: Instruments.guitar))
        let store = DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian))
        #expect(store.history(for: Instruments.guitar) == [
            DailyRecord(dayStart: Date(timeIntervalSinceReferenceDate: 721_692_800), reps: 12, reactionSum: 18.5, reactionCount: 12, masteredSnapshot: 3)
        ])
    }

    @Test func perInstrumentHistoryIsIndependent() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        store.recordCorrect(for: Instruments.guitar, now: day1, reactionTime: 2.0, masteredCount: 1)
        store.recordCorrect(for: Instruments.bass, now: day1, reactionTime: 1.0, masteredCount: 0)
        store.recordCorrect(for: Instruments.bass, now: day1, reactionTime: 1.0, masteredCount: 0)
        #expect(store.todayReps(for: Instruments.guitar, now: day1) == 1)
        #expect(store.todayReps(for: Instruments.bass, now: day1) == 2)
    }

    @Test func perInstrumentMissingHistoryIsEmpty() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.history(for: Instruments.bass).isEmpty)
        #expect(store.todayReps(for: Instruments.bass, now: day1) == 0)
    }
}
