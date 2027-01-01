import Foundation

struct FretRangeStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> FretRange {
        guard let stored = defaults.string(forKey: GameSettingsKeys.fretRange), let range = FretRange(rawValue: stored) else {
            return .firstTwelve
        }
        return range
    }

    func save(_ range: FretRange) {
        defaults.set(range.rawValue, forKey: GameSettingsKeys.fretRange)
    }
}
