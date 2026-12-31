import Foundation

enum FindThemAllState: Equatable {
    case idle
    case finding(FindThemAllRound, since: Date)
    case complete(FindThemAllRound, FindThemAllResult)

    var round: FindThemAllRound? {
        switch self {
        case .idle: nil
        case .finding(let round, _), .complete(let round, _): round
        }
    }
}

@MainActor
final class FindThemAllViewModel: ObservableObject {
    @Published private(set) var state = FindThemAllState.idle
    @Published private(set) var lastWrongPosition: FretPosition?
    @Published private(set) var errorMessage: String?

    let instrument: Instrument
    let standing: PlayerStanding
    private let frets: () -> ClosedRange<Int>
    private let allowedNoteNames: () -> Set<NoteName>
    private let clock: Clock
    private let randomUnit: () -> Double
    private let bests: FindThemAllBestStore
    private let notePlayer: NotePlaying
    private let playsNotesOnTap: () -> Bool

    init(
        instrument: Instrument,
        standing: PlayerStanding,
        frets: @escaping () -> ClosedRange<Int>,
        allowedNoteNames: @escaping () -> Set<NoteName>,
        clock: Clock,
        randomUnit: @escaping () -> Double,
        bests: FindThemAllBestStore,
        notePlayer: NotePlaying,
        playsNotesOnTap: @escaping () -> Bool
    ) {
        self.instrument = instrument
        self.standing = standing
        self.frets = frets
        self.allowedNoteNames = allowedNoteNames
        self.clock = clock
        self.randomUnit = randomUnit
        self.bests = bests
        self.notePlayer = notePlayer
        self.playsNotesOnTap = playsNotesOnTap
    }

    func start() {
        lastWrongPosition = nil
        errorMessage = nil
        let range = frets()
        let noteName = FindThemAllRound.nextNoteName(
            among: allowedNoteNames(),
            after: state.round?.noteName,
            instrument: instrument,
            frets: range,
            randomUnit: randomUnit()
        )
        guard let noteName, let round = FindThemAllRound(noteName: noteName, instrument: instrument, frets: range) else {
            errorMessage = "Select at least one note to find."
            state = .idle
            return
        }
        notePlayer.prepare()
        state = .finding(round, since: clock.now())
    }

    func tap(_ position: FretPosition) {
        guard case .finding(var round, let since) = state else { return }
        if playsNotesOnTap(), let note = instrument.note(at: position.string, fret: position.fret) {
            notePlayer.play(note, on: instrument)
        }
        switch round.tap(position) {
        case .alreadyFound:
            return
        case .miss:
            lastWrongPosition = position
            state = .finding(round, since: since)
        case .found:
            lastWrongPosition = nil
            state = round.isComplete ? .complete(round, finish(round, startedAt: since)) : .finding(round, since: since)
        }
    }

    func stop() {
        notePlayer.stop()
        lastWrongPosition = nil
        state = .idle
    }

    private func finish(_ round: FindThemAllRound, startedAt: Date) -> FindThemAllResult {
        let range = frets()
        let seconds = clock.now().timeIntervalSince(startedAt)
        let previousBest = bests.best(for: round.noteName, instrument: instrument, frets: range)
        bests.record(seconds, for: round.noteName, instrument: instrument, frets: range)
        return FindThemAllResult(seconds: seconds, missCount: round.missCount, previousBest: previousBest)
    }
}
