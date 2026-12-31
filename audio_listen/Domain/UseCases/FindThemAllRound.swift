import Foundation

struct FindThemAllRound: Equatable {
    enum TapOutcome: Equatable {
        case found
        case alreadyFound
        case miss
    }

    let noteName: NoteName
    let targets: Set<FretPosition>
    private(set) var found: Set<FretPosition> = []
    private(set) var missCount = 0

    init?(noteName: NoteName, instrument: Instrument, frets: ClosedRange<Int>) {
        let targets = Self.places(of: noteName, on: instrument, frets: frets)
        guard !targets.isEmpty else { return nil }
        self.noteName = noteName
        self.targets = targets
    }

    var isComplete: Bool { found == targets }

    mutating func tap(_ position: FretPosition) -> TapOutcome {
        guard targets.contains(position) else {
            missCount += 1
            return .miss
        }
        guard found.insert(position).inserted else { return .alreadyFound }
        return .found
    }

    static func places(of noteName: NoteName, on instrument: Instrument, frets: ClosedRange<Int>) -> Set<FretPosition> {
        var places: Set<FretPosition> = []
        for string in 1...instrument.stringCount {
            for fret in frets where instrument.note(at: string, fret: fret)?.name == noteName {
                places.insert(FretPosition(string: string, fret: fret))
            }
        }
        return places
    }
}

struct FindThemAllResult: Equatable {
    let noteCount: Int
    let wrongTaps: Int
    let seconds: TimeInterval
    let stars: Int
    let bestStars: Int
    let isNewBest: Bool
    let feathersJustUnlocked: [Cosmetic]
}
