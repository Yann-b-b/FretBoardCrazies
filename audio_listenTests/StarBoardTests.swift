import Foundation
import Testing
@testable import audio_listen

struct StarBoardTests {
    private func access(stars: Int, kept: Set<String> = [], trophies: Set<String> = []) -> CollectionAccess {
        CollectionAccess(earnedTrophyIDs: trophies, bestBelt: .white, giftsOpened: 0, pathStars: stars, keptCosmeticIDs: kept, isPro: false)
    }

    @Test func theSixBoardsOpenAtTheirStarTotals() {
        let needed = [Cosmetics.maple, Cosmetics.walnut, Cosmetics.cherry, Cosmetics.ebony, Cosmetics.ocean, Cosmetics.forest].map(\.unlock)
        #expect(needed == [.stars(5), .stars(12), .stars(20), .stars(32), .stars(45), .stars(60)])
        #expect(Cosmetics.rosewood.unlock == .always)
        #expect(Cosmetics.midnight.unlock == .pro)
        #expect(!access(stars: 4).isUnlocked(Cosmetics.maple))
        #expect(access(stars: 5).isUnlocked(Cosmetics.maple))
        #expect(!access(stars: 5).isUnlocked(Cosmetics.walnut))
        #expect(access(stars: 60).earnedIDs().count == 6)
        #expect(!access(stars: 60).isUnlocked(Cosmetics.midnight))
    }

    @Test func aTrophyAloneNoLongerOpensABoard() {
        let everyTrophy = Set(Achievements.all.map(\.id))
        let boards = Cosmetics.options(for: .fretboard).filter(access(stars: 0, trophies: everyTrophy).isUnlocked)
        #expect(boards == [Cosmetics.rosewood])
    }

    @Test func aBoardOwnedThroughItsTrophyBeforeTheChangeStaysOwnedWithNoStars() throws {
        var earlier = PlayerRecord.none
        earlier.bestDayCount = 120
        earlier.totalCorrect = 640
        let savedByTheCurrentApp = try JSONEncoder().encode(earlier)
        let stripped = try #require(JSONSerialization.jsonObject(with: savedByTheCurrentApp) as? [String: Any])
        #expect(stripped["boardIDsKeptFromTrophies"] == nil)

        let decoded = try JSONDecoder().decode(PlayerRecord.self, from: savedByTheCurrentApp)
        #expect(decoded.boardIDsKeptFromTrophies == nil)
        let upgraded = decoded.keepingBoardsOwnedThroughTrophies()
        #expect(upgraded.boardIDsKeptFromTrophies == [Cosmetics.maple.id, Cosmetics.walnut.id])

        let owned = CollectionAccess(record: upgraded, pathStars: 0, isPro: false)
        #expect(owned.isUnlocked(Cosmetics.maple))
        #expect(owned.isUnlocked(Cosmetics.walnut))
        #expect(!owned.isUnlocked(Cosmetics.ebony))
    }

    @Test func boardsAreKeptOnceSoATrophyEarnedAfterTheChangeAddsNone() {
        let newPlayer = PlayerRecord.none.keepingBoardsOwnedThroughTrophies()
        #expect(newPlayer.boardIDsKeptFromTrophies == [])
        var later = newPlayer
        later.totalCorrect = 1200
        later.bestDayCount = 150
        #expect(later.keepingBoardsOwnedThroughTrophies().boardIDsKeptFromTrophies == [])
        #expect(!CollectionAccess(record: later, pathStars: 4, isPro: false).isUnlocked(Cosmetics.maple))
        #expect(CollectionAccess(record: later, pathStars: 5, isPro: false).isUnlocked(Cosmetics.maple))
    }

    @Test func theStoreKeepsTrophyBoardsWhenItBringsARecordUpToDate() throws {
        let suiteName = "StarBoardTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = PlayerRecordStore(defaults: defaults)
        var earlier = PlayerRecord.none
        earlier.totalCorrect = 1100
        store.save(earlier)
        store.bringUpToDate(
            instruments: [Instruments.guitar],
            dailyHistoryStore: DailyHistoryStore(defaults: defaults),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
            path: PathProgressBuilder(sprintBests: SprintBestStore(defaults: defaults)),
            now: Date(timeIntervalSince1970: 1_700_000_000)
        )
        #expect(store.load().boardIDsKeptFromTrophies == [Cosmetics.walnut.id, Cosmetics.ebony.id])
    }

    @Test func aRisingStarTotalNamesTheBoardsItCrosses() {
        #expect(Cosmetics.unlocked(byStarsRisingFrom: 4, to: 5) == [Cosmetics.maple])
        #expect(Cosmetics.unlocked(byStarsRisingFrom: 5, to: 6).isEmpty)
        #expect(Cosmetics.unlocked(byStarsRisingFrom: 10, to: 21) == [Cosmetics.walnut, Cosmetics.cherry])
        let result = SprintResult(score: 30, best: 30, isNewBest: true, reachedTarget: false, endedEarly: false, totalStarsBefore: 4, totalStars: 6)
        #expect(result.boardsUnlocked == [Cosmetics.maple])
    }

    @Test func theStarTotalCountsEveryStoredBestOnEveryInstrument() throws {
        let suiteName = "StarBoardTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = SprintBestStore(defaults: defaults)
        #expect(store.totalStars() == 0)
        _ = store.record(score: 60, forStage: 1, instrument: Instruments.guitar)
        _ = store.record(score: 31, forStage: 2, instrument: Instruments.guitar)
        _ = store.record(score: 12, forStage: 1, instrument: Instruments.bass)
        _ = store.record(score: 9, forStage: 2, instrument: Instruments.bass)
        defaults.set(44, forKey: "unrelated.sprintBest")
        #expect(store.everyBest().sorted() == [9, 12, 31, 60])
        #expect(store.totalStars() == 6)
    }

    @Test func finishingASprintReportsTheStarTotalBeforeAndAfter() {
        let bests = SprintBestsInTests()
        bests.record(score: 60, forStage: 1, instrument: Instruments.guitar)
        bests.record(score: 12, forStage: 2, instrument: Instruments.guitar)
        let start = Date(timeIntervalSince1970: 1_780_000_000)
        let progress = SprintProgress(stageID: 2, instrument: Instruments.guitar, bests: bests, run: SprintRun(startedAt: start, correctCount: 33))
        progress.finish(now: start.addingTimeInterval(60))
        #expect(progress.result?.totalStarsBefore == 4)
        #expect(progress.result?.totalStars == 5)
        #expect(progress.result?.boardsUnlocked == [Cosmetics.maple])
    }
}
