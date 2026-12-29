import Foundation

struct FocusedDrill: Identifiable {
    enum Origin {
        case path
        case coach
    }

    let id = UUID()
    let origin: Origin
    let title: String
    let detail: String
    let items: [DrillItemKey]
    let sprint: SprintProgress?
    var playsByEar = false
    var asksInOrder = false
}

enum DrillAnnouncement: Equatable {
    case giftOpened(GiftContents)
    case farGoalReached(FarGoal)
    case trophyEarned(title: String)
    case questDone(Quest)

    static func mostImportant(recorded: RecordedAnswer) -> DrillAnnouncement? {
        if let gift = recorded.openedGifts.last { return .giftOpened(gift) }
        if let farGoal = recorded.reachedFarGoalIDs.last.flatMap(FarGoals.goal(withID:)) { return .farGoalReached(farGoal) }
        if let trophy = Achievements.all.last(where: { recorded.earnedTrophyIDs.contains($0.id) }) { return .trophyEarned(title: trophy.title) }
        return recorded.completedQuests.last.map(DrillAnnouncement.questDone)
    }

    var text: String {
        switch self {
        case .giftOpened(.outfit(let outfit)): "Gift for \(Gifts.recipientName): \(outfit.rewardName)"
        case .giftOpened(.goldenFeather(let number)): "Gift for \(Gifts.recipientName): golden feather \(number)"
        case .farGoalReached(let goal): "Far goal reached: \(goal.title)"
        case .trophyEarned(let title): "Trophy earned: \(title)"
        case .questDone(let quest): "Quest done: \(quest.title)"
        }
    }

    var systemImage: String {
        switch self {
        case .giftOpened: "gift.fill"
        case .farGoalReached: "mountain.2.fill"
        case .trophyEarned: "trophy.fill"
        case .questDone: "star.fill"
        }
    }
}
