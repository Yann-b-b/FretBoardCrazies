struct PathStagePlan {
    let id: Int
    let chapter: PathChapter
    let kind: PathStageKind
    let label: String?
    let positions: [FretPosition]
    let asksInOrder: Bool
    let reason: PathStageReason

    static func region(
        _ number: Int,
        _ chapter: PathChapter,
        _ positions: [FretPosition],
        label: String? = nil,
        now: String,
        matters: String? = nil,
        learn: String? = nil
    ) -> PathStagePlan {
        PathStagePlan(
            id: PathStageIdentity.id(ofLinkedStringsStage: number),
            chapter: chapter,
            kind: .region,
            label: label,
            positions: positions,
            asksInOrder: false,
            reason: PathStageReason(whyNow: now, whyItMatters: matters, goodTimeToLearn: learn)
        )
    }

    static func boss(
        _ number: Int,
        _ chapter: PathChapter,
        _ positions: [FretPosition],
        label: String,
        inOrder: Bool = false,
        now: String,
        matters: String? = nil,
        learn: String? = nil
    ) -> PathStagePlan {
        PathStagePlan(
            id: PathStageIdentity.id(ofLinkedStringsStage: number),
            chapter: chapter,
            kind: .boss,
            label: label,
            positions: positions,
            asksInOrder: inOrder,
            reason: PathStageReason(whyNow: now, whyItMatters: matters, goodTimeToLearn: learn)
        )
    }
}

struct PathNeck {
    static let lastFret = 12
    static let fourthsOrder: [NoteName] = [.c, .f, .aSharp, .dSharp, .gSharp, .cSharp, .fSharp, .b, .e, .a, .d, .g]

    let instrument: Instrument

    var stringsFromTheTop: [Int] { Array((1...instrument.stringCount).reversed()) }

    var openStrings: [FretPosition] {
        stringsFromTheTop.map { FretPosition(string: $0, fret: instrument.strings[$0 - 1].startFret) }
    }

    func on(_ string: Int, _ frets: Int...) -> [FretPosition] {
        frets.map { FretPosition(string: string, fret: $0) }
    }

    func row(_ fret: Int) -> [FretPosition] {
        stringsFromTheTop.map { FretPosition(string: $0, fret: fret) }
    }

    func naturals(onStrings strings: [Int], upToFret lastFret: Int = PathNeck.lastFret) -> [FretPosition] {
        notes(onStrings: strings, upToFret: lastFret) { $0.isNatural }
    }

    func everyNote(onStrings strings: [Int]) -> [FretPosition] {
        notes(onStrings: strings, upToFret: Self.lastFret) { _ in true }
    }

    func oneNoteAtATime(_ names: [NoteName], onStrings strings: [Int]) -> [FretPosition] {
        names.flatMap { name in
            strings.compactMap { string in
                instrument.lowestFret(of: DrillItemKey(noteName: name, string: string)).map { FretPosition(string: string, fret: $0) }
            }
        }
    }

    private func notes(onStrings strings: [Int], upToFret lastFret: Int, where isWanted: (NoteName) -> Bool) -> [FretPosition] {
        strings.flatMap { string in
            (0...lastFret).compactMap { fret in
                instrument.note(at: string, fret: fret).flatMap { isWanted($0.name) ? FretPosition(string: string, fret: fret) : nil }
            }
        }
    }
}

enum PathOrders {
    static func plans(for family: Instrument) -> [PathStagePlan] {
        let neck = PathNeck(instrument: family)
        switch family.id {
        case Instruments.guitar.id: return guitar(neck)
        case Instruments.bass.id: return bass(neck)
        case Instruments.ukulele.id: return ukulele(neck)
        case Instruments.banjo.id: return banjo(neck)
        case Instruments.mandolin.id: return mandolin(neck)
        default: return []
        }
    }
}
