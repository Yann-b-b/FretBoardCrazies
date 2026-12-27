import Foundation
import Testing
@testable import audio_listen

private final class RecordingScheduler: PracticeReminderScheduling {
    enum Call: Equatable {
        case schedule(DateComponents, skippingToday: Bool)
        case cancel
    }

    var grantsPermission = true
    private(set) var permissionRequests = 0
    private(set) var calls: [Call] = []

    func requestPermission() async -> Bool {
        permissionRequests += 1
        return grantsPermission
    }

    func schedule(dailyAt time: DateComponents, skippingToday: Bool) {
        calls.append(.schedule(time, skippingToday: skippingToday))
    }

    func cancel() {
        calls.append(.cancel)
    }
}

private struct StillClock: Clock {
    let date: Date
    func now() -> Date { date }
}

struct PracticeReminderTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let defaults: UserDefaults
    private let scheduler = RecordingScheduler()
    private let sevenThirty = DateComponents(hour: 7, minute: 30)

    init() {
        let suiteName = "PracticeReminderTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
    }

    private var playerRecord: PlayerRecordStore {
        PlayerRecordStore(defaults: defaults, calendar: calendar)
    }

    private var reminder: PracticeReminder {
        PracticeReminder(
            settingsStore: ReminderSettingsStore(defaults: defaults),
            scheduler: scheduler,
            playerRecord: playerRecord,
            clock: StillClock(date: now)
        )
    }

    private var answer: CorrectAnswer {
        CorrectAnswer(
            key: DrillItemKey(noteName: .c, string: 6),
            combo: 1,
            isFast: true,
            standing: InstrumentStanding(instrumentID: "guitar", belt: .white, masteredNoteCount: 0, masteredStringCount: 0, hasFinishedPath: false),
            reactionTime: 1
        )
    }

    @Test func turningOnAsksForPermissionThenSchedulesAtTheChosenTime() async {
        reminder.update(ReminderSettings(isEnabled: false, hour: 7, minute: 30))
        let turnedOn = await reminder.turnOn()
        #expect(turnedOn)
        #expect(scheduler.permissionRequests == 1)
        #expect(reminder.settings == ReminderSettings(isEnabled: true, hour: 7, minute: 30))
        #expect(scheduler.calls.last == .schedule(sevenThirty, skippingToday: false))
    }

    @Test func deniedPermissionLeavesTheReminderOffAndSchedulesNothing() async {
        scheduler.grantsPermission = false
        let turnedOn = await reminder.turnOn()
        #expect(!turnedOn)
        #expect(!reminder.settings.isEnabled)
        #expect(scheduler.calls.isEmpty)
    }

    @Test func turningOffCancelsTheNotification() async {
        _ = await reminder.turnOn()
        reminder.update(ReminderSettings(isEnabled: false, hour: 7, minute: 30))
        #expect(scheduler.calls.last == .cancel)
    }

    @Test func changingTheTimeSchedulesAgain() async {
        _ = await reminder.turnOn()
        reminder.update(ReminderSettings(isEnabled: true, hour: 21, minute: 5))
        #expect(scheduler.calls.last == .schedule(DateComponents(hour: 21, minute: 5), skippingToday: false))
    }

    @Test func refreshSkipsTodayOnceTheDayHasAnAnswer() async {
        reminder.update(ReminderSettings(isEnabled: false, hour: 7, minute: 30))
        _ = await reminder.turnOn()
        _ = playerRecord.recordCorrect(answer, quests: [], now: now)
        reminder.refresh()
        #expect(scheduler.calls.last == .schedule(sevenThirty, skippingToday: true))
    }

    @Test func theFirstAnswerOfTheDayMovesTheReminderAndLaterAnswersLeaveItAlone() async {
        reminder.update(ReminderSettings(isEnabled: false, hour: 7, minute: 30))
        _ = await reminder.turnOn()
        let recording = ReminderRefreshingPlayerRecord(playerRecord: playerRecord, reminder: reminder)
        let callsBefore = scheduler.calls.count
        _ = recording.recordCorrect(answer, quests: [], now: now)
        #expect(scheduler.calls.count == callsBefore + 1)
        #expect(scheduler.calls.last == .schedule(sevenThirty, skippingToday: true))
        _ = recording.recordCorrect(answer, quests: [], now: now)
        #expect(scheduler.calls.count == callsBefore + 1)
        #expect(recording.todayCount(now: now) == 2)
    }

    @Test func anAnswerWithTheReminderOffSchedulesNothing() {
        let recording = ReminderRefreshingPlayerRecord(playerRecord: playerRecord, reminder: reminder)
        _ = recording.recordCorrect(answer, quests: [], now: now)
        #expect(scheduler.calls == [.cancel])
    }
}

struct ReminderFireTimesTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private var noon: Date {
        calendar.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 12))!
    }

    @Test func aDayNotYetPractisedGetsOneRepeatingNotification() {
        let fireTimes = LocalNotificationReminder.fireTimes(dailyAt: DateComponents(hour: 19, minute: 0), skippingToday: false, now: noon, calendar: calendar)
        #expect(fireTimes == [ReminderFireTime(components: DateComponents(hour: 19, minute: 0), repeats: true)])
    }

    @Test func aPractisedDayWhoseReminderHasPassedKeepsTheRepeatingNotification() {
        let fireTimes = LocalNotificationReminder.fireTimes(dailyAt: DateComponents(hour: 9, minute: 0), skippingToday: true, now: noon, calendar: calendar)
        #expect(fireTimes == [ReminderFireTime(components: DateComponents(hour: 9, minute: 0), repeats: true)])
    }

    @Test func aPractisedDayWhoseReminderIsStillAheadStartsTomorrow() {
        let fireTimes = LocalNotificationReminder.fireTimes(dailyAt: DateComponents(hour: 19, minute: 30), skippingToday: true, now: noon, calendar: calendar)
        #expect(fireTimes.count == LocalNotificationReminder.daysPlannedAhead)
        #expect(fireTimes.first == ReminderFireTime(components: DateComponents(year: 2026, month: 6, day: 16, hour: 19, minute: 30), repeats: false))
        #expect(fireTimes.last == ReminderFireTime(components: DateComponents(year: 2026, month: 6, day: 29, hour: 19, minute: 30), repeats: false))
        #expect(fireTimes.allSatisfy { !$0.repeats })
    }
}
