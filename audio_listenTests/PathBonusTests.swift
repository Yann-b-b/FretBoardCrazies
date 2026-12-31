import Foundation
import Testing
@testable import audio_listen

struct PathBonusStopTests {
    private let guitar = Instruments.guitar
    private var stages: [PathStage] { GuidedPath.stages(for: guitar) }
    private var stops: [PathBonusStop] { GuidedPath.bonusStops(after: stages, on: guitar) }

    @Test func everyBossIsFollowedByAByEarStopOnItsOwnNotes() {
        let bosses = stages.filter { $0.kind == .boss }
        let earStops = stops.filter { $0.modes == [.earByTapping, .earBySaying] }
        #expect(earStops.map(\.boss) == bosses)
        for stop in earStops {
            #expect(stop.kind == .byEar(items: stop.boss.items))
        }
    }

    @Test func theNaturalsAreHuntedAfterTheBossThatMixesThemAndTheRestAfterTheLastBoss() {
        let findStops = stops.filter { $0.modes == [.findThemAll] }
        #expect(findStops.map(\.boss.number) == [21, 24])
        #expect(findStops[0].kind == .findThemAll(noteNames: [.c, .f, .b, .e, .a, .d, .g]))
        #expect(findStops[1].kind == .findThemAll(noteNames: [.aSharp, .dSharp, .gSharp, .cSharp, .fSharp]))
    }

    @Test func stopsFollowThePathAndHaveDistinctNames() {
        #expect(stops.map(\.boss.index) == stops.map(\.boss.index).sorted())
        #expect(Set(stops.map(\.id)).count == stops.count)
    }

    @Test func everyTuningOfEveryInstrumentHasDistinctStopsAndBuildsItsProgress() {
        let store = BonusStarStore(defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!)
        for instrument in Instruments.all {
            for tuning in Tunings.common(for: instrument) {
                let retuned = instrument.retuned(to: tuning)
                let stages = GuidedPath.stages(for: retuned)
                let stops = GuidedPath.bonusStops(after: stages, on: retuned)
                #expect(Set(stops.map(\.id)).count == stops.count, "\(retuned.id)")
                #expect(PathBonusProgressBuilder(stars: store).progress(for: retuned, stages: stages).stops == stops)
            }
        }
    }

    @Test func aTuningCanPutBothHuntsAfterTheSameBoss() throws {
        let dadgad = try #require(Tunings.common(for: guitar).first { $0.id == "dadgad" })
        let retuned = guitar.retuned(to: dadgad)
        let findStops = GuidedPath.bonusStops(after: GuidedPath.stages(for: retuned), on: retuned).filter { $0.modes == [.findThemAll] }
        #expect(findStops.map(\.boss.number) == [24, 24])
    }

    @Test func everyInstrumentHuntsEveryNoteOnceItsPlacesAreTaught() {
        for instrument in Instruments.all {
            let stages = GuidedPath.stages(for: instrument)
            let findStops = GuidedPath.bonusStops(after: stages, on: instrument).filter { $0.modes == [.findThemAll] }
            #expect(findStops.count == 2, "\(instrument.id)")
            for stop in findStops {
                guard case .findThemAll(let noteNames) = stop.kind else { continue }
                let taught = Set(stages.prefix(stop.boss.index + 1).flatMap(\.items))
                let needed = instrument.drillUniverse.filter { noteNames.contains($0.noteName) }
                #expect(taught.isSuperset(of: needed), "\(instrument.id)")
            }
        }
    }
}

struct BonusStarRuleTests {
    @Test func earStarsComeAtSixEightAndTenRightFirstTime() {
        #expect([5, 6, 7, 8, 9, 10].map(BonusStars.stars(forEarRoundWithRightFirstTime:)) == [0, 1, 1, 2, 2, 3])
    }

    @Test func findingAllAlwaysEarnsAStarAndCleanQuickRunsEarnThree() {
        #expect(BonusStars.stars(forFindingAllWith: 9, seconds: 500, noteCount: 7) == 1)
        #expect(BonusStars.stars(forFindingAllWith: 2, seconds: 500, noteCount: 7) == 2)
        #expect(BonusStars.stars(forFindingAllWith: 0, seconds: 64, noteCount: 7) == 2)
        #expect(BonusStars.stars(forFindingAllWith: 0, seconds: 63, noteCount: 7) == 3)
    }
}

struct BonusStarStoreTests {
    private let store = BonusStarStore(defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!)
    private let guitar = Instruments.guitar

    @Test func onlyMoreStarsReplaceTheBestAndModesAreKeptApart() {
        #expect(store.record(stars: 2, forStop: "a", mode: .earByTapping, instrument: guitar))
        #expect(!store.record(stars: 1, forStop: "a", mode: .earByTapping, instrument: guitar))
        #expect(store.record(stars: 1, forStop: "a", mode: .earBySaying, instrument: guitar))
        #expect(store.stars(forStop: "a", instrument: guitar) == [.earByTapping: 2, .earBySaying: 1])
        #expect(store.stars(forStop: "b", instrument: guitar).isEmpty)
        #expect(store.stars(forStop: "a", instrument: Instruments.bass).isEmpty)
    }

    @Test func theTotalCountsEveryStopModeAndInstrument() {
        _ = store.record(stars: 2, forStop: "a", mode: .earByTapping, instrument: guitar)
        _ = store.record(stars: 3, forStop: "b", mode: .findThemAll, instrument: Instruments.bass)
        #expect(store.totalStars() == 5)
    }

    @Test func aStopWithNoStarsRecordsNothing() {
        #expect(!store.record(stars: 0, forStop: "a", mode: .earByTapping, instrument: guitar))
        #expect(store.totalStars() == 0)
    }
}
