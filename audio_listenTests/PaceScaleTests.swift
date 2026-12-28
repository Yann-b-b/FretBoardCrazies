import Foundation
import Testing
@testable import audio_listen

struct PaceScaleTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private func stats(attempts: Int, last: TimeInterval?, smoothed: TimeInterval?) -> ItemStats {
        ItemStats(box: 1, attempts: attempts, correct: attempts, lastReactionTime: last, lastSeenAt: now, smoothedReactionTime: smoothed)
    }

    @Test func tappingIsHotAtOneSecondAndColdAtThree() {
        let scale = PaceScale.scale(for: .tapping)
        #expect([0.4, 1.0, 1.5, 2.0, 3.0, 8.0].map(scale.pace(forSeconds:)) == [1, 1, 0.75, 0.5, 0, 0])
    }

    @Test func playingAnInstrumentIsHotAtTwoSecondsAndColdAtFour() {
        let scale = PaceScale.scale(for: .instrument)
        #expect([1.0, 2.0, 3.0, 4.0, 9.0].map(scale.pace(forSeconds:)) == [1, 1, 0.5, 0, 0])
    }

    @Test func anUnseenNoteHasNoPaceAndANoteNeverAnsweredRightIsCold() {
        let scale = PaceScale.tapping
        #expect(scale.pace(of: nil) == nil)
        #expect(scale.pace(of: ItemStats.unseen(at: now)) == nil)
        #expect(scale.pace(of: stats(attempts: 2, last: nil, smoothed: nil)) == 0)
    }

    @Test func paceReadsTheSmoothedTimeAndFallsBackToTheLastOne() {
        let scale = PaceScale.tapping
        #expect(scale.pace(of: stats(attempts: 3, last: 3.0, smoothed: 1.0)) == 1)
        #expect(scale.pace(of: stats(attempts: 3, last: 2.0, smoothed: nil)) == 0.5)
    }

    @Test func pacesCoverOnlyTheNotesThePlayerHasMet() {
        let met = DrillItemKey(noteName: .e, string: 6)
        let unmet = DrillItemKey(noteName: .f, string: 6)
        let paces = PaceScale.tapping.paces(of: [met, unmet], stats: [met: stats(attempts: 1, last: 1.5, smoothed: 1.5)])
        #expect(paces == [met: 0.75])
    }

    @Test func smoothingMovesThirtyPercentOfTheWayToEachNewAnswer() {
        #expect(PaceScale.smoothed(earlier: nil, answerSeconds: 2.5) == 2.5)
        #expect(abs(PaceScale.smoothed(earlier: 2.0, answerSeconds: 1.0) - 1.7) < 0.0001)
        #expect(PaceScale.smoothed(earlier: nil, answerSeconds: 40) == PaceScale.slowestAnswerCountedSeconds)
        let afterTenQuickAnswers = (0..<10).reduce(3.0) { earlier, _ in PaceScale.smoothed(earlier: earlier, answerSeconds: 0.8) }
        #expect(PaceScale.tapping.pace(forSeconds: afterTenQuickAnswers) == 1)
    }
}
