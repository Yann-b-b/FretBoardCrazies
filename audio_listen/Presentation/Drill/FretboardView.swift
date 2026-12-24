import SwiftUI

struct FretboardView: View {
    var highlightedString: Int? = nil
    var highlightedPosition: FretPosition? = nil
    var revealLabel: String? = nil
    var heatmap: [DrillItemKey: MasteryLevel] = [:]
    var onTap: ((FretPosition) -> Void)? = nil
    var wrongPosition: FretPosition? = nil
    var minHeight: CGFloat = 220
    var instrument: Instrument = Instruments.guitar

    private enum Style {
        static let nutWidth: CGFloat = 5
        static let fretWidth: CGFloat = 2
        static let fretOpacity = 0.75
        static let thinnestString: CGFloat = 1
        static let stringGrowth: CGFloat = 0.35
        static let stringOpacity = 0.8
        static let glowWidth: CGFloat = 4
        static let glowRadius: CGFloat = 6
        static let inlaySize: CGFloat = 11
        static let inlayOpacity = 0.5
        static let heatmapDotSize: CGFloat = 15
        static let markerSize: CGFloat = 26
        static let markerRing: CGFloat = 2.5
        static let singleInlayFrets = [3, 5, 7, 9]
        static let octaveFret = 12
    }

    private var stringCount: Int { instrument.stringCount }
    private let fretCount = 12

    var body: some View {
        GeometryReader { proxy in
            let geo = FretboardGeometry(size: proxy.size, stringCount: stringCount, fretCount: fretCount)
            ZStack {
                inlayDots(geo)
                fretLines(geo)
                stringLines(geo)
                if let string = highlightedString {
                    stringGlow(geo, string: string)
                }
                heatmapDots(geo)
                if let position = highlightedPosition {
                    marker(geo, position: position, fill: Palette.accent, label: revealLabel)
                        .transition(.scale.combined(with: .opacity))
                }
                if let position = wrongPosition {
                    marker(geo, position: position, fill: Palette.miss, label: nil)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(Motion.bouncy, value: highlightedPosition)
            .animation(Motion.bouncy, value: wrongPosition)
            .modifier(TapToFret(geo: geo, onTap: onTap))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Fretboard")
        .accessibilityIdentifier("fretboard")
        .frame(minHeight: minHeight)
        .background(
            LinearGradient(colors: [Palette.rosewoodLight, Palette.rosewoodDark], startPoint: .top, endPoint: .bottom)
        )
        .clipShape(.rect(cornerRadius: Radius.fretboard))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.fretboard)
                .strokeBorder(Palette.bone.opacity(Style.inlayOpacity), lineWidth: Sizing.panelBorder)
        }
        .cutShadow()
    }

    private func fretLines(_ geo: FretboardGeometry) -> some View {
        ForEach(0...fretCount, id: \.self) { fret in
            let isNut = fret == 0
            let x = geo.size.width / CGFloat(fretCount + 1) * CGFloat(fret + 1)
            Path { p in
                p.move(to: CGPoint(x: x, y: geo.stringY(1)))
                p.addLine(to: CGPoint(x: x, y: geo.stringY(lastStringCrossing(fret: fret))))
            }
            .stroke(
                isNut ? Palette.bone : Palette.brass.opacity(Style.fretOpacity),
                style: StrokeStyle(lineWidth: isNut ? Style.nutWidth : Style.fretWidth, lineCap: .round)
            )
        }
    }

    private func stringLines(_ geo: FretboardGeometry) -> some View {
        ForEach(1...stringCount, id: \.self) { string in
            stringPath(geo, string: string)
                .stroke(
                    Palette.steel.opacity(Style.stringOpacity),
                    lineWidth: Style.thinnestString + CGFloat(higherPitchedStringCount(than: string)) * Style.stringGrowth
                )
        }
    }

    private func stringPath(_ geo: FretboardGeometry, string: Int) -> Path {
        Path { p in
            p.move(to: CGPoint(x: stringStartX(geo, string: string), y: geo.stringY(string)))
            p.addLine(to: CGPoint(x: geo.size.width, y: geo.stringY(string)))
        }
    }

    private func lastStringCrossing(fret: Int) -> Int {
        instrument.strings.lastIndex { $0.startFret <= fret + 1 }.map { $0 + 1 } ?? stringCount
    }

    private func higherPitchedStringCount(than string: Int) -> Int {
        let pitch = instrument.strings[string - 1].openNote.midiNumber
        return instrument.strings.count { $0.openNote.midiNumber > pitch }
    }

    private func stringStartX(_ geo: FretboardGeometry, string: Int) -> CGFloat {
        let startFret = instrument.strings[string - 1].startFret
        return geo.size.width / CGFloat(fretCount + 1) * CGFloat(startFret)
    }

    private func inlayDots(_ geo: FretboardGeometry) -> some View {
        let centerY = geo.size.height / 2
        let stringSpacing = geo.stringY(1)
        return ZStack {
            ForEach(Style.singleInlayFrets, id: \.self) { fret in
                inlay.position(x: geo.point(string: 1, fret: fret).x, y: centerY)
            }
            ForEach([centerY - stringSpacing, centerY + stringSpacing], id: \.self) { y in
                inlay.position(x: geo.point(string: 1, fret: Style.octaveFret).x, y: y)
            }
        }
    }

    private var inlay: some View {
        Circle()
            .fill(Palette.pearl.opacity(Style.inlayOpacity))
            .frame(width: Style.inlaySize, height: Style.inlaySize)
    }

    private func stringGlow(_ geo: FretboardGeometry, string: Int) -> some View {
        stringPath(geo, string: string)
            .stroke(Palette.gold, style: StrokeStyle(lineWidth: Style.glowWidth, lineCap: .round))
            .shadow(color: Palette.gold, radius: Style.glowRadius)
    }

    @ViewBuilder
    private func heatmapDots(_ geo: FretboardGeometry) -> some View {
        ForEach(Array(heatmap.keys), id: \.self) { key in
            if let fret = fret(for: key), let level = heatmap[key] {
                MasteryDot(level: level, size: Style.heatmapDotSize)
                    .position(geo.point(string: key.string, fret: fret))
            }
        }
    }

    private func fret(for key: DrillItemKey) -> Int? {
        for fret in 0...fretCount where instrument.note(at: key.string, fret: fret)?.name == key.noteName {
            return fret
        }
        return nil
    }

    private func marker(_ geo: FretboardGeometry, position: FretPosition, fill: Color, label: String?) -> some View {
        Circle()
            .fill(fill)
            .overlay { Circle().strokeBorder(Palette.onAccent, lineWidth: Style.markerRing) }
            .overlay {
                if let label {
                    Text(label)
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.onAccent)
                        .minimumScaleFactor(Typeface.tightFitScale)
                }
            }
            .frame(width: Style.markerSize, height: Style.markerSize)
            .position(geo.point(string: position.string, fret: position.fret))
    }
}

struct MasteryDot: View {
    let level: MasteryLevel
    let size: CGFloat

    private static let unseenOpacity = 0.45
    private static let unseenRingWidth: CGFloat = 1.5

    var body: some View {
        switch level {
        case .unseen:
            Circle()
                .strokeBorder(Palette.pearl.opacity(Self.unseenOpacity), lineWidth: Self.unseenRingWidth)
                .frame(width: size, height: size)
        case .learning:
            Circle().fill(Palette.amber).frame(width: size, height: size)
        case .mastered:
            Circle().fill(Palette.jade).frame(width: size, height: size)
        }
    }
}

private struct TapToFret: ViewModifier {
    let geo: FretboardGeometry
    let onTap: ((FretPosition) -> Void)?

    func body(content: Content) -> some View {
        if let onTap {
            content
                .contentShape(.rect)
                .gesture(
                    DragGesture(minimumDistance: 0).onEnded { value in
                        if let position = geo.hitTest(point: value.location) {
                            onTap(position)
                        }
                    }
                )
        } else {
            content
        }
    }
}

#Preview {
    FretboardView(highlightedPosition: FretPosition(string: 6, fret: 1), revealLabel: "")
        .padding()
}
