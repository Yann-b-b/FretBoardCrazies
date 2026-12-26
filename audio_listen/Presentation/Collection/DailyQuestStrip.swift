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
            Capsule()
                .fill(Palette.inkFaint)
                .frame(width: Spacing.hairline, height: Spacing.large)
            HStack(spacing: Spacing.hairline) {
                Image(decorative: "gift-box")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Self.giftSize, height: Self.giftSize)
                Text("\(board.questsTowardsNextGift)/\(Gifts.questsPerGift)")
                    .font(Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.inkSoft)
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
    let onClose: () -> Void

    static let width: CGFloat = 500
    private static let ringSize: CGFloat = 30
    private static let giftSize: CGFloat = 36

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack {
                Text("Today's quests")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Button("Close quests", systemImage: "xmark", action: onClose)
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Palette.inkSoft)
                    .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(.plain)
            }
            HStack(alignment: .top, spacing: Spacing.medium) {
                ForEach(board.statuses) { status in
                    quest(status)
                }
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

    private func quest(_ status: QuestStatus) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            HStack(spacing: Spacing.small) {
                QuestRing(status: status, size: Self.ringSize)
                VStack(alignment: .leading, spacing: 0) {
                    Text(status.quest.title)
                        .font(Typeface.control)
                        .foregroundStyle(Palette.ink)
                    Text("\(status.progress) / \(status.quest.goal)")
                        .font(Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(status.isComplete ? Palette.jade : Palette.inkSoft)
                }
                .lineLimit(1)
                .fixedSize()
            }
            Text(status.quest.detail)
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var giftText: String {
        let remaining = Gifts.questsPerGift - board.questsTowardsNextGift
        let inside: String
        switch board.nextGift {
        case .outfit(let outfit): inside = "\(outfit.rewardName) to wear"
        case .goldenFeather: inside = "a golden feather for the nest"
        }
        return "\(remaining) more \(remaining == 1 ? "quest" : "quests") and \(CompanionLook.name) opens a gift: \(inside)."
    }
}

struct OpenQuestList {
    let strip: Anchor<CGRect>
    let board: DailyQuestBoard
    let close: () -> Void
}

struct OpenQuestListKey: PreferenceKey {
    static var defaultValue: OpenQuestList? { nil }

    static func reduce(value: inout OpenQuestList?, nextValue: () -> OpenQuestList?) {
        value = value ?? nextValue()
    }
}

struct DailyQuestButton: View {
    let board: DailyQuestBoard

    @State private var isShowingQuests = false

    var body: some View {
        Button {
            isShowingQuests.toggle()
        } label: {
            DailyQuestStrip(board: board)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Daily quests")
        .accessibilityValue("\(board.completedCount) of \(board.statuses.count) done")
        .anchorPreference(key: OpenQuestListKey.self, value: .bounds) { strip in
            isShowingQuests ? OpenQuestList(strip: strip, board: board, close: { isShowingQuests = false }) : nil
        }
    }
}

extension View {
    func hostingQuestList() -> some View {
        overlayPreferenceValue(OpenQuestListKey.self) { open in
            GeometryReader { proxy in
                if let open {
                    let strip = proxy[open.strip]
                    let widestLeading = proxy.size.width - DailyQuestList.width - 2 * Spacing.large
                    ZStack(alignment: .topLeading) {
                        Color.clear
                            .contentShape(.rect)
                            .onTapGesture(perform: open.close)
                            .accessibilityHidden(true)
                        DailyQuestList(board: open.board, onClose: open.close)
                            .padding(Spacing.large)
                            .paperPanel()
                            .offset(x: max(0, min(strip.minX, widestLeading)), y: strip.maxY + Spacing.small)
                    }
                }
            }
        }
    }
}
