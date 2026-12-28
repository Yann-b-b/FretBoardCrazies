import Testing
@testable import audio_listen

struct ComboJiggleTests {
    @Test(arguments: [0, 1, 50, 499])
    func nothingJigglesBelowAComboOfFiveHundred(combo: Int) {
        #expect(ComboJiggle.reachInPoints(forCombo: combo) == 0)
    }

    @Test func theJiggleStartsAtFiveHundredAndGrowsAtOneAndTwoThousand() {
        let fiveHundred = ComboJiggle.reachInPoints(forCombo: 500)
        let oneThousand = ComboJiggle.reachInPoints(forCombo: 1000)
        let twoThousand = ComboJiggle.reachInPoints(forCombo: 2000)
        #expect(ComboJiggle.firstJigglingCombo == 500)
        #expect(fiveHundred > 0)
        #expect(oneThousand > fiveHundred)
        #expect(twoThousand > oneThousand)
    }

    @Test func theReachHoldsBetweenThresholds() {
        #expect(ComboJiggle.reachInPoints(forCombo: 999) == ComboJiggle.reachInPoints(forCombo: 500))
        #expect(ComboJiggle.reachInPoints(forCombo: 1999) == ComboJiggle.reachInPoints(forCombo: 1000))
        #expect(ComboJiggle.reachInPoints(forCombo: 1_000_000) == ComboJiggle.reachInPoints(forCombo: 2000))
    }

    @Test func theJiggleStaysSmallAndBrief() {
        #expect(ComboJiggle.reachInPoints(forCombo: 1_000_000) <= 3)
        #expect(ComboJiggle.seconds < 0.5)
    }
}
