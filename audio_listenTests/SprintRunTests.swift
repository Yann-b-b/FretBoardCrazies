import Foundation
import Testing
@testable import audio_listen

private final class SprintBestsInMemory: SprintBestKeeping {
    private var bests: [String: Int] = [:]

    func best(forStage stageID: Int, instrument: Instrument) -> Int {
        bests["\(instrument.id).\(stageID)"] ?? 0
    }

    func record(score: Int, forStage stageID: Int, instrument: Instrument) -> Bool {
        guard score > best(forStage: stageID, instrument: instrument) else { return false }
        bests["\(instrument.id).\(stageID)"] = score
        return true
    }

    func everyBest() -> [Int] { Array(bests.values) }
}

struct SprintRunTests {
    private let start = Date(timeIntervalSince1970: 1_780_000_000)

    @Test func runLastsSixtySecondsByTheGivenClock() {
        let run = SprintRun(startedAt: start, correctCount: 0)
        #expect(run.remaining(now: start) == 60)
        #expect(run.remaining(now: start.addingTimeInterval(59.5)) == 0.5)
        #expect(!run.isOver(now: start.addingTimeInterval(59.9)))
        #expect(run.isOver(now: start.addingTimeInterval(60)))
        #expect(run.remaining(now: start.addingTimeInterval(75)) == 0)
    }

    @Test func reachingSixtyRightAnswersReachesTheTarget() {
        var run = SprintRun(startedAt: start, correctCount: SprintRun.target - 1)
        #expect(!run.hasReachedTarget)
        run.recordCorrect()
        #expect(run.correctCount == 60)
        #expect(run.hasReachedTarget)
    }
}

struct SprintProgressTests {
    private let start = Date(timeIntervalSince1970: 1_780_000_000)
    private let bests = SprintBestsInMemory()

    private func makeProgress(stageID: Int = 2, run: SprintRun? = nil) -> SprintProgress {
        SprintProgress(stageID: stageID, instrument: Instruments.guitar, bests: bests, run: run)
    }

    @Test func runStartsAtTheFirstPromptAndNotAgain() {
        let progress = makeProgress()
        #expect(progress.run == nil)
        #expect(progress.secondsLeft == 60)
        progress.begin(now: start)
        progress.begin(now: start.addingTimeInterval(20))
        #expect(progress.run?.startedAt == start)
        #expect(progress.secondsLeft == 40)
    }

    @Test func answersBeforeTheFirstPromptAreNotCounted() {
        let progress = makeProgress()
        #expect(!progress.recordCorrect(now: start))
        #expect(progress.correctCount == 0)
    }

    @Test func answersAfterTimeUpAreNotCounted() {
        let progress = makeProgress()
        progress.begin(now: start)
        #expect(progress.recordCorrect(now: start.addingTimeInterval(59)))
        #expect(!progress.recordCorrect(now: start.addingTimeInterval(60)))
        #expect(progress.correctCount == 1)
    }

    @Test func secondsLeftRoundUpSoTheLastSecondStillShowsOne() {
        let progress = makeProgress()
        progress.begin(now: start)
        #expect(!progress.finishIfOver(now: start.addingTimeInterval(59.2)))
        #expect(progress.secondsLeft == 1)
        #expect(progress.result == nil)
    }

    @Test func timeUpStoresAndReportsANewBest() {
        let progress = makeProgress(run: SprintRun(startedAt: start, correctCount: 41))
        #expect(progress.finishIfOver(now: start.addingTimeInterval(60)))
        #expect(progress.result == SprintResult(score: 41, best: 41, isNewBest: true, reachedTarget: false, endedEarly: false, totalStarsBefore: 0, totalStars: 2))
        #expect(progress.secondsLeft == 0)
        #expect(bests.best(forStage: 2, instrument: Instruments.guitar) == 41)
    }

    @Test func lowerScoreKeepsTheEarlierBest() {
        _ = bests.record(score: 50, forStage: 2, instrument: Instruments.guitar)
        let progress = makeProgress(run: SprintRun(startedAt: start, correctCount: 41))
        progress.finish(now: start)
        #expect(progress.result == SprintResult(score: 41, best: 50, isNewBest: false, reachedTarget: false, endedEarly: true, totalStarsBefore: 2, totalStars: 2))
        #expect(progress.best == 50)
    }

    @Test func finishingTwiceKeepsTheFirstResult() {
        let progress = makeProgress(run: SprintRun(startedAt: start, correctCount: 60))
        progress.finish(now: start)
        progress.finish(now: start)
        #expect(progress.result == SprintResult(score: 60, best: 60, isNewBest: true, reachedTarget: true, endedEarly: true, totalStarsBefore: 0, totalStars: 3))
        #expect(!progress.recordCorrect(now: start))
    }

    @Test func endingBeforeTheMinuteIsOverIsReportedAsEndedEarlyWithNoTimeLeftToPlay() {
        let progress = makeProgress(run: SprintRun(startedAt: start, correctCount: 7))
        progress.finish(now: start.addingTimeInterval(18))
        #expect(progress.result?.endedEarly == true)
        #expect(progress.secondsLeft == 0)
    }

    @Test func aLaterTimeCheckLeavesAnEndedSprintAtNoTimeLeft() {
        let progress = makeProgress(run: SprintRun(startedAt: start, correctCount: 7))
        progress.finish(now: start.addingTimeInterval(18))
        #expect(progress.finishIfOver(now: start.addingTimeInterval(18)))
        #expect(progress.secondsLeft == 0)
        #expect(progress.result?.endedEarly == true)
    }

    @Test func endingOnceTheMinuteIsOverIsNotEndedEarly() {
        let progress = makeProgress(run: SprintRun(startedAt: start, correctCount: 7))
        progress.finish(now: start.addingTimeInterval(60))
        #expect(progress.result?.endedEarly == false)
    }

    @Test func aSprintThatNeverStartedHasNoResult() {
        let progress = makeProgress()
        progress.finish(now: start)
        #expect(progress.result == nil)
    }
}

struct SprintBestStoreTests {
    private let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!

    @Test func bestIsZeroBeforeAnySprint() {
        #expect(SprintBestStore(defaults: defaults).best(forStage: 1, instrument: Instruments.guitar) == 0)
    }

    @Test func higherScoreReplacesTheBestAndIsReported() {
        let store = SprintBestStore(defaults: defaults)
        #expect(store.record(score: 30, forStage: 1, instrument: Instruments.guitar))
        #expect(!store.record(score: 30, forStage: 1, instrument: Instruments.guitar))
        #expect(!store.record(score: 12, forStage: 1, instrument: Instruments.guitar))
        #expect(store.record(score: 31, forStage: 1, instrument: Instruments.guitar))
        #expect(SprintBestStore(defaults: defaults).best(forStage: 1, instrument: Instruments.guitar) == 31)
    }

    @Test func bestsAreKeptPerStageAndInstrument() {
        let store = SprintBestStore(defaults: defaults)
        _ = store.record(score: 30, forStage: 1, instrument: Instruments.guitar)
        #expect(store.best(forStage: 2, instrument: Instruments.guitar) == 0)
        #expect(store.best(forStage: 1, instrument: Instruments.bass) == 0)
    }

    @Test func aScoreOfZeroIsNeverANewBest() {
        #expect(!SprintBestStore(defaults: defaults).record(score: 0, forStage: 1, instrument: Instruments.guitar))
    }
}

struct SpeedMeterTests {
    @Test func meterIsEmptyWithoutACombo() {
        #expect(SpeedMeter(combo: 0).level == 0)
        #expect(!SpeedMeter(combo: 0).isBlazing)
    }

    @Test func meterFillsEvenlyUpToTwelve() {
        #expect(SpeedMeter(combo: 6).level == 0.5)
        #expect(!SpeedMeter(combo: 11).isBlazing)
    }

    @Test func meterIsFullAtTwelveAndStaysFull() {
        #expect(SpeedMeter(combo: 12).level == 1)
        #expect(SpeedMeter(combo: 12).isBlazing)
        #expect(SpeedMeter(combo: 40).level == 1)
    }
}

struct PathSprintTests {
    @Test func sprintForAStageAsksOnlyThatStagesNotes() {
        let stage = GuidedPath.stages(for: Instruments.guitar)[2]
        let sprint = PathSessionBuilder.sprint(for: stage)
        #expect(sprint.stage == stage)
        #expect(sprint.items == stage.items)
        #expect(sprint.newItems.isEmpty)
    }
}
