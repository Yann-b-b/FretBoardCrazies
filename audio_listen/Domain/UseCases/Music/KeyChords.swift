enum KeyChords {
    private static let majorTriads: [ProgressionStep] = [
        ProgressionStep(degree: 0, qualityId: "maj"),
        ProgressionStep(degree: 2, qualityId: "m"),
        ProgressionStep(degree: 4, qualityId: "m"),
        ProgressionStep(degree: 5, qualityId: "maj"),
        ProgressionStep(degree: 7, qualityId: "maj"),
        ProgressionStep(degree: 9, qualityId: "m"),
    ]

    private static let minorTriads: [ProgressionStep] = [
        ProgressionStep(degree: 0, qualityId: "m"),
        ProgressionStep(degree: 3, qualityId: "maj"),
        ProgressionStep(degree: 5, qualityId: "m"),
        ProgressionStep(degree: 7, qualityId: "m"),
        ProgressionStep(degree: 8, qualityId: "maj"),
        ProgressionStep(degree: 10, qualityId: "maj"),
    ]

    static func triads(in mode: Mode) -> [ProgressionStep] {
        mode == .major ? majorTriads : minorTriads
    }

    static func sevenths(in mode: Mode) -> [ProgressionStep] {
        DiatonicModel.diatonic(Key(tonic: .c, mode: mode)).map { ProgressionStep(degree: $0.degree, qualityId: $0.qualityId) }
    }
}
