import SwiftUI

struct SprintResultCard: View {
    let result: SprintResult
    let returnTitle: String
    let onAgain: () -> Void
    let onReturn: () -> Void

    @Environment(\.activeStyle) private var activeStyle
    @EnvironmentObject private var notices: UnlockNotices
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private static let buttonColumnWidth: CGFloat = 230

    private var compact: Bool { verticalSizeClass == .compact }
    private var companionHeight: CGFloat { compact ? 96 : 140 }
    private var scoreSize: CGFloat { compact ? 64 : 88 }
    private var starSize: CGFloat { compact ? 26 : 34 }

    private var heading: String {
        result.endedEarly ? "Sprint ended" : "Time is up"
    }

    private var bestText: String {
        result.isNewBest ? "New best for this stage" : "Best for this stage: \(result.best)"
    }

    private var targetText: String {
        if result.reachedTarget { return "Target of \(SprintRun.target) reached" }
        guard let nextStarScore = PathStars.scoreForNextStar(afterBest: result.best) else {
            return "\(SprintRun.target - result.score) short of the target of \(SprintRun.target)"
        }
        let nextStar = PathStarRow.nextStarNote(afterBest: result.best)
        return nextStarScore == SprintRun.target ? nextStar : "\(nextStar), \(SprintRun.target) for all \(PathStars.scores.count)"
    }

    private var boardsJustUnlocked: [Cosmetic] {
        result.boardsUnlocked.filter { notices.newIDs.contains($0.id) }
    }

    var body: some View {
        HStack(spacing: Spacing.xLarge) {
            CompanionView(look: activeStyle.companion, expression: .cheer)
                .frame(height: companionHeight)
            VStack(alignment: .leading, spacing: Spacing.small) {
                Text(heading)
                    .eyebrowStyle()
                PathStarRow(earned: PathStars.stars(forBest: result.best), size: starSize)
                HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                    Text("\(result.score)")
                        .font(Typeface.display(scoreSize))
                        .foregroundStyle(Palette.accent)
                        .monospacedDigit()
                    Text("right answers")
                        .font(Typeface.sectionTitle)
                        .foregroundStyle(Palette.ink)
                }
                Label(bestText, systemImage: result.isNewBest ? "trophy.fill" : "trophy")
                    .font(Typeface.body)
                    .foregroundStyle(result.isNewBest ? Palette.jade : Palette.inkSoft)
                Label(targetText, systemImage: result.reachedTarget ? "checkmark.circle.fill" : "flag.checkered")
                    .font(Typeface.body)
                    .foregroundStyle(result.reachedTarget ? Palette.jade : Palette.inkSoft)
                if !boardsJustUnlocked.isEmpty {
                    Label("New in Collection: \(boardsJustUnlocked.map(\.rewardName).joined(separator: ", "))", systemImage: "paintpalette.fill")
                        .font(Typeface.body)
                        .foregroundStyle(Palette.accent)
                }
            }
            .fixedSize(horizontal: true, vertical: false)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("sprint-result")
            Spacer(minLength: 0)
            VStack(spacing: Spacing.medium) {
                Button(action: onAgain) {
                    Label("Again", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.sticker(.primary, fillsWidth: true))
                .keyboardShortcut(.space, modifiers: [])
                Button(returnTitle, action: onReturn)
                    .buttonStyle(.sticker(.quiet, fillsWidth: true))
            }
            .frame(width: Self.buttonColumnWidth)
        }
        .padding(Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .paperPanel()
    }
}
