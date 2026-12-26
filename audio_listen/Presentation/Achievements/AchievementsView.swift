import SwiftUI

struct AchievementsView: View {
    let store: AchievementProgressStore
    let instrument: Instrument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                VStack(alignment: .leading, spacing: Spacing.hairline) {
                    Text("Achievements")
                        .screenTitleStyle()
                    Text(instrument.name)
                        .font(Typeface.sectionTitle)
                        .foregroundStyle(Palette.accent)
                }
                HStack(alignment: .top, spacing: Spacing.large) {
                    ForEach(InputMode.allCases, id: \.self) { mode in
                        column(for: mode)
                    }
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollRestingOnLaunchGrid()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-progress") }
    }

    private func column(for mode: InputMode) -> some View {
        let progress = store.load(for: instrument, mode: mode)
        return VStack(alignment: .leading, spacing: Spacing.small) {
            Label(mode.shortTitle, systemImage: mode.systemImage)
                .eyebrowStyle()
                .padding(.leading, Spacing.large)
            ForEach(Achievements.all) { achievement in
                AchievementCard(achievement: achievement, progress: progress)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct AchievementCard: View {
    let achievement: Achievement
    let progress: AchievementProgress

    private static let medallionSize: CGFloat = 44

    private var isEarned: Bool { achievement.isEarned(in: progress) }

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Image(systemName: achievement.systemImage)
                .font(Typeface.stat)
                .foregroundStyle(isEarned ? Palette.onAccent : Palette.inkSoft)
                .frame(width: Self.medallionSize, height: Self.medallionSize)
                .background(isEarned ? Palette.accent : Palette.inkFaint, in: .circle)
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text(achievement.title)
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Text(achievement.detail)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                HStack(spacing: Spacing.small) {
                    ProgressView(value: Double(achievement.reached(in: progress)), total: Double(achievement.goal))
                        .tint(isEarned ? Palette.jade : Palette.accent)
                    Text(isEarned ? "Earned" : "\(achievement.reached(in: progress)) / \(achievement.goal)")
                        .font(Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(isEarned ? Palette.jade : Palette.inkSoft)
                }
            }
        }
        .padding(Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperPanel()
        .accessibilityElement(children: .combine)
    }
}
