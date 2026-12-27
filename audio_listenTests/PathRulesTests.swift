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
        let lockedBoss = stages[11]
        let progress = progress(sprintBests: [lockedRegion.id: SprintRun.target, lockedBoss.id: SprintRun.target + 4], rule: rule)
        #expect(progress.status(of: lockedRegion) == .complete)
        #expect(progress.status(of: lockedBoss) == .complete)
        #expect(progress.hasReachedSprintTarget(lockedRegion))
        #expect(!progress.hasLearned(lockedRegion))
        #expect(progress.currentStage == stages[0])
        #expect(progress.status(of: stages[0]) == .current)
        #expect(progress.furthestStage == stages[12])
        #expect(progress.completedCount == 2)
    }

    @Test func aBossIsPassedLikeARegionOverItsLargerSetOfNotes() {
        let boss = stages[3]
        #expect(boss.kind == .boss)
        #expect(PathProgress.learnedNeeded(in: boss) == 9)
        let regionsLearned = progress(learning: Array(stages[0...2]), rule: .either)
        #expect(regionsLearned.isComplete(boss))
        #expect(regionsLearned.currentStage == stages[4])

        let regionsSprinted = progress(sprintBests: [stages[0].id: 60, stages[1].id: 60, stages[2].id: 60], rule: .either)
        #expect(regionsSprinted.currentStage == boss)
        #expect(regionsSprinted.status(of: boss) == .current)

        let sprintOnly = progress(learning: Array(stages[0...2]), sprintBests: [stages[0].id: 60, stages[1].id: 60, stages[2].id: 60], rule: .sprintOnly)
        #expect(sprintOnly.currentStage == boss)
        #expect(progress(sprintBests: [boss.id: 60], rule: .sprintOnly).isComplete(boss))
    }

    @Test func unlockedItemsAreEveryNoteOfTheCompletedStagesOnce() {
        #expect(progress(rule: .either).unlockedItems.isEmpty)
        let mixed = progress(learning: Array(stages[0...2]), sprintBests: [stages[5].id: SprintRun.target], rule: .either)
        let expected = stages[0].items + stages[1].items + stages[2].items + stages[5].items
        #expect(mixed.unlockedItems == expected)
        #expect(Set(mixed.unlockedItems).count == mixed.unlockedItems.count)
        let finished = progress(learning: stages, rule: .either)
        #expect(Set(finished.unlockedItems) == Set(guitar.drillUniverse))
        #expect(finished.unlockedItems.count == guitar.drillUniverse.count)
    }

    @Test func aPlayerOfThePreviousBuildSeesLearnedStagesCompleteAndRiffAheadOfThem() {
        let learnedBefore = Array(stages[0...2]) + Array(stages[4...6])
        let progress = progress(learning: learnedBefore, rule: .either)
        #expect(stages[0...7].allSatisfy { progress.status(of: $0) == .complete })
        #expect(progress.currentStage == stages[8])
        #expect(progress.furthestStage == stages[8])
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
        let boss = stages[3]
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

    @Test(arguments: Instruments.all.map(\.id))
    func everyLessonIsAttachedToExactlyOneStage(instrumentID: String) throws {
        let instrument = try #require(Instruments.all.first { $0.id == instrumentID })
        let stages = GuidedPath.stages(for: instrument)
        let attached = stages.compactMap(\.lessonID)
        #expect(attached.sorted() == PathLessons.all.map(\.id).sorted())
        let regions = stages.filter { $0.kind == .region }
        #expect(regions.prefix(4).map(\.lessonID) == PathLessons.forTheOpeningRegions.map(\.id))
        #expect(stages.first { $0.kind == .boss }?.lessonID == PathLessons.boss.id)
        #expect(stages.first { $0.chapter == .sharps }?.lessonID == PathLessons.sharps.id)
    }

    @Test func aLessonIsATitleAndAtMostTwoShortSentences() {
        #expect(Set(PathLessons.all.map(\.id)).count == PathLessons.all.count)
        #expect(PathLessons.all.count == 6)
        for lesson in PathLessons.all {
            #expect(!lesson.title.isEmpty)
            let sentences = lesson.body.split(separator: ". ")
            #expect((1...2).contains(sentences.count), "\(lesson.id)")
            #expect(lesson.body.count <= 150, "\(lesson.id) is \(lesson.body.count) characters")
            #expect(PathLessons.lesson(withID: lesson.id) == lesson)
        }
        #expect(PathLessons.lesson(withID: "no-such-lesson") == nil)
    }

    @Test func seenLessonsAreRememberedAcrossStores() throws {
        let suiteName = "PathRulesTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        #expect(PathLessonStore(defaults: defaults).seenIDs().isEmpty)
        PathLessonStore(defaults: defaults).markSeen(PathLessons.sprint.id)
        PathLessonStore(defaults: defaults).markSeen(PathLessons.boss.id)
        #expect(PathLessonStore(defaults: defaults).seenIDs() == [PathLessons.sprint.id, PathLessons.boss.id])
    }
}
