import SwiftUI

struct DrillSetupRow: View {
    let questBoard: DailyQuestBoard
    let instrument: Instrument
    let allowedStrings: Set<Int>
    let allowedNoteNames: Set<NoteName>
    let onChooseStrings: (Set<Int>) -> Void
    let onChooseNoteNames: (Set<NoteName>) -> Void
    @Binding var isChoosingNote: Bool

    @EnvironmentObject private var notation: NotationSettings
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false

    private static let allNotesTag = -1
    private static let noteChoicesPerRow = 6

    private var selectedStringChoice: StringChoice {
        stringChoices.first { $0.strings == allowedStrings } ?? singleStringChoices.first ?? instrument.defaultStringChoice
    }

    private var singleStringChoices: [StringChoice] { instrument.singleStringChoices(style: notation.style) }
    private var cumulativeStringChoices: [StringChoice] { instrument.cumulativeStringChoices(style: notation.style) }
    private var stringChoices: [StringChoice] { singleStringChoices + cumulativeStringChoices }

    private var focusedNoteName: NoteName? {
        allowedNoteNames.count == 1 ? allowedNoteNames.first : nil
    }

    private var stringChoiceSelection: Binding<String> {
        Binding(
            get: { selectedStringChoice.id },
            set: { id in
                guard let choice = stringChoices.first(where: { $0.id == id }) else { return }
                onChooseStrings(choice.strings)
            }
        )
    }

    private var noteChoiceSelection: Binding<Int> {
        Binding(
            get: { focusedNoteName?.rawValue ?? Self.allNotesTag },
            set: { raw in
                onChooseNoteNames(NoteName(rawValue: raw).map { Set([$0]) } ?? Set(NoteName.allCases))
            }
        )
    }

    var body: some View {
        HStack(spacing: gap) {
            DailyQuestButton(board: questBoard)
            HStack(spacing: gap) {
                if !touchMode {
                    HandsFreeToggle(layout: .compact)
                }
                stringPicker
                notePicker
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private var gap: CGFloat { touchMode ? Spacing.medium : Spacing.small }
    private var chipPadding: CGFloat { touchMode ? Spacing.large : Spacing.medium }

    private var stringPicker: some View {
        Menu {
            Picker("One string", selection: stringChoiceSelection) {
                ForEach(singleStringChoices) { Text($0.label).tag($0.id) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            Menu("Several strings") {
                Picker("Several strings", selection: stringChoiceSelection) {
                    ForEach(cumulativeStringChoices) { Text($0.label).tag($0.id) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
        } label: {
            SetupChip(title: "Strings", value: selectedStringChoice.label, horizontalPadding: chipPadding)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: allowedStrings)
    }

    private var notePicker: some View {
        Button {
            isChoosingNote = true
        } label: {
            SetupChip(title: "Note", value: focusedNoteName?.displayName(style: notation.style) ?? "All notes", horizontalPadding: chipPadding)
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isChoosingNote, arrowEdge: .top) {
            noteChoices
                .presentationCompactAdaptation(.popover)
        }
        .sensoryFeedback(.selection, trigger: allowedNoteNames)
    }

    private var noteChoices: some View {
        let rows = stride(from: 0, to: NoteName.allCases.count, by: Self.noteChoicesPerRow).map { start in
            Array(NoteName.allCases[start..<min(start + Self.noteChoicesPerRow, NoteName.allCases.count)])
        }
        return VStack(spacing: Spacing.medium) {
            noteChoice("All notes", tag: Self.allNotesTag)
            Grid(horizontalSpacing: Spacing.small, verticalSpacing: Spacing.medium) {
                ForEach(rows, id: \.self) { row in
                    GridRow {
                        ForEach(row, id: \.self) { note in
                            noteChoice(note.displayName(style: notation.style), tag: note.rawValue)
                        }
                    }
                }
            }
        }
        .padding(Spacing.large)
    }

    private func noteChoice(_ title: String, tag: Int) -> some View {
        Button(title) {
            noteChoiceSelection.wrappedValue = tag
            isChoosingNote = false
        }
        .buttonStyle(.sticker(noteChoiceSelection.wrappedValue == tag ? .primary : .quiet))
        .accessibilityAddTraits(noteChoiceSelection.wrappedValue == tag ? .isSelected : [])
    }
}

struct SetupChip: View {
    let title: String
    let value: String
    var horizontalPadding = Spacing.large

    var body: some View {
        HStack(spacing: Spacing.small) {
            Text(title)
                .eyebrowStyle()
            Text(value)
                .font(Typeface.control)
                .foregroundStyle(Palette.ink)
            Image(systemName: "chevron.up.chevron.down")
                .font(Typeface.caption)
                .foregroundStyle(Palette.accent)
        }
        .lineLimit(1)
        .padding(.horizontal, horizontalPadding)
        .frame(height: Sizing.tapTarget)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .contentShape(.capsule)
        .accessibilityElement(children: .combine)
    }
}
