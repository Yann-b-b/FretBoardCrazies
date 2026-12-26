import Foundation

enum SessionGoal: Int, CaseIterable, Identifiable {
    case thirty = 30
    case sixty = 60

    static let standard = SessionGoal.thirty

    var id: Int { rawValue }
    var correctAnswers: Int { rawValue }
}

struct SessionTally: Equatable {
    let goal: Int
    private(set) var correctCount = 0

    init(goal: Int, correctCount: Int = 0) {
        self.goal = goal
        self.correctCount = correctCount
    }

    var hasReachedGoal: Bool { correctCount >= goal }

    mutating func recordCorrect() -> Bool {
        let hadReachedGoal = hasReachedGoal
        correctCount += 1
        return hasReachedGoal && !hadReachedGoal
    }
}
