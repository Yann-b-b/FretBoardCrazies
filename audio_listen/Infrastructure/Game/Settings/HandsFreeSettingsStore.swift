import Foundation

struct HandsFreeSettingsStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> HandsFreeSettings {
        HandsFreeSettings(
            isEnabled: defaults.bool(forKey: GameSettingsKeys.handsFree),
            rate: defaults.string(forKey: GameSettingsKeys.speechRate).flatMap(SpeechRate.init(rawValue:)) ?? .normal
        )
    }

    func save(_ settings: HandsFreeSettings) {
        defaults.set(settings.isEnabled, forKey: GameSettingsKeys.handsFree)
        defaults.set(settings.rate.rawValue, forKey: GameSettingsKeys.speechRate)
    }
}
