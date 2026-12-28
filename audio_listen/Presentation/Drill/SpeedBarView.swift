import SwiftUI

struct SpeedBarView: View {
    let meter: SpeedMeter
    let length: CGFloat

    @Environment(\.clock) private var clock
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let barHeight: CGFloat = 10
    private static let rowHeight: CGFloat = 20
    private static let emptyHue = 0.06
    private static let fullHue = 0.46
    private static let framesPerSecond = 30.0
    private static let rainbowTurnsPerSecond = 0.5
    private static let shakesPerSecond = 11.0
    private static let shakeReach: CGFloat = 1.5
    private static let sparkCount = 5
    private static let smallestSparkRadius: CGFloat = 2.5
    private static let largestSparkRadius: CGFloat = 4
    private static let rainbow: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .red]

    var body: some View {
        if ambientMotionEnabled {
            TimelineView(.animation(minimumInterval: 1 / Self.framesPerSecond)) { timeline in
                bar(seconds: timeline.date.timeIntervalSinceReferenceDate)
            }
        } else {
            bar(seconds: 0)
        }
    }

    private func bar(seconds: TimeInterval) -> some View {
        let now = clock.now()
        let level = meter.level(at: now)
        let isRainbow = meter.isRainbow(at: now)
        let isLively = isRainbow && ambientMotionEnabled && !reduceMotion
        return ZStack(alignment: .leading) {
            Capsule()
                .fill(Palette.paper)
                .overlay { Capsule().strokeBorder(Palette.inkFaint, lineWidth: Sizing.panelBorder) }
                .frame(height: Self.barHeight)
            Capsule()
                .fill(fill(level: level, isRainbow: isRainbow))
                .hueRotation(.degrees(isLively ? Self.turn(seconds, perSecond: Self.rainbowTurnsPerSecond) * 360 : 0))
                .frame(width: length * level, height: Self.barHeight)
                .animation(Motion.settle, value: meter)
            if isRainbow {
                SparkCanvas(sparks: sparks, cyclesThroughRainbow: true)
            }
        }
        .frame(width: length, height: Self.rowHeight)
        .offset(isLively ? Self.shake(seconds) : .zero)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Speed")
        .accessibilityValue("\(Int((level * 100).rounded())) percent\(isRainbow ? ", on fire" : "")")
    }

    private static func turn(_ seconds: TimeInterval, perSecond: Double) -> Double {
        (seconds * perSecond).truncatingRemainder(dividingBy: 1)
    }

    private static func shake(_ seconds: TimeInterval) -> CGSize {
        let angle = turn(seconds, perSecond: shakesPerSecond) * 2 * .pi
        return CGSize(width: CGFloat(sin(angle)) * shakeReach, height: CGFloat(cos(angle * 0.7)) * shakeReach / 2)
    }

    private func fill(level: Double, isRainbow: Bool) -> AnyShapeStyle {
        if isRainbow {
            return AnyShapeStyle(LinearGradient(colors: Self.rainbow, startPoint: .leading, endPoint: .trailing))
        }
        let hue = Self.emptyHue + (Self.fullHue - Self.emptyHue) * level
        return AnyShapeStyle(Color(hue: hue, saturation: 0.85, brightness: 0.9))
    }

    private var sparks: [Spark] {
        let barTop = (Self.rowHeight - Self.barHeight) / 2
        return (0..<Self.sparkCount).map { index in
            let radius = Self.smallestSparkRadius
                + (Self.largestSparkRadius - Self.smallestSparkRadius) * CGFloat(Spark.scatter(index, salt: 1))
            let edge = index.isMultiple(of: 2) ? barTop : barTop + Self.barHeight
            return Spark(
                center: CGPoint(x: radius + (length - radius * 2) * CGFloat(Spark.scatter(index, salt: 0)), y: edge),
                radius: radius,
                phase: Spark.scatter(index, salt: 2)
            )
        }
    }
}
