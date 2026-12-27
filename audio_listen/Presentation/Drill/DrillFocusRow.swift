import SwiftUI

struct DrillFocus {
    let title: String
    let detail: String
    let heatmap: [DrillItemKey: MasteryLevel]
    let returnTitle: String
    let onFreePractice: () -> Void
    let onReturn: () -> Void
    let onSprintAgain: (() -> Void)?
}

struct DrillFocusRow: View {
    let focus: DrillFocus

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Text(focus.detail)
                .font(Typeface.caption)
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button("Free practice", action: focus.onFreePractice)
                .buttonStyle(.sticker(.quiet))
            Button(focus.returnTitle, action: focus.onReturn)
                .buttonStyle(.sticker(.quiet))
        }
    }
}
