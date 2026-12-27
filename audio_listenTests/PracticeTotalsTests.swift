import Foundation
import Testing
@testable import audio_listen

struct PracticeTotalsTests {
    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    @Test func totalsComeFromASeededRecord() {
        var record = PlayerRecord.none
        record.practice = PracticeTally(correct: 30, wrong: 10, secondsPractised: 600, answerSeconds: 45, lastAnswerAt: start)
        let totals = PracticeTotals(tally: record.practice)
        #expect(totals.secondsPractised == 600)
        #expect(totals.correct == 30)
        #expect(totals.wrong == 10)
        #expect(totals.successRate == 0.75)
        #expect(totals.averageAnswerSeconds == 1.5)
    }

    @Test func successRateAndAverageWithZeroAnswersAreZero() {
        let totals = PracticeTotals(tally: PracticeTally())
        #expect(totals.successRate == 0)
        #expect(totals.averageAnswerSeconds == 0)
        #expect(totals.secondsPractised == 0)
    }

    @Test func firstAnswerOfASittingAddsItsOwnReactionTime() {
        let tally = PracticeTally().recordingCorrect(reactionTime: 2.5, now: start)
        #expect(tally == PracticeTally(correct: 1, wrong: 0, secondsPractised: 2.5, answerSeconds: 2.5, lastAnswerAt: start))
    }

    @Test func aFollowingAnswerAddsTheTimeSinceTheOneBefore() {
        let tally = PracticeTally()
            .recordingCorrect(reactionTime: 2, now: start)
            .recordingCorrect(reactionTime: 3, now: start.addingTimeInterval(5))
        #expect(tally.secondsPractised == 7)
        #expect(tally.answerSeconds == 5)
        #expect(tally.correct == 2)
    }

    @Test func aGapLongerThanTheLimitStartsANewSitting() {
        let afterABreak = start.addingTimeInterval(PracticeTally.longestCountedGapSeconds + 1)
        let tally = PracticeTally()
            .recordingCorrect(reactionTime: 2, now: start)
            .recordingCorrect(reactionTime: 3, now: afterABreak)
        #expect(tally.secondsPractised == 5)
    }

    @Test func aWrongAnswerCountsAndAddsOnlyTheTimeSinceTheAnswerBefore() {
        let alone = PracticeTally().recordingWrong(now: start)
        #expect(alone == PracticeTally(correct: 0, wrong: 1, secondsPractised: 0, answerSeconds: 0, lastAnswerAt: start))
        let following = PracticeTally()
            .recordingCorrect(reactionTime: 2, now: start)
            .recordingWrong(now: start.addingTimeInterval(4))
        #expect(following.wrong == 1)
        #expect(following.secondsPractised == 6)
        #expect(following.answerSeconds == 2)
    }

    @Test func aClockThatWentBackwardsAddsNoNegativeTime() {
        let tally = PracticeTally()
            .recordingCorrect(reactionTime: 2, now: start)
            .recordingCorrect(reactionTime: 1, now: start.addingTimeInterval(-30))
        #expect(tally.secondsPractised == 3)
    }
}
