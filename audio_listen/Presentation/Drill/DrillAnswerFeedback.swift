import SwiftUI

struct DrillAnswerFeedback: View {
    let companionExpression: CompanionExpression
    let success: Success?

    struct Success: Equatable {
        let reactionTime: TimeInterval
        let announcement: DrillAnnouncement?
    }

    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var compact: Bool { verticalSizeClass == .compact }
    private var companionHeight: CGFloat { compact ? 40 : 64 }

    var body: some View {
        HStack(spacing: Spacing.small) {
            CompanionView(look: activeStyle.companion, expression: companionExpression)
                .frame(height: companionHeight)
            if let success {
                DrillSuccessStatus(success: success)
            }
        }
        .jigglesAtVeryHighCombos(leaningFirstTowards: .bottomLeading)
    }
}

private struct DrillSuccessStatus: View {
    let success: DrillAnswerFeedback.Success

    @State private var checkPop = false
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var correctHeight: CGFloat { verticalSizeClass == .compact ? 30 : 48 }
    private var reactionTimeText: String { String(format: "%.2f s", success.reactionTime) }

    var body: some View {
        Group {
            if let announcement = success.announcement {
                HStack(spacing: Spacing.small) {
                    checkSticker
                    pill(saying: announcement.text)
                }
            } else {
                HStack(spacing: Spacing.small) {
                    checkSticker
                    correctOverTheReactionTime
                }
                .spacePlate()
                .padding(.leading, Spacing.small)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Correct!")
        .accessibilityValue(success.announcement?.text ?? reactionTimeText)
    }

    private func pill(saying text: String) -> some View {
        Text(text)
            .font(Typeface.caption)
            .multilineTextAlignment(.leading)
            .foregroundStyle(Palette.onAccent)
            .lineLimit(2)
            .minimumScaleFactor(Typeface.tightFitScale)
            .padding(.horizontal, Spacing.small)
            .padding(.vertical, Spacing.xSmall)
            .background(Palette.jade, in: .rect(cornerRadius: Radius.panel))
    }

    private var correctOverTheReactionTime: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Correct!")
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.jade)
            Text(reactionTimeText)
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(Typeface.tightFitScale)
    }

    private var checkSticker: some View {
        Image(decorative: "correct-sticker")
            .resizable()
            .scaledToFit()
            .frame(height: correctHeight)
            .scaleEffect(checkPop ? 1.0 : 0.5)
            .opacity(checkPop ? 1 : 0)
            .onAppear(perform: popTheCheck)
    }

    private func popTheCheck() {
        guard ambientMotionEnabled else {
            checkPop = true
            return
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { checkPop = true }
    }
}
