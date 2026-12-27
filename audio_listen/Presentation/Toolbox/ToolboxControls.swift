import SwiftUI

struct ToolboxScreen<Controls: View, Content: View>: View {
    let title: String
    @ViewBuilder let controls: Controls
    @ViewBuilder let content: Content

    @Environment(\.leaveToolboxTool) private var leaveTool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                if let leaveTool {
                    ToolboxIconButton(systemImage: "chevron.left", label: "Back to the Toolbox", action: leaveTool)
                }
                Text(title)
                    .screenTitleStyle()
                    .layoutPriority(1)
                Spacer(minLength: 0)
                controls
            }
            content
        }
        .padding(.horizontal, Spacing.medium)
        .padding(.vertical, Spacing.small)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct ToolboxMenuChip<Value: Hashable>: View {
    struct Option {
        let value: Value
        let label: String
    }

    let title: String
    let options: [Option]
    @Binding var selection: Value

    var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                ForEach(options, id: \.value) { Text($0.label).tag($0.value) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            SetupChip(title: title, value: options.first { $0.value == selection }?.label ?? "")
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selection)
    }
}

struct KeyMenuChip: View {
    @Binding var key: Key

    @EnvironmentObject private var notation: NotationSettings

    private var tonic: Binding<NoteName> {
        Binding(get: { key.tonic }, set: { key = Key(tonic: $0, mode: key.mode) })
    }

    private var mode: Binding<Mode> {
        Binding(get: { key.mode }, set: { key = Key(tonic: key.tonic, mode: $0) })
    }

    @State private var isChoosing = false

    private static let modeChoiceWidth: CGFloat = 220

    var body: some View {
        Button {
            isChoosing = true
        } label: {
            SetupChip(title: "Key", value: key.title(style: notation.style))
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isChoosing, arrowEdge: .top) {
            VStack(spacing: Spacing.medium) {
                ChoiceChips(
                    options: Mode.allCases.map { ChoiceChips.Option(value: $0, title: $0.title) },
                    selection: mode
                )
                .frame(width: Self.modeChoiceWidth)
                NoteChoiceGrid(selection: tonic, style: notation.style) { isChoosing = false }
            }
            .padding(Spacing.large)
            .presentationCompactAdaptation(.popover)
        }
        .sensoryFeedback(.selection, trigger: key)
    }
}

struct NoteChip: View {
    let title: String
    @Binding var selection: NoteName

    @EnvironmentObject private var notation: NotationSettings
    @State private var isChoosing = false

    var body: some View {
        Button {
            isChoosing = true
        } label: {
            SetupChip(title: title, value: selection.displayName(style: notation.style))
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isChoosing, arrowEdge: .top) {
            NoteChoiceGrid(selection: $selection, style: notation.style) { isChoosing = false }
                .padding(Spacing.large)
                .presentationCompactAdaptation(.popover)
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}

struct NoteChoiceGrid: View {
    @Binding var selection: NoteName
    let style: NotationStyle
    let onChosen: () -> Void

    private static let notesPerRow = 6

    private var rows: [[NoteName]] {
        stride(from: 0, to: NoteName.allCases.count, by: Self.notesPerRow).map { start in
            Array(NoteName.allCases[start..<min(start + Self.notesPerRow, NoteName.allCases.count)])
        }
    }

    var body: some View {
        Grid(horizontalSpacing: Spacing.small, verticalSpacing: Spacing.medium) {
            ForEach(rows, id: \.self) { row in
                GridRow {
                    ForEach(row, id: \.self) { note in
                        Button(note.displayName(style: style)) {
                            selection = note
                            onChosen()
                        }
                        .buttonStyle(.sticker(selection == note ? .primary : .quiet))
                        .accessibilityAddTraits(selection == note ? .isSelected : [])
                    }
                }
            }
        }
    }
}

extension Mode {
    var title: String {
        switch self {
        case .major: "Major"
        case .minor: "Minor"
        }
    }
}

extension Key {
    func title(style: NotationStyle) -> String {
        "\(tonic.displayName(style: style)) \(mode.title.lowercased())"
    }
}

struct ToolboxCaption: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Typeface.body)
            .foregroundStyle(Palette.ink)
            .lineLimit(2)
            .minimumScaleFactor(Typeface.tightFitScale)
            .padding(.horizontal, Spacing.medium)
            .frame(minHeight: Sizing.tapTarget)
            .paperPanel(cornerRadius: Sizing.tapTarget / 2)
    }
}

struct ToolboxProblemLine: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "exclamationmark.triangle.fill")
            .font(Typeface.caption)
            .foregroundStyle(Palette.accent)
            .lineLimit(2)
    }
}

struct ToolboxIconButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    private static let disabledOpacity = 0.4

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(Typeface.control)
                .foregroundStyle(Palette.ink)
                .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                .paperPanel(cornerRadius: Sizing.tapTarget / 2)
                .opacity(isEnabled ? 1 : Self.disabledOpacity)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct ChordChipStrip<Chips: View>: View {
    @ViewBuilder let chips: Chips

    private static var fadeWidth: CGFloat { Spacing.xLarge }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.small) {
                chips
            }
            .padding(.vertical, Sizing.cutDepth)
            .padding(.trailing, Self.fadeWidth)
        }
        .scrollIndicators(.hidden)
        .mask {
            HStack(spacing: 0) {
                Rectangle()
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                    .frame(width: Self.fadeWidth)
            }
        }
    }
}

struct ChordChip: View {
    enum Emphasis {
        case plain, selected, sounding
    }

    let name: String
    let emphasis: Emphasis

    private static let minimumWidth: CGFloat = 52

    var body: some View {
        Text(name)
            .font(Typeface.control)
            .foregroundStyle(emphasis == .plain ? Palette.ink : Palette.onAccent)
            .lineLimit(1)
            .padding(.horizontal, Spacing.medium)
            .frame(minWidth: Self.minimumWidth, minHeight: Sizing.tapTarget)
            .background(fill, in: .capsule)
            .overlay {
                Capsule().strokeBorder(emphasis == .plain ? Palette.inkFaint : Palette.onAccent, lineWidth: Sizing.panelBorder)
            }
            .cutShadow()
            .contentShape(.capsule)
    }

    private var fill: Color {
        switch emphasis {
        case .plain: Palette.paper
        case .selected: Palette.accent
        case .sounding: Palette.jade
        }
    }
}
