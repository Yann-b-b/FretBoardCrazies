import Foundation
import Testing
@testable import audio_listen

struct PathRulesTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let guitar = Instruments.guitar
    private var stages: [PathStage] { GuidedPath.stages(for: guitar) }

    private func learned(_ stages: [PathStage]) -> [DrillItemKey: ItemStats] {
        let learnedNote = ItemStats(box: PathProgress.learnedBox, attempts: 4, correct: 3, lastReactionTime: 1.2, lastSeenAt: now)
        return Dictionary(stages.flatMap(\.items).map { ($0, learnedNote) }, uniquingKeysWith: { first, _ in first })
    }

    private func progress(learning learnedStages: [PathStage] = [], sprintBests: [Int: Int] = [:]) -> PathProgress {
        PathProgress(stages: stages, stats: learned(learnedStages), sprintBests: sprintBests)
    }

    @Test func learningThreeQuartersOfAStageCompletesItWithoutAnyStar() {
        let first = stages[0]
        let progress = progress(learning: [first])
        #expect(progress.isComplete(first))
        #expect(progress.currentStage == stages[1])
        #expect(progress.stars(of: first) == 0)
    }

    @Test func reachingTheSprintTargetCompletesAnyStageWhereverItStands() {
        let lockedRegion = stages[5]
        let lockedBoss = stages[8]
        let progress = progress(sprintBests: [lockedRegion.id: SprintRun.target, lockedBoss.id: SprintRun.target + 4])
        #expect(progress.status(of: lockedRegion) == .complete)
        #expect(progress.status(of: lockedBoss) == .complete)
        #expect(progress.hasReachedSprintTarget(lockedRegion))
        #expect(!progress.hasLearned(lockedRegion))
        #expect(progress.currentStage == stages[0])
        #expect(progress.status(of: stages[0]) == .current)
        #expect(lockedBoss.kind == .boss)
        #expect(progress.furthestStage == stages[9])
        #expect(progress.completedCount == 2)
    }

    @Test func aBossIsPassedLikeARegionOverItsLargerSetOfNotes() {
        let boss = stages[4]
        let regionsBefore = Array(stages[0...3])
        let regionBests = Dictionary(uniqueKeysWithValues: regionsBefore.map { ($0.id, SprintRun.target) })
        #expect(boss.kind == .boss)
        #expect(boss.items.count == 7)
        #expect(PathProgress.learnedNeeded(in: boss) == 6)
        let regionsLearned = progress(learning: regionsBefore)
        #expect(regionsLearned.isComplete(boss))
        #expect(regionsLearned.currentStage == stages[5])

        let regionsSprinted = progress(sprintBests: regionBests)
        #expect(regionsSprinted.currentStage == boss)
        #expect(regionsSprinted.status(of: boss) == .current)
        #expect(progress(sprintBests: [boss.id: SprintRun.target]).isComplete(boss))
    }

    @Test func unlockedItemsAreEveryNoteOfTheCompletedStagesOnce() {
        #expect(progress().unlockedItems.isEmpty)
        let mixed = progress(learning: Array(stages[0...2]), sprintBests: [stages[5].id: SprintRun.target])
        var seen = Set<DrillItemKey>()
        let expected = (stages[0].items + stages[1].items + stages[2].items + stages[5].items).filter { seen.insert($0).inserted }
        #expect(mixed.unlockedItems == expected)
        #expect(Set(mixed.unlockedItems).count == mixed.unlockedItems.count)
        let finished = progress(learning: stages)
        #expect(Set(finished.unlockedItems) == Set(guitar.drillUniverse))
        #expect(finished.unlockedItems.count == guitar.drillUniverse.count)
    }

    @Test func aPlayerOfThePreviousBuildSeesLearnedStagesCompleteAndRiffAheadOfThem() {
        let learnedBefore = Array(stages[0...3]) + Array(stages[5...7])
        let progress = progress(learning: learnedBefore)
        #expect(stages[0...8].allSatisfy { progress.status(of: $0) == .complete })
        #expect(progress.currentStage == stages[9])
        #expect(progress.furthestStage == stages[9])
    }

    @Test func starsComeFromTheBestSprintAtFiveTenAndFifteen() {
        #expect(PathStars.scores == [5, 10, 15])
        #expect(SprintRun.target == 15)
        #expect([0, 4, 5, 9, 10, 14, 15, 60].map(PathStars.stars(forBest:)) == [0, 0, 1, 1, 2, 2, 3, 3])
        #expect([0, 4, 5, 10, 14, 15].map(PathStars.scoreForNextStar(afterBest:)) == [5, 5, 10, 15, 15, nil])
        #expect(PathStars.total(forBests: [0, 7, 10, 15, 60]) == 9)
        let progress = progress(sprintBests: [stages[0].id: 14])
        #expect(progress.stars(of: stages[0]) == 2)
        #expect(progress.sprintBest(of: stages[0]) == 14)
        #expect(!progress.isComplete(stages[0]))
    }

    @Test func theProgressBuilderReadsEachStagesBestByItsIdentity() {
        let bests = SprintBestsInTests()
        let boss = stages[4]
        bests.record(score: SprintRun.target, forStage: boss.id, instrument: guitar)
        bests.record(score: SprintRun.target, forStage: boss.id, instrument: Instruments.bass)
        let progress = PathProgressBuilder(sprintBests: bests).progress(for: guitar, stats: [:])
        #expect(progress.isComplete(boss))
        #expect(progress.completedCount == 1)
    }

    @Test func aPathFinishedBySprintsCountsAsFinishedForTheInstrumentsStanding() {
        let bests = SprintBestsInTests()
        for stage in stages { bests.record(score: SprintRun.target, forStage: stage.id, instrument: guitar) }
        let path = PathProgressBuilder(sprintBests: bests)
        #expect(InstrumentStanding.from(stats: [:], instrument: guitar, path: path).hasFinishedPath)
        #expect(!InstrumentStanding.from(stats: [:], instrument: Instruments.bass, path: path).hasFinishedPath)
    }

    @Test func seenReasonsAreRememberedAcrossStores() throws {
        let suiteName = "PathRulesTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let first = PathStageReason.seenID(ofStage: stages[0].id, instrumentFamilyID: guitar.familyID)
        let boss = PathStageReason.seenID(ofStage: stages[4].id, instrumentFamilyID: guitar.familyID)
        #expect(first != PathStageReason.seenID(ofStage: stages[0].id, instrumentFamilyID: Instruments.bass.familyID))
        defaults.set(["reading-a-prompt", "boss"], forKey: GameSettingsKeys.seenPathLessons)
        #expect(!PathLessonStore(defaults: defaults).seenIDs().contains(first))
        PathLessonStore(defaults: defaults).markSeen(first)
        PathLessonStore(defaults: defaults).markSeen(boss)
        #expect(PathLessonStore(defaults: defaults).seenIDs().isSuperset(of: [first, boss]))
    }
}
