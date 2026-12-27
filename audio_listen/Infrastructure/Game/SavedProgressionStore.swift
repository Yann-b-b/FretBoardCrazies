import Foundation

struct SavedProgressionStore {
    static let userDefaultsKey = "audio_listen_saved_progressions"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() throws -> [SavedProgression] {
        guard let data = defaults.data(forKey: Self.userDefaultsKey) else { return [] }
        do {
            return try JSONDecoder().decode([SavedProgression].self, from: data)
        } catch {
            throw SavedProgressionError.unreadable(error.localizedDescription)
        }
    }

    func save(_ progression: SavedProgression, isPro: Bool) throws {
        guard !progression.steps.isEmpty else { throw SavedProgressionError.nothingToSave }
        var saved = try load()
        guard SavedProgression.canSave(progression, alongside: saved, isPro: isPro) else {
            throw SavedProgressionError.proRequired
        }
        if let existing = saved.firstIndex(where: { $0.id == progression.id }) {
            saved[existing] = progression
        } else {
            saved.append(progression)
        }
        try write(saved)
    }

    func delete(id: UUID) throws {
        try write(try load().filter { $0.id != id })
    }

    private func write(_ saved: [SavedProgression]) throws {
        defaults.set(try JSONEncoder().encode(saved), forKey: Self.userDefaultsKey)
    }
}
