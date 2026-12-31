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

    static func nextNoteName(among allowed: Set<NoteName>, after previous: NoteName?, instrument: Instrument, frets: ClosedRange<Int>, randomUnit: Double) -> NoteName? {
        let playable = allowed
            .filter { !places(of: $0, on: instrument, frets: frets).isEmpty }
            .sorted { $0.rawValue < $1.rawValue }
        let fresh = playable.filter { $0 != previous }
        let candidates = fresh.isEmpty ? playable : fresh
        guard !candidates.isEmpty else { return nil }
        return candidates[min(Int(randomUnit * Double(candidates.count)), candidates.count - 1)]
    }
}

struct FindThemAllResult: Equatable {
    let seconds: TimeInterval
    let missCount: Int
    let previousBest: TimeInterval?

    var isNewBest: Bool { previousBest.map { seconds < $0 } ?? true }
}
