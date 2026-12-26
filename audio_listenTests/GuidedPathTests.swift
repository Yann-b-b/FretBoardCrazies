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
        Dictionary(uniqueKeysWithValues: stages.flatMap(\.items).map { ($0, learned(daysAgo: daysAgo)) })
    }

    private func session(_ instrument: Instrument, _ stats: [DrillItemKey: ItemStats]) -> PathSession {
        let progress = PathProgress(stages: GuidedPath.stages(for: instrument), stats: stats)
        return PathSessionBuilder.build(progress: progress, stats: stats, universe: instrument.drillUniverse, now: now)
    }

    @Test(arguments: Instruments.all.map(\.id))
    func stagesCoverEveryDrillNoteExactlyOnce(instrumentID: String) throws {
        let instrument = try #require(Instruments.all.first { $0.id == instrumentID })
        let items = GuidedPath.stages(for: instrument).flatMap(\.items)
        #expect(items.count == Set(items).count)
        #expect(Set(items) == Set(instrument.drillUniverse))
    }

    @Test(arguments: Instruments.all.map(\.id))
    func everyStageIntroducesOnlyAFewNotesOnOneString(instrumentID: String) throws {
        let instrument = try #require(Instruments.all.first { $0.id == instrumentID })
        let stages = GuidedPath.stages(for: instrument)
        #expect(stages.map(\.index) == Array(stages.indices))
        for stage in stages {
            #expect((GuidedPath.smallestStage...5).contains(stage.items.count), "\(instrumentID) stage \(stage.number) has \(stage.items.count)")
            #expect(stage.items.allSatisfy { $0.string == stage.string })
        }
    }

    @Test(arguments: Instruments.all.map(\.id))
    func naturalNotesComeBeforeSharpsAndLowFretsBeforeHigh(instrumentID: String) throws {
        let instrument = try #require(Instruments.all.first { $0.id == instrumentID })
        let stages = GuidedPath.stages(for: instrument)
        #expect(stages.map(\.chapter.rawValue) == stages.map(\.chapter.rawValue).sorted())
        for stage in stages {
            let frets = stage.items.compactMap(instrument.lowestFret(of:))
            #expect(frets == frets.sorted())
            switch stage.chapter {
            case .lowNaturals:
                #expect(stage.items.allSatisfy { $0.noteName.isNatural })
                #expect(frets.first.map { $0 <= PathChapter.lastLowFret } == true)
            case .highNaturals:
                #expect(stage.items.allSatisfy { $0.noteName.isNatural })
            case .sharps:
                #expect(stage.items.allSatisfy { !$0.noteName.isNatural })
            }
        }
    }

    @Test func guitarPathStartsOnTheLowEStringWithItsOpenPositionNaturals() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        #expect(stages.count == 18)
        #expect(stages[0].string == 6)
        #expect(stages[0].items.map(\.noteName) == [.e, .f, .g, .a])
        #expect(stages[1].string == 5)
        #expect(stages[6].chapter == .highNaturals)
        #expect(stages[6].items.map(\.noteName) == [.b, .c, .d])
        #expect(stages[12].chapter == .sharps)
        #expect(stages[12].items.count == 5)
    }

    @Test func banjoShortStringIsTaughtFromItsFifthFretAndLast() {
        let banjo = Instruments.banjo
        let stages = GuidedPath.stages(for: banjo)
        let shortString = 5
        let shortStringStages = stages.filter { $0.string == shortString }
        #expect(shortStringStages.map(\.chapter) == [.highNaturals, .sharps])
        #expect(shortStringStages[0].items.map(\.noteName) == [.g, .a, .b, .c])
        #expect(shortStringStages[1].items.map(\.noteName) == [.gSharp, .aSharp, .cSharp])
        #expect(stages.last?.string == shortString)
        for item in shortStringStages.flatMap(\.items) {
            #expect((banjo.lowestFret(of: item) ?? 0) >= Instruments.banjoDroneStartFret)
        }
        #expect(stages.filter { $0.chapter == .lowNaturals }.map(\.string) == [4, 3, 2, 1])
    }

    @Test func newPlayerStandsAtTheFirstStageWithEverythingElseLocked() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let progress = PathProgress(stages: stages, stats: [:])
        #expect(progress.currentStage == stages[0])
        #expect(progress.completedCount == 0)
        #expect(progress.status(of: stages[0]) == .current)
        #expect(stages.dropFirst().allSatisfy { progress.status(of: $0) == .locked })
    }

    @Test func stageOpensTheNextOnceThreeQuartersOfItsNotesAreLearned() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let first = stages[0]
        #expect(PathProgress.learnedNeeded(in: first) == 3)
        var stats: [DrillItemKey: ItemStats] = [:]
        for item in first.items.prefix(2) { stats[item] = learned() }
        stats[first.items[2]] = struggling(box: PathProgress.learnedBox - 1)
        #expect(PathProgress(stages: stages, stats: stats).currentStage == first)
        stats[first.items[2]] = learned()
        let moved = PathProgress(stages: stages, stats: stats)
        #expect(moved.status(of: first) == .complete)
        #expect(moved.currentStage == stages[1])
        #expect(moved.learnedCounts[0] == 3)
        #expect(PathProgress.learnedNeeded(in: stages[12]) == 4)
    }

    @Test func forgettingAnEarlierStageBringsThePlayerBackToIt() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        var stats = stats(learning: stages.prefix(3))
        for item in stages[1].items.prefix(2) { stats[item] = struggling(box: 0) }
        let progress = PathProgress(stages: stages, stats: stats)
        #expect(progress.currentStage == stages[1])
        #expect(progress.status(of: stages[2]) == .complete)
        #expect(progress.status(of: stages[3]) == .open)
        #expect(progress.status(of: stages[4]) == .locked)
    }

    @Test func theFurthestStageIsNeverBehindAStageLearnedInFreePractice() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let newcomer = PathProgress(stages: stages, stats: [:])
        #expect(newcomer.furthestStage == stages[0])
        let inOrder = PathProgress(stages: stages, stats: stats(learning: stages.prefix(2)))
        #expect(inOrder.furthestStage == stages[2])
        #expect(inOrder.furthestStage == inOrder.currentStage)

        let learnedAheadInFreePractice = PathProgress(stages: stages, stats: stats(learning: stages[4...6]))
        #expect(learnedAheadInFreePractice.currentStage == stages[0])
        #expect(learnedAheadInFreePractice.furthestStage == stages[7])
        #expect(learnedAheadInFreePractice.status(of: stages[0]) == .current)
        #expect(learnedAheadInFreePractice.status(of: stages[2]) == .open)
        #expect(learnedAheadInFreePractice.status(of: stages[5]) == .complete)
        #expect(learnedAheadInFreePractice.status(of: stages[7]) == .open)
        #expect(learnedAheadInFreePractice.status(of: stages[8]) == .locked)
        #expect(!learnedAheadInFreePractice.isFinished)
    }

    @Test func whenOnlyEarlierStagesAreLeftTheFurthestStageIsTheOneStillToLearn() {
        let stages = GuidedPath.stages(for: Instruments.ukulele)
        let allButTheSecond = PathProgress(stages: stages, stats: stats(learning: stages[...]).filter { !stages[1].items.contains($0.key) })
        #expect(allButTheSecond.currentStage == stages[1])
        #expect(allButTheSecond.furthestStage == stages[1])
    }

    @Test func finishedPathHasNoCurrentStage() {
        let stages = GuidedPath.stages(for: Instruments.ukulele)
        let progress = PathProgress(stages: stages, stats: stats(learning: stages[...]))
        #expect(progress.currentStage == nil)
        #expect(progress.furthestStage == nil)
        #expect(progress.isFinished)
        #expect(progress.completedCount == stages.count)
    }

    @Test func firstSessionIsOnlyAFewNewNotesFromTheFirstStage() {
        let planned = session(Instruments.guitar, [:])
        let first = GuidedPath.stages(for: Instruments.guitar)[0]
        #expect(planned.newItems == Array(first.items.prefix(PathSession.mostNewNotes)))
        #expect(planned.items == planned.newItems)
        #expect(planned.stage == first)
    }

    @Test func sessionMixesTheStageInHandWithDueReviewsAndWeakSpots() {
        let guitar = Instruments.guitar
        let stages = GuidedPath.stages(for: guitar)
        var stats = stats(learning: stages.prefix(2), daysAgo: 5)
        stats[stages[1].items[0]] = learned(daysAgo: 0)
        let current = stages[2]
        stats[current.items[0]] = struggling()
        let straggler = stages[9].items[0]
        stats[straggler] = struggling(box: 0)
        let planned = session(guitar, stats)

        #expect(planned.stage == current)
        #expect(planned.stageItems == [current.items[0]])
        #expect(planned.newItems == Array(current.items.dropFirst().prefix(PathSession.mostNewNotes)))
        #expect(planned.reviewItems.count == PathSession.mostReviews)
        #expect(planned.reviewItems.allSatisfy { stages[0].items.contains($0) || stages[1].items.contains($0) })
        #expect(!planned.reviewItems.contains(stages[1].items[0]))
        #expect(planned.weakItems.first == straggler)
        #expect(planned.weakItems.count <= PathSession.mostWeakSpots)
        #expect(Set(planned.items).count == planned.items.count)
    }

    @Test(arguments: Instruments.all.map(\.id))
    func noSessionEverHoldsMoreThanThreeNotesThePlayerHasNotMet(instrumentID: String) throws {
        let instrument = try #require(Instruments.all.first { $0.id == instrumentID })
        let universe = instrument.drillUniverse
        var generator = SystemRandomNumberGenerator()
        for _ in 0..<200 {
            var stats: [DrillItemKey: ItemStats] = [:]
            for item in universe where Bool.random(using: &generator) {
                let box = Int.random(in: 0...DrillTuning.maxBox, using: &generator)
                stats[item] = ItemStats(box: box, attempts: Int.random(in: 0...6, using: &generator), correct: 1, lastReactionTime: 1.5,
                                        lastSeenAt: now.addingTimeInterval(-Double.random(in: 0...10, using: &generator) * secondsPerDay))
            }
            let planned = session(instrument, stats)
            let unmet = planned.items.filter { (stats[$0]?.attempts ?? 0) == 0 }
            #expect(unmet.count <= PathSession.mostNewNotes)
            #expect(Set(unmet).isSubset(of: Set(planned.stage?.items ?? [])))
            #expect(Set(planned.items).count == planned.items.count)
            #expect(Set(planned.items).isSubset(of: Set(universe)))
            #expect(planned.reviewItems.count <= PathSession.mostReviews)
            #expect(planned.weakItems.count <= PathSession.mostWeakSpots)
        }
    }

    @Test func finishedPathGivesAReviewOnlySessionAndAnEmptyOneWhenNothingIsDue() {
        let ukulele = Instruments.ukulele
        let stages = GuidedPath.stages(for: ukulele)
        let mastered = Dictionary(uniqueKeysWithValues: ukulele.drillUniverse.map { ($0, learned(daysAgo: 0, box: DrillTuning.maxBox)) })
        #expect(session(ukulele, mastered).isEmpty)
        let fresh = session(ukulele, stats(learning: stages[...], daysAgo: 0))
        #expect(fresh.reviewItems.isEmpty)
        #expect(fresh.weakItems.count == PathSession.mostWeakSpots)
        let stale = session(ukulele, stats(learning: stages[...], daysAgo: 9))
        #expect(stale.stage == nil)
        #expect(stale.newItems.isEmpty)
        #expect(stale.reviewItems.count == PathSession.mostReviews)
    }

    @Test func aSessionAimsAtThirtyAnswersUnlessThePlayerChoseSixty() {
        #expect(SessionGoal.standard.correctAnswers == 30)
        #expect(SessionGoal.allCases.map(\.correctAnswers) == [30, 60])
    }

    @Test func aSessionTallyReportsItsGoalOnceAndKeepsCountingPastIt() {
        var tally = SessionTally(goal: 2)
        let reachedGoalOnEachAnswer = [tally.recordCorrect(), tally.recordCorrect(), tally.recordCorrect()]
        #expect(reachedGoalOnEachAnswer == [false, true, false])
        #expect(tally.correctCount == 3)
        #expect(tally.hasReachedGoal)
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
        let progress = PathProgress(stages: stages, stats: repository.loadAll(for: Instruments.mandolin))
        #expect(progress.currentStage == stages[1])
        #expect(PathProgress(stages: GuidedPath.stages(for: Instruments.guitar), stats: repository.loadAll(for: Instruments.guitar)).completedCount == 0)
    }
}
