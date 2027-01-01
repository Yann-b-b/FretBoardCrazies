import Foundation

struct SeenUnlocksStore {
    static let userDefaultsKey = "audio_listen_seen_unlocks"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func seenIDs() -> Set<String> {
        Set(defaults.stringArray(forKey: Self.userDefaultsKey) ?? [])
    }

    func markSeen(_ ids: Set<String>) {
        defaults.set(seenIDs().union(ids).sorted(), forKey: Self.userDefaultsKey)
    }
}
