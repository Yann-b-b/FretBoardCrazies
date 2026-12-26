import Foundation

struct DailyRecord: Codable, Equatable {
    var dayStart: Date
    var reps: Int
    var reactionSum: TimeInterval
    var reactionCount: Int
    var masteredSnapshot: Int

    var averageReaction: Double {
        reactionCount == 0 ? 0 : reactionSum / Double(reactionCount)
    }
}
