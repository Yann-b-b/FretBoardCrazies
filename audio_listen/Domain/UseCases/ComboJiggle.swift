import Foundation

enum ComboJiggle {
    static let firstJigglingCombo = 500
    static let seconds = 0.32

    private static let reachInPointsFromEachCombo: [(combo: Int, points: Double)] = [
        (firstJigglingCombo, 1.5),
        (1000, 2.25),
        (2000, 3)
    ]

    static func reachInPoints(forCombo combo: Int) -> Double {
        reachInPointsFromEachCombo.last { combo >= $0.combo }?.points ?? 0
    }
}
