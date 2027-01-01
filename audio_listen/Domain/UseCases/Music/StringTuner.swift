import Foundation

struct StringTuningReading: Equatable {
    let string: Int
    let note: Note
    let cents: Double
}

enum StringTuner {
    private static let centsPerOctave = 1200.0

    static func reading(frequency: Double, instrument: Instrument) -> StringTuningReading? {
        guard frequency > 0 else { return nil }
        return instrument.stringsByPitch
            .map { string in
                StringTuningReading(
                    string: string.number,
                    note: string.note,
                    cents: centsPerOctave * log2(frequency / string.note.frequency)
                )
            }
            .min { abs($0.cents) < abs($1.cents) }
    }
}
