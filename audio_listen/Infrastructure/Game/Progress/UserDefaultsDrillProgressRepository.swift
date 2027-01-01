import Foundation

struct UserDefaultsDrillProgressRepository: DrillProgressRepositoryProtocol {
    static let noteDrillKeyPrefix = "audio_listen_drill_progress"

    static func userDefaultsKey(for instrument: Instrument) -> String {
        "\(noteDrillKeyPrefix).\(instrument.id)"
    }

    private struct Entry: Codable {
        let key: DrillItemKey
        let stats: ItemStats
    }

    private let defaults: UserDefaults
    private let keyPrefix: String

    init(defaults: UserDefaults = .standard, keyPrefix: String = UserDefaultsDrillProgressRepository.noteDrillKeyPrefix) {
        self.defaults = defaults
        self.keyPrefix = keyPrefix
    }

    private func key(for instrument: Instrument) -> String {
        "\(keyPrefix).\(instrument.id)"
    }

    func loadAll(for instrument: Instrument) -> [DrillItemKey: ItemStats] {
        let entries = StoredJSON(defaults: defaults).read([Entry].self, forKey: key(for: instrument)) ?? []
        return Dictionary(entries.map { ($0.key, $0.stats) }, uniquingKeysWith: { _, last in last })
    }

    func save(_ stats: [DrillItemKey: ItemStats], for instrument: Instrument) {
        let entries = stats.map { Entry(key: $0.key, stats: $0.value) }
        StoredJSON(defaults: defaults).write(entries, forKey: key(for: instrument))
    }
}
