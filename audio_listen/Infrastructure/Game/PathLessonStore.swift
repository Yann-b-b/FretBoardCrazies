import Foundation

struct PathLessonStore: PathLessonKeeping {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func seenIDs() -> Set<String> {
        Set(defaults.stringArray(forKey: GameSettingsKeys.seenPathLessons) ?? [])
    }

    func markSeen(_ id: String) {
        defaults.set(seenIDs().union([id]).sorted(), forKey: GameSettingsKeys.seenPathLessons)
    }
}
