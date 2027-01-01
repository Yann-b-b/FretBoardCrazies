enum ScaleNotes {
    static let positionFretSpan = 5
    private static let semitonesPerOctave = 12

    static func noteNames(root: NoteName, scale: Scale) -> [NoteName] {
        NeckNotes.noteNames(root: root, intervals: scale.intervals)
    }

    static func acrossNeck(root: NoteName, scale: Scale, instrument: Instrument, frets: ClosedRange<Int>) -> [NeckNote] {
        NeckNotes.positions(root: root, intervals: scale.intervals, instrument: instrument, frets: frets)
    }

    static func positionWindows(root: NoteName, scale: Scale, instrument: Instrument, lastFret: Int) -> [ClosedRange<Int>] {
        guard let lowestString = instrument.strings.filter({ $0.startFret == 0 }).min(by: { $0.openNote.midiNumber < $1.openNote.midiNumber }) else {
            return []
        }
        let highestStart = max(0, lastFret - positionFretSpan + 1)
        let openPitchClass = lowestString.openNote.name.semitonesFromC
        return noteNames(root: root, scale: scale).map { name in
            let fret = ((name.semitonesFromC - openPitchClass) % semitonesPerOctave + semitonesPerOctave) % semitonesPerOctave
            let start = min(fret, highestStart)
            return start...min(start + positionFretSpan - 1, lastFret)
        }
    }

    static func matching(key: Key, pentatonic: Bool) -> Scale {
        switch (key.mode, pentatonic) {
        case (.major, true): Scales.majorPentatonic
        case (.major, false): Scales.major
        case (.minor, true): Scales.minorPentatonic
        case (.minor, false): Scales.naturalMinor
        }
    }
}
