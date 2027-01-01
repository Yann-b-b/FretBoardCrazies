struct GuitarString: Equatable {
    let openNote: Note
    let startFret: Int
}

struct Instrument: Equatable {
    let id: String
    let name: String
    let strings: [GuitarString]
    let fretCount: Int
    let tuningName: String?

    init(id: String, name: String, strings: [GuitarString], fretCount: Int, tuningName: String? = nil) {
        self.id = id
        self.name = name
        self.strings = strings
        self.fretCount = fretCount
        self.tuningName = tuningName
    }

    var stringCount: Int { strings.count }

    func note(at string: Int, fret: Int) -> Note? {
        guard string >= 1, string <= strings.count else { return nil }
        let guitarString = strings[string - 1]
        guard fret >= guitarString.startFret, fret <= fretCount else { return nil }
        return Note.from(midiNumber: guitarString.openNote.midiNumber + (fret - guitarString.startFret))
    }

    func positions(for note: Note, maxFretInclusive: Int) -> [FretPosition] {
        let targetMidi = note.midiNumber
        let cap = min(maxFretInclusive, fretCount)
        var result: [FretPosition] = []
        for index in strings.indices {
            let guitarString = strings[index]
            let fret = (targetMidi - guitarString.openNote.midiNumber) + guitarString.startFret
            if fret >= guitarString.startFret, fret <= cap {
                result.append(FretPosition(string: index + 1, fret: fret))
            }
        }
        return result
    }
}

extension Instrument {
    static let tuningSeparator: Character = "@"

    static func familyID(ofInstrumentID instrumentID: String) -> String {
        instrumentID.split(separator: tuningSeparator, maxSplits: 1).first.map(String.init) ?? instrumentID
    }

    var familyID: String { Self.familyID(ofInstrumentID: id) }

    var nameWithTuning: String {
        tuningName.map { "\(name) · \($0)" } ?? name
    }

    func retuned(to tuning: Tuning) -> Instrument {
        precondition(
            tuning.openMidiNumbers.count == strings.count,
            "Tuning \(tuning.id) has \(tuning.openMidiNumbers.count) notes for the \(strings.count) strings of \(familyID)"
        )
        let retunedStrings = zip(strings, tuning.openMidiNumbers).map { string, midiNumber in
            guard let openNote = Note.from(midiNumber: midiNumber) else {
                preconditionFailure("Tuning \(tuning.id) holds \(midiNumber), which is not a MIDI note")
            }
            return GuitarString(openNote: openNote, startFret: string.startFret)
        }
        return Instrument(
            id: tuning.isStandard ? familyID : "\(familyID)\(Self.tuningSeparator)\(tuning.id)",
            name: name,
            strings: retunedStrings,
            fretCount: fretCount,
            tuningName: tuning.isStandard ? nil : tuning.name
        )
    }
}
