import SwiftUI

extension PathView {
    static let mostBonusLinksBesideTheScope = 1

    func bonusLinks(after stage: PathStage) -> some View {
        HStack(spacing: Spacing.medium) {
            ForEach(bonus.stops(after: stage)) { bonusStop in
                Button {
                    viewModel.select(bonusStop)
                } label: {
                    Label(bonusStop.stopName, systemImage: mode(of: bonusStop).systemImage)
                        .font(Typeface.eyebrow)
                        .foregroundStyle(Palette.ember)
                        .frame(minHeight: Sizing.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .fixedSize()
                .padding(.vertical, -Spacing.large)
                .accessibilityLabel(PathMapView.spokenName(of: bonusStop))
            }
        }
    }

    func bonusCard(_ bonusStop: PathBonusStop) -> some View {
        let isOpen = viewModel.isOpen(bonusStop)
        return VStack(alignment: .leading, spacing: Spacing.small) {
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Text("Bonus · after stage \(bonusStop.boss.number)")
                    .eyebrowStyle()
                    .lineLimit(1)
                HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                    Text(bonusStop.title)
                        .font(Typeface.stat)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    PathStarRow(earned: bonus.stars(of: bonusStop, in: mode(of: bonusStop)), size: Self.cardStarSize, kind: .bonus)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("path-bonus-card")
                Text(PathViewModel.purpose(of: bonusStop))
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            stageNoteText(isOpen
                ? "A bonus stop: the Path never waits for it. Its dark-orange stars open feather colours for \(CompanionLook.name) in Collection. You have \(bonus.totalStars)."
                : "Opens when the stage \(bonusStop.boss.number) boss is finished.")
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
    }

    func bonusStartCard(for bonusStop: PathBonusStop) -> some View {
        let isOpen = viewModel.isOpen(bonusStop)
        let mode = mode(of: bonusStop)
        return VStack(alignment: .leading, spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                Text(bonusStop.modes.count > 1 ? "\(bonusStop.title) · \(mode.title.lowercased())" : bonusStop.title)
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                if mapStyle == .neck, let otherMode = bonusStop.modes.first(where: { $0 != mode }) {
                    Button {
                        chosenEarModeName = otherMode.rawValue
                    } label: {
                        PathGhostSign(bonusMode: otherMode, isOpen: isOpen, stars: bonus.stars(of: bonusStop, in: otherMode))
                            .frame(width: Sizing.tapTarget, height: PathGhostSign.height)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(otherMode.title)
                    .accessibilityValue(PathStarRow.spoken(bonus.stars(of: bonusStop, in: otherMode), kind: .bonus))
                }
            }
            Text(PathViewModel.rules(of: bonusStop, in: mode, style: notation.style))
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button {
                onStartBonus(viewModel.bonusRun(for: bonusStop, in: mode, style: notation.style))
            } label: {
                Label(isOpen ? "Start" : "Locked", systemImage: isOpen ? mode.systemImage : "lock.fill")
            }
            .buttonStyle(.sticker(.primary, fillsWidth: true))
            .disabled(!isOpen)
            .accessibilityHint("For up to \(BonusStars.perStop) bonus stars")
        }
        .padding(Spacing.large)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
        .sensoryFeedback(.selection, trigger: chosenEarModeName)
    }
}
