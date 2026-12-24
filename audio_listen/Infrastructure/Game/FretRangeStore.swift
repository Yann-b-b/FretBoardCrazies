import Foundation

struct FretRangeStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> FretRange {
        if let stored = defaults.string(forKey: GameSettingsKeys.fretRange), let range = FretRange(rawValue: stored) {
            return range
        }
        return legacyLimitWasTurnedOff ? .wholeNeck : .firstTwelve
    }

    func save(_ range: FretRange) {
        defaults.set(range.rawValue, forKey: GameSettingsKeys.fretRange)
    }

    private var legacyLimitWasTurnedOff: Bool {
        defaults.object(forKey: GameSettingsKeys.limitFretsToTwelve) != nil
            && !defaults.bool(forKey: GameSettingsKeys.limitFretsToTwelve)
    }
}
