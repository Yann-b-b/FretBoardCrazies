import SwiftUI

struct ComboSparksBackdrop: View {
    let combo: Int

    static let firstSparkCombo = 3
    static let everySparkAtCombo = 12
    static let mostSparks = 26
    private static let reach: CGFloat = 10
    private static let smallestRadius: CGFloat = 4
    private static let largestRadius: CGFloat = 6
    private static let cornerClearance: CGFloat = Radius.fretboard
    private static let shareOfRadiusPastTheEdge: CGFloat = 0.6

    static func sparkCount(forCombo combo: Int) -> Int {
        guard combo >= firstSparkCombo else { return 0 }
        let share = min(1, Double(combo) / Double(everySparkAtCombo))
        return Int((share * Double(mostSparks)).rounded())
    }

    var body: some View {
        GeometryReader { geometry in
            SparkCanvas(sparks: sparks(around: geometry.size), cyclesThroughRainbow: combo >= Self.everySparkAtCombo)
        }
        .padding(-Self.reach)
    }

    private func sparks(around canvas: CGSize) -> [Spark] {
        let board = CGRect(origin: .zero, size: canvas).insetBy(dx: Self.reach, dy: Self.reach)
        guard board.width > Self.cornerClearance * 2, board.height > Self.cornerClearance * 2 else { return [] }
        return (0..<Self.sparkCount(forCombo: combo)).map { index in
            let radius = Self.smallestRadius + (Self.largestRadius - Self.smallestRadius) * CGFloat(Spark.scatter(index, salt: 1))
            return Spark(
                center: Self.pointOnEdge(of: board.insetBy(dx: -radius * Self.shareOfRadiusPastTheEdge, dy: -radius * Self.shareOfRadiusPastTheEdge), at: Spark.scatter(index, salt: 0)),
                radius: radius,
                phase: Spark.scatter(index, salt: 2)
            )
        }
    }

    private static func pointOnEdge(of board: CGRect, at share: Double) -> CGPoint {
        let along = board.width - cornerClearance * 2
        let down = board.height - cornerClearance * 2
        let distance = CGFloat(share) * (along + down) * 2
        if distance < along {
            return CGPoint(x: board.minX + cornerClearance + distance, y: board.minY)
        }
        if distance < along + down {
            return CGPoint(x: board.maxX, y: board.minY + cornerClearance + distance - along)
        }
        if distance < along * 2 + down {
            return CGPoint(x: board.maxX - cornerClearance - (distance - along - down), y: board.maxY)
        }
        return CGPoint(x: board.minX, y: board.maxY - cornerClearance - (distance - along * 2 - down))
    }
}
