import Foundation

enum FindThemAllState: Equatable {
    case idle
    case demo(FindThemAllDemo)
    case finding(FindThemAllRound, since: Date)
    case finished(FindThemAllResult)

    var round: FindThemAllRound? {
        if case .finding(let round, _) = self { return round }
        return nil
    }
}

struct FindThemAllHunt: Equatable {
    static let frets = 0...PathNeck.lastFret

    let stopID: String
    let noteNames: [NoteName]
}

@MainActor
final class FindThemAllViewModel: ObservableObject {
    @Published private(set) var state = FindThemAllState.idle
    @Published private(set) var lastWrongPosition: FretPosition?
    @Published private(set) var noteNumber = 0
    @Published private(set) var wrongTaps = 0

    let instrument: Instrument
    let standing: PlayerStanding
    let hunt: FindThemAllHunt
    let demo: FindThemAllDemo?

    private let clock: Clock
    private let bonusStars: BonusStarKeeping
    private let lessons: PathLessonKeeping
    private let notePlayer: NotePlaying
    private let playsNotesOnTap: () -> Bool
    private var secondsSpentFinding: TimeInterval = 0

    init(
        instrument: Instrument,
        standing: PlayerStanding,
        hunt: FindThemAllHunt,
        clock: Clock,
        bonusStars: BonusStarKeeping,
        lessons: PathLessonKeeping,
        notePlayer: NotePlaying,
        playsNotesOnTap: @escaping () -> Bool
    ) {
        self.instrument = instrument
        self.standing = standing
        self.hunt = hunt
        self.clock = clock
        self.bonusStars = bonusStars
        self.lessons = lessons
        self.notePlayer = notePlayer
        self.playsNotesOnTap = playsNotesOnTap
        demo = FindThemAllDemo.make(for: instrument, lastFret: FindThemAllHunt.frets.upperBound)
    }

    private var demoSeenID: String {
        FindThemAllDemo.seenID(instrumentFamilyID: instrument.familyID)
    }

    func start() {
        if let demo, !lessons.seenIDs().contains(demoSeenID) {
            state = .demo(demo)
            return
        }
        beginFinding()
    }

    func showDemo() {
        guard let demo else { return }
        state = .demo(demo)
    }

    func beginFinding() {
        lessons.markSeen(demoSeenID)
        lastWrongPosition = nil
        wrongTaps = 0
        secondsSpentFinding = 0
        noteNumber = 0
        notePlayer.prepare()
        askForNextNote()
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
            wrongTaps += 1
            state = .finding(round, since: since)
        case .found:
            lastWrongPosition = nil
            guard round.isComplete else {
                state = .finding(round, since: since)
                return
            }
            secondsSpentFinding += clock.now().timeIntervalSince(since)
            askForNextNote()
        }
    }

    func skip() {
        guard case .finding(let round, let since) = state else { return }
        wrongTaps += round.targets.count - round.found.count
        secondsSpentFinding += clock.now().timeIntervalSince(since)
        lastWrongPosition = nil
        askForNextNote()
    }

    func stop() {
        notePlayer.stop()
        lastWrongPosition = nil
        state = .idle
    }

    private func askForNextNote() {
        while noteNumber < hunt.noteNames.count {
            let noteName = hunt.noteNames[noteNumber]
            noteNumber += 1
            if let round = FindThemAllRound(noteName: noteName, instrument: instrument, frets: FindThemAllHunt.frets) {
                state = .finding(round, since: clock.now())
                return
            }
        }
        finish()
    }

    private func finish() {
        notePlayer.stop()
        let stars = BonusStars.stars(forFindingAllWith: wrongTaps, seconds: secondsSpentFinding, noteCount: hunt.noteNames.count)
        let earlierBest = bonusStars.stars(forStop: hunt.stopID, instrument: instrument)[.findThemAll] ?? 0
        let totalBefore = bonusStars.totalStars()
        let isNewBest = bonusStars.record(stars: stars, forStop: hunt.stopID, mode: .findThemAll, instrument: instrument)
        state = .finished(FindThemAllResult(
            noteCount: hunt.noteNames.count,
            wrongTaps: wrongTaps,
            seconds: secondsSpentFinding,
            stars: stars,
            bestStars: max(earlierBest, stars),
            isNewBest: isNewBest,
            feathersJustUnlocked: Cosmetics.unlocked(byBonusStarsRisingFrom: totalBefore, to: bonusStars.totalStars())
        ))
    }
}
