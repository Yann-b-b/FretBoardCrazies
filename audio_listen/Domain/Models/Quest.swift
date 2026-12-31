import Foundation

struct QuestActivity: Codable, Equatable {
    var correctCount = 0
    var bestCombo = 0
    var fastAnswers = 0
    var strings: Set<Int> = []
    var noteNames: Set<NoteName> = []

    func recording(_ answer: CorrectAnswer) -> QuestActivity {
        QuestActivity(
            correctCount: correctCount + 1,
            bestCombo: max(bestCombo, answer.combo),
            fastAnswers: fastAnswers + (answer.isFast ? 1 : 0),
            strings: strings.union([answer.key.string]),
            noteNames: noteNames.union([answer.key.noteName])
        )
    }
}

enum QuestMeasure: Equatable {
    case correctAnswers
    case bestCombo
    case fastAnswers
    case differentStrings
    case differentNotes

    func value(in activity: QuestActivity) -> Int {
        switch self {
        case .correctAnswers: activity.correctCount
        case .bestCombo: activity.bestCombo
        case .fastAnswers: activity.fastAnswers
        case .differentStrings: activity.strings.count
        case .differentNotes: activity.noteNames.count
        }
    }
}

struct Quest: Identifiable, Equatable {
    let id: String
    let title: String
    let detail: String
    let goal: Int
    let measure: QuestMeasure

    func progress(in activity: QuestActivity) -> Int {
        min(measure.value(in: activity), goal)
    }

    func isComplete(in activity: QuestActivity) -> Bool {
        measure.value(in: activity) >= goal
    }
}

enum QuestCatalogue {
    static let questsPerDay = 3

    static let volumePool = [
        Quest(id: "warm-up", title: "Warm-up", detail: "Get 20 notes right today", goal: 20, measure: .correctAnswers),
        Quest(id: "solid-session", title: "Solid session", detail: "Get 30 notes right today", goal: 30, measure: .correctAnswers),
        Quest(id: "deep-practice", title: "Deep practice", detail: "Get 40 notes right today", goal: 40, measure: .correctAnswers)
    ]

    static let speedPool = [
        Quest(id: "on-a-roll", title: "On a roll", detail: "Reach an 8 combo", goal: 8, measure: .bestCombo),
        Quest(id: "hot-streak", title: "Hot streak", detail: "Reach a 10 combo", goal: 10, measure: .bestCombo),
        Quest(
            id: "quick-fingers",
            title: "Quick fingers",
            detail: "Answer 12 notes fast: \(Int(SprintMedium.touch.fastAnswerSeconds)) s tapped, \(Int(SprintMedium.instrument.fastAnswerSeconds)) s played",
            goal: 12,
            measure: .fastAnswers
        )
    ]

    static let breadthPool = [
        Quest(id: "string-hopper", title: "String hopper", detail: "Practise 2 different strings", goal: 2, measure: .differentStrings),
        Quest(id: "string-explorer", title: "String explorer", detail: "Practise 3 different strings", goal: 3, measure: .differentStrings),
        Quest(id: "note-collector", title: "Note collector", detail: "Get 7 different notes right", goal: 7, measure: .differentNotes)
    ]

    private static let referenceDay = DateComponents(year: 2026, month: 1, day: 1)
    private static let speedSalt: UInt64 = 23
    private static let breadthSalt: UInt64 = 37

    static func dailyQuests(dayNumber: Int) -> [Quest] {
        [
            volumePool[((dayNumber % volumePool.count) + volumePool.count) % volumePool.count],
            speedPool[scrambledIndex(dayNumber: dayNumber, salt: speedSalt, count: speedPool.count)],
            breadthPool[scrambledIndex(dayNumber: dayNumber, salt: breadthSalt, count: breadthPool.count)]
        ]
    }

    static func dailyQuests(on date: Date, calendar: Calendar) -> [Quest] {
        dailyQuests(dayNumber: dayNumber(for: date, calendar: calendar))
    }

    static func dayNumber(for date: Date, calendar: Calendar) -> Int {
        guard let reference = calendar.date(from: referenceDay) else { return 0 }
        return calendar.dateComponents([.day], from: reference, to: calendar.startOfDay(for: date)).day ?? 0
    }

    private static func scrambledIndex(dayNumber: Int, salt: UInt64, count: Int) -> Int {
        var mixed = UInt64(bitPattern: Int64(dayNumber)) &* 0x9E37_79B9_7F4A_7C15 &+ salt &* 0xD1B5_4A32_D192_ED03
        mixed ^= mixed >> 31
        mixed &*= 0xBF58_476D_1CE4_E5B9
        mixed ^= mixed >> 29
        return Int(mixed % UInt64(count))
    }
}

enum GiftContents: Equatable {
    case outfit(Cosmetic)
    case goldenFeather(number: Int)
}

enum Gifts {
    static let questsPerGift = 3
    static let recipientName = "Riff"

    static var outfitCount: Int {
        Cosmetics.all.count { cosmetic in
            if case .gift = cosmetic.unlock { return true }
            return false
        }
    }

    static func opened(questsCompleted: Int) -> Int {
        questsCompleted / questsPerGift
    }

    static func questsTowardsNext(questsCompleted: Int) -> Int {
        questsCompleted % questsPerGift
    }

    static func goldenFeathers(giftsOpened: Int) -> Int {
        max(0, giftsOpened - outfitCount)
    }

    static func contents(ofGift number: Int) -> GiftContents {
        if let outfit = Cosmetics.gift(number: number) {
            return .outfit(outfit)
        }
        return .goldenFeather(number: number - outfitCount)
    }
}

struct QuestStatus: Identifiable, Equatable {
    let quest: Quest
    let progress: Int

    var id: String { quest.id }
    var isComplete: Bool { progress >= quest.goal }
}

struct DailyQuestBoard: Equatable {
    let statuses: [QuestStatus]
    let questsTowardsNextGift: Int
    let nextGift: GiftContents

    init(statuses: [QuestStatus], questsTowardsNextGift: Int, nextGift: GiftContents) {
        self.statuses = statuses
        self.questsTowardsNextGift = questsTowardsNextGift
        self.nextGift = nextGift
    }

    init(record: PlayerRecord, quests: [Quest], now: Date, calendar: Calendar) {
        let activity = record.activity(on: now, calendar: calendar)
        statuses = quests.map { QuestStatus(quest: $0, progress: $0.progress(in: activity)) }
        questsTowardsNextGift = Gifts.questsTowardsNext(questsCompleted: record.questsCompleted)
        nextGift = Gifts.contents(ofGift: record.giftsOpened + 1)
    }

    var completedCount: Int { statuses.count(where: \.isComplete) }
}
