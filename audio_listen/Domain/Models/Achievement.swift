import Foundation

enum TrophyGroup: String, CaseIterable, Identifiable {
    case streaks
    case volume
    case days
    case mastery

    var id: Self { self }

    var title: String {
        switch self {
        case .streaks: "Streaks"
        case .volume: "Notes played"
        case .days: "Days practised"
        case .mastery: "Notes and strings mastered"
        }
    }
}

struct Achievement: Identifiable {
    let id: String
    let group: TrophyGroup
    let title: String
    let detail: String
    let spriteName: String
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
    private static let streakRule = "in a row under \(Int(DrillTuning.fastReactionSeconds)) s"

    static let tenStreak = Achievement(
        id: "ten-streak", group: .streaks, title: "10 streak", detail: "10 \(streakRule)",
        spriteName: "trophy-bronze", goal: 10, measure: \.bestCombo
    )
    static let twentyFiveStreak = Achievement(
        id: "twenty-five-streak", group: .streaks, title: "25 streak", detail: "25 \(streakRule)",
        spriteName: "trophy-silver", goal: 25, measure: \.bestCombo
    )
    static let fiftyStreak = Achievement(
        id: "fifty-streak", group: .streaks, title: "50 streak", detail: "50 \(streakRule)",
        spriteName: "trophy-gold", goal: 50, measure: \.bestCombo
    )
    static let hundredStreak = Achievement(
        id: "hundred-streak", group: .streaks, title: "100 streak", detail: "100 \(streakRule)",
        spriteName: "trophy-crown", goal: 100, measure: \.bestCombo
    )

    static let firstNotes = Achievement(
        id: "first-notes", group: .volume, title: "First notes", detail: "10 correct",
        spriteName: "keepsake-note", goal: 10, measure: \.totalCorrect
    )
    static let hundredInADay = Achievement(
        id: "hundred-in-a-day", group: .volume, title: "100 in a day", detail: "100 correct in a day",
        spriteName: "keepsake-medal", goal: 100, measure: \.bestDayCount
    )
    static let fiveHundredNotes = Achievement(
        id: "five-hundred-notes", group: .volume, title: "500 notes", detail: "500 correct",
        spriteName: "keepsake-amp", goal: 500, measure: \.totalCorrect
    )
    static let thousandNotes = Achievement(
        id: "thousand-notes", group: .volume, title: "1,000 notes", detail: "1,000 correct",
        spriteName: "keepsake-record", goal: 1000, measure: \.totalCorrect
    )
    static let fiveThousandNotes = Achievement(
        id: "five-thousand-notes", group: .volume, title: "5,000 notes", detail: "5,000 correct",
        spriteName: "keepsake-record-platinum", goal: 5000, measure: \.totalCorrect
    )

    static let threeDayHabit = Achievement(
        id: "three-day-habit", group: .days, title: "3 days", detail: "Practise on 3 days",
        spriteName: "keepsake-metronome", goal: 3, measure: \.practiceDayCount
    )
    static let sevenDayHabit = Achievement(
        id: "seven-day-habit", group: .days, title: "7 days", detail: "Practise on 7 days",
        spriteName: "keepsake-calendar-week", goal: 7, measure: \.practiceDayCount
    )
    static let thirtyDayHabit = Achievement(
        id: "thirty-day-habit", group: .days, title: "30 days", detail: "Practise on 30 days",
        spriteName: "keepsake-calendar-month", goal: 30, measure: \.practiceDayCount
    )
    static let hundredDayHabit = Achievement(
        id: "hundred-day-habit", group: .days, title: "100 days", detail: "Practise on 100 days",
        spriteName: "keepsake-calendar-hundred", goal: 100, measure: \.practiceDayCount
    )

    static let firstNoteMastered = Achievement(
        id: "first-note-mastered", group: .mastery, title: "First mastery", detail: "Master 1 note",
        spriteName: "keepsake-star", goal: 1, measure: \.masteredNoteCount
    )
    static let twelveNotesMastered = Achievement(
        id: "twelve-notes-mastered", group: .mastery, title: "A dozen", detail: "Master 12 notes",
        spriteName: "keepsake-gem", goal: 12, measure: \.masteredNoteCount
    )
    static let oneStringMastered = Achievement(
        id: "one-string-mastered", group: .mastery, title: "One string", detail: "Master a whole string",
        spriteName: "keepsake-rosette-blue", goal: 1, measure: \.masteredStringCount
    )
    static let twoStringsMastered = Achievement(
        id: "two-strings-mastered", group: .mastery, title: "Two strings", detail: "Master 2 strings",
        spriteName: "keepsake-rosette-red", goal: 2, measure: \.masteredStringCount
    )
    static let fourStringsMastered = Achievement(
        id: "four-strings-mastered", group: .mastery, title: "Four strings", detail: "Master 4 strings",
        spriteName: "keepsake-rosette-gold", goal: 4, measure: \.masteredStringCount
    )

    static let all = [
        tenStreak, twentyFiveStreak, fiftyStreak, hundredStreak,
        firstNotes, hundredInADay, fiveHundredNotes, thousandNotes, fiveThousandNotes,
        threeDayHabit, sevenDayHabit, thirtyDayHabit, hundredDayHabit,
        firstNoteMastered, twelveNotesMastered, oneStringMastered, twoStringsMastered, fourStringsMastered
    ]

    static func trophies(in group: TrophyGroup) -> [Achievement] {
        all.filter { $0.group == group }
    }

    static func earnedIDs(in record: PlayerRecord) -> Set<String> {
        Set(all.filter { $0.isEarned(in: record) }.map(\.id))
    }
}
