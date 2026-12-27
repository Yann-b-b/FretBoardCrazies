import Foundation
import Testing
@testable import audio_listen

struct SavedProgressionStoreTests {
    private func makeStore() -> (SavedProgressionStore, UserDefaults, String) {
        let suite = "test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        return (SavedProgressionStore(defaults: defaults), defaults, suite)
    }

    private func progression(in tonic: NoteName = .g) -> SavedProgression {
        SavedProgression(id: UUID(), key: Key(tonic: tonic, mode: .major), steps: CommonProgressions.major[0].steps)
    }

    @Test func nothingIsSavedAtFirst() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(try store.load().isEmpty)
    }

    @Test func theFirstProgressionIsSavedFreeAndNamedAfterItsChords() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = progression()
        try store.save(first, isPro: false)
        #expect(try store.load() == [first])
        #expect(first.name == "G – D – Em – C")
    }

    @Test func aSecondProgressionNeedsPro() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = progression()
        try store.save(first, isPro: false)
        #expect(throws: SavedProgressionError.proRequired) { try store.save(progression(in: .a), isPro: false) }
        #expect(try store.load() == [first])
    }

    @Test func proSavesAsManyAsWanted() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let all = [progression(), progression(in: .a), progression(in: .d)]
        for each in all { try store.save(each, isPro: true) }
        #expect(try store.load() == all)
    }

    @Test func savingAgainReplacesTheSameProgressionWithoutPro() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        var first = progression()
        try store.save(first, isPro: false)
        first.key = Key(tonic: .e, mode: .minor)
        first.steps = CommonProgressions.minor[0].steps
        try store.save(first, isPro: false)
        #expect(try store.load() == [first])
    }

    @Test func aLapsedSubscriberKeepsAndEditsWhatWasSavedButAddsNoMore() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        var first = progression()
        let second = progression(in: .a)
        try store.save(first, isPro: true)
        try store.save(second, isPro: true)
        first.key = Key(tonic: .d, mode: .major)
        try store.save(first, isPro: false)
        #expect(try store.load() == [first, second])
        #expect(throws: SavedProgressionError.proRequired) { try store.save(progression(in: .b), isPro: false) }
    }

    @Test func deletingFreesTheSlot() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = progression()
        try store.save(first, isPro: false)
        try store.delete(id: first.id)
        let replacement = progression(in: .a)
        try store.save(replacement, isPro: false)
        #expect(try store.load() == [replacement])
    }

    @Test func anEmptyProgressionIsRefused() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let empty = SavedProgression(id: UUID(), key: Key(tonic: .c, mode: .major), steps: [])
        #expect(throws: SavedProgressionError.nothingToSave) { try store.save(empty, isPro: true) }
    }

    @Test func unreadableDataIsReportedNotHidden() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data("not json".utf8), forKey: SavedProgressionStore.userDefaultsKey)
        #expect(throws: SavedProgressionError.self) { try store.load() }
    }
}
