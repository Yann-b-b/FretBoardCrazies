import Foundation

struct PlayerRecordStore {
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
        guard let data = defaults.data(forKey: Self.userDefaultsKey),
              let record = try? JSONDecoder().decode(PlayerRecord.self, from: data) else {
            return .none
        }
        return record
    }

    func save(_ record: PlayerRecord) {
        guard let data = try? JSONEncoder().encode(record) else { return }
        defaults.set(data, forKey: Self.userDefaultsKey)
    }

    func recordCorrect(_ answer: CorrectAnswer, quests: [Quest], now: Date) -> RecordedAnswer {
        let recorded = load().recording(answer, quests: quests, now: now, calendar: calendar)
        save(recorded.record)
        return recorded
    }

    func questBoard(quests: [Quest], now: Date) -> DailyQuestBoard {
        DailyQuestBoard(record: load(), quests: quests, now: now, calendar: calendar)
    }

    func rebuildFromEarlierData(
        instruments: [Instrument],
        dailyHistoryStore: DailyHistoryStore,
        progressRepository: DrillProgressRepositoryProtocol
    ) {
        guard !hasStoredRecord else { return }
        let histories = instruments.map { dailyHistoryStore.history(for: $0) }
        guard histories.contains(where: { !$0.isEmpty }) else { return }
        let standings = instruments.map { instrument -> (belt: Belt, masteredStrings: Int) in
            let stats = progressRepository.loadAll(for: instrument)
            let rank = BeltRank.from(stats: stats, maxBox: DrillTuning.maxBox, universeSize: DrillTuning.universeSize(for: instrument))
            let masteredStrings = MasteryBreakdown.masteredStringCount(
                stats: stats,
                universe: instrument.drillUniverse,
                stringCount: instrument.stringCount,
                maxBox: DrillTuning.maxBox
            )
            return (rank.belt, masteredStrings)
        }
        save(PlayerRecord.rebuilt(
            fromHistories: histories,
            bestCombo: legacyBestCombo(),
            bestBelt: standings.map(\.belt).max { $1.outranks($0) } ?? .white,
            masteredStringCount: standings.map(\.masteredStrings).max() ?? 0,
            calendar: calendar
        ))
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
