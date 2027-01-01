import Foundation

struct IntervalShape: Equatable {
    let stringsTowardTheFirst: Int
    let fretsUp: Int

    init(from root: FretPosition, to place: FretPosition) {
        stringsTowardTheFirst = root.string - place.string
        fretsUp = place.fret - root.fret
    }

    var reach: Int { abs(stringsTowardTheFirst) + abs(fretsUp) }
}

struct IntervalQuestion: Equatable {
    let root: FretPosition
    let rootNote: Note
    let interval: Interval
    let targetNote: Note
    let answers: Set<FretPosition>

    var nearestAnswer: FretPosition? {
        answers.min { first, second in
            (shape(to: first).reach, first.string, first.fret) < (shape(to: second).reach, second.string, second.fret)
        }
    }

    func shape(to place: FretPosition) -> IntervalShape {
        IntervalShape(from: root, to: place)
    }

    static func all(from roots: [DrillItemKey], asking intervals: [Interval], on instrument: Instrument, frets: ClosedRange<Int>) -> [IntervalQuestion] {
        roots.flatMap { root -> [IntervalQuestion] in
            guard let fret = frets.first(where: { instrument.note(at: root.string, fret: $0)?.name == root.noteName }),
                  let rootNote = instrument.note(at: root.string, fret: fret) else { return [] }
            return intervals.compactMap { interval in
                guard let targetNote = Note.from(midiNumber: rootNote.midiNumber + interval.semitones) else { return nil }
                let answers = instrument.positions(for: targetNote, maxFretInclusive: frets.upperBound).filter { $0.fret >= frets.lowerBound }
                guard !answers.isEmpty else { return nil }
                return IntervalQuestion(
                    root: FretPosition(string: root.string, fret: fret),
                    rootNote: rootNote,
                    interval: interval,
                    targetNote: targetNote,
                    answers: Set(answers)
                )
            }
        }
    }
}

struct IntervalPool: Equatable {
    static let frets = 0...PathNeck.lastFret
    static let intervalsAddedAtEachStop: [[Interval]] = [[.fifth, .octave], [.majorThird, .minorThird], [.fourth]]

    let intervals: [Interval]
    let newIntervals: [Interval]
    let questions: [IntervalQuestion]

    static func bossOrdinalsOfTheStops(among bossCount: Int) -> [Int] {
        guard bossCount > 0 else { return [] }
        let stopCount = intervalsAddedAtEachStop.count
        let ordinals = (1...stopCount).map { max(0, $0 * bossCount / stopCount - 1) }
        return ordinals.enumerated().filter { $0.offset == ordinals.lastIndex(of: $0.element) }.map(\.element)
    }

    private static func stepsReached(atBossOrdinal ordinal: Int, among bossCount: Int) -> [Int] {
        let stopCount = intervalsAddedAtEachStop.count
        return (1...stopCount).filter { max(0, $0 * bossCount / stopCount - 1) <= ordinal }
    }

    static func intervals(atBossOrdinal ordinal: Int, among bossCount: Int) -> [Interval] {
        let stepCount = stepsReached(atBossOrdinal: ordinal, among: bossCount).count
        return Array(intervalsAddedAtEachStop.prefix(stepCount).joined())
    }

    static func newIntervals(atBossOrdinal ordinal: Int, among bossCount: Int) -> [Interval] {
        let stepsFirstReachedHere = stepsReached(atBossOrdinal: ordinal, among: bossCount)
            .filter { max(0, $0 * bossCount / intervalsAddedAtEachStop.count - 1) == ordinal }
        return stepsFirstReachedHere.flatMap { intervalsAddedAtEachStop[$0 - 1] }
    }

    static func forStop(atBossOrdinal ordinal: Int, among bossCount: Int, after boss: PathStage, in stages: [PathStage], on instrument: Instrument) -> IntervalPool? {
        let intervals = intervals(atBossOrdinal: ordinal, among: bossCount)
        let taught = stages.filter { $0.index <= boss.index }.flatMap(\.items)
        var seen = Set<DrillItemKey>()
        let roots = taught.filter { seen.insert($0).inserted }
        let questions = IntervalQuestion.all(from: roots, asking: intervals, on: instrument, frets: frets)
        guard !questions.isEmpty else { return nil }
        return IntervalPool(intervals: intervals, newIntervals: newIntervals(atBossOrdinal: ordinal, among: bossCount), questions: questions)
    }
}

struct IntervalDemo: Equatable {
    static let seenIDPrefix = "interval-finder-demo"

    let question: IntervalQuestion

    static func seenID(stopID: String, instrumentFamilyID: String) -> String {
        "\(seenIDPrefix).\(stopID).\(instrumentFamilyID)"
    }

    static func make(from pool: IntervalPool) -> IntervalDemo? {
        let naturalRoots = pool.questions.filter { $0.rootNote.name.isNatural && $0.root.fret > 0 }
        let question = naturalRoots.first { $0.interval == pool.newIntervals.first } ?? pool.questions.first
        return question.map(IntervalDemo.init)
    }
}
