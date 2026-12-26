import Foundation

struct CorrectAnswer: Equatable {
    let key: DrillItemKey
    let combo: Int
    let isFast: Bool
    let belt: Belt
    let masteredStringCount: Int
}

struct QuestDay: Codable, Equatable {
    var dayStart: Date
    var activity: QuestActivity
    var completedQuestIDs: [String]
}

struct RecordedAnswer: Equatable {
    let record: PlayerRecord
    let completedQuests: [Quest]
}

struct PlayerRecord: Codable, Equatable {
    var totalCorrect = 0
    var bestCombo = 0
    var bestDayCount = 0
    var practiceDayCount = 0
    var bestBeltRank = Belt.white.rawValue
    var masteredStringCount = 0
    var questsCompleted = 0
    var perfectDayCount = 0
    var today: QuestDay?

    static let none = PlayerRecord()

    var bestBelt: Belt { Belt(rawValue: bestBeltRank) ?? .white }
    var giftsOpened: Int { Gifts.opened(questsCompleted: questsCompleted) }

    func activity(on now: Date, calendar: Calendar) -> QuestActivity {
        questDay(on: now, calendar: calendar)?.activity ?? QuestActivity()
    }

    func recording(_ answer: CorrectAnswer, quests: [Quest], now: Date, calendar: Calendar) -> RecordedAnswer {
        let continued = questDay(on: now, calendar: calendar)
        let activity = (continued?.activity ?? QuestActivity()).recording(answer)
        let alreadyCompleted = continued?.completedQuestIDs ?? []
        let completedNow = quests.filter { $0.isComplete(in: activity) && !alreadyCompleted.contains($0.id) }
        let completedToday = alreadyCompleted + completedNow.map(\.id)
        let finishedTheDay = !completedNow.isEmpty && !quests.isEmpty && quests.allSatisfy { completedToday.contains($0.id) }

        var next = self
        next.totalCorrect += 1
        next.bestCombo = max(bestCombo, answer.combo)
        next.bestDayCount = max(bestDayCount, activity.correctCount)
        next.practiceDayCount += continued == nil ? 1 : 0
        next.bestBeltRank = max(bestBeltRank, answer.belt.rawValue)
        next.masteredStringCount = max(masteredStringCount, answer.masteredStringCount)
        next.questsCompleted += completedNow.count
        next.perfectDayCount += finishedTheDay ? 1 : 0
        next.today = QuestDay(dayStart: calendar.startOfDay(for: now), activity: activity, completedQuestIDs: completedToday)
        return RecordedAnswer(record: next, completedQuests: completedNow)
    }

    static func rebuilt(
        fromHistories histories: [[DailyRecord]],
        bestCombo: Int,
        bestBelt: Belt,
        masteredStringCount: Int,
        calendar: Calendar
    ) -> PlayerRecord {
        var repsByDay: [Date: Int] = [:]
        for record in histories.joined() {
            repsByDay[calendar.startOfDay(for: record.dayStart), default: 0] += record.reps
        }
        return PlayerRecord(
            totalCorrect: repsByDay.values.reduce(0, +),
            bestCombo: bestCombo,
            bestDayCount: repsByDay.values.max() ?? 0,
            practiceDayCount: repsByDay.count,
            bestBeltRank: bestBelt.rawValue,
            masteredStringCount: masteredStringCount
        )
    }

    private func questDay(on now: Date, calendar: Calendar) -> QuestDay? {
        guard let today, calendar.isDate(today.dayStart, inSameDayAs: now) else { return nil }
        return today
    }
}
