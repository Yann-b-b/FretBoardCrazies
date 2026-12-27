import Foundation

struct BackingTrackPosition: Equatable {
    let bar: Int
    let beat: Int
    let chordIndex: Int
}

struct BackingTrackRun: Equatable {
    static let beatsPerBar = 4
    static let tempoRange = 60...180
    static let defaultTempo = 90
    private static let secondsPerMinute = 60.0
    private static let beatBoundaryTolerance = 1e-6

    private(set) var tempo: Int
    private var countedFrom: Date
    private var beatsBeforeThen = 0.0

    init(tempo: Int, startedAt: Date) {
        self.tempo = Self.clamped(tempo)
        self.countedFrom = startedAt
    }

    static func clamped(_ tempo: Int) -> Int {
        min(max(tempo, tempoRange.lowerBound), tempoRange.upperBound)
    }

    func beatsElapsed(now: Date) -> Int {
        Int((fractionalBeatsElapsed(now: now) + Self.beatBoundaryTolerance).rounded(.down))
    }

    private func fractionalBeatsElapsed(now: Date) -> Double {
        let seconds = max(0, now.timeIntervalSince(countedFrom))
        return beatsBeforeThen + seconds * Double(tempo) / Self.secondsPerMinute
    }

    func position(now: Date, chordCount: Int) -> BackingTrackPosition {
        let beats = beatsElapsed(now: now)
        let bar = beats / Self.beatsPerBar
        return BackingTrackPosition(bar: bar, beat: beats % Self.beatsPerBar, chordIndex: chordCount > 0 ? bar % chordCount : 0)
    }

    mutating func changeTempo(to newTempo: Int, now: Date) {
        beatsBeforeThen = fractionalBeatsElapsed(now: now)
        countedFrom = now
        tempo = Self.clamped(newTempo)
    }
}
