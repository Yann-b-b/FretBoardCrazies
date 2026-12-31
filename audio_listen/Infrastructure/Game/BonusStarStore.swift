import Foundation

struct BonusStarStore: BonusStarKeeping {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func stars(forStop stopID: String, instrument: Instrument) -> [PathBonusMode: Int] {
        Dictionary(uniqueKeysWithValues: PathBonusMode.allCases.compactMap { mode in
            let stars = defaults.integer(forKey: key(forStop: stopID, mode: mode, instrument: instrument))
            return stars > 0 ? (mode, stars) : nil
        })
    }

    func record(stars: Int, forStop stopID: String, mode: PathBonusMode, instrument: Instrument) -> Bool {
        guard stars > (self.stars(forStop: stopID, instrument: instrument)[mode] ?? 0) else { return false }
        defaults.set(stars, forKey: key(forStop: stopID, mode: mode, instrument: instrument))
        return true
    }

    func totalStars() -> Int {
        defaults.dictionaryRepresentation()
            .filter { $0.key.hasPrefix("\(GameSettingsKeys.bonusStarsPrefix).") }
            .compactMap { $0.value as? Int }
            .reduce(0, +)
    }

    private func key(forStop stopID: String, mode: PathBonusMode, instrument: Instrument) -> String {
        "\(GameSettingsKeys.bonusStarsPrefix).\(mode.rawValue).\(instrument.id).\(stopID)"
    }
}
