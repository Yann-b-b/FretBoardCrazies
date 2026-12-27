import SwiftUI

struct PathLessonCard: View {
    let lesson: PathLesson
    let onDismiss: () -> Void

    @Environment(\.activeStyle) private var activeStyle

    private static let teacherSize: CGFloat = 64

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.medium) {
            VStack(spacing: Spacing.small) {
                CompanionView(look: activeStyle.companion, expression: .wink)
                    .frame(width: Self.teacherSize, height: Self.teacherSize)
                    .accessibilityHidden(true)
                Button("Got it", action: onDismiss)
                    .buttonStyle(.sticker(.quiet))
                    .fixedSize()
            }
            VStack(alignment: .leading, spacing: Spacing.small) {
                Text("\(CompanionLook.name)'s lesson")
                    .eyebrowStyle()
                Text(lesson.title)
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
                Text(lesson.body)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
        .padding(Spacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
        .accessibilityIdentifier("path-lesson-card")
    }
}
