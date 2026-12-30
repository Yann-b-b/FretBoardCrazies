import Foundation
import Testing
@testable import audio_listen

struct GuidedPathTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let secondsPerDay: TimeInterval = 24 * 60 * 60

    private func learned(daysAgo: Double = 0, box: Int = PathProgress.learnedBox) -> ItemStats {
        ItemStats(box: box, attempts: 4, correct: 3, lastReactionTime: 1.2, lastSeenAt: now.addingTimeInterval(-daysAgo * secondsPerDay))
    }

    private func struggling(box: Int = 1) -> ItemStats {
        ItemStats(box: box, attempts: 3, correct: 1, lastReactionTime: 2.8, lastSeenAt: now)
    }

    private func stats(learning stages: ArraySlice<PathStage>, daysAgo: Double = 0) -> [DrillItemKey: ItemStats] {
        Dictionary(stages.flatMap(\.items).map { ($0, learned(daysAgo: daysAgo)) }, uniquingKeysWith: { first, _ in first })
    }

    private func pathProgress(
        _ stages: [PathStage],
        _ stats: [DrillItemKey: ItemStats],
        sprintBests: [Int: Int] = [:]
    ) -> PathProgress {
        PathProgress(stages: stages, stats: stats, touchSprintBests: sprintBests)
    }

    private func regions(of instrument: Instrument) -> [PathStage] {
        GuidedPath.stages(for: instrument).filter { $0.kind == .region }
    }

    @Test func newPlayerStandsAtTheFirstStageWithEverythingElseLocked() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let progress = pathProgress(stages, [:])
        #expect(progress.currentStage == stages[0])
        #expect(progress.completedCount == 0)
        #expect(progress.status(of: stages[0]) == .current)
        #expect(stages.dropFirst().allSatisfy { progress.status(of: $0) == .locked })
    }

    @Test func stageOpensTheNextOnceThreeQuartersOfItsNotesAreLearned() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let first = stages[0]
        #expect(first.items.count == 6)
        #expect(PathProgress.learnedNeeded(in: first) == 5)
        var stats: [DrillItemKey: ItemStats] = [:]
        for item in first.items.prefix(4) { stats[item] = learned() }
        stats[first.items[4]] = struggling(box: PathProgress.learnedBox - 1)
        #expect(pathProgress(stages, stats).currentStage == first)
        stats[first.items[4]] = learned()
        let moved = pathProgress(stages, stats)
        #expect(moved.status(of: first) == .complete)
        #expect(moved.currentStage == stages[1])
        #expect(moved.learnedCounts[0] == 5)
        #expect(PathProgress.learnedNeeded(in: stages[1]) == 3)
        #expect(PathProgress.learnedNeeded(in: stages[9]) == 5)
    }

    @Test func forgettingAnEarlierStageBringsThePlayerBackToIt() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        var stats = stats(learning: stages.prefix(3))
        for item in stages[1].items.prefix(2) { stats[item] = struggling(box: 0) }
        let progress = pathProgress(stages, stats)
        #expect(progress.currentStage == stages[1])
        #expect(progress.status(of: stages[0]) == .complete)
        #expect(progress.status(of: stages[2]) == .complete)
        #expect(progress.status(of: stages[3]) == .complete)
        #expect(progress.status(of: stages[4]) == .open)
        #expect(progress.status(of: stages[5]) == .locked)
    }

    @Test func theFurthestStageIsNeverBehindAStageLearnedInFreePractice() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let newcomer = pathProgress(stages, [:])
        #expect(newcomer.furthestStage == stages[0])
        let inOrder = pathProgress(stages, stats(learning: stages.prefix(2)))
        #expect(inOrder.furthestStage == stages[2])
        #expect(inOrder.furthestStage == inOrder.currentStage)

        let learnedAheadInFreePractice = pathProgress(stages, stats(learning: stages[4...5]))
        #expect(learnedAheadInFreePractice.currentStage == stages[0])
        #expect(learnedAheadInFreePractice.status(of: stages[5]) == .complete)
        #expect(learnedAheadInFreePractice.status(of: stages[6]) == .complete)
        #expect(learnedAheadInFreePractice.furthestStage == stages[7])
        #expect(learnedAheadInFreePractice.status(of: stages[0]) == .current)
        #expect(learnedAheadInFreePractice.status(of: stages[2]) == .open)
        #expect(learnedAheadInFreePractice.status(of: stages[4]) == .complete)
        #expect(learnedAheadInFreePractice.status(of: stages[7]) == .open)
        #expect(learnedAheadInFreePractice.status(of: stages[8]) == .locked)
        #expect(!learnedAheadInFreePractice.isFinished)
    }

    @Test func whenOnlyEarlierStagesAreLeftTheFurthestStageIsTheOneStillToLearn() {
        let stages = GuidedPath.stages(for: Instruments.ukulele)
        let allButTheSecond = pathProgress(stages, stats(learning: stages[...]).filter { !stages[1].items.contains($0.key) })
        #expect(allButTheSecond.currentStage == stages[1])
        #expect(allButTheSecond.furthestStage == stages[1])
    }

    @Test func finishedPathHasNoCurrentStage() {
        let stages = GuidedPath.stages(for: Instruments.ukulele)
        let progress = pathProgress(stages, stats(learning: stages[...]))
        #expect(progress.currentStage == nil)
        #expect(progress.furthestStage == nil)
        #expect(progress.isFinished)
        #expect(progress.completedCount == stages.count)
    }

    @Test func pathReadsTheSameStoredMasteryTheDrillWrites() {
        let defaults = UserDefaults(suiteName: "GuidedPathTests-\(UUID().uuidString)")!
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        let stages = GuidedPath.stages(for: Instruments.mandolin)
        var stored: [DrillItemKey: ItemStats] = [:]
        let update = UpdateItemStatsUseCase()
        for item in stages[0].items {
            var itemStats = ItemStats.unseen(at: now)
            for _ in 0..<PathProgress.learnedBox { itemStats = update.applyCorrect(to: itemStats, reactionTime: 1, now: now) }
            stored[item] = itemStats
        }
        repository.save(stored, for: Instruments.mandolin)
        let progress = pathProgress(stages, repository.loadAll(for: Instruments.mandolin))
        #expect(progress.currentStage == stages[1])
        #expect(pathProgress(GuidedPath.stages(for: Instruments.guitar), repository.loadAll(for: Instruments.guitar)).completedCount == 0)
    }
}
