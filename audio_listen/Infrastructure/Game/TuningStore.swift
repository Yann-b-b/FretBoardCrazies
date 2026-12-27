import Foundation
import os

struct TuningStore {
    static let selectionKey = "audio_listen_selected_tunings"

    private static let logger = Logger(subsystem: "audio_listen", category: "TuningStore")

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    static func customTuningsKey(for instrument: Instrument) -> String {
        "audio_listen_custom_tunings.\(instrument.familyID)"
    }

    func tunings(for instrument: Instrument) -> [Tuning] {
        Tunings.common(for: instrument) + customTunings(for: instrument)
    }

    func selectedTuning(for instrument: Instrument) -> Tuning {
        let selectedID = selectedTuningIDsByFamily()[instrument.familyID]
        return tunings(for: instrument).first { $0.id == selectedID } ?? Tunings.standard(for: instrument)
    }

    func select(_ tuning: Tuning, for instrument: Instrument) {
        var selectedIDs = selectedTuningIDsByFamily()
        selectedIDs[instrument.familyID] = tuning.id
        save(selectedIDs, forKey: Self.selectionKey)
    }

    func addCustomTuning(openMidiNumbers: [Int], for instrument: Instrument) throws -> Tuning {
        let tuning = try Tunings.custom(openMidiNumbers: openMidiNumbers, for: instrument, existing: tunings(for: instrument))
        save(customTunings(for: instrument) + [tuning], forKey: Self.customTuningsKey(for: instrument))
        return tuning
    }

    func delete(_ tuning: Tuning, for instrument: Instrument) {
        let kept = customTunings(for: instrument).filter { $0.id != tuning.id }
        save(kept, forKey: Self.customTuningsKey(for: instrument))
        if selectedTuningIDsByFamily()[instrument.familyID] == tuning.id {
            select(Tunings.standard(for: instrument), for: instrument)
        }
    }

    func instrumentsInEveryTuning(of instruments: [Instrument]) -> [Instrument] {
        instruments.flatMap { instrument in
            tunings(for: instrument).map(instrument.retuned(to:))
        }
    }

    private func customTunings(for instrument: Instrument) -> [Tuning] {
        load([Tuning].self, forKey: Self.customTuningsKey(for: instrument), otherwise: [])
            .filter { $0.isCustom && $0.openMidiNumbers.count == instrument.stringCount }
    }

    private func selectedTuningIDsByFamily() -> [String: String] {
        load([String: String].self, forKey: Self.selectionKey, otherwise: [:])
    }

    private func load<Stored: Decodable>(_ type: Stored.Type, forKey key: String, otherwise nothingStored: Stored) -> Stored {
        guard let data = defaults.data(forKey: key) else { return nothingStored }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            Self.logger.error("Stored tunings under \(key) could not be read: \(error.localizedDescription)")
            return nothingStored
        }
    }

    private func save(_ value: some Encodable, forKey key: String) {
        do {
            defaults.set(try JSONEncoder().encode(value), forKey: key)
        } catch {
            Self.logger.error("Tunings under \(key) could not be saved: \(error.localizedDescription)")
        }
    }
}
