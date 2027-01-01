import SwiftUI

struct CircleOfFifthsWheel: View {
    let root: NoteName
    let found: NoteName?
    let interval: Interval

    @EnvironmentObject private var notation: NotationSettings

    static let identifier = "circle-of-fifths"
    private static let chipSize: CGFloat = 26
    private static let hintWidthShare: CGFloat = 0.5

    var body: some View {
        GeometryReader { proxy in
            let diameter = min(proxy.size.width, proxy.size.height)
            let radius = (diameter - Self.chipSize) / 2
            ZStack {
                Circle()
                    .stroke(Palette.inkSoft.opacity(0.35), lineWidth: 1)
                    .frame(width: radius * 2, height: radius * 2)
                VStack(spacing: 0) {
                    Text(interval.name)
                        .font(Typeface.eyebrow)
                        .foregroundStyle(Palette.ink)
                    Text(interval.wayRoundTheCircleOfFifths)
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                }
                .multilineTextAlignment(.center)
                .minimumScaleFactor(Typeface.tightFitScale)
                .frame(width: diameter * Self.hintWidthShare)
                ForEach(Array(CircleOfFifths.noteNames.enumerated()), id: \.element) { step, name in
                    let angle = Angle.degrees(Double(step) * 360 / Double(CircleOfFifths.noteNames.count) - 90)
                    chip(for: name, atStep: step)
                        .offset(x: radius * cos(angle.radians), y: radius * sin(angle.radians))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier(Self.identifier)
        .accessibilityLabel("Circle of fifths from \(root.displayName(style: notation.style))")
        .accessibilityValue("A \(interval.name) is \(interval.wayRoundTheCircleOfFifths)")
    }

    private func chip(for name: NoteName, atStep step: Int) -> some View {
        let isRoot = name == root
        let isFound = name == found
        return Text(CircleOfFifths.displayName(atStep: step, style: notation.style))
            .font(Typeface.eyebrow)
            .foregroundStyle(isRoot || isFound ? Palette.onAccent : Palette.ink)
            .minimumScaleFactor(Typeface.tightFitScale)
            .lineLimit(1)
            .frame(width: Self.chipSize, height: Self.chipSize)
            .background {
                Circle().fill(isFound ? Palette.jade : isRoot ? Palette.accent : Palette.paper)
            }
    }
}
