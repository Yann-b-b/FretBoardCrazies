import SwiftUI

struct PathLessonCard: View {
    let lesson: PathLesson
    let onDismiss: () -> Void

    @Environment(\.activeStyle) private var activeStyle

    private static let teacherSize: CGFloat = 72

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: .wink)
                .frame(width: Self.teacherSize, height: Self.teacherSize)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.small) {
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
                Spacer(minLength: 0)
                Button("Got it", action: onDismiss)
                    .buttonStyle(.sticker(.quiet))
            }
        }
        .padding(Spacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
        .accessibilityIdentifier("path-lesson-card")
    }
}
