import Foundation

struct TapSoundStore {
    static let playsNotesUntilChosen = true

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var playsNotesOnTap: Bool {
        defaults.object(forKey: GameSettingsKeys.playNotesOnTap) as? Bool ?? Self.playsNotesUntilChosen
    }
}
