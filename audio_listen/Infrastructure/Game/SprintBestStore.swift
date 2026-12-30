import Foundation

struct SprintBestStore: SprintBestKeeping {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    static func userDefaultsKey(forStage stageID: Int, medium: SprintMedium, instrument: Instrument) -> String {
        "\(GameSettingsKeys.sprintBestByMediumPrefix).\(medium.rawValue).\(instrument.id).\(stageID)"
    }

    func bests(forStage stageID: Int, instrument: Instrument) -> [SprintMedium: Int] {
        Dictionary(uniqueKeysWithValues: SprintMedium.allCases.compactMap { medium in
            let best = defaults.integer(forKey: Self.userDefaultsKey(forStage: stageID, medium: medium, instrument: instrument))
            return best > 0 ? (medium, best) : nil
        })
    }

    func record(score: Int, forStage stageID: Int, medium: SprintMedium, instrument: Instrument) -> Bool {
        guard score > best(forStage: stageID, medium: medium, instrument: instrument) else { return false }
        defaults.set(score, forKey: Self.userDefaultsKey(forStage: stageID, medium: medium, instrument: instrument))
        return true
    }

    func totalStars() -> Int {
        let stored = defaults.dictionaryRepresentation()
        return SprintMedium.allCases.reduce(0) { total, medium in
            let prefix = "\(GameSettingsKeys.sprintBestByMediumPrefix).\(medium.rawValue)."
            let bests = stored.filter { $0.key.hasPrefix(prefix) }.compactMap { $0.value as? Int }
            return total + bests.reduce(0) { $0 + PathStars.stars(forBest: $1, in: medium) }
        }
    }
}
