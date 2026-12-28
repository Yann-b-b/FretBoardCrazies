import SwiftUI

extension Palette {
    private struct PaceStop {
        let red: Double
        let green: Double
        let blue: Double

        var colour: Color { Color(red: red, green: green, blue: blue) }

        func blended(with other: PaceStop, share: Double) -> PaceStop {
            PaceStop(
                red: red + (other.red - red) * share,
                green: green + (other.green - green) * share,
                blue: blue + (other.blue - blue) * share
            )
        }
    }

    private static let paceStops = [
        PaceStop(red: 0.36, green: 0.62, blue: 0.94),
        PaceStop(red: 0.99, green: 0.90, blue: 0.60),
        PaceStop(red: 0.95, green: 0.34, blue: 0.14)
    ]

    static let paceGradient = LinearGradient(colors: paceStops.map(\.colour), startPoint: .leading, endPoint: .trailing)
    static let paceOutline = Color.black.opacity(0.45)

    static func pace(_ pace: Double) -> Color {
        let position = min(max(pace, 0), 1) * Double(paceStops.count - 1)
        let lowerIndex = min(Int(position), paceStops.count - 2)
        return paceStops[lowerIndex].blended(with: paceStops[lowerIndex + 1], share: position - Double(lowerIndex)).colour
    }
}

struct PaceDot: View {
    let pace: Double
    let isMastered: Bool
    let size: CGFloat

    private static let slowestDotScale = 0.7
    private static let outlineWidth: CGFloat = 1
    private static let masteredRingWidth: CGFloat = 2.5
    private static let masteredRingGap: CGFloat = 1.5

    private var diameter: CGFloat {
        size * (Self.slowestDotScale + (1 - Self.slowestDotScale) * min(max(pace, 0), 1))
    }

    var body: some View {
        Circle()
            .fill(Palette.pace(pace))
            .overlay { Circle().strokeBorder(Palette.paceOutline, lineWidth: Self.outlineWidth) }
            .frame(width: diameter, height: diameter)
            .padding(isMastered ? Self.masteredRingWidth + Self.masteredRingGap : 0)
            .overlay {
                if isMastered {
                    Circle().strokeBorder(Palette.jade, lineWidth: Self.masteredRingWidth)
                }
            }
    }
}

struct PaceLegend: View {
    private static let barWidth: CGFloat = 96
    private static let barHeight: CGFloat = 10

    var body: some View {
        HStack(spacing: Spacing.small) {
            Text("Slower")
                .eyebrowStyle()
            Capsule()
                .fill(Palette.paceGradient)
                .overlay { Capsule().strokeBorder(Palette.paceOutline, lineWidth: 1) }
                .frame(width: Self.barWidth, height: Self.barHeight)
            Text("Faster")
                .eyebrowStyle()
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Dot colour and size show answer speed, from slower in blue and small to faster in orange and large")
    }
}
