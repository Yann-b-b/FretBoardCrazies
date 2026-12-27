import Foundation

struct PracticeReminder {
    private let settingsStore: ReminderSettingsStore
    private let scheduler: PracticeReminderScheduling
    private let playerRecord: PlayerRecordKeeping
    private let clock: Clock

    init(settingsStore: ReminderSettingsStore, scheduler: PracticeReminderScheduling, playerRecord: PlayerRecordKeeping, clock: Clock) {
        self.settingsStore = settingsStore
        self.scheduler = scheduler
        self.playerRecord = playerRecord
        self.clock = clock
    }

    var settings: ReminderSettings { settingsStore.load() }

    func turnOn() async -> Bool {
        guard await scheduler.requestPermission() else { return false }
        var chosen = settings
        chosen.isEnabled = true
        update(chosen)
        return true
    }

    func update(_ chosen: ReminderSettings) {
        settingsStore.save(chosen)
        refresh()
    }

    func refresh() {
        let current = settings
        guard current.isEnabled else {
            scheduler.cancel()
            return
        }
        scheduler.schedule(dailyAt: current.timeOfDay, skippingToday: playerRecord.todayCount(now: clock.now()) > 0)
    }
}

struct ReminderRefreshingPlayerRecord: PlayerRecordKeeping {
    let playerRecord: PlayerRecordKeeping
    let reminder: PracticeReminder

    func recordCorrect(_ answer: CorrectAnswer, quests: [Quest], now: Date) -> RecordedAnswer {
        let isFirstAnswerOfTheDay = playerRecord.todayCount(now: now) == 0
        let recorded = playerRecord.recordCorrect(answer, quests: quests, now: now)
        if isFirstAnswerOfTheDay {
            reminder.refresh()
        }
        return recorded
    }

    func recordMiss(now: Date) {
        playerRecord.recordMiss(now: now)
    }

    func dayStreak(now: Date) -> Int {
        playerRecord.dayStreak(now: now)
    }

    func todayCount(now: Date) -> Int {
        playerRecord.todayCount(now: now)
    }

    func questBoard(quests: [Quest], now: Date) -> DailyQuestBoard {
        playerRecord.questBoard(quests: quests, now: now)
    }
}
