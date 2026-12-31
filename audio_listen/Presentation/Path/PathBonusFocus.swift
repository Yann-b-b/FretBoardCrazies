import SwiftUI

struct PathBonusFocus {
    let title: String
    let detail: String
    let heatmap: [DrillItemKey: MasteryLevel]
    let onReturn: () -> Void

    static let returnTitle = "Back to the Path"
}

struct PathBonusFocusRow: View {
    let focus: PathBonusFocus

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Text(focus.detail)
                .font(Typeface.caption)
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(PathBonusFocus.returnTitle, action: focus.onReturn)
                .buttonStyle(.sticker(.quiet))
        }
        .frame(minHeight: Sizing.tapTarget)
    }
}

struct BonusResultCard: View {
    let heading: String
    let stars: Int
    let score: String
    let scoreCaption: String
    let isNewBest: Bool
    let bestStars: Int
    let nextStarNote: String
    let feathersJustUnlocked: [Cosmetic]
    let onAgain: () -> Void
    let onReturn: () -> Void

    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    static let identifier = "bonus-result"
    private static let buttonColumnWidth: CGFloat = 230

    private var compact: Bool { verticalSizeClass == .compact }
    private var companionHeight: CGFloat { compact ? 96 : 140 }
    private var scoreSize: CGFloat { compact ? 64 : 88 }
    private var starSize: CGFloat { compact ? 26 : 34 }

    private var bestText: String {
        isNewBest ? "New best for this stop" : "Best for this stop: \(PathStarRow.spoken(bestStars, kind: .bonus))"
    }

    var body: some View {
        HStack(spacing: Spacing.xLarge) {
            CompanionView(look: activeStyle.companion, expression: .cheer)
                .frame(width: companionHeight, height: companionHeight)
            VStack(alignment: .leading, spacing: Spacing.small) {
                Text(heading)
                    .eyebrowStyle()
                PathStarRow(earned: stars, size: starSize, kind: .bonus)
                HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                    Text(score)
                        .font(Typeface.display(scoreSize))
                        .foregroundStyle(Palette.accent)
                        .monospacedDigit()
                    Text(scoreCaption)
                        .font(Typeface.sectionTitle)
                        .foregroundStyle(Palette.ink)
                }
                Label(bestText, systemImage: isNewBest ? "trophy.fill" : "trophy")
                    .font(Typeface.body)
                    .foregroundStyle(isNewBest ? Palette.jade : Palette.inkSoft)
                Label(nextStarNote, systemImage: stars == BonusStars.perStop ? "checkmark.circle.fill" : "flag.checkered")
                    .font(Typeface.body)
                    .foregroundStyle(stars == BonusStars.perStop ? Palette.jade : Palette.inkSoft)
                if !feathersJustUnlocked.isEmpty {
                    Label("New in Collection: \(feathersJustUnlocked.map(\.rewardName).joined(separator: ", "))", systemImage: "paintpalette.fill")
                        .font(Typeface.body)
                        .foregroundStyle(Palette.ember)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(Typeface.tightFitScale)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(Self.identifier)
            Spacer(minLength: 0)
            VStack(spacing: Spacing.medium) {
                Button(action: onAgain) {
                    Label("Again", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.sticker(.primary, fillsWidth: true))
                .keyboardShortcut(.space, modifiers: [])
                Button(PathBonusFocus.returnTitle, action: onReturn)
                    .buttonStyle(.sticker(.quiet, fillsWidth: true))
            }
            .frame(width: Self.buttonColumnWidth)
        }
        .padding(Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .paperPanel()
    }
}
