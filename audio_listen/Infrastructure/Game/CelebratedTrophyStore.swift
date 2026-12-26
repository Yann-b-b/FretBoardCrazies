import Foundation

struct CelebratedTrophyStore {
    static let userDefaultsKey = "audio_listen_celebrated_trophies"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func takeUncelebrated(from earnedIDs: Set<String>) -> Set<String> {
        let celebrated = Set(defaults.stringArray(forKey: Self.userDefaultsKey) ?? [])
        let uncelebrated = earnedIDs.subtracting(celebrated)
        if !uncelebrated.isEmpty {
            defaults.set(celebrated.union(earnedIDs).sorted(), forKey: Self.userDefaultsKey)
        }
        return uncelebrated
    }
}
