import Foundation

struct HandednessStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> Handedness {
        defaults.bool(forKey: GameSettingsKeys.leftHanded) ? .left : .right
    }

    func save(_ handedness: Handedness) {
        defaults.set(handedness == .left, forKey: GameSettingsKeys.leftHanded)
    }
}
