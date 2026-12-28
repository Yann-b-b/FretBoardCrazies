struct PluckedStringTimbre: Equatable {
    let pluckPositionAlongString: Double
    let harmonicRolloff: Double
    let sustainSeconds: Double
    let highHarmonicDamping: Double
    let courseDetuneCents: Double
    let level: Double

    static let guitar = PluckedStringTimbre(
        pluckPositionAlongString: 0.18,
        harmonicRolloff: 1.4,
        sustainSeconds: 2.4,
        highHarmonicDamping: 0.05,
        courseDetuneCents: 0,
        level: 0.3
    )

    static let bass = PluckedStringTimbre(
        pluckPositionAlongString: 0.28,
        harmonicRolloff: 1.6,
        sustainSeconds: 3.6,
        highHarmonicDamping: 0.09,
        courseDetuneCents: 0,
        level: 0.36
    )

    static let ukulele = PluckedStringTimbre(
        pluckPositionAlongString: 0.3,
        harmonicRolloff: 2.0,
        sustainSeconds: 1.1,
        highHarmonicDamping: 0.3,
        courseDetuneCents: 0,
        level: 0.3
    )

    static let banjo = PluckedStringTimbre(
        pluckPositionAlongString: 0.07,
        harmonicRolloff: 0.9,
        sustainSeconds: 0.55,
        highHarmonicDamping: 0.012,
        courseDetuneCents: 0,
        level: 0.26
    )

    static let mandolin = PluckedStringTimbre(
        pluckPositionAlongString: 0.12,
        harmonicRolloff: 1.2,
        sustainSeconds: 0.9,
        highHarmonicDamping: 0.04,
        courseDetuneCents: 3,
        level: 0.28
    )

    private static let timbresByInstrumentFamily = [
        Instruments.guitar.id: guitar,
        Instruments.bass.id: bass,
        Instruments.ukulele.id: ukulele,
        Instruments.banjo.id: banjo,
        Instruments.mandolin.id: mandolin
    ]

    static func timbre(of instrument: Instrument) -> PluckedStringTimbre {
        timbresByInstrumentFamily[instrument.familyID] ?? guitar
    }
}
