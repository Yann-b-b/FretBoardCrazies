import SwiftUI

struct TotalsCard: View {
    let totals: PracticeTotals
    let isSubscribed: Bool
    let onUnlock: () -> Void

    private static let secondsPerMinute = 60
    private static let minutesPerHour = 60
    private static let noAnswersYet = "—"
    private static let figureHiddenFromFreePlayers = "000"

    var body: some View {
        CoachCard(title: "Totals", isLocked: !isSubscribed, lockedLabel: "Totals", onUnlock: onUnlock) {
            HStack(alignment: .top, spacing: Spacing.medium) {
                figure("Time practised", timePractised)
                figure("Right", "\(totals.correct)")
                figure("Wrong", "\(totals.wrong)")
                figure("Success rate", successRate)
                figure("Average time", averageTime)
            }
            .redacted(reason: isSubscribed ? [] : .placeholder)
            .coachContentLocked(!isSubscribed)
        }
    }

    private func figure(_ title: String, _ value: String) -> CoachFigure {
        CoachFigure(title: title, value: isSubscribed ? value : Self.figureHiddenFromFreePlayers, detail: nil)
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
