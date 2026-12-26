import SwiftUI

struct WardrobeView: View {
    let record: PlayerRecord
    let access: CollectionAccess
    let board: DailyQuestBoard
    let newIDs: Set<String>
    let onNeedsPro: () -> Void

    @Environment(\.activeStyle) private var activeStyle
    @EnvironmentObject private var style: StyleSettings

    private static let companionColumnWidth: CGFloat = 200
    private static let companionSize: CGFloat = 128
    private static let columns = Array(repeating: GridItem(.flexible(), spacing: Spacing.small), count: 6)
    private static let goalColumns = [GridItem(.flexible(), spacing: Spacing.small), GridItem(.flexible(), spacing: Spacing.small)]

    private var newGifts: [Cosmetic] {
        Cosmetics.all.filter { cosmetic in
            guard case .gift = cosmetic.unlock else { return false }
            return newIDs.contains(cosmetic.id)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.large) {
            VStack(spacing: Spacing.small) {
                CompanionView(look: activeStyle.companion, expression: .cheer)
                    .frame(width: Self.companionSize, height: Self.companionSize)
                if let nearest = FarGoals.nearest(in: record) {
                    FarGoalRow(goal: nearest, record: record, heading: "Nearest far goal")
                }
                Text(Cosmetics.unlockRuleSummary)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(width: Self.companionColumnWidth)
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.small) {
                    HStack(spacing: Spacing.small) {
                        DailyQuestButton(board: board)
                        NestTag(goldenFeatherCount: record.goldenFeatherCount, giftsOpened: record.giftsOpened)
                    }
                    ForEach(newGifts) { gift in
                        OpenedGiftBanner(gift: gift) { style.choose(gift) }
                    }
                    ForEach(CosmeticSlot.companionWardrobe) { slot in
                        Text(slot.title)
                            .eyebrowStyle()
                            .padding(.leading, Spacing.small)
                        CosmeticGrid(slot: slot, access: access, newIDs: newIDs, columns: Self.columns, onNeedsPro: onNeedsPro)
                    }
                    farGoals
                }
                .padding(.top, Spacing.xSmall)
                .padding(.trailing, Spacing.xSmall)
                .padding(.bottom, Spacing.small)
            }
            .scrollRestingOnLaunchGrid()
        }
    }

    private var farGoals: some View {
        let reachedCount = FarGoals.all.count { $0.isReached(in: record) }
        return VStack(alignment: .leading, spacing: Spacing.small) {
            Text("Far goals · \(reachedCount) of \(FarGoals.all.count) reached")
                .eyebrowStyle()
                .padding(.leading, Spacing.small)
            LazyVGrid(columns: Self.goalColumns, spacing: Spacing.small) {
                ForEach(FarGoals.all) { goal in
                    FarGoalRow(goal: goal, record: record, heading: nil)
                }
            }
        }
        .accessibilityIdentifier("far-goals")
    }
}

private struct FarGoalRow: View {
    let goal: FarGoal
    let record: PlayerRecord
    let heading: String?

    private static let previewSize: CGFloat = 40
    private static let barHeight: CGFloat = 6
    private static let unreachedPreviewOpacity = 0.55

    private var isReached: Bool { goal.isReached(in: record) }

    var body: some View {
        HStack(spacing: Spacing.small) {
            if let outfit = Cosmetics.unlocked(by: goal) {
                CosmeticPreview(cosmetic: outfit)
                    .frame(width: Self.previewSize, height: Self.previewSize)
                    .opacity(isReached ? 1 : Self.unreachedPreviewOpacity)
            }
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                if let heading {
                    Text(heading)
                        .eyebrowStyle()
                }
                Text(goal.title)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.ink)
                Capsule()
                    .fill(Palette.inkFaint)
                    .frame(height: Self.barHeight)
                    .overlay(alignment: .leading) {
                        GeometryReader { proxy in
                            Capsule()
                                .fill(isReached ? Palette.jade : Palette.accent)
                                .frame(width: proxy.size.width * FarGoals.fraction(of: goal, in: record))
                        }
                    }
                Text(status)
                    .font(Typeface.eyebrow)
                    .monospacedDigit()
                    .foregroundStyle(isReached ? Palette.jade : Palette.inkSoft)
            }
            .lineLimit(1)
        }
        .padding(Spacing.small)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperPanel(cornerRadius: Spacing.large)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Far goal, \(goal.detail)")
        .accessibilityValue(status)
    }

    private var status: String {
        let reward = Cosmetics.unlocked(by: goal)?.rewardName ?? ""
        guard !isReached else { return "Reached · \(reward)" }
        return "\(goal.reached(in: record).formatted()) / \(goal.goal.formatted()) · \(reward)"
    }
}

private struct NestTag: View {
    let goldenFeatherCount: Int
    let giftsOpened: Int

    private static let featherSize: CGFloat = 28

    var body: some View {
        HStack(spacing: Spacing.small) {
            Image(decorative: "keepsake-feather")
                .resizable()
                .scaledToFit()
                .frame(width: Self.featherSize, height: Self.featherSize)
            Text(text)
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.large)
        .frame(minHeight: Sizing.tapTarget)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .accessibilityElement(children: .combine)
    }

    private var text: String {
        let outfitsLeft = Gifts.outfitCount - giftsOpened
        if outfitsLeft > 0 {
            return "\(giftsOpened) of \(Gifts.outfitCount) gift outfits opened. After those, every gift adds a golden feather."
        }
        return "\(goldenFeatherCount.formatted()) golden \(goldenFeatherCount == 1 ? "feather" : "feathers") in the nest. Every gift adds one."
    }
}

private struct OpenedGiftBanner: View {
    let gift: Cosmetic
    let onWear: () -> Void

    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @State private var hasPopped = false

    private static let giftSize: CGFloat = 44
    private static let startingScale = 0.4

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Image(decorative: "gift-box")
                .resizable()
                .scaledToFit()
                .frame(width: Self.giftSize, height: Self.giftSize)
                .scaleEffect(hasPopped ? 1 : Self.startingScale)
            CosmeticPreview(cosmetic: gift)
                .frame(width: Self.giftSize, height: Self.giftSize)
            Text("\(CompanionLook.name) opened a gift: \(gift.rewardName)")
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button("Wear it", action: onWear)
                .buttonStyle(.sticker)
                .accessibilityLabel("Wear \(gift.rewardName)")
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.small)
        .paperPanel()
        .onAppear {
            guard ambientMotionEnabled else {
                hasPopped = true
                return
            }
            withAnimation(Motion.bouncy.delay(0.2)) { hasPopped = true }
        }
    }
}
