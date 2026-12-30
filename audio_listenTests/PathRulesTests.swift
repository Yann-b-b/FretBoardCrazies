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
        PathProgress(stages: stages, stats: learned(learnedStages), touchSprintBests: sprintBests)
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
        let lockedBoss = stages[6]
        let progress = progress(sprintBests: [lockedRegion.id: TouchSprint.passScore, lockedBoss.id: TouchSprint.passScore + 4])
        #expect(progress.status(of: lockedRegion) == .complete)
        #expect(progress.status(of: lockedBoss) == .complete)
        #expect(progress.hasReachedSprintTarget(lockedRegion))
        #expect(!progress.hasLearned(lockedRegion))
        #expect(progress.currentStage == stages[0])
        #expect(progress.status(of: stages[0]) == .current)
        #expect(lockedBoss.kind == .boss)
        #expect(progress.furthestStage == stages[7])
        #expect(progress.completedCount == 2)
    }

    @Test func aBossIsPassedLikeARegionOverItsLargerSetOfNotes() {
        let boss = stages[3]
        let regionsBefore = Array(stages[0...2])
        let regionBests = Dictionary(uniqueKeysWithValues: regionsBefore.map { ($0.id, TouchSprint.passScore) })
        #expect(boss.kind == .boss)
        #expect(boss.items.count == 8)
        #expect(PathProgress.learnedNeeded(in: boss) == 6)
        let regionsLearned = progress(learning: regionsBefore)
        #expect(regionsLearned.isComplete(boss))
        #expect(regionsLearned.currentStage == stages[4])

        let regionsSprinted = progress(sprintBests: regionBests)
        #expect(regionsSprinted.currentStage == boss)
        #expect(regionsSprinted.status(of: boss) == .current)
        #expect(progress(sprintBests: [boss.id: TouchSprint.passScore]).isComplete(boss))
    }

    @Test func unlockedItemsAreEveryNoteOfTheCompletedStagesOnce() {
        #expect(progress().unlockedItems.isEmpty)
        let mixed = progress(learning: Array(stages[0...2]), sprintBests: [stages[5].id: TouchSprint.passScore])
        var seen = Set<DrillItemKey>()
        let expected = (stages[0].items + stages[1].items + stages[2].items + stages[5].items).filter { seen.insert($0).inserted }
        #expect(mixed.unlockedItems == expected)
        #expect(Set(mixed.unlockedItems).count == mixed.unlockedItems.count)
        let finished = progress(learning: stages)
        #expect(Set(finished.unlockedItems) == Set(guitar.drillUniverse))
        #expect(finished.unlockedItems.count == guitar.drillUniverse.count)
    }

    @Test func aPlayerOfThePreviousBuildSeesLearnedStagesCompleteAndRiffAheadOfThem() {
        let learnedBefore = Array(stages[0...2]) + Array(stages[4...5])
        let progress = progress(learning: learnedBefore)
        #expect(stages[0...7].allSatisfy { progress.status(of: $0) == .complete })
        #expect(progress.currentStage == stages[8])
        #expect(progress.furthestStage == stages[8])
    }

    @Test func aBestOneShortOfTheFirstStarNeitherEarnsItNorFinishesTheStage() {
        let progress = progress(sprintBests: [stages[0].id: 14])
        #expect(progress.stars(of: stages[0]) == 0)
        #expect(progress.sprintBest(of: stages[0]) == 14)
        #expect(!progress.isComplete(stages[0]))
    }

    @Test func theProgressBuilderReadsEachStagesBestByItsIdentity() {
        let bests = SprintBestsInTests()
        let boss = stages[4]
        bests.record(score: TouchSprint.passScore, forStage: boss.id, instrument: guitar)
        bests.record(score: TouchSprint.passScore, forStage: boss.id, instrument: Instruments.bass)
        let progress = PathProgressBuilder(sprintBests: bests).progress(for: guitar, stats: [:])
        #expect(progress.isComplete(boss))
        #expect(progress.completedCount == 1)
    }

    @Test func aPathFinishedBySprintsCountsAsFinishedForTheInstrumentsStanding() {
        let bests = SprintBestsInTests()
        for stage in stages { bests.record(score: TouchSprint.passScore, forStage: stage.id, instrument: guitar) }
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
