#if DEBUG
import Foundation

extension FrameFixture {
    struct Habit: Decodable {
        let streakDays: Int
        let notificationsDenied: Bool
    }

    private static let seededTally = PracticeTally(correct: 1840, wrong: 212, secondsPractised: 18_420, answerSeconds: 3_128, lastAnswerAt: nil)

    var reminderScheduler: PracticeReminderScheduling {
        HeldReminderScheduler(grantsPermission: habit?.notificationsDenied != true)
    }

    func withPracticeTotals(_ record: PlayerRecord) -> PlayerRecord {
        guard hasPractisedOnEarlierDays else { return record }
        var seeded = record
        seeded.practice = Self.seededTally
        return seeded
    }

    func withHabit(_ record: PlayerRecord) -> PlayerRecord {
        guard let habit else { return record }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Self.referenceDate)
        var seeded = record
        seeded.practisedDayStarts = (0..<habit.streakDays)
            .compactMap { calendar.date(byAdding: .day, value: -($0 + 1), to: today) }
            .sorted()
        seeded.practiceDayCount = max(record.practiceDayCount, habit.streakDays)
        return seeded
    }
}

private struct HeldReminderScheduler: PracticeReminderScheduling {
    let grantsPermission: Bool

    func requestPermission() async -> Bool { grantsPermission }
    func schedule(dailyAt time: DateComponents, skippingToday: Bool) {}
    func cancel() {}
}
#endif
