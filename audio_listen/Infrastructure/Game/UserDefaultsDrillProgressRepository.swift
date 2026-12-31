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
        decode(defaults.data(forKey: key(for: instrument)))
    }

    func save(_ stats: [DrillItemKey: ItemStats], for instrument: Instrument) {
        encode(stats, forKey: key(for: instrument))
    }

    private func decode(_ data: Data?) -> [DrillItemKey: ItemStats] {
        guard let data, let entries = try? JSONDecoder().decode([Entry].self, from: data) else {
            return [:]
        }
        return Dictionary(entries.map { ($0.key, $0.stats) }, uniquingKeysWith: { _, last in last })
    }

    private func encode(_ stats: [DrillItemKey: ItemStats], forKey key: String) {
        let entries = stats.map { Entry(key: $0.key, stats: $0.value) }
        guard let data = try? JSONEncoder().encode(entries) else { return }
        defaults.set(data, forKey: key)
    }
}
