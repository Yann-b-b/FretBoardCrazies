import SwiftUI

extension TrophyEmblem {
    var assetName: String {
        switch self {
        case .pick: "keepsake-pick"
        case .medal: "keepsake-medal"
        case .record: "keepsake-record"
        case .bronzeCup: "trophy-bronze"
        case .silverCup: "trophy-silver"
        case .goldCup: "trophy-gold"
        case .metronome: "keepsake-metronome"
        case .amp: "keepsake-amp"
        case .skyCalendar: "keepsake-calendar-sky"
        case .violetCalendar: "keepsake-calendar-violet"
        case .goldCalendar: "keepsake-calendar-gold"
        case .jadeStar: "keepsake-star-jade"
        case .goldStar: "keepsake-star-gold"
        case .sun: "keepsake-sun"
        case .rosette: "keepsake-rosette"
        }
    }
}

struct TrophyShelfView: View {
    let record: PlayerRecord

    private static let trophiesPerShelf = 5

    private var shelves: [[Achievement]] {
        stride(from: 0, to: Achievements.all.count, by: Self.trophiesPerShelf).map { start in
            Array(Achievements.all[start..<min(start + Self.trophiesPerShelf, Achievements.all.count)])
        }
    }

    private var earnedCount: Int { Achievements.earnedIDs(in: record).count }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text("Belts · best on any instrument")
                .eyebrowStyle()
                .padding(.leading, Spacing.small)
            shelf(Belt.allCases, id: \.self) { belt in
                ShelfFigure(assetName: belt.assetName, isEarned: !belt.outranks(record.bestBelt))
            } caption: { belt in
                BeltCaption(belt: belt, isEarned: !belt.outranks(record.bestBelt))
            }
            Text("Trophies · \(earnedCount) of \(Achievements.all.count)")
                .eyebrowStyle()
                .padding(.leading, Spacing.small)
            ForEach(shelves, id: \.first?.id) { trophies in
                shelf(trophies, id: \.id) { trophy in
                    ShelfFigure(assetName: trophy.emblem.assetName, isEarned: trophy.isEarned(in: record))
                } caption: { trophy in
                    TrophyCaption(trophy: trophy, record: record)
                }
            }
        }
    }

    private func shelf<Item, ID: Hashable>(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        @ViewBuilder figure: @escaping (Item) -> some View,
        @ViewBuilder caption: @escaping (Item) -> some View
    ) -> some View {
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
    let assetName: String
    let isEarned: Bool

    private static let height: CGFloat = 70

    var body: some View {
        figure
            .frame(height: Self.height)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var figure: some View {
        if isEarned {
            Image(decorative: assetName)
                .resizable()
                .scaledToFit()
        } else {
            Image(decorative: assetName)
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
                Label(outfit.rewardName, systemImage: isEarned ? "checkmark.seal.fill" : "lock.fill")
                    .font(Typeface.eyebrow)
                    .foregroundStyle(isEarned ? Palette.jade : Palette.inkSoft)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(Typeface.tightFitScale)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(belt.displayName) belt, \(isEarned ? "earned" : "not earned yet")")
    }
}

private struct TrophyCaption: View {
    let trophy: Achievement
    let record: PlayerRecord

    private var isEarned: Bool { trophy.isEarned(in: record) }

    private var status: String {
        let progress = isEarned ? "Earned" : "\(trophy.reached(in: record)) / \(trophy.goal)"
        return [progress, Cosmetics.unlocked(by: trophy)?.rewardName].compactMap(\.self).joined(separator: " · ")
    }

    var body: some View {
        VStack(spacing: Spacing.hairline) {
            Text(trophy.title)
                .font(Typeface.sectionTitle)
                .foregroundStyle(isEarned ? Palette.ink : Palette.inkSoft)
            Text(trophy.detail)
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
            Text(status)
                .font(Typeface.caption)
                .monospacedDigit()
                .foregroundStyle(isEarned ? Palette.jade : Palette.inkSoft)
        }
        .lineLimit(1)
        .minimumScaleFactor(Typeface.tightFitScale)
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .combine)
    }
}
