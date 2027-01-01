import Foundation

struct LastOpenTabStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> String? {
        defaults.string(forKey: GameSettingsKeys.lastOpenTab)
    }

    func save(_ tabName: String) {
        defaults.set(tabName, forKey: GameSettingsKeys.lastOpenTab)
    }
}
