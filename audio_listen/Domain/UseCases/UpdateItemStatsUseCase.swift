import Foundation

struct UpdateItemStatsUseCase {
    let maxBox: Int
    let fastReactionSeconds: TimeInterval

    init(maxBox: Int = DrillTuning.maxBox, fastReactionSeconds: TimeInterval = DrillTuning.fastReactionSeconds) {
        self.maxBox = maxBox
        self.fastReactionSeconds = fastReactionSeconds
    }

    func applyCorrect(to stats: ItemStats, reactionTime: TimeInterval, now: Date) -> ItemStats {
        var next = stats
        next.attempts += 1
        next.correct += 1
        next.lastReactionTime = reactionTime
        next.smoothedReactionTime = PaceScale.smoothed(earlier: stats.recentReactionTime, answerSeconds: reactionTime)
        next.lastSeenAt = now
        if reactionTime <= fastReactionSeconds {
            next.box = min(maxBox, next.box + 1)
        }
        return next
    }

    func applyCorrectAfterAWrongTry(to stats: ItemStats, reactionTime: TimeInterval, now: Date) -> ItemStats {
        var next = applyCorrect(to: stats, reactionTime: reactionTime, now: now)
        next.box = stats.box
        return next
    }
}
