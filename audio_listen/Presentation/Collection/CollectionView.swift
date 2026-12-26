import SwiftUI

struct CollectionView: View {
    enum Page: String, CaseIterable {
        case shelf = "Shelf"
        case companion = "Riff"
        case looks = "Looks"

        var title: String {
            switch self {
            case .shelf: "Trophy shelf"
            case .companion: "\(CompanionLook.name)'s wardrobe"
            case .looks: "Drill looks"
            }
        }

        var slots: [CosmeticSlot] {
            switch self {
            case .shelf: []
            case .companion: CosmeticSlot.companionWardrobe
            case .looks: CosmeticSlot.drillLooks
            }
        }
    }

    let playerRecordStore: PlayerRecordStore
    let celebratedTrophyStore: CelebratedTrophyStore
    let questBoard: () -> DailyQuestBoard

    @EnvironmentObject private var subscription: SubscriptionState
    @EnvironmentObject private var notices: UnlockNotices
    @State private var page = Page.shelf
    @State private var record = PlayerRecord.none
    @State private var isShowingPaywall = false
    @State private var celebratingTrophyIDs: Set<String> = []

    private static let pageSwitchWidth: CGFloat = 280
    private static let looksRule = "Each trophy on the shelf unlocks one look. Pro adds a board and a flame."
    private static let looksColumns = Array(repeating: GridItem(.flexible(), spacing: Spacing.small), count: 9)
    private static let slotTitleWidth: CGFloat = 84

    private var access: CollectionAccess {
        CollectionAccess(record: record, isPro: subscription.isSubscribed)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            header
            switch page {
            case .shelf:
                ScrollView {
                    TrophyShelfView(record: record, celebratingTrophyIDs: celebratingTrophyIDs)
                        .padding(.bottom, Spacing.small)
                }
                .scrollRestingOnLaunchGrid()
            case .companion:
                WardrobeView(record: record, access: access, board: questBoard(), newIDs: notices.newIDs) { isShowingPaywall = true }
            case .looks:
                ScrollView {
                    looks
                        .padding(.bottom, Spacing.small)
                }
                .scrollRestingOnLaunchGrid()
            }
        }
        .padding(.horizontal, Spacing.medium)
        .padding(.top, Spacing.small)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background { PaperBackdrop(assetName: "bg-progress") }
        .paywall(isPresented: $isShowingPaywall)
        .onAppear {
            record = playerRecordStore.load()
            celebratingTrophyIDs = celebratedTrophyStore.takeUncelebrated(from: Achievements.earnedIDs(in: record))
        }
        .onChange(of: page) { leftPage, _ in
            markSeen(on: leftPage)
            celebratingTrophyIDs = []
        }
        .onDisappear { markSeen(on: page) }
    }

    private var header: some View {
        HStack(spacing: Spacing.medium) {
            Text(page.title)
                .screenTitleStyle()
            if page == .looks {
                Text(Self.looksRule)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                    .lineLimit(2)
                    .minimumScaleFactor(Typeface.tightFitScale)
            }
            Spacer(minLength: 0)
            ChoiceChips(
                options: Page.allCases.map { page in
                    ChoiceChips.Option(value: page, title: page.rawValue, showsDot: hasNews(on: page))
                },
                selection: $page
            )
            .paperPanel(cornerRadius: Radius.panel + Spacing.xSmall)
            .frame(width: Self.pageSwitchWidth)
        }
    }

    private var looks: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            ForEach(CosmeticSlot.drillLooks) { slot in
                HStack(spacing: Spacing.small) {
                    Text(slot.title)
                        .eyebrowStyle()
                        .lineLimit(1)
                        .minimumScaleFactor(Typeface.tightFitScale)
                        .frame(width: Self.slotTitleWidth, alignment: .leading)
                        .padding(.leading, Spacing.small)
                    CosmeticGrid(slot: slot, access: access, newIDs: notices.newIDs, columns: Self.looksColumns) { isShowingPaywall = true }
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, Spacing.xSmall)
    }

    private func cosmeticIDs(on page: Page) -> Set<String> {
        Set(Cosmetics.all.filter { page.slots.contains($0.slot) }.map(\.id))
    }

    private func hasNews(on page: Page) -> Bool {
        !cosmeticIDs(on: page).isDisjoint(with: notices.newIDs)
    }

    private func markSeen(on page: Page) {
        notices.markSeen(cosmeticIDs(on: page))
    }
}
