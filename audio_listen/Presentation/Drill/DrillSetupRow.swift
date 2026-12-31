import SwiftUI

struct DrillSetupRow: View {
    let questBoard: DailyQuestBoard?
    let instrument: Instrument
    let allowedStrings: Set<Int>
    let allowedNoteNames: Set<NoteName>
    var offersHandsFree = true
    let onChooseStrings: (Set<Int>) -> Void
    let onChooseNoteNames: (Set<NoteName>) -> Void
    @Binding var isChoosingNote: Bool

    @EnvironmentObject private var notation: NotationSettings
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false

    private var selectedStringChoice: StringChoice {
        stringChoices.first { $0.strings == allowedStrings } ?? singleStringChoices.first ?? instrument.defaultStringChoice
    }

    private var singleStringChoices: [StringChoice] { instrument.singleStringChoices(style: notation.style) }
    private var cumulativeStringChoices: [StringChoice] { instrument.cumulativeStringChoices(style: notation.style) }
    private var stringChoices: [StringChoice] { singleStringChoices + cumulativeStringChoices }

    private var stringChoiceSelection: Binding<String> {
        Binding(
            get: { selectedStringChoice.id },
            set: { id in
                guard let choice = stringChoices.first(where: { $0.id == id }) else { return }
                onChooseStrings(choice.strings)
            }
        )
    }

    var body: some View {
        HStack(spacing: gap) {
            if let questBoard {
                DailyQuestButton(board: questBoard)
            }
            HStack(spacing: gap) {
                if !touchMode, offersHandsFree {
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
        NoteChoiceChip(allowedNoteNames: allowedNoteNames, horizontalPadding: chipPadding, onChoose: onChooseNoteNames, isChoosing: $isChoosingNote)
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
