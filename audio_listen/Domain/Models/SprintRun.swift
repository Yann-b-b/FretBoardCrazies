import Foundation

struct SprintRun: Equatable {
    static let seconds: TimeInterval = 60
    static let target = 60

    let startedAt: Date
    private(set) var correctCount: Int

    init(startedAt: Date, correctCount: Int) {
        self.startedAt = startedAt
        self.correctCount = correctCount
    }

    var hasReachedTarget: Bool { correctCount >= Self.target }

    func remaining(now: Date) -> TimeInterval {
        min(Self.seconds, max(0, Self.seconds - now.timeIntervalSince(startedAt)))
    }

    func isOver(now: Date) -> Bool {
        remaining(now: now) <= 0
    }

    mutating func recordCorrect() {
        correctCount += 1
    }
}

struct SprintStanding: Equatable {
    let secondsLeft: Int
    let correctCount: Int
}

struct SprintResult: Equatable {
    let score: Int
    let best: Int
    let isNewBest: Bool
    let reachedTarget: Bool
    let endedEarly: Bool
    let totalStarsBefore: Int
    let totalStars: Int

    var boardsUnlocked: [Cosmetic] {
        Cosmetics.unlocked(byStarsRisingFrom: totalStarsBefore, to: totalStars)
    }
}

enum DrillSession {
    case count(SessionProgress)
    case sprint(SprintProgress)

    var countProgress: SessionProgress? {
        if case .count(let progress) = self { return progress }
        return nil
    }

    var sprintProgress: SprintProgress? {
        if case .sprint(let progress) = self { return progress }
        return nil
    }
}
