import SwiftUI

struct NoteChoiceChip: View {
    let allowedNoteNames: Set<NoteName>
    var horizontalPadding = Spacing.large
    let onChoose: (Set<NoteName>) -> Void
    @Binding var isChoosing: Bool

    @EnvironmentObject private var notation: NotationSettings

    private static let allNotesTag = -1
    private static let noteChoicesPerRow = 6

    private var focusedNoteName: NoteName? {
        allowedNoteNames.count == 1 ? allowedNoteNames.first : nil
    }

    private var selectedTag: Int { focusedNoteName?.rawValue ?? Self.allNotesTag }

    var body: some View {
        Button {
            isChoosing = true
        } label: {
            SetupChip(title: "Note", value: focusedNoteName?.displayName(style: notation.style) ?? "All notes", horizontalPadding: horizontalPadding)
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isChoosing, arrowEdge: .top) {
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
            onChoose(NoteName(rawValue: tag).map { Set([$0]) } ?? Set(NoteName.allCases))
            isChoosing = false
        }
        .buttonStyle(.sticker(selectedTag == tag ? .primary : .quiet))
        .accessibilityAddTraits(selectedTag == tag ? .isSelected : [])
    }
}
