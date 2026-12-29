struct OpenStringDrill: Equatable {
    enum Register: Equatable {
        case low
        case high
    }

    private let openNotes: [Note]

    init?(items: Set<DrillItemKey>?, instrument: Instrument) {
        guard let items, !items.isEmpty else { return nil }
        var openNotes: [Note] = []
        for item in items {
            guard instrument.strings.indices.contains(item.string - 1) else { return nil }
            let openNote = instrument.strings[item.string - 1].openNote
            guard openNote.name == item.noteName else { return nil }
            openNotes.append(openNote)
        }
        self.openNotes = openNotes
    }

    func register(of note: Note) -> Register? {
        let namesakes = openNotes.filter { $0.name == note.name }
        guard namesakes.count > 1, let lowest = namesakes.map(\.midiNumber).min() else { return nil }
        return note.midiNumber == lowest ? .low : .high
    }
}
