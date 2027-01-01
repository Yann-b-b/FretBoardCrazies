import Foundation

struct PlayerRecordStore: PlayerRecordKeeping {
    static let userDefaultsKey = "audio_listen_player_record"
    static let legacyAchievementKeyPrefix = "audio_listen_achievements."

    private let defaults: UserDefaults
    private let calendar: Calendar

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
    }

    var hasStoredRecord: Bool {
        defaults.data(forKey: Self.userDefaultsKey) != nil
    }

    func load() -> PlayerRecord {
        StoredJSON(defaults: defaults).read(PlayerRecord.self, forKey: Self.userDefaultsKey) ?? .none
    }

    func save(_ record: PlayerRecord) {
        StoredJSON(defaults: defaults).write(record, forKey: Self.userDefaultsKey)
    }

    func recordCorrect(_ answer: CorrectAnswer, quests: [Quest], now: Date) -> RecordedAnswer {
        let recorded = load().recording(answer, quests: quests, now: now, calendar: calendar)
        save(recorded.record)
        return recorded
    }

    func recordMiss(now: Date) {
        save(load().recordingMiss(now: now))
    }

    func dayStreak(now: Date) -> Int {
        load().dayStreak(on: now, calendar: calendar)
    }

    func todayCount(now: Date) -> Int {
        load().todayCount(on: now, calendar: calendar)
    }

    func questBoard(quests: [Quest], now: Date) -> DailyQuestBoard {
        DailyQuestBoard(record: load(), quests: quests, now: now, calendar: calendar)
    }

    func bringUpToDate(
        instruments: [Instrument],
        dailyHistoryStore: DailyHistoryStore,
        progressRepository: DrillProgressRepositoryProtocol,
        path: PathProgressBuilder,
        now: Date
    ) {
        let stored = hasStoredRecord
            ? load()
            : PlayerRecord.rebuilt(
                fromHistories: instruments.map { dailyHistoryStore.history(for: $0) },
                bestCombo: legacyBestCombo(),
                now: now,
                calendar: calendar
            )
        let current = instruments.reduce(stored) { record, instrument in
            record.recordingStanding(InstrumentStanding.from(stats: progressRepository.loadAll(for: instrument), instrument: instrument, path: path))
        }.keepingBoardsOwnedThroughTrophies()
        if current != load() {
            save(current)
        }
    }

    private struct LegacyAchievementProgress: Decodable {
        let bestStreak: Int
    }

    private func legacyBestCombo() -> Int {
        defaults.dictionaryRepresentation().keys
            .filter { $0.hasPrefix(Self.legacyAchievementKeyPrefix) }
            .compactMap { defaults.data(forKey: $0) }
            .compactMap { try? JSONDecoder().decode(LegacyAchievementProgress.self, from: $0) }
            .map(\.bestStreak)
            .max() ?? 0
    }
}
