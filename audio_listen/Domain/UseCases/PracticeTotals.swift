import Foundation

struct PracticeTally: Codable, Equatable {
    static let longestCountedGapSeconds: TimeInterval = 60

    var correct = 0
    var wrong = 0
    var secondsPractised: TimeInterval = 0
    var answerSeconds: TimeInterval = 0
    var lastAnswerAt: Date?

    func recordingCorrect(reactionTime: TimeInterval, now: Date) -> PracticeTally {
        var next = self
        next.correct += 1
        next.answerSeconds += reactionTime
        next.secondsPractised += secondsSinceLastAnswer(now: now) ?? min(reactionTime, Self.longestCountedGapSeconds)
        next.lastAnswerAt = now
        return next
    }

    func recordingWrong(now: Date) -> PracticeTally {
        var next = self
        next.wrong += 1
        next.secondsPractised += secondsSinceLastAnswer(now: now) ?? 0
        next.lastAnswerAt = now
        return next
    }

    private func secondsSinceLastAnswer(now: Date) -> TimeInterval? {
        guard let lastAnswerAt else { return nil }
        let gap = now.timeIntervalSince(lastAnswerAt)
        return (0...Self.longestCountedGapSeconds).contains(gap) ? gap : nil
    }
}

struct PracticeTotals: Equatable {
    let secondsPractised: TimeInterval
    let correct: Int
    let wrong: Int
    let averageAnswerSeconds: TimeInterval

    var successRate: Double {
        let answers = correct + wrong
        return answers == 0 ? 0 : Double(correct) / Double(answers)
    }
}

extension PracticeTotals {
    init(tally: PracticeTally) {
        self.init(
            secondsPractised: tally.secondsPractised,
            correct: tally.correct,
            wrong: tally.wrong,
            averageAnswerSeconds: tally.correct == 0 ? 0 : tally.answerSeconds / Double(tally.correct)
        )
    }
}
