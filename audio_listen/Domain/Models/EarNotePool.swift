struct EarNotePool: Equatable {
    static let fewestNoteNames = 2

    let noteNames: [NoteName]
    let items: [DrillItemKey]

    static func noteNames(walkingOutFromTheOpenStringsOf instrument: Instrument) -> [NoteName] {
        let openStrings = instrument.strings.map(\.openNote).sorted { $0.midiNumber < $1.midiNumber }.map(\.name)
        let naturalsThenSharps = PathNeck.fourthsOrder.filter(\.isNatural) + PathNeck.fourthsOrder.filter { !$0.isNatural }
        return (openStrings + naturalsThenSharps).reduce(into: [NoteName]()) { ordered, name in
            if !ordered.contains(name) { ordered.append(name) }
        }
    }

    static func noteNameCount(forStop ordinal: Int, of stopCount: Int) -> Int {
        let everyNoteName = NoteName.allCases.count
        guard stopCount > 1 else { return fewestNoteNames }
        return fewestNoteNames + (everyNoteName - fewestNoteNames) * ordinal / (stopCount - 1)
    }

    static func forStop(_ ordinal: Int, of stopCount: Int, after boss: PathStage, in stages: [PathStage], on instrument: Instrument) -> EarNotePool {
        let planned = noteNames(walkingOutFromTheOpenStringsOf: instrument).prefix(noteNameCount(forStop: ordinal, of: stopCount))
        let taughtSoFar = stages.prefix(through: boss.index).flatMap(\.items).reduce(into: [DrillItemKey]()) { taught, item in
            if !taught.contains(item) { taught.append(item) }
        }
        let noteNames = planned.filter { name in taughtSoFar.contains { $0.noteName == name } }
        return EarNotePool(noteNames: noteNames, items: taughtSoFar.filter { noteNames.contains($0.noteName) })
    }
}

extension Instrument {
    var lowestOpenNote: Note? {
        strings.map(\.openNote).min { $0.midiNumber < $1.midiNumber }
    }
}
