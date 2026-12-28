import SwiftUI

struct DayRunLine: View {
    let dayStreak: Int
    let practisedToday: Bool

    var body: some View {
        if let statement = DayStreak.statement(forLength: dayStreak, practisedToday: practisedToday) {
            Text(statement)
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .lineLimit(1)
                .fixedSize()
                .accessibilityIdentifier("day-run")
        }
    }
}
