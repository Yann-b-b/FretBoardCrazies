import SwiftUI

struct TrophyShelfView: View {
    let record: PlayerRecord
    let celebratingTrophyIDs: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            beltShelf
            ForEach(TrophyGroup.allCases) { group in
                trophyShelf(group)
            }
        }
    }

    private func hasEarned(_ belt: Belt) -> Bool {
        !belt.outranks(record.bestBelt)
    }

    private var beltShelf: some View {
        let earnedCount = Belt.allCases.count(where: hasEarned)
        return VStack(alignment: .leading, spacing: Spacing.small) {
            ShelfLabel(title: "Belts · best on any instrument", earned: earnedCount, total: Belt.allCases.count)
            ShelfRow(items: Belt.allCases, id: \.self) { belt in
                ShelfFigure(spriteName: belt.assetName, isEarned: hasEarned(belt), isCelebrating: false, height: ShelfFigure.beltHeight)
            } caption: { belt in
                BeltCaption(belt: belt, isEarned: hasEarned(belt))
            }
        }
        .shelfUnit()
    }

    private func trophyShelf(_ group: TrophyGroup) -> some View {
        let trophies = Achievements.trophies(in: group)
        return VStack(alignment: .leading, spacing: Spacing.small) {
            ShelfLabel(title: group.title, earned: trophies.count { $0.isEarned(in: record) }, total: trophies.count)
            ShelfRow(items: trophies, id: \.id) { trophy in
                ShelfFigure(
                    spriteName: trophy.spriteName,
                    isEarned: trophy.isEarned(in: record),
                    isCelebrating: celebratingTrophyIDs.contains(trophy.id),
                    height: ShelfFigure.trophyHeight
                )
            } caption: { trophy in
                TrophyCaption(trophy: trophy, record: record)
            }
        }
        .shelfUnit()
    }
}

private extension View {
    func shelfUnit() -> some View {
        padding(.horizontal, Spacing.small)
            .padding(.vertical, Spacing.medium)
            .paperPanel()
    }
}

private struct ShelfLabel: View {
    let title: String
    let earned: Int
    let total: Int

    var body: some View {
        HStack(spacing: Spacing.small) {
            Text(title)
                .eyebrowStyle()
            Text("\(earned) / \(total)")
                .font(Typeface.eyebrow)
                .monospacedDigit()
                .foregroundStyle(earned == total ? Palette.jade : Palette.inkSoft)
        }
        .padding(.leading, Spacing.small)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(earned) of \(total) earned")
        .accessibilityAddTraits(.isHeader)
    }
}

private struct ShelfRow<Item, ID: Hashable, Figure: View, Caption: View>: View {
    let items: [Item]
    let id: KeyPath<Item, ID>
    @ViewBuilder let figure: (Item) -> Figure
    @ViewBuilder let caption: (Item) -> Caption

    var body: some View {
        VStack(spacing: Spacing.small) {
            VStack(spacing: -ShelfPlank.standingOverlap) {
                HStack(alignment: .bottom, spacing: Spacing.small) {
                    ForEach(items, id: id) { item in
                        figure(item).frame(maxWidth: .infinity)
                    }
                }
                .zIndex(1)
                ShelfPlank()
            }
            HStack(alignment: .top, spacing: Spacing.small) {
                ForEach(items, id: id) { item in
                    caption(item).frame(maxWidth: .infinity)
                }
            }
        }
    }
}

private struct ShelfPlank: View {
    static let standingOverlap: CGFloat = 10
    private static let thickness: CGFloat = 14
    private static let lipThickness: CGFloat = 5
    private static let cornerRadius: CGFloat = 5

    var body: some View {
        VStack(spacing: 0) {
            Palette.shelfWood
            Palette.shelfWoodDeep.frame(height: Self.lipThickness)
        }
        .frame(height: Self.thickness)
        .clipShape(.rect(cornerRadius: Self.cornerRadius))
        .cutShadow()
        .accessibilityHidden(true)
    }
}

private struct ShelfFigure: View {
    static let trophyHeight: CGFloat = 76
    static let beltHeight: CGFloat = 52

    let spriteName: String
    let isEarned: Bool
    let isCelebrating: Bool
    let height: CGFloat

    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @State private var hasLanded = true

    private static let startingScale = 0.35
    private static let burstScale = 1.5
    private static let liftBeforeLanding = Duration.milliseconds(60)
    private static let landing = Motion.bouncy.delay(0.15)
    private static let burstFade = Animation.easeOut(duration: 0.8).delay(0.6)

    var body: some View {
        figure
            .frame(height: height)
            .scaleEffect(hasLanded ? 1 : Self.startingScale, anchor: .bottom)
            .animation(Self.landing, value: hasLanded)
            .background {
                if isCelebrating {
                    Image(decorative: "combo-burst")
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(Self.burstScale)
                        .opacity(!ambientMotionEnabled || !hasLanded ? 1 : 0)
                        .animation(Self.burstFade, value: hasLanded)
                }
            }
            .task(id: isCelebrating) {
                guard isCelebrating, ambientMotionEnabled else { return }
                var withoutAnimation = Transaction()
                withoutAnimation.disablesAnimations = true
                withTransaction(withoutAnimation) { hasLanded = false }
                do {
                    try await Task.sleep(for: Self.liftBeforeLanding)
                } catch {
                    return
                }
                hasLanded = true
            }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var figure: some View {
        if isEarned {
            Image(decorative: spriteName)
                .resizable()
                .scaledToFit()
        } else {
            Image(decorative: spriteName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundStyle(Palette.dust)
        }
    }
}

private struct BeltCaption: View {
    let belt: Belt
    let isEarned: Bool

    var body: some View {
        VStack(spacing: Spacing.hairline) {
            Text(belt.displayName)
                .font(Typeface.caption)
                .foregroundStyle(isEarned ? Palette.ink : Palette.inkSoft)
            if let outfit = Cosmetics.unlocked(by: belt) {
                Text(outfit.rewardName)
                    .font(Typeface.eyebrow)
                    .foregroundStyle(isEarned ? Palette.accent : Palette.inkSoft)
            }
        }
        .lineLimit(1)
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(belt.displayName) belt, \(isEarned ? "earned" : "not earned yet")")
        .accessibilityValue(Cosmetics.unlocked(by: belt).map { "\(isEarned ? "unlocked" : "unlocks") \($0.rewardName) for \(CompanionLook.name)" } ?? "")
    }
}

private struct TrophyCaption: View {
    let trophy: Achievement
    let record: PlayerRecord

    private var isEarned: Bool { trophy.isEarned(in: record) }

    private var progressText: String {
        isEarned ? "Earned" : "\(trophy.reached(in: record).formatted()) / \(trophy.goal.formatted())"
    }

    var body: some View {
        VStack(spacing: Spacing.hairline) {
            Text(trophy.title)
                .font(Typeface.sectionTitle)
                .foregroundStyle(isEarned ? Palette.ink : Palette.inkSoft)
            Text(trophy.detail)
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
            Label(progressText, systemImage: isEarned ? "checkmark.seal.fill" : "lock.fill")
                .font(Typeface.caption)
                .monospacedDigit()
                .foregroundStyle(isEarned ? Palette.jade : Palette.inkSoft)
            if let reward = Cosmetics.unlocked(by: trophy) {
                Label(reward.rewardName, systemImage: "paintpalette.fill")
                    .font(Typeface.caption)
                    .foregroundStyle(isEarned ? Palette.accent : Palette.inkSoft)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(Typeface.tightFitScale)
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(trophy.title)
        .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: String {
        let reward = Cosmetics.unlocked(by: trophy).map { isEarned ? "unlocked \($0.rewardName)" : "unlocks \($0.rewardName)" }
        return ([trophy.detail, progressText] + [reward].compactMap(\.self)).joined(separator: ", ")
    }
}
