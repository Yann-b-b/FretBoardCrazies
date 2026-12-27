import Foundation

protocol DailyHistoryRecording {
    func recordCorrect(for instrument: Instrument, now: Date, reactionTime: TimeInterval, masteredCount: Int)
}

protocol PlayerRecordKeeping {
    func recordCorrect(_ answer: CorrectAnswer, quests: [Quest], now: Date) -> RecordedAnswer
    func recordMiss(now: Date)
    func dayStreak(now: Date) -> Int
    func todayCount(now: Date) -> Int
    func questBoard(quests: [Quest], now: Date) -> DailyQuestBoard
}
