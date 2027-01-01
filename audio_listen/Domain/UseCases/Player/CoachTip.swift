import Foundation

enum CoachTip: Equatable {
    case startDrilling
    case weakestString(string: Int, mastered: Int, total: Int)
    case everythingMastered

    static func tip(stats: [DrillItemKey: ItemStats], strings: [MasteryShare]) -> CoachTip {
        guard stats.values.contains(where: { $0.attempts > 0 }) else { return .startDrilling }
        let unfinished = strings.filter { $0.total > 0 && !$0.isComplete }
        let weakest = unfinished.min { first, second in
            first.fraction != second.fraction ? first.fraction < second.fraction : first.id < second.id
        }
        guard let weakest else { return .everythingMastered }
        return .weakestString(string: weakest.id, mastered: weakest.mastered, total: weakest.total)
    }
}
