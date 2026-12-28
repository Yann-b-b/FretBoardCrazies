import Foundation
import Testing
@testable import audio_listen

struct SpeedMeterTests {
    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    private func meter(_ pace: SpeedPace = .touch, afterReactions reactions: [TimeInterval], secondsApart: TimeInterval = 0) -> SpeedMeter {
        var meter = SpeedMeter(pace: pace)
        for (index, reaction) in reactions.enumerated() {
            meter.recordCorrect(reactionTime: reaction, at: start.addingTimeInterval(Double(index) * secondsApart))
        }
        return meter
    }

    @Test func startsEmptyAndPlain() {
        let meter = SpeedMeter(pace: .touch)
        #expect(meter.level(at: start) == 0)
        #expect(!meter.isRainbow(at: start))
    }

    @Test func aFastAnswerRaisesTheBarByTheGain() {
        let meter = meter(afterReactions: [0.4])
        #expect(meter.level(at: start) == SpeedMeter.gainPerFastAnswer)
    }

    @Test func anAnswerAtTheThresholdIsNotFast() {
        #expect(meter(afterReactions: [1.0]).level(at: start) == 0)
        #expect(meter(afterReactions: [0.99]).level(at: start) > 0)
    }

    @Test func microphoneModeAllowsTwoSeconds() {
        #expect(meter(.microphone, afterReactions: [1.9]).level(at: start) == SpeedMeter.gainPerFastAnswer)
        #expect(meter(.microphone, afterReactions: [2.0]).level(at: start) == 0)
        #expect(meter(.touch, afterReactions: [1.9]).level(at: start) == 0)
    }

    @Test func drainsSlowlyOnItsOwn() {
        let meter = meter(afterReactions: [0.4, 0.4])
        let twoSecondsOn = meter.level(at: start.addingTimeInterval(2))
        #expect(abs(twoSecondsOn - (0.3 - 2 * SpeedPace.touch.drainPerSecond)) < 1e-9)
    }

    @Test func microphoneModeDrainsAtHalfTheRate() {
        #expect(SpeedPace.microphone.drainPerSecond == SpeedPace.touch.drainPerSecond / 2)
    }

    @Test func neverDrainsBelowEmpty() {
        let meter = meter(afterReactions: [0.4])
        #expect(meter.level(at: start.addingTimeInterval(600)) == 0)
    }

    @Test func aClockThatStepsBackDoesNotRefillTheBar() {
        let meter = meter(afterReactions: [0.4])
        #expect(meter.level(at: start.addingTimeInterval(-30)) == SpeedMeter.gainPerFastAnswer)
    }

    @Test func aSlowAnswerLeavesTheBarWhereTheDrainPutIt() {
        var meter = meter(afterReactions: [0.4, 0.4])
        meter.recordCorrect(reactionTime: 2.5, at: start.addingTimeInterval(2))
        #expect(abs(meter.level(at: start.addingTimeInterval(2)) - 0.2) < 1e-9)
    }

    @Test func neverRisesAboveFull() {
        let meter = meter(afterReactions: Array(repeating: 0.3, count: 20))
        #expect(meter.level(at: start) == 1)
    }

    @Test func turnsRainbowWhenFullAndTheLastEightAverageFast() {
        let sevenAnswers = meter(afterReactions: Array(repeating: 0.3, count: 7))
        #expect(sevenAnswers.level(at: start) == 1)
        #expect(!sevenAnswers.isRainbow(at: start))
        let eightAnswers = meter(afterReactions: Array(repeating: 0.3, count: 8))
        #expect(eightAnswers.isRainbow(at: start))
    }

    @Test func aFullBarIsNotRainbowWhenTheRecentAverageIsSlow() {
        let meter = meter(afterReactions: Array(repeating: 0.3, count: 8) + [0.9, 0.9, 0.9, 6.0])
        #expect(meter.level(at: start) == 1)
        #expect(!meter.recentAverageIsFast)
        #expect(!meter.isRainbow(at: start))
    }

    @Test func onlyTheLastEightAnswersCountTowardsTheAverage() {
        let meter = meter(afterReactions: [30, 30] + Array(repeating: 0.3, count: 8))
        #expect(meter.recentAverageIsFast)
    }

    @Test func rainbowSurvivesTheDrainBetweenTwoAnswersThenFades() {
        let meter = meter(afterReactions: Array(repeating: 0.3, count: 8))
        #expect(meter.isRainbow(at: start.addingTimeInterval(2)))
        #expect(!meter.isRainbow(at: start.addingTimeInterval(4)))
    }

    @Test func steadyFastTouchPlayWithTheSessionHoldReachesRainbow() {
        let meter = meter(afterReactions: Array(repeating: 0.7, count: 20), secondsApart: 1.7)
        #expect(meter.isRainbow(at: start.addingTimeInterval(19 * 1.7)))
    }

    @Test func steadyFastMicrophonePlayWithTheSessionHoldReachesRainbow() {
        let meter = meter(.microphone, afterReactions: Array(repeating: 1.6, count: 20), secondsApart: 2.6)
        #expect(meter.isRainbow(at: start.addingTimeInterval(19 * 2.6)))
    }

    @Test func playJustOverTheThresholdNeverFillsTheBar() {
        let meter = meter(afterReactions: Array(repeating: 1.2, count: 40), secondsApart: 2.2)
        #expect(meter.level(at: start.addingTimeInterval(39 * 2.2)) == 0)
    }

    @Test func primedMeterMatchesThatManyInstantAnswers() {
        #expect(SpeedMeter.primed(pace: .touch, fastAnswers: 3, at: start) == meter(afterReactions: [0, 0, 0]))
        #expect(SpeedMeter.primed(pace: .touch, fastAnswers: 0, at: start) == SpeedMeter(pace: .touch))
        #expect(SpeedMeter.primed(pace: .touch, fastAnswers: 8, at: start).isRainbow(at: start))
    }
}
