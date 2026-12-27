import SwiftUI

struct SpeedBarView: View {
    let meter: SpeedMeter

    @State private var rainbowPhase = 0.0
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled

    private static let barHeight: CGFloat = 10
    private static let rowHeight: CGFloat = 20
    private static let emptyHue = 0.06
    private static let fullHue = 0.46
    private static let sparkCount = 12
    private static let smallestSparkRadius: CGFloat = 3
    private static let largestSparkRadius: CGFloat = 5
    private static let rainbow: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .red]

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Palette.paper)
                    .overlay { Capsule().strokeBorder(Palette.inkFaint, lineWidth: Sizing.panelBorder) }
                    .frame(height: Self.barHeight)
                Capsule()
                    .fill(fill)
                    .hueRotation(.degrees(meter.isBlazing ? rainbowPhase : 0))
                    .frame(width: geometry.size.width * meter.level, height: Self.barHeight)
                    .animation(Motion.settle, value: meter.level)
                if meter.isBlazing {
                    SparkCanvas(sparks: sparks(along: geometry.size), cyclesThroughRainbow: true)
                }
            }
            .frame(height: Self.rowHeight)
        }
        .frame(height: Self.rowHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Speed")
        .accessibilityValue("\(Int((meter.level * 100).rounded())) percent")
        .onAppear {
            guard ambientMotionEnabled else { return }
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rainbowPhase = 360
            }
        }
    }

    private var fill: AnyShapeStyle {
        if meter.isBlazing {
            return AnyShapeStyle(LinearGradient(colors: Self.rainbow, startPoint: .leading, endPoint: .trailing))
        }
        let hue = Self.emptyHue + (Self.fullHue - Self.emptyHue) * meter.level
        return AnyShapeStyle(Color(hue: hue, saturation: 0.85, brightness: 0.9))
    }

    private func sparks(along row: CGSize) -> [Spark] {
        let barTop = (row.height - Self.barHeight) / 2
        return (0..<Self.sparkCount).map { index in
            let radius = Self.smallestSparkRadius
                + (Self.largestSparkRadius - Self.smallestSparkRadius) * CGFloat(Spark.scatter(index, salt: 1))
            let edge = index.isMultiple(of: 2) ? barTop : barTop + Self.barHeight
            return Spark(
                center: CGPoint(x: radius + (row.width - radius * 2) * CGFloat(Spark.scatter(index, salt: 0)), y: edge),
                radius: radius,
                phase: Spark.scatter(index, salt: 2)
            )
        }
    }
}
