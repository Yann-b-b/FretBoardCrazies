import SwiftUI

struct ScaleExplorerView: View {
    enum Layout {
        case wholeNeck, onePosition
    }

    let instrument: Instrument

    @EnvironmentObject private var notation: NotationSettings
    @State private var root = NoteName.c
    @State private var scaleId = Scales.major.id
    @State private var layout = Layout.wholeNeck
    @State private var positionIndex = 0

    private static let layoutChoiceWidth: CGFloat = 270

    private var scale: Scale { Scales.byId(scaleId) ?? Scales.major }
    private var lastFret: Int { ToolboxBoardView.fretCount(for: instrument) }
    private var scaleName: String { "\(root.displayName(style: notation.style)) \(scale.name.lowercased())" }

    private var positions: [ClosedRange<Int>] {
        ScaleNotes.positionWindows(root: root, scale: scale, instrument: instrument, lastFret: lastFret)
    }

    private var shownPosition: ClosedRange<Int>? {
        layout == .onePosition && positions.indices.contains(positionIndex) ? positions[positionIndex] : nil
    }

    private var dots: [BoardDot] {
        ScaleNotes.acrossNeck(root: root, scale: scale, instrument: instrument, frets: shownPosition ?? 0...lastFret)
            .map { BoardDot(neckNote: $0, style: notation.style) }
    }

    private var caption: String {
        let names = ScaleNotes.noteNames(root: root, scale: scale).map { $0.displayName(style: notation.style) }
        return "\(scaleName): \(names.joined(separator: " "))"
    }

    var body: some View {
        ToolboxScreen(title: ToolboxTool.scaleExplorer.title) {
            ToolboxMenuChip(title: "Root", options: NoteName.menuOptions(style: notation.style), selection: $root)
            ToolboxMenuChip(
                title: "Scale",
                options: Scales.all.map { ToolboxMenuChip.Option(value: $0.id, label: $0.name) },
                selection: $scaleId
            )
        } content: {
            ToolboxBoardView(instrument: instrument, dots: dots, spokenSummary: caption)
            HStack(spacing: Spacing.small) {
                ChoiceChips(
                    options: [
                        ChoiceChips.Option(value: Layout.wholeNeck, title: "Whole neck"),
                        ChoiceChips.Option(value: Layout.onePosition, title: "One position")
                    ],
                    selection: $layout
                )
                .frame(width: Self.layoutChoiceWidth)
                if let shownPosition {
                    positionStepper(shownPosition)
                } else {
                    ToolboxCaption(text: caption)
                }
                Spacer(minLength: 0)
            }
        }
        .onChange(of: scaleId) { _, _ in positionIndex = 0 }
    }

    private func positionStepper(_ frets: ClosedRange<Int>) -> some View {
        HStack(spacing: Spacing.small) {
            ToolboxIconButton(systemImage: "chevron.left", label: "Previous position") { step(by: -1) }
            ToolboxCaption(text: "Position \(positionIndex + 1) of \(positions.count) · frets \(frets.lowerBound)–\(frets.upperBound)")
            ToolboxIconButton(systemImage: "chevron.right", label: "Next position") { step(by: 1) }
        }
    }

    private func step(by offset: Int) {
        positionIndex = (positionIndex + offset + positions.count) % positions.count
    }
}
