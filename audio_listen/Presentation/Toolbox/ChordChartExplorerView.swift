import SwiftUI

struct ChordChartExplorerView: View {
    let instrument: Instrument
    let player: ChordAudioPlaying

    @EnvironmentObject private var notation: NotationSettings
    @State private var root = NoteName.c
    @State private var qualityId = ChordQualities.major.id
    @State private var shape = 0
    @State private var audioProblem: String?

    private static let shapeChoiceWidth: CGFloat = 230

    private var quality: ChordQuality { ChordQualities.byId(qualityId) ?? ChordQualities.major }
    private var shapes: [Voicing] { Voicings.suit(instrument) ? Voicings.chartVoicings(qualityId: qualityId) : [] }
    private var chordName: String { "\(root.displayName(style: notation.style)) \(quality.name.lowercased())" }

    private var noteNames: [String] {
        NeckNotes.noteNames(root: root, intervals: quality.formula).map { $0.displayName(style: notation.style) }
    }

    private var drawing: ChordDrawing {
        ChordDrawing.preferred(root: root, quality: quality, shape: shape, instrument: instrument, style: notation.style)
    }

    private var caption: String {
        let spelled = "\(chordName): \(noteNames.joined(separator: " "))"
        guard let rootFret = drawing.rootFret else {
            return "\(spelled). Fingered shapes need a guitar in standard tuning, so this is every one of those notes on the \(instrument.name.lowercased())."
        }
        return "\(spelled) · root at fret \(rootFret)"
    }

    var body: some View {
        let drawing = drawing
        ToolboxScreen(title: ToolboxTool.chordChart.title) {
            ToolboxMenuChip(title: "Root", options: NoteName.menuOptions(style: notation.style), selection: $root)
            ToolboxMenuChip(
                title: "Type",
                options: (ChordQualities.triads + ChordQualities.all).map { ToolboxMenuChip.Option(value: $0.id, label: $0.name) },
                selection: $qualityId
            )
        } content: {
            ToolboxBoardView(
                instrument: instrument,
                dots: drawing.dots,
                mutedStrings: drawing.mutedStrings,
                spokenSummary: caption,
                onTap: hear
            )
            HStack(spacing: Spacing.small) {
                if shapes.count > 1 {
                    ChoiceChips(
                        options: shapes.indices.map { ChoiceChips.Option(value: $0, title: "\(shapes[$0].rootString.label) root") },
                        selection: $shape
                    )
                    .frame(width: Self.shapeChoiceWidth)
                }
                ToolboxCaption(text: caption)
                Spacer(minLength: 0)
                Button(action: hear) {
                    Label("Hear it", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(.sticker)
            }
            if let audioProblem {
                ToolboxProblemLine(text: audioProblem)
            }
        }
        .onChange(of: qualityId) { _, _ in shape = 0 }
    }

    private func hear() {
        do {
            try player.prepare()
            audioProblem = nil
            player.play(midiNumbers: drawing.midiNumbers)
        } catch {
            audioProblem = "Sound could not start: \(error.localizedDescription)"
        }
    }
}
