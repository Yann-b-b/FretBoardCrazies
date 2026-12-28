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

    private func progress(learning learnedStages: [PathStage] = [], sprintBests: [Int: Int] = [:], rule: PathPassRule) -> PathProgress {
        PathProgress(stages: stages, stats: learned(learnedStages), sprintBests: sprintBests, rule: rule)
    }

    @Test(arguments: [PathPassRule.learnThenStars, .either])
    func learningThreeQuartersOfAStageCompletesItUnlessOnlyTheSprintCounts(rule: PathPassRule) {
        let first = stages[0]
        let progress = progress(learning: [first], rule: rule)
        #expect(progress.isComplete(first))
        #expect(progress.currentStage == stages[1])
        #expect(progress.stars(of: first) == 0)
    }

    @Test func underSprintOnlyLearningANoteDoesNotCompleteItsStage() {
        let first = stages[0]
        let learnedOnly = progress(learning: [first], rule: .sprintOnly)
        #expect(!learnedOnly.isComplete(first))
        #expect(learnedOnly.currentStage == first)
        let sprinted = progress(sprintBests: [first.id: SprintRun.target], rule: .sprintOnly)
        #expect(sprinted.isComplete(first))
        #expect(sprinted.currentStage == stages[1])
        #expect(!progress(sprintBests: [first.id: SprintRun.target - 1], rule: .sprintOnly).isComplete(first))
    }

    @Test(arguments: [PathPassRule.learnThenStars, .sprintOnly, .either])
    func reachingTheSprintTargetCompletesAnyStageWhereverItStands(rule: PathPassRule) {
        let lockedRegion = stages[5]
        let lockedBoss = stages[8]
        let progress = progress(sprintBests: [lockedRegion.id: SprintRun.target, lockedBoss.id: SprintRun.target + 4], rule: rule)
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
        let regionsLearned = progress(learning: regionsBefore, rule: .either)
        #expect(regionsLearned.isComplete(boss))
        #expect(regionsLearned.currentStage == stages[5])

        let regionsSprinted = progress(sprintBests: regionBests, rule: .either)
        #expect(regionsSprinted.currentStage == boss)
        #expect(regionsSprinted.status(of: boss) == .current)

        let sprintOnly = progress(learning: regionsBefore, sprintBests: regionBests, rule: .sprintOnly)
        #expect(sprintOnly.currentStage == boss)
        #expect(progress(sprintBests: [boss.id: 60], rule: .sprintOnly).isComplete(boss))
    }

    @Test func unlockedItemsAreEveryNoteOfTheCompletedStagesOnce() {
        #expect(progress(rule: .either).unlockedItems.isEmpty)
        let mixed = progress(learning: Array(stages[0...2]), sprintBests: [stages[5].id: SprintRun.target], rule: .either)
        var seen = Set<DrillItemKey>()
        let expected = (stages[0].items + stages[1].items + stages[2].items + stages[5].items).filter { seen.insert($0).inserted }
        #expect(mixed.unlockedItems == expected)
        #expect(Set(mixed.unlockedItems).count == mixed.unlockedItems.count)
        let finished = progress(learning: stages, rule: .either)
        #expect(Set(finished.unlockedItems) == Set(guitar.drillUniverse))
        #expect(finished.unlockedItems.count == guitar.drillUniverse.count)
    }

    @Test func aPlayerOfThePreviousBuildSeesLearnedStagesCompleteAndRiffAheadOfThem() {
        let learnedBefore = Array(stages[0...3]) + Array(stages[5...7])
        let progress = progress(learning: learnedBefore, rule: .either)
        #expect(stages[0...8].allSatisfy { progress.status(of: $0) == .complete })
        #expect(progress.currentStage == stages[9])
        #expect(progress.furthestStage == stages[9])
    }

    @Test func starsComeFromTheBestSprintAtTwentyFortyAndSixty() {
        #expect(PathStars.scores == [20, 40, 60])
        #expect([0, 19, 20, 39, 40, 59, 60, 75].map(PathStars.stars(forBest:)) == [0, 0, 1, 1, 2, 2, 3, 3])
        let progress = progress(sprintBests: [stages[0].id: 41], rule: .learnThenStars)
        #expect(progress.stars(of: stages[0]) == 2)
        #expect(progress.sprintBest(of: stages[0]) == 41)
        #expect(!progress.isComplete(stages[0]))
    }

    @Test func theProgressBuilderReadsEachStagesBestByItsIdentity() {
        let bests = SprintBestsInTests()
        let boss = stages[4]
        bests.record(score: 60, forStage: boss.id, instrument: guitar)
        bests.record(score: 60, forStage: boss.id, instrument: Instruments.bass)
        let progress = PathProgressBuilder(sprintBests: bests, rule: .sprintOnly).progress(for: guitar, stats: [:])
        #expect(progress.isComplete(boss))
        #expect(progress.completedCount == 1)
        #expect(progress.rule == .sprintOnly)
    }

    @Test func aPathFinishedBySprintsCountsAsFinishedForTheInstrumentsStanding() {
        let bests = SprintBestsInTests()
        for stage in stages { bests.record(score: SprintRun.target, forStage: stage.id, instrument: guitar) }
        let sprintOnly = PathProgressBuilder(sprintBests: bests, rule: .sprintOnly)
        #expect(InstrumentStanding.from(stats: [:], instrument: guitar, path: sprintOnly).hasFinishedPath)
        #expect(!InstrumentStanding.from(stats: [:], instrument: Instruments.bass, path: sprintOnly).hasFinishedPath)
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
