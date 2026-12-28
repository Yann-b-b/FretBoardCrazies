import SwiftUI

struct PathLessonCard: View {
    let stage: PathStage
    let reason: PathStageReason
    let naming: PathStageNaming
    let onDismiss: () -> Void

    @Environment(\.activeStyle) private var activeStyle

    private static let teacherSize: CGFloat = 64

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.large) {
            VStack(spacing: Spacing.small) {
                CompanionView(look: activeStyle.companion, expression: .wink)
                    .frame(width: Self.teacherSize, height: Self.teacherSize)
                    .accessibilityHidden(true)
                Button("Got it", action: onDismiss)
                    .buttonStyle(.sticker(.quiet))
                    .fixedSize()
            }
            VStack(alignment: .leading, spacing: Spacing.small) {
                Text("Why stage \(stage.number) comes now · \(naming.title(of: stage))")
                    .eyebrowStyle()
                    .lineLimit(1)
                Text(naming.shownAsSentence(reason.whyNow))
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let whyItMatters = reason.whyItMatters {
                    Text(naming.shownAsSentence(whyItMatters))
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let goodTimeToLearn = reason.goodTimeToLearn {
                    Text("Good time to learn: \(naming.shown(goodTimeToLearn))")
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .paperPanel()
        .accessibilityIdentifier("path-lesson-card")
    }
}
