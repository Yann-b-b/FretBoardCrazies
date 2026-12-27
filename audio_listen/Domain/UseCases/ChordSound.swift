enum ChordSound {
    static let lowestRootMidiNumber = 48
    private static let semitonesPerOctave = 12

    static func midiNumbers(root: NoteName, quality: ChordQuality) -> [Int] {
        let rootMidiNumber = lowestRootMidiNumber + root.semitonesFromC
        return [rootMidiNumber - semitonesPerOctave] + quality.formula.map { rootMidiNumber + $0 }
    }

    static func midiNumbers(of chord: PlacedChord, on instrument: Instrument) -> [Int] {
        chord.notes
            .compactMap { instrument.note(at: $0.string, fret: $0.fret)?.midiNumber }
            .sorted()
    }
}
