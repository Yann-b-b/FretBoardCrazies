#if DEBUG
import Foundation

extension FrameFixture {
    func seedTuning() {
        let store = TuningStore()
        let instrument = SelectedInstrumentStore().selectedFamily
        if let customTuning {
            do {
                _ = try store.addCustomTuning(openMidiNumbers: customTuning, for: instrument)
            } catch {
                fatalError("The frame fixture's custom tuning \(customTuning) does not fit \(instrument.id): \(error)")
            }
        }
        guard let tuning else { return }
        guard let chosen = store.tunings(for: instrument).first(where: { $0.id == tuning }) else {
            fatalError("The frame fixture's tuning \(tuning) is not a tuning of \(instrument.id)")
        }
        store.select(chosen, for: instrument)
    }
}
#endif
