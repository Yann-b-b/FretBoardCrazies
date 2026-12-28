import SwiftUI

struct DrillHeader: View {
    let title: String
    let tuningName: String?
    let sessionTally: SessionTally?
    let sprint: SprintStanding?
    let speedMeter: SpeedMeter?
    let comboCount: Int
    let beltRank: BeltRank
    let todayCount: Int
    let beltPulse: Bool
    let beltBurst: Bool

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private static let roomForTheComboBadgeToGrow = Spacing.large

    private var headerHeight: CGFloat { verticalSizeClass == .compact ? 44 : 72 }
    private var showsCombo: Bool { sprint == nil && comboCount >= ComboBadge.firstShownCombo }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(HeaderDensity.allCases, id: \.self) { density in
                row(density)
            }
        }
        .frame(height: headerHeight)
        .animation(Motion.settle, value: showsCombo)
    }

    private func row(_ density: HeaderDensity) -> some View {
        HStack(spacing: Spacing.medium) {
            Text(title)
                .screenTitleStyle()
                .minimumScaleFactor(density == .tight ? Typeface.tightFitScale : 1)
                .spacePlate()
                .jigglesAtVeryHighCombos(leaningFirstTowards: .topLeading)
            if let tuningName {
                TuningTag(name: tuningName, showsName: density != .tight)
                    .jigglesAtVeryHighCombos(leaningFirstTowards: .bottomTrailing)
            }
            if let sessionTally {
                SessionTallyTag(tally: sessionTally)
                    .jigglesAtVeryHighCombos(leaningFirstTowards: .topTrailing)
            }
            if let sprint {
                SprintHeaderView(secondsLeft: sprint.secondsLeft, correctCount: sprint.correctCount)
                    .jigglesAtVeryHighCombos(leaningFirstTowards: .topTrailing)
            }
            Spacer(minLength: 0)
            if let speedMeter {
                SpeedBarView(meter: speedMeter, length: density.speedBarLength)
                    .transition(.opacity)
            }
            if showsCombo {
                ComboBadge(comboCount: comboCount)
                    .fixedSize()
                    .padding(.horizontal, Self.roomForTheComboBadgeToGrow)
                    .transition(.opacity)
            }
            if speedMeter != nil || showsCombo {
                Spacer(minLength: 0)
            }
            RankTag(
                beltRank: beltRank,
                beltNaming: density.beltNaming,
                todayCount: todayCount,
                beltPulse: beltPulse,
                beltBurst: beltBurst
            )
            .fixedSize()
            .jigglesAtVeryHighCombos(leaningFirstTowards: .bottomLeading)
        }
    }
}

private enum HeaderDensity: CaseIterable {
    case roomy, snug, tight

    var speedBarLength: CGFloat {
        switch self {
        case .roomy: 72
        case .snug: 56
        case .tight: 40
        }
    }

    var beltNaming: BeltNaming {
        switch self {
        case .roomy: .colourAndBelt
        case .snug: .colourOnly
        case .tight: .pictureOnly
        }
    }
}

private enum BeltNaming {
    case colourAndBelt, colourOnly, pictureOnly
}

private struct RankTag: View {
    let beltRank: BeltRank
    let beltNaming: BeltNaming
    let todayCount: Int
    let beltPulse: Bool
    let beltBurst: Bool

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var compact: Bool { verticalSizeClass == .compact }
    private var beltHeight: CGFloat { compact ? 36 : 60 }
    private var burstHeight: CGFloat { compact ? 80 : 160 }
    private var spokenBeltName: String { "\(beltRank.belt.displayName) belt" }

    var body: some View {
        HStack(spacing: Spacing.small) {
            Image(beltRank.belt.assetName)
                .resizable()
                .scaledToFit()
                .frame(height: beltHeight)
                .scaleEffect(beltPulse ? 1.3 : 1.0)
                .accessibilityLabel(spokenBeltName)
                .accessibilityHidden(beltNaming != .pictureOnly)
                .overlay {
                    Image(decorative: "combo-burst")
                        .resizable()
                        .scaledToFit()
                        .frame(height: burstHeight)
                        .opacity(beltBurst ? 1 : 0)
                        .scaleEffect(beltBurst ? 1.2 : 0.6)
                        .allowsHitTesting(false)
                }
            if beltNaming != .pictureOnly {
                Text(beltNaming == .colourAndBelt ? spokenBeltName : beltRank.belt.displayName)
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                    .accessibilityLabel(spokenBeltName)
            }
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
