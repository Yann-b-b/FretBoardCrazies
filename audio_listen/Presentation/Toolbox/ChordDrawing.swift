import Foundation

struct ChordDrawing {
    let dots: [BoardDot]
    let mutedStrings: Set<Int>
    let midiNumbers: [Int]
    let rootFret: Int?

    static func fingered(_ voicing: Voicing, root: NoteName, instrument: Instrument, style: NotationStyle) -> ChordDrawing {
        let placed = ChordPlacement.place(voicing: voicing, rootPitchClass: root.semitonesFromC, instrument: instrument)
        let dots = placed.notes.compactMap { placedNote -> BoardDot? in
            guard let note = instrument.note(at: placedNote.string, fret: placedNote.fret) else { return nil }
            return BoardDot(
                position: FretPosition(string: placedNote.string, fret: placedNote.fret),
                label: note.name.displayName(style: style),
                isRoot: note.name == root
            )
        }
        return ChordDrawing(
            dots: dots,
            mutedStrings: Set(1...instrument.stringCount).subtracting(placed.notes.map(\.string)),
            midiNumbers: ChordSound.midiNumbers(of: placed, on: instrument),
            rootFret: placed.rootFret
        )
    }

    static func tonesAcrossNeck(root: NoteName, quality: ChordQuality, instrument: Instrument, style: NotationStyle) -> ChordDrawing {
        let lastFret = ToolboxBoardView.fretCount(for: instrument)
        let notes = NeckNotes.positions(root: root, intervals: quality.formula, instrument: instrument, frets: 0...lastFret)
        return ChordDrawing(
            dots: notes.map { BoardDot(neckNote: $0, style: style) },
            mutedStrings: [],
            midiNumbers: ChordSound.midiNumbers(root: root, quality: quality),
            rootFret: nil
        )
    }

    static func preferred(root: NoteName, quality: ChordQuality, shape: Int = 0, instrument: Instrument, style: NotationStyle) -> ChordDrawing {
        let voicings = Voicings.chartVoicings(qualityId: quality.id)
        guard Voicings.suit(instrument), voicings.indices.contains(shape) else {
            return tonesAcrossNeck(root: root, quality: quality, instrument: instrument, style: style)
        }
        return fingered(voicings[shape], root: root, instrument: instrument, style: style)
    }
}

extension BoardDot {
    init(neckNote: NeckNote, style: NotationStyle) {
        self.init(position: neckNote.position, label: neckNote.name.displayName(style: style), isRoot: neckNote.isRoot)
    }
}

extension ProgressionStep {
    func chord(in key: Key) -> (root: NoteName, quality: ChordQuality)? {
        guard let quality = ChordQualities.byId(qualityId) else { return nil }
        return (ChordNaming.rootName(tonic: key.tonic, degree: degree), quality)
    }
}
