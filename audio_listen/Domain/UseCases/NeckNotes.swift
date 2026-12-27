struct NeckNote: Hashable {
    let position: FretPosition
    let name: NoteName
    let isRoot: Bool
}

enum NeckNotes {
    private static let semitonesPerOctave = 12

    static func noteNames(root: NoteName, intervals: [Int]) -> [NoteName] {
        var names: [NoteName] = []
        for interval in intervals {
            let pitchClass = ((root.semitonesFromC + interval) % semitonesPerOctave + semitonesPerOctave) % semitonesPerOctave
            guard let name = NoteName(rawValue: pitchClass), !names.contains(name) else { continue }
            names.append(name)
        }
        return names
    }

    static func positions(root: NoteName, intervals: [Int], instrument: Instrument, frets: ClosedRange<Int>) -> [NeckNote] {
        let wanted = Set(noteNames(root: root, intervals: intervals))
        return (1...instrument.stringCount).flatMap { string in
            frets.compactMap { fret -> NeckNote? in
                guard let note = instrument.note(at: string, fret: fret), wanted.contains(note.name) else { return nil }
                return NeckNote(position: FretPosition(string: string, fret: fret), name: note.name, isRoot: note.name == root)
            }
        }
    }
}
