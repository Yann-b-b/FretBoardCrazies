import Foundation

enum Tunings {
    static let lowestAllowedMidiNumber = 28
    static let widestRetuneSemitones = 12

    private static let standardNamesByFamily = ["banjo": "Open G"]

    private static let alternatesByFamily: [String: [Tuning]] = [
        "guitar": [
            Tuning(id: "drop-d", name: "Drop D", openMidiNumbers: [64, 59, 55, 50, 45, 38]),
            Tuning(id: "d-standard", name: "D standard", openMidiNumbers: [62, 57, 53, 48, 43, 38]),
            Tuning(id: "dadgad", name: "DADGAD", openMidiNumbers: [62, 57, 55, 50, 45, 38]),
            Tuning(id: "open-g", name: "Open G", openMidiNumbers: [62, 59, 55, 50, 43, 38]),
            Tuning(id: "open-d", name: "Open D", openMidiNumbers: [62, 57, 54, 50, 45, 38]),
            Tuning(id: "half-step-down", name: "Half step down", openMidiNumbers: [63, 58, 54, 49, 44, 39])
        ],
        "bass": [Tuning(id: "drop-d", name: "Drop D", openMidiNumbers: [43, 38, 33, 26])],
        "ukulele": [Tuning(id: "low-g", name: "Low G", openMidiNumbers: [69, 64, 60, 55])],
        "banjo": [Tuning(id: "double-c", name: "Double C", openMidiNumbers: [62, 60, 55, 48, 67])]
    ]

    static func standard(for instrument: Instrument) -> Tuning {
        let family = family(of: instrument)
        return Tuning(
            id: Tuning.standardID,
            name: standardNamesByFamily[family.id] ?? "Standard",
            openMidiNumbers: family.strings.map(\.openNote.midiNumber)
        )
    }

    static func common(for instrument: Instrument) -> [Tuning] {
        [standard(for: instrument)] + (alternatesByFamily[instrument.familyID] ?? [])
    }

    static func allowedMidiNumbers(forString string: Int, of instrument: Instrument) -> ClosedRange<Int> {
        let standardMidiNumber = standard(for: instrument).openMidiNumbers[string - 1]
        let lowest = max(lowestAllowedMidiNumber, standardMidiNumber - widestRetuneSemitones)
        return lowest...max(lowest, standardMidiNumber + widestRetuneSemitones)
    }

    static func custom(openMidiNumbers: [Int], for instrument: Instrument, existing: [Tuning]) throws -> Tuning {
        guard openMidiNumbers.count == instrument.stringCount else {
            throw TuningError.wrongStringCount(expected: instrument.stringCount, actual: openMidiNumbers.count)
        }
        for (index, midiNumber) in openMidiNumbers.enumerated()
        where !allowedMidiNumbers(forString: index + 1, of: instrument).contains(midiNumber) {
            throw TuningError.outOfRange(string: index + 1)
        }
        if let listed = existing.first(where: { $0.openMidiNumbers == openMidiNumbers }) {
            throw TuningError.alreadyListed(name: listed.name)
        }
        return Tuning(
            id: Tuning.customIDPrefix + openMidiNumbers.map(String.init).joined(separator: "-"),
            name: noteNamesFromTheLowest(of: openMidiNumbers),
            openMidiNumbers: openMidiNumbers
        )
    }

    private static func noteNamesFromTheLowest(of openMidiNumbers: [Int]) -> String {
        openMidiNumbers.sorted()
            .compactMap { Note.from(midiNumber: $0)?.name.displayName }
            .joined(separator: " ")
    }

    private static func family(of instrument: Instrument) -> Instrument {
        Instruments.all.first { $0.id == instrument.familyID } ?? instrument
    }
}
