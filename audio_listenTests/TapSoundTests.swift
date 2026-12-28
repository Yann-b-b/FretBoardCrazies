import Combine
import Foundation
import Testing
@testable import audio_listen

private final class NotePlayerSpy: NotePlaying {
    private(set) var prepareCount = 0
    private(set) var stopCount = 0
    private(set) var played: [Note] = []
    private(set) var instrumentsPlayed: [Instrument] = []

    func prepare() { prepareCount += 1 }

    func play(_ note: Note, on instrument: Instrument) {
        played.append(note)
        instrumentsPlayed.append(instrument)
    }

    func stop() { stopCount += 1 }
}

private final class SwitchBox {
    var playsNotesOnTap = true
}

@MainActor
private struct TappedDrill {
    let player = NotePlayerSpy()
    let switchBox = SwitchBox()
    let clock = FakeClock()
    let scheduler = FakeScheduler()
    let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    let instrument: Instrument
    let viewModel: DrillViewModel

    init(instrument: Instrument = Instruments.guitar, tapping: Bool = true, sprints: Bool = false) {
        self.instrument = instrument
        let switchBox = switchBox
        let touch = TouchInputSource(instrument: instrument)
        let lowestString = instrument.familyID == Instruments.banjo.id ? 4 : instrument.stringCount
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        let sprint = sprints ? SprintProgress(stageID: 1, instrument: instrument, bests: SprintBestStore(defaults: defaults), run: nil) : nil
        viewModel = DrillViewModel(
            input: touch,
            touchSubmit: tapping ? { touch.submit($0) } : nil,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0, instrument: instrument),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: repository,
            recordAnswer: RecordAnswerUseCase(
                instrument: instrument,
                updateStats: UpdateItemStatsUseCase(),
                progressRepository: repository,
                dailyHistory: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                questsForDay: { _ in [] },
                session: sprint.map(DrillSession.sprint),
                path: .learningOnly
            ),
            clock: clock,
            scheduler: scheduler,
            allowedStrings: { Set([lowestString]) },
            allowedNoteNames: { Set(NoteName.allCases) },
            fretRange: { 0...11 },
            pacing: sprints ? .sprint : .session(countdownEnabled: false),
            randomUnit: { 0.0 },
            instrument: instrument,
            sprint: sprint,
            notePlayer: player,
            playsNotesOnTap: { switchBox.playsNotesOnTap }
        )
    }

    var promptOnScreen: DrillPrompt? {
        if case .playing(_, let prompt) = viewModel.state { return prompt }
        return nil
    }

    var rightPosition: FretPosition? {
        guard let prompt = promptOnScreen else { return nil }
        return instrument.positions(for: prompt.targetNote, maxFretInclusive: 12).first { $0.string == prompt.string }
    }

    func tap(_ position: FretPosition?) async {
        guard let position else { return }
        viewModel.submitTouch(position)
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    func tapWrongFret() async {
        guard let right = rightPosition else { return }
        await tap(FretPosition(string: right.string, fret: right.fret == 0 ? 1 : right.fret - 1))
    }
}

@MainActor
struct TapSoundDrillTests {
    @Test func rightTapSoundsTheNoteAtThatStringAndFret() async throws {
        let drill = TappedDrill()
        drill.viewModel.start()
        let position = try #require(drill.rightPosition)
        await drill.tap(position)
        let lowEMidiNumber = 40
        #expect(drill.player.played.map(\.midiNumber) == [lowEMidiNumber + position.fret])
        #expect(drill.player.instrumentsPlayed == [Instruments.guitar])
    }

    @Test func rightTapSoundsThePitchOfTheCurrentTuning() async throws {
        let dropD = try #require(Tunings.common(for: Instruments.guitar).first { $0.id == "drop-d" })
        let retuned = Instruments.guitar.retuned(to: dropD)
        let drill = TappedDrill(instrument: retuned)
        drill.viewModel.start()
        let position = try #require(drill.rightPosition)
        await drill.tap(position)
        let lowDMidiNumber = 38
        #expect(drill.player.played.map(\.midiNumber) == [lowDMidiNumber + position.fret])
        #expect(drill.player.instrumentsPlayed == [retuned])
    }

    @Test func rightTapOnEveryInstrumentSoundsThatInstrument() async throws {
        for instrument in Instruments.all {
            let drill = TappedDrill(instrument: instrument)
            drill.viewModel.start()
            let position = try #require(drill.rightPosition)
            await drill.tap(position)
            #expect(drill.player.played == [instrument.note(at: position.string, fret: position.fret)])
            #expect(drill.player.instrumentsPlayed == [instrument])
        }
    }

    @Test func wrongTapStaysSilent() async {
        let drill = TappedDrill()
        drill.viewModel.start()
        await drill.tapWrongFret()
        #expect(drill.viewModel.lastWrongPosition != nil)
        #expect(drill.player.played.isEmpty)
    }

    @Test func thePlayerIsMadeReadyWhenTheDrillStartsNotOnTheFirstTap() {
        let drill = TappedDrill()
        #expect(drill.player.prepareCount == 0)
        drill.viewModel.start()
        #expect(drill.player.prepareCount == 1)
        #expect(drill.player.played.isEmpty)
    }

    @Test func nothingSoundsOrStartsWhenTheSwitchIsOff() async {
        let drill = TappedDrill()
        drill.switchBox.playsNotesOnTap = false
        drill.viewModel.start()
        await drill.tap(drill.rightPosition)
        #expect(drill.viewModel.comboCount == 1)
        #expect(drill.player.prepareCount == 0)
        #expect(drill.player.played.isEmpty)
    }

    @Test func turningTheSwitchOnMidDrillSoundsTheNextRightTap() async {
        let drill = TappedDrill(sprints: true)
        drill.switchBox.playsNotesOnTap = false
        drill.viewModel.start()
        await drill.tap(drill.rightPosition)
        drill.switchBox.playsNotesOnTap = true
        await drill.tap(drill.rightPosition)
        #expect(drill.player.played.count == 1)
    }

    @Test func theSprintSoundsEveryRightTap() async {
        let drill = TappedDrill(sprints: true)
        drill.viewModel.start()
        await drill.tap(drill.rightPosition)
        await drill.tap(drill.rightPosition)
        #expect(drill.player.played.count == 2)
    }

    @Test func aDrillThatListensToTheMicrophoneNeverStartsOrSoundsThePlayer() async throws {
        let drill = TappedDrill(tapping: false)
        drill.viewModel.start()
        let prompt = try #require(drill.promptOnScreen)
        #expect(drill.player.prepareCount == 0)
        drill.viewModel.submitTouch(FretPosition(string: prompt.string, fret: 0))
        #expect(drill.player.played.isEmpty)
    }

    @Test func aDrillThatWasLeftMakesThePlayerReadyAgainAtItsNextPrompt() async {
        let drill = TappedDrill()
        drill.viewModel.start()
        drill.viewModel.leaveDrill()
        await drill.tap(drill.rightPosition)
        #expect(drill.player.played.count == 1)
        drill.scheduler.firePendingAfter()
        #expect(drill.promptOnScreen != nil)
        #expect(drill.player.prepareCount == 2)
    }

    @Test func leavingTheDrillStopsThePlayer() {
        let drill = TappedDrill()
        drill.viewModel.start()
        drill.viewModel.leaveDrill()
        #expect(drill.player.stopCount == 1)
    }
}

struct TapSoundAvailabilityTests {
    @Test func notesAreOnlyEverSoundedInTouchModeWithSoundEffectsOn() {
        #expect(TapSound.isAvailable(inputMode: .tapping, soundEffectsEnabled: true))
        #expect(!TapSound.isAvailable(inputMode: .tapping, soundEffectsEnabled: false))
        #expect(!TapSound.isAvailable(inputMode: .instrument, soundEffectsEnabled: true))
        #expect(!TapSound.isAvailable(inputMode: .instrument, soundEffectsEnabled: false))
    }

    @Test func theSwitchIsOnUntilThePlayerTurnsItOff() {
        let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        #expect(TapSoundStore(defaults: defaults).playsNotesOnTap)
        defaults.set(false, forKey: GameSettingsKeys.playNotesOnTap)
        #expect(!TapSoundStore(defaults: defaults).playsNotesOnTap)
        defaults.set(true, forKey: GameSettingsKeys.playNotesOnTap)
        #expect(TapSoundStore(defaults: defaults).playsNotesOnTap)
    }

    @Test func theSilentPlayerAcceptsEveryCall() {
        let player = SilentNotePlayer()
        player.prepare()
        player.play(Note(.a, octave: 2), on: Instruments.guitar)
        player.stop()
    }
}
