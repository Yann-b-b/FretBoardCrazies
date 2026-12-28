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
        let lockedBoss = stages[11]
        let progress = progress(sprintBests: [lockedRegion.id: SprintRun.target, lockedBoss.id: SprintRun.target + 4])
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
        let regionsLearned = progress(learning: Array(stages[0...2]))
        #expect(regionsLearned.isComplete(boss))
        #expect(regionsLearned.currentStage == stages[4])

        let regionsSprinted = progress(sprintBests: [stages[0].id: 60, stages[1].id: 60, stages[2].id: 60])
        #expect(regionsSprinted.currentStage == boss)
        #expect(regionsSprinted.status(of: boss) == .current)
        #expect(progress(sprintBests: [boss.id: 60]).isComplete(boss))
    }

    @Test func unlockedItemsAreEveryNoteOfTheCompletedStagesOnce() {
        #expect(progress().unlockedItems.isEmpty)
        let mixed = progress(learning: Array(stages[0...2]), sprintBests: [stages[5].id: SprintRun.target])
        let expected = stages[0].items + stages[1].items + stages[2].items + stages[5].items
        #expect(mixed.unlockedItems == expected)
        #expect(Set(mixed.unlockedItems).count == mixed.unlockedItems.count)
        let finished = progress(learning: stages)
        #expect(Set(finished.unlockedItems) == Set(guitar.drillUniverse))
        #expect(finished.unlockedItems.count == guitar.drillUniverse.count)
    }

    @Test func aPlayerOfThePreviousBuildSeesLearnedStagesCompleteAndRiffAheadOfThem() {
        let learnedBefore = Array(stages[0...2]) + Array(stages[4...6])
        let progress = progress(learning: learnedBefore)
        #expect(stages[0...7].allSatisfy { progress.status(of: $0) == .complete })
        #expect(progress.currentStage == stages[8])
        #expect(progress.furthestStage == stages[8])
    }

    @Test func starsComeFromTheBestSprintAtTenThirtyAndSixty() {
        #expect(PathStars.scores == [10, 30, 60])
        #expect([0, 9, 10, 29, 30, 59, 60, 75].map(PathStars.stars(forBest:)) == [0, 0, 1, 1, 2, 2, 3, 3])
        #expect([0, 9, 10, 30, 59, 60].map(PathStars.scoreForNextStar(afterBest:)) == [10, 10, 30, 60, 60, nil])
        #expect(PathStars.total(forBests: [0, 12, 30, 60, 75]) == 9)
        let progress = progress(sprintBests: [stages[0].id: 41])
        #expect(progress.stars(of: stages[0]) == 2)
        #expect(progress.sprintBest(of: stages[0]) == 41)
        #expect(!progress.isComplete(stages[0]))
    }

    @Test func theProgressBuilderReadsEachStagesBestByItsIdentity() {
        let bests = SprintBestsInTests()
        let boss = stages[3]
        bests.record(score: 60, forStage: boss.id, instrument: guitar)
        bests.record(score: 60, forStage: boss.id, instrument: Instruments.bass)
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
