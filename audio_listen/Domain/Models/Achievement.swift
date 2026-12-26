import Foundation

enum TrophyEmblem: String, CaseIterable {
    case pick, medal, record
    case bronzeCup, silverCup, goldCup
    case metronome, amp
    case skyCalendar, violetCalendar, goldCalendar
    case jadeStar, goldStar
    case sun, rosette
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let emblem: TrophyEmblem
    let goal: Int
    let measure: (PlayerRecord) -> Int

    func reached(in record: PlayerRecord) -> Int {
        min(measure(record), goal)
    }

    func isEarned(in record: PlayerRecord) -> Bool {
        measure(record) >= goal
    }
}

enum Achievements {
    private static let fastSeconds = Int(DrillTuning.fastReactionSeconds)

    static let firstNotes = Achievement(id: "first-notes", title: "First notes", detail: "10 correct answers", emblem: .pick, goal: 10, measure: \.totalCorrect)
    static let tenCombo = Achievement(id: "ten-combo", title: "10 combo", detail: "10 in a row, each under \(fastSeconds) s", emblem: .bronzeCup, goal: 10, measure: \.bestCombo)
    static let threeDays = Achievement(id: "three-days", title: "Three days", detail: "Practise on 3 days", emblem: .skyCalendar, goal: 3, measure: \.practiceDayCount)
    static let fiftyInADay = Achievement(id: "fifty-in-a-day", title: "50 in a day", detail: "50 correct in one day", emblem: .metronome, goal: 50, measure: \.bestDayCount)
    static let fiveQuests = Achievement(id: "five-quests", title: "Quest starter", detail: "Finish 5 daily quests", emblem: .jadeStar, goal: 5, measure: \.questsCompleted)

    static let twentyFiveCombo = Achievement(id: "twenty-five-combo", title: "25 combo", detail: "25 in a row, each under \(fastSeconds) s", emblem: .silverCup, goal: 25, measure: \.bestCombo)
    static let fiveHundredNotes = Achievement(id: "five-hundred-notes", title: "500 notes", detail: "500 correct answers", emblem: .medal, goal: 500, measure: \.totalCorrect)
    static let sevenDays = Achievement(id: "seven-days", title: "Seven days", detail: "Practise on 7 days", emblem: .violetCalendar, goal: 7, measure: \.practiceDayCount)
    static let perfectDay = Achievement(id: "perfect-day", title: "Perfect day", detail: "All 3 quests in one day", emblem: .sun, goal: 1, measure: \.perfectDayCount)
    static let hundredInADay = Achievement(id: "hundred-in-a-day", title: "100 in a day", detail: "100 correct in one day", emblem: .amp, goal: 100, measure: \.bestDayCount)

    static let stringMaster = Achievement(id: "string-master", title: "String master", detail: "Master every note on a string", emblem: .rosette, goal: 1, measure: \.masteredStringCount)
    static let fiftyCombo = Achievement(id: "fifty-combo", title: "50 combo", detail: "50 in a row, each under \(fastSeconds) s", emblem: .goldCup, goal: 50, measure: \.bestCombo)
    static let twentyFiveQuests = Achievement(id: "twenty-five-quests", title: "Quest hunter", detail: "Finish 25 daily quests", emblem: .goldStar, goal: 25, measure: \.questsCompleted)
    static let twoThousandNotes = Achievement(id: "two-thousand-notes", title: "2,000 notes", detail: "2,000 correct answers", emblem: .record, goal: 2000, measure: \.totalCorrect)
    static let thirtyDays = Achievement(id: "thirty-days", title: "Thirty days", detail: "Practise on 30 days", emblem: .goldCalendar, goal: 30, measure: \.practiceDayCount)

    static let all = [
        firstNotes, tenCombo, threeDays, fiftyInADay, fiveQuests,
        twentyFiveCombo, fiveHundredNotes, sevenDays, perfectDay, hundredInADay,
        stringMaster, fiftyCombo, twentyFiveQuests, twoThousandNotes, thirtyDays
    ]

    static func earnedIDs(in record: PlayerRecord) -> Set<String> {
        Set(all.filter { $0.isEarned(in: record) }.map(\.id))
    }
}
