import Combine
import Foundation

final class SessionProgress: ObservableObject {
    @Published private(set) var tally: SessionTally

    init(tally: SessionTally) {
        self.tally = tally
    }

    func recordCorrect() -> Bool {
        tally.recordCorrect()
    }
}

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
    let session: SessionProgress?
}

enum DrillAnnouncement: Equatable {
    case sessionGoalReached(goal: Int)
    case giftOpened(GiftContents)
    case farGoalReached(FarGoal)
    case trophyEarned(title: String)
    case questDone(Quest)

    static func mostImportant(reachedSessionGoal: Int?, recorded: RecordedAnswer) -> DrillAnnouncement? {
        if let goal = reachedSessionGoal { return .sessionGoalReached(goal: goal) }
        if let gift = recorded.openedGifts.last { return .giftOpened(gift) }
        if let farGoal = recorded.reachedFarGoalIDs.last.flatMap(FarGoals.goal(withID:)) { return .farGoalReached(farGoal) }
        if let trophy = Achievements.all.last(where: { recorded.earnedTrophyIDs.contains($0.id) }) { return .trophyEarned(title: trophy.title) }
        return recorded.completedQuests.last.map(DrillAnnouncement.questDone)
    }

    var text: String {
        switch self {
        case .sessionGoalReached(let goal): "Session goal reached: \(goal) notes. Keep going if you like"
        case .giftOpened(.outfit(let outfit)): "Gift for \(Gifts.recipientName): \(outfit.rewardName)"
        case .giftOpened(.goldenFeather(let number)): "Gift for \(Gifts.recipientName): golden feather \(number)"
        case .farGoalReached(let goal): "Far goal reached: \(goal.title)"
        case .trophyEarned(let title): "Trophy earned: \(title)"
        case .questDone(let quest): "Quest done: \(quest.title)"
        }
    }

    var systemImage: String {
        switch self {
        case .sessionGoalReached: "flag.checkered"
        case .giftOpened: "gift.fill"
        case .farGoalReached: "mountain.2.fill"
        case .trophyEarned: "trophy.fill"
        case .questDone: "star.fill"
        }
    }
}
