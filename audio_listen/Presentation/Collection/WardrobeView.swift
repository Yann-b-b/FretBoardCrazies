import SwiftUI

struct WardrobeView: View {
    let access: CollectionAccess
    let board: DailyQuestBoard
    let newIDs: Set<String>
    let onNeedsPro: () -> Void

    @Environment(\.activeStyle) private var activeStyle

    private static let companionColumnWidth: CGFloat = 200
    private static let companionSize: CGFloat = 150
    private static let columns = Array(repeating: GridItem(.flexible(), spacing: Spacing.small), count: 6)

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.large) {
            VStack(spacing: Spacing.small) {
                CompanionView(look: activeStyle.companion, expression: .cheer)
                    .frame(width: Self.companionSize, height: Self.companionSize)
                Text(Cosmetics.unlockRuleSummary)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(width: Self.companionColumnWidth)
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.small) {
                    DailyQuestButton(board: board)
                    ForEach(CosmeticSlot.companionWardrobe) { slot in
                        Text(slot.title)
                            .eyebrowStyle()
                            .padding(.leading, Spacing.small)
                        CosmeticGrid(slot: slot, access: access, newIDs: newIDs, columns: Self.columns, onNeedsPro: onNeedsPro)
                    }
                }
                .padding(.top, Spacing.xSmall)
                .padding(.trailing, Spacing.xSmall)
                .padding(.bottom, Spacing.small)
            }
        }
    }
}
