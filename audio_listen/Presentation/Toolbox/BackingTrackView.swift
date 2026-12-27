import SwiftUI

struct BackingTrackView: View {
    let instrument: Instrument
    let store: SavedProgressionStore

    @StateObject private var session: BackingTrackSession
    @EnvironmentObject private var notation: NotationSettings
    @State private var key = Key(tonic: .c, mode: .major)
    @State private var steps = CommonProgressions.major[0].steps
    @State private var chosenID = CommonProgressions.major[0].id
    @State private var saved: [SavedProgression] = []
    @State private var usesPentatonic = true
    @State private var problem: String?

    private static let chordsChipMaxWidth: CGFloat = 250
    private static let scaleChoiceWidth: CGFloat = 230
    private static let tempoWidth: CGFloat = 78
    private static let clickSwitchWidth: CGFloat = 120
    private static let beatDotSize: CGFloat = 12
    private static let savedIDPrefix = "saved-"

    init(instrument: Instrument, store: SavedProgressionStore, session: BackingTrackSession) {
        self.instrument = instrument
        self.store = store
        _session = StateObject(wrappedValue: session)
    }

    private var chordNames: [String] { steps.map { ChordNaming.displayName(step: $0, tonic: key.tonic) } }
    private var scale: Scale { ScaleNotes.matching(key: key, pentatonic: usesPentatonic) }

    private var soundedChords: [[Int]] {
        steps.compactMap { step in
            step.chord(in: key).map { ChordSound.midiNumbers(root: $0.root, quality: $0.quality) }
        }
    }

    private var choices: [ToolboxMenuChip<String>.Option] {
        saved.map { ToolboxMenuChip.Option(value: Self.savedIDPrefix + $0.id.uuidString, label: $0.name) }
            + CommonProgressions.suggestions(for: key.mode).map { ToolboxMenuChip.Option(value: $0.id, label: $0.name) }
    }

    private var scaleCaption: String {
        let names = ScaleNotes.noteNames(root: key.tonic, scale: scale).map { $0.displayName(style: notation.style) }
        return "Play along in \(key.tonic.displayName(style: notation.style)) \(scale.name.lowercased()): \(names.joined(separator: " "))"
    }

    private var dots: [BoardDot] {
        let lastFret = ToolboxBoardView.fretCount(for: instrument)
        return ScaleNotes.acrossNeck(root: key.tonic, scale: scale, instrument: instrument, frets: 0...lastFret)
            .map { BoardDot(neckNote: $0, style: notation.style) }
    }

    var body: some View {
        ToolboxScreen(title: ToolboxTool.backingTrack.title) {
            ToolboxMenuChip(title: "Chords", options: choices, selection: $chosenID)
                .frame(maxWidth: Self.chordsChipMaxWidth)
            KeyMenuChip(key: $key)
        } content: {
            transportRow
            tempoRow
            ToolboxBoardView(instrument: instrument, dots: dots, spokenSummary: scaleCaption)
            Text(problem ?? session.audioProblem ?? scaleCaption)
                .font(Typeface.caption)
                .foregroundStyle(problem == nil && session.audioProblem == nil ? Palette.ink : Palette.accent)
                .lineLimit(1)
                .minimumScaleFactor(Typeface.tightFitScale)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .onAppear(perform: loadSaved)
        .onDisappear { session.stop() }
        .onChange(of: chosenID) { _, _ in applyChoice() }
        .onChange(of: key.mode) { _, mode in keepChoiceOffered(in: mode) }
        .onChange(of: soundedChords) { _, chords in
            if session.isPlaying { session.start(chords: chords) }
        }
    }

    private var transportRow: some View {
        HStack(spacing: Spacing.small) {
            ScrollView(.horizontal) {
                HStack(spacing: Spacing.small) {
                    ForEach(Array(chordNames.enumerated()), id: \.offset) { index, name in
                        ChordChip(name: name, emphasis: session.position?.chordIndex == index ? .sounding : .plain)
                            .accessibilityLabel("Bar \(index + 1), \(name)")
                            .accessibilityAddTraits(session.position?.chordIndex == index ? .isSelected : [])
                    }
                }
                .padding(.vertical, Sizing.cutDepth)
            }
            .scrollIndicators(.hidden)
            beatDots
            Button(action: togglePlayback) {
                Label(session.isPlaying ? "Stop" : "Play", systemImage: session.isPlaying ? "stop.fill" : "play.fill")
            }
            .buttonStyle(.sticker)
        }
    }

    private var beatDots: some View {
        HStack(spacing: Spacing.xSmall) {
            ForEach(0..<BackingTrackRun.beatsPerBar, id: \.self) { beat in
                Circle()
                    .fill(session.position?.beat == beat ? Palette.accent : Palette.inkFaint)
                    .frame(width: Self.beatDotSize, height: Self.beatDotSize)
            }
        }
        .padding(.horizontal, Spacing.medium)
        .frame(height: Sizing.tapTarget)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Beat")
        .accessibilityValue(session.position.map { "\($0.beat + 1) of \(BackingTrackRun.beatsPerBar)" } ?? "Stopped")
    }

    private var tempoRow: some View {
        HStack(spacing: Spacing.medium) {
            HStack(spacing: Spacing.small) {
                Slider(
                    value: Binding(get: { Double(session.tempo) }, set: { session.setTempo(Int($0.rounded())) }),
                    in: Double(BackingTrackRun.tempoRange.lowerBound)...Double(BackingTrackRun.tempoRange.upperBound),
                    step: 1
                )
                .tint(Palette.accent)
                .accessibilityLabel("Tempo")
                .accessibilityValue("\(session.tempo) beats a minute")
                Text("\(session.tempo) BPM")
                    .font(Typeface.control)
                    .monospacedDigit()
                    .foregroundStyle(Palette.ink)
                    .frame(width: Self.tempoWidth, alignment: .trailing)
            }
            Toggle("Click", isOn: $session.clickEnabled)
                .font(Typeface.control)
                .foregroundStyle(Palette.ink)
                .tint(Palette.accent)
                .frame(width: Self.clickSwitchWidth)
            ChoiceChips(
                options: [ChoiceChips.Option(value: true, title: "Pentatonic"), ChoiceChips.Option(value: false, title: "Full scale")],
                selection: $usesPentatonic
            )
            .frame(width: Self.scaleChoiceWidth)
        }
        .padding(.horizontal, Spacing.medium)
        .frame(height: Sizing.tapTarget + Spacing.small)
        .paperPanel(cornerRadius: (Sizing.tapTarget + Spacing.small) / 2)
    }

    private func togglePlayback() {
        if session.isPlaying {
            session.stop()
        } else {
            session.start(chords: soundedChords)
        }
    }

    private func loadSaved() {
        do {
            saved = try store.load()
            if let first = saved.first {
                chosenID = Self.savedIDPrefix + first.id.uuidString
            }
        } catch {
            problem = "Saved progressions could not be read: \(error.localizedDescription)"
        }
    }

    private func applyChoice() {
        if let chosen = saved.first(where: { Self.savedIDPrefix + $0.id.uuidString == chosenID }) {
            key = chosen.key
            steps = chosen.steps
        } else if let chosen = CommonProgressions.suggestions(for: key.mode).first(where: { $0.id == chosenID }) {
            steps = chosen.steps
        }
    }

    private func keepChoiceOffered(in mode: Mode) {
        guard !choices.contains(where: { $0.value == chosenID }) else { return }
        chosenID = CommonProgressions.suggestions(for: mode)[0].id
    }
}
