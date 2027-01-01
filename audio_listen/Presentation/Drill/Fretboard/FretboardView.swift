import SwiftUI

struct FretboardView: View {
    var highlightedString: Int? = nil
    var highlightedPosition: FretPosition? = nil
    var revealLabel: String? = nil
    var foundPositions: [FretPosition] = []
    var foundLabel: String? = nil
    var heatmap: [DrillItemKey: MasteryLevel] = [:]
    var namesHeatmapNotes = false
    var paces: [DrillItemKey: Double] = [:]
    var onTap: ((FretPosition) -> Void)? = nil
    var wrongPosition: FretPosition? = nil
    var minHeight: CGFloat = 220
    var instrument: Instrument = Instruments.guitar

    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.handedness) private var handedness
    @EnvironmentObject private var notation: NotationSettings

    private enum Style {
        static let nutWidth: CGFloat = 5
        static let fretWidth: CGFloat = 2
        static let thinnestString: CGFloat = 1
        static let stringGrowth: CGFloat = 0.35
        static let glowWidth: CGFloat = 4
        static let glowRadius: CGFloat = 6
        static let inlaySize: CGFloat = 11
        static let starInlaySize: CGFloat = 14
        static let heatmapDotSize: CGFloat = 15
        static let paceDotSize: CGFloat = 17
        static let markerSize: CGFloat = 26
        static let markerRing: CGFloat = 2.5
        static let singleInlayFrets = [3, 5, 7, 9, 15]
        static let octaveFret = 12
    }

    private var look: FretboardLook { activeStyle.fretboard }
    private var stringCount: Int { instrument.stringCount }
    var fretCount = 12

    var body: some View {
        GeometryReader { proxy in
            let geo = FretboardGeometry(size: proxy.size, stringCount: stringCount, fretCount: fretCount, handedness: handedness)
            ZStack {
                inlayDots(geo)
                fretLines(geo)
                stringLines(geo)
                if let string = highlightedString {
                    stringGlow(geo, string: string)
                }
                heatmapDots(geo)
                ForEach(foundPositions, id: \.self) { position in
                    marker(geo, position: position, fill: activeStyle.marker.fill, label: foundLabel)
                        .transition(.scale.combined(with: .opacity))
                }
                if let position = highlightedPosition {
                    marker(geo, position: position, fill: activeStyle.marker.fill, label: revealLabel)
                        .transition(.scale.combined(with: .opacity))
                }
                if let position = wrongPosition {
                    marker(geo, position: position, fill: Palette.miss, label: nil)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(Motion.bouncy, value: highlightedPosition)
            .animation(Motion.bouncy, value: wrongPosition)
            .animation(Motion.bouncy, value: foundPositions)
            .modifier(TapToFret(geo: geo, onTap: onTap))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Fretboard")
        .accessibilityIdentifier("fretboard")
        .frame(minHeight: minHeight)
        .background(
            LinearGradient(colors: [look.boardTop, look.boardBottom], startPoint: .top, endPoint: .bottom)
        )
        .clipShape(.rect(cornerRadius: Radius.fretboard))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.fretboard)
                .strokeBorder(look.edge, lineWidth: Sizing.panelBorder)
        }
        .cutShadow()
    }

    private func fretLines(_ geo: FretboardGeometry) -> some View {
        ForEach(0...fretCount, id: \.self) { fret in
            let isNut = fret == 0
            let x = geo.fretWireX(fret)
            Path { p in
                p.move(to: CGPoint(x: x, y: geo.stringY(1)))
                p.addLine(to: CGPoint(x: x, y: geo.stringY(lastStringCrossing(fret: fret))))
            }
            .stroke(
                isNut ? look.nut : look.fret,
                style: StrokeStyle(lineWidth: isNut ? Style.nutWidth : Style.fretWidth, lineCap: .round)
            )
        }
    }

    private func stringLines(_ geo: FretboardGeometry) -> some View {
        ForEach(1...stringCount, id: \.self) { string in
            stringPath(geo, string: string)
                .stroke(
                    look.string,
                    lineWidth: Style.thinnestString + CGFloat(higherPitchedStringCount(than: string)) * Style.stringGrowth
                )
        }
    }

    private func stringPath(_ geo: FretboardGeometry, string: Int) -> Path {
        Path { p in
            p.move(to: CGPoint(x: geo.stringStartX(startFret: instrument.strings[string - 1].startFret), y: geo.stringY(string)))
            p.addLine(to: CGPoint(x: geo.bodyEdgeX, y: geo.stringY(string)))
        }
    }

    private func lastStringCrossing(fret: Int) -> Int {
        instrument.strings.lastIndex { $0.startFret <= fret + 1 }.map { $0 + 1 } ?? stringCount
    }

    private func higherPitchedStringCount(than string: Int) -> Int {
        let pitch = instrument.strings[string - 1].openNote.midiNumber
        return instrument.strings.count { $0.openNote.midiNumber > pitch }
    }

    private func inlayDots(_ geo: FretboardGeometry) -> some View {
        ZStack {
            ForEach(Style.singleInlayFrets.filter { $0 <= fretCount }, id: \.self) { fret in
                inlay.position(x: geo.point(string: 1, fret: fret).x, y: geo.inlayCentreY)
            }
            ForEach(geo.octaveInlayYs, id: \.self) { y in
                inlay.position(x: geo.point(string: 1, fret: Style.octaveFret).x, y: y)
            }
        }
    }

    @ViewBuilder
    private var inlay: some View {
        switch look.inlayShape {
        case .dot:
            Circle()
                .fill(look.inlay)
                .frame(width: Style.inlaySize, height: Style.inlaySize)
        case .star:
            Image(systemName: "star.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(look.inlay)
                .frame(width: Style.starInlaySize, height: Style.starInlaySize)
        }
    }

    private func stringGlow(_ geo: FretboardGeometry, string: Int) -> some View {
        stringPath(geo, string: string)
            .stroke(look.stringGlow, style: StrokeStyle(lineWidth: Style.glowWidth, lineCap: .round))
            .shadow(color: look.stringGlow, radius: Style.glowRadius)
    }

    @ViewBuilder
    private func heatmapDots(_ geo: FretboardGeometry) -> some View {
        ForEach(Array(heatmap.keys), id: \.self) { key in
            if let fret = fret(for: key), let level = heatmap[key] {
                Group {
                    if namesHeatmapNotes {
                        NamedNoteDot(name: key.noteName.displayName(style: notation.style), level: level, size: Style.markerSize)
                    } else if let pace = paces[key], level != .unseen {
                        PaceDot(pace: pace, isMastered: level == .mastered, size: Style.paceDotSize)
                    } else {
                        MasteryDot(level: level, size: Style.heatmapDotSize, unseenColour: look.unseenDot)
                    }
                }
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
    var unseenColour = FretboardLook.rosewood.unseenDot

    private static let unseenRingWidth: CGFloat = 1.5

    var body: some View {
        switch level {
        case .unseen:
            Circle()
                .strokeBorder(unseenColour, lineWidth: Self.unseenRingWidth)
                .frame(width: size, height: size)
        case .learning:
            Circle().fill(Palette.amber).frame(width: size, height: size)
        case .mastered:
            Circle().fill(Palette.jade).frame(width: size, height: size)
        }
    }
}

struct NamedNoteDot: View {
    let name: String
    let level: MasteryLevel
    let size: CGFloat

    private static let ringWidth: CGFloat = 2

    private var fill: Color {
        switch level {
        case .unseen: Palette.rosewoodLight
        case .learning: Palette.amber
        case .mastered: Palette.jade
        }
    }

    var body: some View {
        Circle()
            .fill(fill)
            .overlay { Circle().strokeBorder(Palette.onAccent, lineWidth: Self.ringWidth) }
            .overlay {
                Text(name)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.onAccent)
                    .lineLimit(1)
                    .minimumScaleFactor(Typeface.tightFitScale)
            }
            .frame(width: size, height: size)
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
