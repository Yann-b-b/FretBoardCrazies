import Foundation

struct SpokenAnswerStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> Bool {
        defaults.bool(forKey: GameSettingsKeys.answersBySpeaking)
    }

    func save(_ answersBySpeaking: Bool) {
        defaults.set(answersBySpeaking, forKey: GameSettingsKeys.answersBySpeaking)
    }
}
