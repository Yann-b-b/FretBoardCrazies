import Foundation

struct StyleSelectionStore {
    static func userDefaultsKey(for slot: CosmeticSlot) -> String {
        "audio_listen_style.\(slot.rawValue)"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> StyleSelection {
        var chosenIDs: [CosmeticSlot: String] = [:]
        for slot in CosmeticSlot.allCases {
            chosenIDs[slot] = defaults.string(forKey: Self.userDefaultsKey(for: slot))
        }
        return StyleSelection(chosenIDs: chosenIDs)
    }

    func save(_ selection: StyleSelection) {
        for (slot, cosmeticID) in selection.chosenIDs {
            defaults.set(cosmeticID, forKey: Self.userDefaultsKey(for: slot))
        }
    }
}
