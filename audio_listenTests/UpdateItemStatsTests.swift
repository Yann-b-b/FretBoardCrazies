import Foundation
import Testing
@testable import audio_listen

struct UpdateItemStatsTests {
    let now = Date(timeIntervalSince1970: 1_700_000_000)

    @Test func correctAndFastPromotes() {
        let uc = UpdateItemStatsUseCase()
        let start = ItemStats.unseen(at: now)
        let out = uc.applyCorrect(to: start, reactionTime: 1.0, now: now)
        #expect(out.box == 1)
        #expect(out.attempts == 1)
        #expect(out.correct == 1)
        #expect(out.lastReactionTime == 1.0)
        #expect(out.lastSeenAt == now)
    }

    @Test func correctButSlowDoesNotPromote() {
        let uc = UpdateItemStatsUseCase(maxBox: 4, fastReactionSeconds: 3.0)
        let start = ItemStats(box: 2, attempts: 3, correct: 3, lastReactionTime: 1.0, lastSeenAt: now)
        let out = uc.applyCorrect(to: start, reactionTime: 5.0, now: now)
        #expect(out.box == 2)
        #expect(out.correct == 4)
    }

    @Test func promotionCapsAtMaxBox() {
        let uc = UpdateItemStatsUseCase(maxBox: 4, fastReactionSeconds: 3.0)
        let start = ItemStats(box: 4, attempts: 9, correct: 9, lastReactionTime: 1.0, lastSeenAt: now)
        let out = uc.applyCorrect(to: start, reactionTime: 1.0, now: now)
        #expect(out.box == 4)
    }

    @Test func missDemotesAndCountsAttempt() {
        let uc = UpdateItemStatsUseCase()
        let start = ItemStats(box: 3, attempts: 5, correct: 4, lastReactionTime: 1.0, lastSeenAt: now)
        let out = uc.applyMiss(to: start, now: now)
        #expect(out.box == 2)
        #expect(out.attempts == 6)
        #expect(out.correct == 4)
    }

    @Test func theFirstRightAnswerSetsTheSmoothedTimeAndLaterOnesMoveItPartWay() {
        let uc = UpdateItemStatsUseCase()
        let first = uc.applyCorrect(to: ItemStats.unseen(at: now), reactionTime: 2.0, now: now)
        #expect(first.smoothedReactionTime == 2.0)
        let second = uc.applyCorrect(to: first, reactionTime: 1.0, now: now)
        #expect(abs((second.smoothedReactionTime ?? 0) - 1.7) < 0.0001)
        #expect(second.lastReactionTime == 1.0)
    }

    @Test func statsSavedBeforeSmoothingStartFromTheirLastReactionTime() {
        let uc = UpdateItemStatsUseCase()
        let saved = ItemStats(box: 2, attempts: 4, correct: 3, lastReactionTime: 3.0, lastSeenAt: now)
        #expect(saved.recentReactionTime == 3.0)
        let out = uc.applyCorrect(to: saved, reactionTime: 1.0, now: now)
        #expect(abs((out.smoothedReactionTime ?? 0) - 2.4) < 0.0001)
    }

    @Test func anAnswerLeftWaitingCountsNoSlowerThanTheCap() {
        let uc = UpdateItemStatsUseCase()
        let out = uc.applyCorrect(to: ItemStats.unseen(at: now), reactionTime: 95, now: now)
        #expect(out.smoothedReactionTime == PaceScale.slowestAnswerCountedSeconds)
        #expect(out.lastReactionTime == 95)
    }

    @Test func aMissPullsTheSmoothedTimeTowardsSlowAndLeavesTheLastRightTimeAlone() {
        let uc = UpdateItemStatsUseCase()
        let quick = ItemStats(box: 3, attempts: 5, correct: 5, lastReactionTime: 1.0, lastSeenAt: now, smoothedReactionTime: 1.0)
        let missed = uc.applyMiss(to: quick, now: now)
        #expect(abs((missed.smoothedReactionTime ?? 0) - 1.9) < 0.0001)
        #expect(missed.lastReactionTime == 1.0)
        let neverRight = uc.applyMiss(to: ItemStats.unseen(at: now), now: now)
        #expect(neverRight.smoothedReactionTime == PaceScale.missCountsAsSeconds)
    }

    @Test func statsSavedByTheCurrentAppStillDecode() throws {
        let saved = Data(#"{"box":3,"attempts":7,"correct":6,"lastReactionTime":1.25,"lastSeenAt":721692800}"#.utf8)
        let stats = try JSONDecoder().decode(ItemStats.self, from: saved)
        #expect(stats.box == 3)
        #expect(stats.smoothedReactionTime == nil)
        #expect(stats.recentReactionTime == 1.25)
        let neverRight = try JSONDecoder().decode(ItemStats.self, from: Data(#"{"box":0,"attempts":1,"correct":0,"lastSeenAt":721692800}"#.utf8))
        #expect(neverRight.recentReactionTime == nil)
        let roundTrip = try JSONDecoder().decode(ItemStats.self, from: JSONEncoder().encode(ItemStats(box: 1, attempts: 2, correct: 2, lastReactionTime: 1.5, lastSeenAt: now, smoothedReactionTime: 1.8)))
        #expect(roundTrip.smoothedReactionTime == 1.8)
    }

    @Test func missDoesNotGoBelowZero() {
        let uc = UpdateItemStatsUseCase()
        let start = ItemStats.unseen(at: now)
        let out = uc.applyMiss(to: start, now: now)
        #expect(out.box == 0)
        #expect(out.attempts == 1)
    }
}
