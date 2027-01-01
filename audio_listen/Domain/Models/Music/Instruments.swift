enum Instruments {
    static let guitar = Instrument(
        id: "guitar",
        name: "Guitar",
        strings: [
            Note(.e, octave: 4), Note(.b, octave: 3), Note(.g, octave: 3),
            Note(.d, octave: 3), Note(.a, octave: 2), Note(.e, octave: 2)
        ].map { GuitarString(openNote: $0, startFret: 0) },
        fretCount: 24
    )

    static let bass = Instrument(
        id: "bass",
        name: "Bass",
        strings: [
            Note(.g, octave: 2), Note(.d, octave: 2), Note(.a, octave: 1), Note(.e, octave: 1)
        ].map { GuitarString(openNote: $0, startFret: 0) },
        fretCount: 21
    )

    static let ukulele = Instrument(
        id: "ukulele",
        name: "Ukulele",
        strings: [
            Note(.a, octave: 4), Note(.e, octave: 4), Note(.c, octave: 4), Note(.g, octave: 4)
        ].map { GuitarString(openNote: $0, startFret: 0) },
        fretCount: 15
    )

    static let banjoDroneStartFret = 5

    static let banjo = Instrument(
        id: "banjo",
        name: "Banjo",
        strings: [
            Note(.d, octave: 4), Note(.b, octave: 3), Note(.g, octave: 3), Note(.d, octave: 3)
        ].map { GuitarString(openNote: $0, startFret: 0) }
            + [GuitarString(openNote: Note(.g, octave: 4), startFret: banjoDroneStartFret)],
        fretCount: 22
    )

    static let mandolin = Instrument(
        id: "mandolin",
        name: "Mandolin",
        strings: [
            Note(.e, octave: 5), Note(.a, octave: 4), Note(.d, octave: 4), Note(.g, octave: 3)
        ].map { GuitarString(openNote: $0, startFret: 0) },
        fretCount: 20
    )

    static let all: [Instrument] = [guitar, bass, ukulele, banjo, mandolin]
}
