import SwiftUI

struct QuestRing: View {
    let status: QuestStatus
    var size: CGFloat = 22

    private static let lineWidth: CGFloat = 3.5

    var body: some View {
        ZStack {
            Circle().stroke(Palette.inkFaint, lineWidth: Self.lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(status.progress) / CGFloat(max(status.quest.goal, 1)))
                .stroke(status.isComplete ? Palette.jade : Palette.accent, style: StrokeStyle(lineWidth: Self.lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if status.isComplete {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.45, weight: .black))
                    .foregroundStyle(Palette.jade)
            }
        }
        .frame(width: size, height: size)
    }
}

struct DailyQuestStrip: View {
    let board: DailyQuestBoard

    private static let giftSize: CGFloat = 28

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Text("Quests")
                .eyebrowStyle()
            ForEach(board.statuses) { status in
                QuestRing(status: status)
            }
            if let towardsGift = board.questsTowardsNextGift {
                Capsule()
                    .fill(Palette.inkFaint)
                    .frame(width: Spacing.hairline, height: Spacing.large)
                HStack(spacing: Spacing.hairline) {
                    Image(decorative: "gift-box")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Self.giftSize, height: Self.giftSize)
                    Text("\(towardsGift)/\(Gifts.questsPerGift)")
                        .font(Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.inkSoft)
                }
            }
        }
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, Spacing.large)
        .frame(height: Sizing.tapTarget)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .contentShape(.capsule)
    }
}

struct DailyQuestList: View {
    let board: DailyQuestBoard

    private static let width: CGFloat = 300
    private static let ringSize: CGFloat = 30
    private static let giftSize: CGFloat = 40

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text("Today's quests")
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
            ForEach(board.statuses) { status in
                HStack(spacing: Spacing.medium) {
                    QuestRing(status: status, size: Self.ringSize)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(status.quest.title)
                            .font(Typeface.control)
                            .foregroundStyle(Palette.ink)
                        Text(status.quest.detail)
                            .font(Typeface.caption)
                            .foregroundStyle(Palette.inkSoft)
                    }
                    Spacer(minLength: 0)
                    Text("\(status.progress) / \(status.quest.goal)")
                        .font(Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(status.isComplete ? Palette.jade : Palette.inkSoft)
                }
                .accessibilityElement(children: .combine)
            }
            HStack(spacing: Spacing.medium) {
                Image(decorative: "gift-box")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Self.giftSize, height: Self.giftSize)
                Text(giftText)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(width: Self.width, alignment: .leading)
    }

    private var giftText: String {
        guard let towardsGift = board.questsTowardsNextGift else {
            return "\(CompanionLook.name) has opened every gift. Quests still count towards trophies."
        }
        let remaining = Gifts.questsPerGift - towardsGift
        return "\(remaining) more \(remaining == 1 ? "quest" : "quests") and \(CompanionLook.name) opens a gift with something new to wear."
    }
}

struct DailyQuestButton: View {
    let board: DailyQuestBoard

    @State private var isShowingQuests = false

    var body: some View {
        Button {
            isShowingQuests = true
        } label: {
            DailyQuestStrip(board: board)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Daily quests")
        .accessibilityValue("\(board.completedCount) of \(board.statuses.count) done")
        .popover(isPresented: $isShowingQuests, arrowEdge: .top) {
            DailyQuestList(board: board)
                .padding(Spacing.large)
                .presentationCompactAdaptation(.popover)
        }
    }
}
