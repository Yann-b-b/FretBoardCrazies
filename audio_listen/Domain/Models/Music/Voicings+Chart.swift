extension Voicings {
    private static func form(_ qualityId: String, _ rootString: RootString, _ positions: [(string: Int, fretOffset: Int, finger: Int)]) -> Voicing {
        Voicing(
            qualityId: qualityId,
            rootString: rootString,
            positions: positions.map { VoicingPosition(string: $0.string, fretOffset: $0.fretOffset, finger: $0.finger) }
        )
    }

    static let lowStringTriadForms: [Voicing] = [
        form("maj", .e6, [(6, 0, 1), (5, 2, 3), (4, 2, 4), (3, 1, 2), (2, 0, 1), (1, 0, 1)]),
        form("m", .e6, [(6, 0, 1), (5, 2, 3), (4, 2, 4), (3, 0, 1), (2, 0, 1), (1, 0, 1)]),
    ]

    static let fifthStringForms: [Voicing] = [
        form("maj", .a5, [(5, 0, 1), (4, 2, 2), (3, 2, 3), (2, 2, 4), (1, 0, 1)]),
        form("m", .a5, [(5, 0, 1), (4, 2, 3), (3, 2, 4), (2, 1, 2), (1, 0, 1)]),
        form("7", .a5, [(5, 0, 1), (4, 2, 3), (3, 0, 1), (2, 2, 4), (1, 0, 1)]),
        form("maj7", .a5, [(5, 0, 1), (4, 2, 3), (3, 1, 2), (2, 2, 4), (1, 0, 1)]),
        form("m7", .a5, [(5, 0, 1), (4, 2, 3), (3, 0, 1), (2, 1, 2), (1, 0, 1)]),
    ]

    static func chartVoicings(qualityId: String) -> [Voicing] {
        (lowStringTriadForms + all + fifthStringForms).filter { $0.qualityId == qualityId }
    }

    static func suit(_ instrument: Instrument) -> Bool {
        instrument.strings == Instruments.guitar.strings
    }
}
