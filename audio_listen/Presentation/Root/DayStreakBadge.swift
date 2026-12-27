import SwiftUI

struct DayStreakBadge: View {
    let count: Int

    var body: some View {
        HStack(spacing: Spacing.hairline) {
            Image(systemName: "flame.fill")
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.amber)
            Text("\(count)")
                .font(Typeface.stat)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .fixedSize()
        .animation(Motion.bouncy, value: count)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Day streak")
        .accessibilityValue(count == 1 ? "1 day" : "\(count) days")
    }
}
