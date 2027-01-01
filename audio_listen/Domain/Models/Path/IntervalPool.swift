import Foundation

struct IntervalQuestion: Equatable {
    let root: FretPosition
    let rootNote: Note
    let interval: Interval
    let targetNote: Note
    let answers: Set<FretPosition>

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
    static let intervalsAddedAtEachStop: [[Interval]] = [[.octave, .fifth], [.fourth, .majorThird], [.minorThird]]

    let intervals: [Interval]
    let questions: [IntervalQuestion]

    static func bossOrdinalsOfTheStops(among bossCount: Int) -> [Int] {
        guard bossCount > 0 else { return [] }
        let stopCount = intervalsAddedAtEachStop.count
        let ordinals = (1...stopCount).map { max(0, $0 * bossCount / stopCount - 1) }
        return ordinals.enumerated().filter { $0.offset == ordinals.lastIndex(of: $0.element) }.map(\.element)
    }

    static func intervals(atBossOrdinal ordinal: Int, among bossCount: Int) -> [Interval] {
        let stopCount = intervalsAddedAtEachStop.count
        let lastStepReached = (1...stopCount).last { max(0, $0 * bossCount / stopCount - 1) <= ordinal }
        return lastStepReached.map { Array(intervalsAddedAtEachStop.prefix($0).joined()) } ?? []
    }

    static func forStop(atBossOrdinal ordinal: Int, among bossCount: Int, after boss: PathStage, in stages: [PathStage], on instrument: Instrument) -> IntervalPool? {
        let intervals = intervals(atBossOrdinal: ordinal, among: bossCount)
        let taught = stages.filter { $0.index <= boss.index }.flatMap(\.items)
        var seen = Set<DrillItemKey>()
        let roots = taught.filter { seen.insert($0).inserted }
        let questions = IntervalQuestion.all(from: roots, asking: intervals, on: instrument, frets: frets)
        guard !questions.isEmpty else { return nil }
        return IntervalPool(intervals: intervals, questions: questions)
    }
}

struct IntervalDemo: Equatable {
    static let seenIDPrefix = "interval-finder-demo"
    static let clearestInterval = Interval.fifth

    let question: IntervalQuestion

    static func seenID(instrumentFamilyID: String) -> String {
        "\(seenIDPrefix).\(instrumentFamilyID)"
    }

    static func make(from questions: [IntervalQuestion]) -> IntervalDemo? {
        let naturalRoots = questions.filter { $0.rootNote.name.isNatural && $0.root.fret > 0 }
        let question = naturalRoots.first { $0.interval == clearestInterval } ?? questions.first
        return question.map(IntervalDemo.init)
    }
}
