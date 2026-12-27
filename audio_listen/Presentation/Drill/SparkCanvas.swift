import SwiftUI

struct Spark: Equatable {
    let center: CGPoint
    let radius: CGFloat
    let phase: Double

    static func scatter(_ index: Int, salt: Int) -> Double {
        let goldenStep = 0.618_033_988_749_895
        let saltStep = 0.414_213_562_373_095
        return (Double(index + 1) * goldenStep + Double(salt) * saltStep).truncatingRemainder(dividingBy: 1)
    }
}

struct SparkCanvas: View {
    let sparks: [Spark]
    let cyclesThroughRainbow: Bool

    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled

    private static let twinklesPerSecond = 0.9
    private static let rainbowTurnsPerSecond = 0.5
    private static let smallestScale = 0.55
    private static let innerRadiusShare = 0.38
    private static let outlineWidth: CGFloat = 1

    var body: some View {
        Group {
            if ambientMotionEnabled {
                TimelineView(.animation) { timeline in
                    canvas(seconds: timeline.date.timeIntervalSinceReferenceDate)
                }
            } else {
                canvas(seconds: 0)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func canvas(seconds: TimeInterval) -> some View {
        Canvas { context, _ in
            for spark in sparks {
                let twinkle = (sin((seconds * Self.twinklesPerSecond + spark.phase) * 2 * .pi) + 1) / 2
                let scale = Self.smallestScale + (1 - Self.smallestScale) * twinkle
                let outline = Self.star(center: spark.center, radius: spark.radius * scale)
                context.fill(outline, with: .color(fill(for: spark, seconds: seconds)))
                context.stroke(outline, with: .color(Palette.amber), lineWidth: Self.outlineWidth)
            }
        }
    }

    private func fill(for spark: Spark, seconds: TimeInterval) -> Color {
        guard cyclesThroughRainbow else { return Palette.gold }
        let hue = (spark.phase + seconds * Self.rainbowTurnsPerSecond).truncatingRemainder(dividingBy: 1)
        return Color(hue: hue, saturation: 0.75, brightness: 1)
    }

    private static func star(center: CGPoint, radius: CGFloat) -> Path {
        let pointCount = 4
        var path = Path()
        for corner in 0..<(pointCount * 2) {
            let reach = corner.isMultiple(of: 2) ? radius : radius * innerRadiusShare
            let angle = Double(corner) * .pi / Double(pointCount) - .pi / 2
            let point = CGPoint(x: center.x + CGFloat(cos(angle)) * reach, y: center.y + CGFloat(sin(angle)) * reach)
            if corner == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}
