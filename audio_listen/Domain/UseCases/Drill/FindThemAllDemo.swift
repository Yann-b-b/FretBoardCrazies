import Foundation

struct FindThemAllDemo: Equatable {
    static let seenIDPrefix = "find-them-all-demo"

    let baseNote: NoteName
    let movedNote: NoteName
    let movedPlaces: [FretPosition]
    let fretsMoved: Int

    static func seenID(instrumentFamilyID: String) -> String {
        "\(seenIDPrefix).\(instrumentFamilyID)"
    }

    static func make(for instrument: Instrument, lastFret: Int) -> FindThemAllDemo? {
        let naturals = NoteName.allCases.filter(\.isNatural)
        let demos = naturals.flatMap { base in
            naturals.compactMap { moved in make(from: base, to: moved, on: instrument, lastFret: lastFret) }
        }
        return demos.min { howFarFromTheClearestMove($0) < howFarFromTheClearestMove($1) }
    }

    private static let clearestFretsMoved = 2

    private static func howFarFromTheClearestMove(_ demo: FindThemAllDemo) -> (Int, Int, Int) {
        (abs(demo.fretsMoved - clearestFretsMoved), demo.fretsMoved, demo.baseNote.rawValue)
    }

    private static func make(from base: NoteName, to moved: NoteName, on instrument: Instrument, lastFret: Int) -> FindThemAllDemo? {
        let fretsMoved = (moved.rawValue - base.rawValue + NoteName.allCases.count) % NoteName.allCases.count
        guard fretsMoved > 0 else { return nil }
        var movedPlaces: [FretPosition] = []
        for string in 1...instrument.stringCount {
            guard let baseFret = instrument.lowestFret(of: DrillItemKey(noteName: base, string: string)) else { return nil }
            guard baseFret + fretsMoved <= lastFret else { return nil }
            movedPlaces.append(FretPosition(string: string, fret: baseFret + fretsMoved))
        }
        return FindThemAllDemo(baseNote: base, movedNote: moved, movedPlaces: movedPlaces, fretsMoved: fretsMoved)
    }
}
