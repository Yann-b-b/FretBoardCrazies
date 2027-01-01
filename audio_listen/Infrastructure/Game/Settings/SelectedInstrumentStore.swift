import Foundation

struct SelectedInstrumentStore {
    static let userDefaultsKey = "audio_listen_selected_instrument"

    private let defaults: UserDefaults
    private let tuningStore: TuningStore

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        tuningStore = TuningStore(defaults: defaults)
    }

    var selectedFamily: Instrument {
        let id = defaults.string(forKey: Self.userDefaultsKey)
        return Instruments.all.first { $0.id == id } ?? Instruments.guitar
    }

    var selectedInstrument: Instrument {
        let family = selectedFamily
        return family.retuned(to: tuningStore.selectedTuning(for: family))
    }

    func save(_ id: String) {
        defaults.set(id, forKey: Self.userDefaultsKey)
    }
}
