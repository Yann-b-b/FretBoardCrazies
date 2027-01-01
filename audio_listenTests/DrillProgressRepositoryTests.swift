import Foundation
import Testing
@testable import audio_listen

struct DrillProgressRepositoryTests {
    private func makeDefaults() -> (UserDefaults, String) {
        let suite = "test.\(UUID().uuidString)"
        return (UserDefaults(suiteName: suite)!, suite)
    }

    @Test func perInstrumentKeysAreIndependent() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let repo = UserDefaultsDrillProgressRepository(defaults: defaults)
        let key = DrillItemKey(noteName: .g, string: 3)
        let stats = ItemStats(box: 2, attempts: 3, correct: 2, lastReactionTime: 1.0, lastSeenAt: Date(timeIntervalSince1970: 1_700_000_000))
        repo.save([key: stats], for: Instruments.guitar)
        #expect(repo.loadAll(for: Instruments.guitar) == [key: stats])
        #expect(repo.loadAll(for: Instruments.bass).isEmpty)
    }

    @Test func missingPerInstrumentKeyLoadsEmpty() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let repo = UserDefaultsDrillProgressRepository(defaults: defaults)
        #expect(repo.loadAll(for: Instruments.guitar).isEmpty)
    }

    @Test func unreadableProgressLoadsEmptyAndIsSetAsideBeforeTheNextSaveReplacesIt() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let key = UserDefaultsDrillProgressRepository.userDefaultsKey(for: Instruments.guitar)
        let unreadable = Data("not json".utf8)
        defaults.set(unreadable, forKey: key)
        let repo = UserDefaultsDrillProgressRepository(defaults: defaults)
        #expect(repo.loadAll(for: Instruments.guitar).isEmpty)
        repo.save([DrillItemKey(noteName: .g, string: 3): ItemStats.unseen(at: Date(timeIntervalSince1970: 1_700_000_000))], for: Instruments.guitar)
        #expect(defaults.data(forKey: key + StoredJSON.unreadableSuffix) == unreadable)
        #expect(repo.loadAll(for: Instruments.guitar).count == 1)
    }

    @Test func theFirstUnreadableSaveSetAsideIsNotReplacedByALaterOne() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let key = UserDefaultsDrillProgressRepository.userDefaultsKey(for: Instruments.guitar)
        let repo = UserDefaultsDrillProgressRepository(defaults: defaults)
        defaults.set(Data("first".utf8), forKey: key)
        #expect(repo.loadAll(for: Instruments.guitar).isEmpty)
        defaults.set(Data("second".utf8), forKey: key)
        #expect(repo.loadAll(for: Instruments.guitar).isEmpty)
        #expect(defaults.data(forKey: key + StoredJSON.unreadableSuffix) == Data("first".utf8))
    }

    @Test func progressSavedByAnEarlierBuildStillLoads() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let saved = #"[{"key":{"noteName":7,"string":3},"stats":{"box":3,"attempts":7,"correct":6,"lastReactionTime":1.25,"lastSeenAt":721692800}}]"#
        defaults.set(Data(saved.utf8), forKey: UserDefaultsDrillProgressRepository.userDefaultsKey(for: Instruments.guitar))
        let loaded = UserDefaultsDrillProgressRepository(defaults: defaults).loadAll(for: Instruments.guitar)
        #expect(loaded == [DrillItemKey(noteName: .g, string: 3): ItemStats(box: 3, attempts: 7, correct: 6, lastReactionTime: 1.25, lastSeenAt: Date(timeIntervalSinceReferenceDate: 721_692_800))])
    }
}
