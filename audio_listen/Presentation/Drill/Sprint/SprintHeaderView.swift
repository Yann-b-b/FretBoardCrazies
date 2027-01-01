import SwiftUI

struct SprintHeaderView: View {
    let secondsLeft: Int
    let correctCount: Int
    let passScore: Int

    private static let hurrySeconds = 10
    private static let secondsPerMinute = 60

    private var hasReachedTarget: Bool { correctCount >= passScore }

    private var timeText: String {
        String(format: "%d:%02d", secondsLeft / Self.secondsPerMinute, secondsLeft % Self.secondsPerMinute)
    }

    var body: some View {
        HStack(spacing: Spacing.small) {
            Label(timeText, systemImage: "stopwatch.fill")
                .labelStyle(.titleAndIcon)
                .foregroundStyle(secondsLeft <= Self.hurrySeconds ? Palette.accent : Palette.ink)
                .contentTransition(.numericText(countsDown: true))
            Capsule()
                .fill(Palette.inkFaint)
                .frame(width: Spacing.hairline, height: Spacing.large)
            HStack(spacing: Spacing.xSmall) {
                if hasReachedTarget {
                    Image(systemName: "checkmark.circle.fill")
                }
                Text("\(correctCount) / \(passScore)")
                    .contentTransition(.numericText())
            }
            .foregroundStyle(hasReachedTarget ? Palette.jade : Palette.inkSoft)
        }
        .font(Typeface.sectionTitle)
        .monospacedDigit()
        .fixedSize()
        .padding(.horizontal, Spacing.medium)
        .padding(.vertical, Spacing.xSmall)
        .paperPanel(cornerRadius: Spacing.large)
        .animation(Motion.bouncy, value: correctCount)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sprint")
        .accessibilityValue("\(secondsLeft) seconds left, \(correctCount) of \(passScore) right\(hasReachedTarget ? ", target reached" : "")")
    }
}
