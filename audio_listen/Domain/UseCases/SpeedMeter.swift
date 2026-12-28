import Foundation

struct SpeedPace: Equatable {
    let fastUnderSeconds: TimeInterval
    let drainPerSecond: Double

    static let touch = SpeedPace(fastUnderSeconds: 1, drainPerSecond: 0.05)
    static let microphone = SpeedPace(fastUnderSeconds: 2, drainPerSecond: 0.025)
}

struct SpeedMeter: Equatable {
    static let gainPerFastAnswer = 0.15
    static let recentAnswerCount = 8
    static let rainbowHoldsDownToLevel = 0.85

    let pace: SpeedPace
    private var levelWhenLastAnswered = 0.0
    private var lastAnsweredAt: Date?
    private var recentReactionTimes: [TimeInterval] = []

    init(pace: SpeedPace) {
        self.pace = pace
    }

    static func primed(pace: SpeedPace, fastAnswers: Int, at now: Date) -> SpeedMeter {
        var meter = SpeedMeter(pace: pace)
        for _ in 0..<max(fastAnswers, 0) {
            meter.recordCorrect(reactionTime: 0, at: now)
        }
        return meter
    }

    func level(at now: Date) -> Double {
        guard let lastAnsweredAt else { return 0 }
        let secondsDraining = max(0, now.timeIntervalSince(lastAnsweredAt))
        return max(0, levelWhenLastAnswered - pace.drainPerSecond * secondsDraining)
    }

    var recentAverageIsFast: Bool {
        guard recentReactionTimes.count == Self.recentAnswerCount else { return false }
        let average = recentReactionTimes.reduce(0, +) / Double(recentReactionTimes.count)
        return average < pace.fastUnderSeconds
    }

    func isRainbow(at now: Date) -> Bool {
        recentAverageIsFast && level(at: now) >= Self.rainbowHoldsDownToLevel
    }

    mutating func recordCorrect(reactionTime: TimeInterval, at now: Date) {
        let isFast = reactionTime < pace.fastUnderSeconds
        levelWhenLastAnswered = min(1, level(at: now) + (isFast ? Self.gainPerFastAnswer : 0))
        lastAnsweredAt = now
        recentReactionTimes = Array((recentReactionTimes + [reactionTime]).suffix(Self.recentAnswerCount))
    }
}
