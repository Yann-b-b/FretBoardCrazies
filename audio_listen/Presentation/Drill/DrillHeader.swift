import SwiftUI

struct DrillHeader: View {
    let title: String
    let tuningName: String?
    let sessionTally: SessionTally?
    let sprint: SprintProgress?
    let comboCount: Int
    let beltRank: BeltRank
    let todayCount: Int
    let dayStreak: Int
    let beltPulse: Bool
    let beltBurst: Bool

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var headerHeight: CGFloat { verticalSizeClass == .compact ? 44 : 72 }

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Text(title)
                .screenTitleStyle()
            if let tuningName {
                TuningTag(name: tuningName)
            }
            if let sessionTally {
                SessionTallyTag(tally: sessionTally)
            }
            if let sprint {
                SprintHeaderView(secondsLeft: sprint.secondsLeft, correctCount: sprint.correctCount)
            }
            Spacer(minLength: 0)
            if sprint == nil {
                ComboBadge(comboCount: comboCount)
            }
            Spacer(minLength: 0)
            RankTag(beltRank: beltRank, todayCount: todayCount, dayStreak: dayStreak, beltPulse: beltPulse, beltBurst: beltBurst)
                .fixedSize()
                .layoutPriority(1)
        }
        .frame(height: headerHeight)
    }
}

private struct RankTag: View {
    let beltRank: BeltRank
    let todayCount: Int
    let dayStreak: Int
    let beltPulse: Bool
    let beltBurst: Bool

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var compact: Bool { verticalSizeClass == .compact }
    private var beltHeight: CGFloat { compact ? 36 : 60 }
    private var burstHeight: CGFloat { compact ? 80 : 160 }

    var body: some View {
        HStack(spacing: Spacing.small) {
            Image(decorative: beltRank.belt.assetName)
                .resizable()
                .scaledToFit()
                .frame(height: beltHeight)
                .scaleEffect(beltPulse ? 1.3 : 1.0)
                .overlay {
                    Image(decorative: "combo-burst")
                        .resizable()
                        .scaledToFit()
                        .frame(height: burstHeight)
                        .opacity(beltBurst ? 1 : 0)
                        .scaleEffect(beltBurst ? 1.2 : 0.6)
                        .allowsHitTesting(false)
                }
            Text("\(beltRank.belt.displayName) belt")
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
            Capsule()
                .fill(Palette.inkFaint)
                .frame(width: Spacing.hairline, height: Spacing.large)
            Text("Today")
                .eyebrowStyle()
            Text("\(todayCount)")
                .font(Typeface.stat)
                .foregroundStyle(Palette.accent)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(Motion.bouncy, value: todayCount)
            if dayStreak > 0 {
                DayStreakBadge(count: dayStreak)
            }
        }
        .padding(.leading, Spacing.small)
        .padding(.trailing, Spacing.large)
        .frame(height: Sizing.tapTarget)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .accessibilityElement(children: .combine)
    }
}

private struct SessionTallyTag: View {
    let tally: SessionTally

    var body: some View {
        HStack(spacing: Spacing.xSmall) {
            if tally.hasReachedGoal {
                Image(systemName: "checkmark.circle.fill")
            }
            Text("\(tally.correctCount) / \(tally.goal)")
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .font(Typeface.sectionTitle)
        .foregroundStyle(tally.hasReachedGoal ? Palette.jade : Palette.inkSoft)
        .fixedSize()
        .padding(.horizontal, Spacing.medium)
        .padding(.vertical, Spacing.xSmall)
        .paperPanel(cornerRadius: Spacing.large)
        .animation(Motion.bouncy, value: tally.correctCount)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Session")
        .accessibilityValue("\(tally.correctCount) of \(tally.goal) notes\(tally.hasReachedGoal ? ", goal reached" : "")")
    }
}
