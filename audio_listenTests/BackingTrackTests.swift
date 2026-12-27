import Foundation
import Testing
@testable import audio_listen

final class FakeChordPlayer: ChordAudioPlaying {
    struct PrepareFailure: Error {}

    var failsToPrepare = false
    private(set) var playedChords: [[Int]] = []
    private(set) var clicks: [Bool] = []
    private(set) var stopCount = 0

    func prepare() throws {
        if failsToPrepare { throw PrepareFailure() }
    }

    func play(midiNumbers: [Int]) { playedChords.append(midiNumbers) }
    func click(accented: Bool) { clicks.append(accented) }
    func stop() { stopCount += 1 }
}

struct BackingTrackRunTests {
    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    @Test func aBarAtSixtyBeatsAMinuteLastsFourSeconds() {
        let run = BackingTrackRun(tempo: 60, startedAt: start)
        #expect(run.position(now: start, chordCount: 4) == BackingTrackPosition(bar: 0, beat: 0, chordIndex: 0))
        #expect(run.position(now: start.addingTimeInterval(3.9), chordCount: 4) == BackingTrackPosition(bar: 0, beat: 3, chordIndex: 0))
        #expect(run.position(now: start.addingTimeInterval(4), chordCount: 4) == BackingTrackPosition(bar: 1, beat: 0, chordIndex: 1))
    }

    @Test func theProgressionLoops() {
        let run = BackingTrackRun(tempo: 120, startedAt: start)
        let afterFourBars = start.addingTimeInterval(8)
        #expect(run.position(now: afterFourBars, chordCount: 4) == BackingTrackPosition(bar: 4, beat: 0, chordIndex: 0))
    }

    @Test func beatsLandOnTheirBoundaryAtEveryTempo() {
        for tempo in BackingTrackRun.tempoRange {
            let run = BackingTrackRun(tempo: tempo, startedAt: start)
            let secondsPerBeat = 60.0 / Double(tempo)
            for beat in 0..<32 {
                #expect(run.beatsElapsed(now: start.addingTimeInterval(Double(beat) * secondsPerBeat)) == beat, "tempo \(tempo) beat \(beat)")
            }
        }
    }

    @Test func tempoStaysBetweenSixtyAndOneHundredEighty() {
        #expect(BackingTrackRun(tempo: 20, startedAt: start).tempo == 60)
        #expect(BackingTrackRun(tempo: 400, startedAt: start).tempo == 180)
    }

    @Test func changingTempoKeepsTheBeatsAlreadyPlayed() {
        var run = BackingTrackRun(tempo: 60, startedAt: start)
        let afterSixBeats = start.addingTimeInterval(6)
        run.changeTempo(to: 120, now: afterSixBeats)
        #expect(run.beatsElapsed(now: afterSixBeats) == 6)
        #expect(run.position(now: afterSixBeats.addingTimeInterval(1), chordCount: 4) == BackingTrackPosition(bar: 2, beat: 0, chordIndex: 2))
    }

    @Test func changingTempoMidBeatKeepsThePartOfTheBeatAlreadyPlayed() {
        var run = BackingTrackRun(tempo: 60, startedAt: start)
        let halfwayThroughTheFirstBeat = start.addingTimeInterval(0.5)
        run.changeTempo(to: 120, now: halfwayThroughTheFirstBeat)
        #expect(run.beatsElapsed(now: halfwayThroughTheFirstBeat.addingTimeInterval(0.2)) == 0)
        #expect(run.beatsElapsed(now: halfwayThroughTheFirstBeat.addingTimeInterval(0.25)) == 1)
    }
}

@MainActor
struct BackingTrackSessionTests {
    private let chords = [[43, 55], [50, 62], [52, 64], [48, 60]]

    private func makeSession(tempo: Int = 120) -> (BackingTrackSession, FakeClock, FakeScheduler, FakeChordPlayer) {
        let clock = FakeClock()
        let scheduler = FakeScheduler()
        let player = FakeChordPlayer()
        return (BackingTrackSession(clock: clock, scheduler: scheduler, player: player, tempo: tempo), clock, scheduler, player)
    }

    @Test func startingPlaysTheFirstChordWithAnAccentedClick() {
        let (session, _, _, player) = makeSession()
        session.start(chords: chords)
        #expect(session.isPlaying)
        #expect(session.position == BackingTrackPosition(bar: 0, beat: 0, chordIndex: 0))
        #expect(player.playedChords == [chords[0]])
        #expect(player.clicks == [true])
    }

    @Test func oneChordPerBarAtTheSetTempo() {
        let (session, clock, scheduler, player) = makeSession(tempo: 120)
        session.start(chords: chords)
        for _ in 0..<3 {
            clock.advance(by: 0.5)
            scheduler.fireRepeatingTick()
        }
        #expect(session.position == BackingTrackPosition(bar: 0, beat: 3, chordIndex: 0))
        #expect(player.playedChords == [chords[0]])
        #expect(player.clicks == [true, false, false, false])
        clock.advance(by: 0.5)
        scheduler.fireRepeatingTick()
        #expect(session.position == BackingTrackPosition(bar: 1, beat: 0, chordIndex: 1))
        #expect(player.playedChords == [chords[0], chords[1]])
        #expect(player.clicks.last == true)
    }

    @Test func ticksInsideABeatChangeNothing() {
        let (session, clock, scheduler, player) = makeSession(tempo: 60)
        session.start(chords: chords)
        clock.advance(by: 0.4)
        scheduler.fireRepeatingTick()
        scheduler.fireRepeatingTick()
        #expect(player.clicks == [true])
        #expect(session.position?.beat == 0)
    }

    @Test func itLoopsBackToTheFirstChord() {
        let (session, clock, scheduler, player) = makeSession(tempo: 120)
        session.start(chords: chords)
        for _ in 0..<4 {
            clock.advance(by: 2)
            scheduler.fireRepeatingTick()
        }
        #expect(session.position?.chordIndex == 0)
        #expect(player.playedChords == [chords[0], chords[1], chords[2], chords[3], chords[0]])
    }

    @Test func withTheClickOffOnlyChordsSound() {
        let (session, clock, scheduler, player) = makeSession(tempo: 120)
        session.clickEnabled = false
        session.start(chords: chords)
        clock.advance(by: 0.5)
        scheduler.fireRepeatingTick()
        #expect(player.clicks.isEmpty)
        #expect(player.playedChords == [chords[0]])
    }

    @Test func stoppingSilencesThePlayerAndEndsTicking() {
        let (session, clock, scheduler, player) = makeSession()
        session.start(chords: chords)
        session.stop()
        clock.advance(by: 10)
        scheduler.fireRepeatingTick()
        #expect(!session.isPlaying)
        #expect(player.stopCount == 1)
        #expect(player.playedChords == [chords[0]])
    }

    @Test func aFasterTempoShortensTheBarsThatFollow() {
        let (session, clock, scheduler, _) = makeSession(tempo: 60)
        session.start(chords: chords)
        session.setTempo(120)
        #expect(session.tempo == 120)
        clock.advance(by: 2)
        scheduler.fireRepeatingTick()
        #expect(session.position == BackingTrackPosition(bar: 1, beat: 0, chordIndex: 1))
    }

    @Test func anAudioFailureIsShownAndNothingPlays() {
        let (session, _, _, player) = makeSession()
        player.failsToPrepare = true
        session.start(chords: chords)
        #expect(!session.isPlaying)
        #expect(session.audioProblem != nil)
        #expect(player.playedChords.isEmpty)
    }

    @Test func anEmptyProgressionDoesNotStart() {
        let (session, _, _, player) = makeSession()
        session.start(chords: [])
        #expect(!session.isPlaying)
        #expect(player.playedChords.isEmpty)
    }
}
