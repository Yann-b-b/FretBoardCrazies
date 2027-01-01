import Foundation

struct CorrectAnswer: Equatable {
    let key: DrillItemKey
    let combo: Int
    let isFast: Bool
    let standing: InstrumentStanding
    let reactionTime: TimeInterval
}

struct QuestDay: Codable, Equatable {
    var dayStart: Date
    var activity: QuestActivity
    var completedQuestIDs: [String]
}

struct RecordedAnswer: Equatable {
    let record: PlayerRecord
    let completedQuests: [Quest]
    let earnedTrophyIDs: [String]
    let reachedFarGoalIDs: [String]
    let openedGifts: [GiftContents]
}

struct PlayerRecord: Codable, Equatable {
    var totalCorrect = 0
    var bestCombo = 0
    var bestDayCount = 0
    var practiceDayCount = 0
    var bestBeltRank = Belt.white.rawValue
    var masteredNoteCount = 0
    var masteredStringCount = 0
    var questsCompleted = 0
    var perfectDayCount = 0
    var blackBeltInstrumentIDs: Set<String> = []
    var finishedPathInstrumentIDs: Set<String> = []
    var today: QuestDay?
    var practisedDayStarts: [Date] = []
    var practice = PracticeTally()
    var boardIDsKeptFromTrophies: Set<String>?

    static let none = PlayerRecord()
    static let keptPractisedDays = 400

    var bestBelt: Belt { Belt(rawValue: bestBeltRank) ?? .white }
    var giftsOpened: Int { Gifts.opened(questsCompleted: questsCompleted) }
    var goldenFeatherCount: Int { Gifts.goldenFeathers(giftsOpened: giftsOpened) }

    func activity(on now: Date, calendar: Calendar) -> QuestActivity {
        questDay(on: now, calendar: calendar)?.activity ?? QuestActivity()
    }

    func todayCount(on now: Date, calendar: Calendar) -> Int {
        activity(on: now, calendar: calendar).correctCount
    }

    func dayStreak(on now: Date, calendar: Calendar) -> Int {
        DayStreak.length(practisedDayStarts: practisedDayStarts, today: now, calendar: calendar)
    }

    func keepingBoardsOwnedThroughTrophies() -> PlayerRecord {
        guard boardIDsKeptFromTrophies == nil else { return self }
        var next = self
        next.boardIDsKeptFromTrophies = Cosmetics.boardsOwnedThroughTrophies(in: self)
        return next
    }

    func recordingMiss(now: Date) -> PlayerRecord {
        var next = self
        next.practice = practice.recordingWrong(now: now)
        return next
    }

    func recordingStanding(_ standing: InstrumentStanding) -> PlayerRecord {
        var next = self
        next.bestBeltRank = max(bestBeltRank, standing.belt.rawValue)
        next.masteredNoteCount = max(masteredNoteCount, standing.masteredNoteCount)
        next.masteredStringCount = max(masteredStringCount, standing.masteredStringCount)
        if standing.belt == .black {
            next.blackBeltInstrumentIDs.insert(Instrument.familyID(ofInstrumentID: standing.instrumentID))
        }
        if standing.hasFinishedPath {
            next.finishedPathInstrumentIDs.insert(Instrument.familyID(ofInstrumentID: standing.instrumentID))
        }
        return next
    }

    func recording(_ answer: CorrectAnswer, quests: [Quest], now: Date, calendar: Calendar) -> RecordedAnswer {
        let continued = questDay(on: now, calendar: calendar)
        let activity = (continued?.activity ?? QuestActivity()).recording(answer)
        let alreadyCompleted = continued?.completedQuestIDs ?? []
        let completedNow = quests.filter { $0.isComplete(in: activity) && !alreadyCompleted.contains($0.id) }
        let completedToday = alreadyCompleted + completedNow.map(\.id)
        let finishedTheDay = !completedNow.isEmpty && !quests.isEmpty && quests.allSatisfy { completedToday.contains($0.id) }

        var next = recordingStanding(answer.standing)
        next.totalCorrect += 1
        next.bestCombo = max(bestCombo, answer.combo)
        next.bestDayCount = max(bestDayCount, activity.correctCount)
        next.practiceDayCount += continued == nil ? 1 : 0
        next.questsCompleted += completedNow.count
        next.perfectDayCount += finishedTheDay ? 1 : 0
        next.today = QuestDay(dayStart: calendar.startOfDay(for: now), activity: activity, completedQuestIDs: completedToday)
        next.practisedDayStarts = Self.mostRecentDays(practisedDayStarts + [calendar.startOfDay(for: now)])
        next.practice = practice.recordingCorrect(reactionTime: answer.reactionTime, now: now)
        return RecordedAnswer(
            record: next,
            completedQuests: completedNow,
            earnedTrophyIDs: Achievements.all.filter { $0.isEarned(in: next) && !$0.isEarned(in: self) }.map(\.id),
            reachedFarGoalIDs: FarGoals.all.filter { $0.isReached(in: next) && !$0.isReached(in: self) }.map(\.id),
            openedGifts: (giftsOpened..<next.giftsOpened).map { Gifts.contents(ofGift: $0 + 1) }
        )
    }

    static func rebuilt(fromHistories histories: [[DailyRecord]], bestCombo: Int, now: Date, calendar: Calendar) -> PlayerRecord {
        var repsByDay: [Date: Int] = [:]
        for record in histories.joined() where record.reps > 0 {
            repsByDay[calendar.startOfDay(for: record.dayStart), default: 0] += record.reps
        }
        let todayStart = calendar.startOfDay(for: now)
        let today = repsByDay[todayStart].map { reps in
            QuestDay(dayStart: todayStart, activity: QuestActivity(correctCount: reps), completedQuestIDs: [])
        }
        return PlayerRecord(
            totalCorrect: repsByDay.values.reduce(0, +),
            bestCombo: bestCombo,
            bestDayCount: repsByDay.values.max() ?? 0,
            practiceDayCount: repsByDay.count,
            today: today,
            practisedDayStarts: mostRecentDays(Array(repsByDay.keys))
        )
    }

    private static func mostRecentDays(_ dayStarts: [Date]) -> [Date] {
        Array(Set(dayStarts).sorted().suffix(keptPractisedDays))
    }

    private func questDay(on now: Date, calendar: Calendar) -> QuestDay? {
        guard let today, calendar.localDay(ofStoredDayStart: today.dayStart) == calendar.startOfDay(for: now) else { return nil }
        return today
    }
}

extension PlayerRecord {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        func count(_ key: CodingKeys) throws -> Int {
            try container.decodeIfPresent(Int.self, forKey: key) ?? 0
        }
        self.init(
            totalCorrect: try count(.totalCorrect),
            bestCombo: try count(.bestCombo),
            bestDayCount: try count(.bestDayCount),
            practiceDayCount: try count(.practiceDayCount),
            bestBeltRank: try count(.bestBeltRank),
            masteredNoteCount: try count(.masteredNoteCount),
            masteredStringCount: try count(.masteredStringCount),
            questsCompleted: try count(.questsCompleted),
            perfectDayCount: try count(.perfectDayCount),
            blackBeltInstrumentIDs: try container.decodeIfPresent(Set<String>.self, forKey: .blackBeltInstrumentIDs) ?? [],
            finishedPathInstrumentIDs: try container.decodeIfPresent(Set<String>.self, forKey: .finishedPathInstrumentIDs) ?? [],
            today: try container.decodeIfPresent(QuestDay.self, forKey: .today),
            practisedDayStarts: try container.decodeIfPresent([Date].self, forKey: .practisedDayStarts) ?? [],
            practice: try container.decodeIfPresent(PracticeTally.self, forKey: .practice) ?? PracticeTally(),
            boardIDsKeptFromTrophies: try container.decodeIfPresent(Set<String>.self, forKey: .boardIDsKeptFromTrophies)
        )
    }
}
