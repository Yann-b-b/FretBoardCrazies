import SwiftUI

struct TotalsCard: View {
    let totals: PracticeTotals
    let isSubscribed: Bool
    let onUnlock: () -> Void

    private static let secondsPerMinute = 60
    private static let minutesPerHour = 60
    private static let noAnswersYet = "—"

    var body: some View {
        CoachCard(title: "Totals", isLocked: !isSubscribed, lockedLabel: "Totals", onUnlock: onUnlock) {
            HStack(alignment: .top, spacing: Spacing.medium) {
                CoachFigure(title: "Time practised", value: timePractised, detail: nil)
                CoachFigure(title: "Right", value: "\(totals.correct)", detail: nil)
                CoachFigure(title: "Wrong", value: "\(totals.wrong)", detail: nil)
                CoachFigure(title: "Success rate", value: successRate, detail: nil)
                CoachFigure(title: "Average time", value: averageTime, detail: nil)
            }
            .coachContentLocked(!isSubscribed)
        }
    }

    private var timePractised: String {
        let minutes = Int(totals.secondsPractised) / Self.secondsPerMinute
        let hours = minutes / Self.minutesPerHour
        return hours > 0 ? "\(hours) h \(minutes % Self.minutesPerHour) min" : "\(minutes) min"
    }

    private var successRate: String {
        guard totals.correct + totals.wrong > 0 else { return Self.noAnswersYet }
        return totals.successRate.formatted(.percent.precision(.fractionLength(0)))
    }

    private var averageTime: String {
        guard totals.correct > 0 else { return Self.noAnswersYet }
        return "\(totals.averageAnswerSeconds.formatted(.number.precision(.fractionLength(2)))) s"
    }
}
