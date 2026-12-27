import SwiftUI

struct BoardDot: Hashable {
    let position: FretPosition
    let label: String
    let isRoot: Bool
}

struct ToolboxBoardView: View {
    let instrument: Instrument
    let dots: [BoardDot]
    var mutedStrings: Set<Int> = []
    let spokenSummary: String
    var onTap: (() -> Void)? = nil

    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.handedness) private var handedness

    private enum Style {
        static let longestNeckInFrets = 15
        static let minimumBoardHeight: CGFloat = 96
        static let largestDot: CGFloat = 26
        static let dotShareOfStringGap: CGFloat = 0.9
        static let dotShareOfFretGap: CGFloat = 0.82
        static let labelShareOfDot: CGFloat = 0.5
        static let labelFitScale = 0.55
        static let dotRing: CGFloat = 2
        static let toneRingOpacity = 0.5
        static let mutedMarkShareOfDot: CGFloat = 0.6
        static let numberedFrets = [3, 5, 7, 9, 12, 15]
        static let fretNumberHeight: CGFloat = 14
    }

    static func fretCount(for instrument: Instrument) -> Int {
        min(instrument.fretCount, Style.longestNeckInFrets)
    }

    private var fretCount: Int { Self.fretCount(for: instrument) }

    var body: some View {
        VStack(spacing: Spacing.hairline) {
            FretboardView(
                onTap: onTap.map { hear in { _ in hear() } },
                minHeight: Style.minimumBoardHeight,
                instrument: instrument,
                fretCount: fretCount
            )
            .overlay {
                GeometryReader { proxy in
                    let geo = geometry(in: proxy.size)
                    ZStack {
                        ForEach(mutedStrings.sorted(), id: \.self) { string in
                            mutedMark(geo, string: string)
                        }
                        ForEach(dots, id: \.self) { dot in
                            marker(geo, dot: dot)
                        }
                    }
                }
                .allowsHitTesting(false)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Fretboard")
            .accessibilityValue(spokenSummary)
            .accessibilityAddTraits(onTap == nil ? [] : .isButton)
            .accessibilityAction { onTap?() }
            fretNumbers
        }
    }

    private func geometry(in size: CGSize) -> FretboardGeometry {
        FretboardGeometry(size: size, stringCount: instrument.stringCount, fretCount: fretCount, handedness: handedness)
    }

    private func dotSize(_ geo: FretboardGeometry) -> CGFloat {
        let stringGap = geo.stringY(1)
        let fretGap = abs(geo.fretWireX(1) - geo.fretWireX(0))
        return min(Style.largestDot, stringGap * Style.dotShareOfStringGap, fretGap * Style.dotShareOfFretGap)
    }

    private func marker(_ geo: FretboardGeometry, dot: BoardDot) -> some View {
        let size = dotSize(geo)
        return Circle()
            .fill(dot.isRoot ? activeStyle.marker.fill : Palette.bone)
            .overlay {
                Circle().strokeBorder(
                    dot.isRoot ? Palette.onAccent : Palette.rosewoodDark.opacity(Style.toneRingOpacity),
                    lineWidth: Style.dotRing
                )
            }
            .overlay {
                Text(dot.label)
                    .font(.system(size: size * Style.labelShareOfDot, weight: .heavy, design: .rounded))
                    .foregroundStyle(dot.isRoot ? Palette.onAccent : Palette.rosewoodDark)
                    .lineLimit(1)
                    .minimumScaleFactor(Style.labelFitScale)
                    .padding(.horizontal, Style.dotRing)
            }
            .frame(width: size, height: size)
            .position(geo.point(string: dot.position.string, fret: dot.position.fret))
    }

    private func mutedMark(_ geo: FretboardGeometry, string: Int) -> some View {
        Image(systemName: "xmark")
            .font(.system(size: dotSize(geo) * Style.mutedMarkShareOfDot, weight: .heavy))
            .foregroundStyle(activeStyle.fretboard.nut)
            .position(geo.point(string: string, fret: 0))
    }

    private var fretNumbers: some View {
        GeometryReader { proxy in
            let geo = geometry(in: proxy.size)
            ForEach(Style.numberedFrets.filter { $0 <= fretCount }, id: \.self) { fret in
                Text("\(fret)")
                    .font(Typeface.eyebrow)
                    .foregroundStyle(Palette.inkSoft)
                    .position(x: geo.point(string: 1, fret: fret).x, y: proxy.size.height / 2)
            }
        }
        .frame(height: Style.fretNumberHeight)
        .accessibilityHidden(true)
    }
}
