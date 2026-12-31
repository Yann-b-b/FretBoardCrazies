import Combine
import Foundation
import Testing
@testable import audio_listen

private final class PlayedNotes: NotePlaying {
    private(set) var played: [Note] = []
    func prepare() {}
    func play(_ note: Note, on instrument: Instrument) { played.append(note) }
    func stop() {}
}

private final class SentNotes: NoteInputSource {
    let subject = PassthroughSubject<Note, Never>()
    var notes: AnyPublisher<Note, Never> { subject.eraseToAnyPublisher() }
    func start() throws {}
    func stop() {}
}

@MainActor
private func drainMainQueue() async {
    await withCheckedContinuation { continuation in
        DispatchQueue.main.async { continuation.resume() }
    }
}

private let guitar = Instruments.guitar
private let newPlayerStanding = PlayerStanding(
    beltRank: BeltRank.from(stats: [:], maxBox: DrillTuning.maxBox, universeSize: DrillTuning.universeSize(for: Instruments.guitar)),
    todayCount: 0,
    dayStreak: 0,
    questBoard: DailyQuestBoard(statuses: [], questsTowardsNextGift: 0, nextGift: .goldenFeather(number: 1))
)
private let firstTwelve = FretRange.firstTwelve.frets

struct FindThemAllRoundTests {
    @Test func everyStringHoldsTheNoteOnceWithinTheFirstTwelveFrets() throws {
        let round = try #require(FindThemAllRound(noteName: .a, instrument: guitar, frets: firstTwelve))
        #expect(round.targets == [
            FretPosition(string: 6, fret: 5), FretPosition(string: 5, fret: 0),
            FretPosition(string: 4, fret: 7), FretPosition(string: 3, fret: 2), FretPosition(string: 2, fret: 10),
            FretPosition(string: 1, fret: 5),
        ])
    }

    @Test func aNarrowerFretRangeLeavesOutThePlacesBeyondIt() throws {
        let round = try #require(FindThemAllRound(noteName: .a, instrument: guitar, frets: FretRange.lowerHalf.frets))
        #expect(round.targets == [
            FretPosition(string: 6, fret: 5), FretPosition(string: 5, fret: 0), FretPosition(string: 3, fret: 2), FretPosition(string: 1, fret: 5),
        ])
    }

    @Test func theBanjoShortStringCountsOnlyFromWhereItStarts() throws {
        let banjo = try #require(Instruments.all.first { $0.id == "banjo" })
        let places = FindThemAllRound.places(of: .g, on: banjo, frets: firstTwelve)
        #expect(places.filter { $0.string == 5 } == [FretPosition(string: 5, fret: 5)])
    }

    @Test func aRightTapIsKeptAndAWrongOneCounted() throws {
        var round = try #require(FindThemAllRound(noteName: .a, instrument: guitar, frets: firstTwelve))
        #expect(round.tap(FretPosition(string: 6, fret: 5)) == .found)
        #expect(round.tap(FretPosition(string: 6, fret: 5)) == .alreadyFound)
        #expect(round.tap(FretPosition(string: 6, fret: 6)) == .miss)
        #expect(round.found == [FretPosition(string: 6, fret: 5)])
        #expect(round.missCount == 1)
        #expect(!round.isComplete)
    }

    @Test func theRoundIsCompleteOnceEveryPlaceIsFound() throws {
        var round = try #require(FindThemAllRound(noteName: .a, instrument: guitar, frets: firstTwelve))
        for place in round.targets { _ = round.tap(place) }
        #expect(round.isComplete)
    }

    @Test func theNextNoteIsNeverTheOneJustAskedWhileOthersAreAllowed() {
        for unit in stride(from: 0.0, to: 1.0, by: 0.05) {
            let next = FindThemAllRound.nextNoteName(among: [.a, .c], after: .a, instrument: guitar, frets: firstTwelve, randomUnit: unit)
            #expect(next == .c)
        }
    }

    @Test func aSingleAllowedNoteIsAskedAgain() {
        #expect(FindThemAllRound.nextNoteName(among: [.a], after: .a, instrument: guitar, frets: firstTwelve, randomUnit: 0.5) == .a)
        #expect(FindThemAllRound.nextNoteName(among: [], after: nil, instrument: guitar, frets: firstTwelve, randomUnit: 0.5) == nil)
    }
}

struct FindThemAllBestStoreTests {
    private let store = FindThemAllBestStore(defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!)

    @Test func onlyAFasterTimeReplacesTheBest() {
        #expect(store.best(for: .a, instrument: guitar, frets: firstTwelve) == nil)
        store.record(9, for: .a, instrument: guitar, frets: firstTwelve)
        store.record(12, for: .a, instrument: guitar, frets: firstTwelve)
        #expect(store.best(for: .a, instrument: guitar, frets: firstTwelve) == 9)
        store.record(7, for: .a, instrument: guitar, frets: firstTwelve)
        #expect(store.best(for: .a, instrument: guitar, frets: firstTwelve) == 7)
    }

    @Test func bestsAreKeptPerNoteAndFretRange() {
        store.record(9, for: .a, instrument: guitar, frets: firstTwelve)
        #expect(store.best(for: .c, instrument: guitar, frets: firstTwelve) == nil)
        #expect(store.best(for: .a, instrument: guitar, frets: FretRange.lowerHalf.frets) == nil)
    }
}

@MainActor
struct FindThemAllViewModelTests {
    private let clock = FakeClock()
    private let player = PlayedNotes()
    private let bests = FindThemAllBestStore(defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!)

    private func makeViewModel(notes: Set<NoteName> = [.a]) -> FindThemAllViewModel {
        FindThemAllViewModel(
            instrument: guitar,
            standing: newPlayerStanding,
            frets: { firstTwelve },
            allowedNoteNames: { notes },
            clock: clock,
            randomUnit: { 0 },
            bests: bests,
            notePlayer: player
        )
    }

    private func findEveryPlace(with viewModel: FindThemAllViewModel) {
        for place in viewModel.state.round?.targets ?? [] { viewModel.tap(place) }
    }

    @Test func startingAsksForAnAllowedNote() {
        let viewModel = makeViewModel()
        viewModel.start()
        #expect(viewModel.state.round?.noteName == .a)
        #expect(viewModel.state.round?.found.isEmpty == true)
    }

    @Test func aWrongTapIsShownAndTheNextRightTapClearsIt() {
        let viewModel = makeViewModel()
        viewModel.start()
        viewModel.tap(FretPosition(string: 6, fret: 6))
        #expect(viewModel.lastWrongPosition == FretPosition(string: 6, fret: 6))
        viewModel.tap(FretPosition(string: 6, fret: 5))
        #expect(viewModel.lastWrongPosition == nil)
        #expect(viewModel.state.round?.found == [FretPosition(string: 6, fret: 5)])
    }

    @Test func everyTapSoundsTheNoteUnderIt() {
        let viewModel = makeViewModel()
        viewModel.start()
        viewModel.tap(FretPosition(string: 6, fret: 5))
        #expect(player.played == [Note(.a, octave: 2)])
    }

    @Test func findingTheLastPlaceEndsTheRoundWithItsTime() {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: 8)
        findEveryPlace(with: viewModel)
        guard case .complete(let round, let result) = viewModel.state else {
            Issue.record("The round did not end")
            return
        }
        #expect(round.isComplete)
        #expect(result == FindThemAllResult(seconds: 8, missCount: 0, previousBest: nil))
        #expect(result.isNewBest)
    }

    @Test func aSlowerRoundIsShownAgainstTheBest() {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: 8)
        findEveryPlace(with: viewModel)
        viewModel.start()
        clock.advance(by: 11)
        findEveryPlace(with: viewModel)
        guard case .complete(_, let result) = viewModel.state else {
            Issue.record("The round did not end")
            return
        }
        #expect(result == FindThemAllResult(seconds: 11, missCount: 0, previousBest: 8))
        #expect(!result.isNewBest)
    }

    @Test func tapsAfterTheRoundEndedChangeNothing() {
        let viewModel = makeViewModel()
        viewModel.start()
        findEveryPlace(with: viewModel)
        let ended = viewModel.state
        viewModel.tap(FretPosition(string: 6, fret: 6))
        #expect(viewModel.state == ended)
    }

    @Test func withNoNoteAllowedItSaysSoAndStaysIdle() {
        let viewModel = makeViewModel(notes: [])
        viewModel.start()
        #expect(viewModel.state == .idle)
        #expect(viewModel.errorMessage != nil)
    }
}

@MainActor
private struct EarDrill {
    let source = SentNotes()
    let clock = FakeClock()
    let scheduler = FakeScheduler()
    let player = PlayedNotes()
    let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    let earProgress: UserDefaultsDrillProgressRepository
    let viewModel: EarDrillViewModel

    init(byTapping: Bool) {
        let source = source
        earProgress = UserDefaultsDrillProgressRepository(defaults: defaults, keyPrefix: GameSettingsKeys.earProgressPrefix)
        let touchSubmit: ((FretPosition) -> Void)? = byTapping
            ? { position in guitar.note(at: position.string, fret: position.fret).map(source.subject.send) }
            : nil
        viewModel = EarDrillViewModel(
            instrument: guitar,
            standing: newPlayerStanding,
            input: DrillInput(source: source, microphonePermission: nil, touchSubmit: touchSubmit, nameNoteProbability: 0),
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0, instrument: guitar),
            validateNote: ValidateNoteUseCase(),
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: earProgress,
            clock: clock,
            scheduler: scheduler,
            scope: DrillScope(focusItems: nil, allowedStrings: { [6] }, allowedNoteNames: { [.a, .g] }, fretRange: { firstTwelve }),
            randomUnit: { 0 },
            notePlayer: player
        )
    }

    var prompt: DrillPrompt? { viewModel.state.prompt }

    func position(of prompt: DrillPrompt) -> FretPosition? {
        guitar.positions(for: prompt.targetNote, maxFretInclusive: guitar.fretCount).first { $0.string == prompt.string }
    }
}

@MainActor
struct EarDrillViewModelTests {
    @Test func startingPlaysTheAskedNote() throws {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        #expect(prompt.direction == .findPosition)
        #expect(drill.player.played == [prompt.targetNote])
    }

    @Test func tappingTheRightFretIsASuccessAndIsKeptApartFromNoteMastery() async throws {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.clock.advance(by: 2)
        drill.viewModel.tap(try #require(drill.position(of: prompt)))
        await drainMainQueue()
        #expect(drill.viewModel.state == .success(prompt, reactionTime: 2))
        #expect(drill.viewModel.streak == 1)
        #expect(drill.earProgress.loadAll(for: guitar)[prompt.itemKey]?.attempts == 1)
        #expect(UserDefaultsDrillProgressRepository(defaults: drill.defaults).loadAll(for: guitar).isEmpty)
    }

    @Test func aWrongTapIsShownAndEndsTheStreak() async throws {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        let right = try #require(drill.position(of: prompt))
        let wrong = FretPosition(string: right.string, fret: right.fret == 1 ? 2 : 1)
        drill.viewModel.tap(wrong)
        await drainMainQueue()
        #expect(drill.viewModel.lastWrongPosition == wrong)
        #expect(drill.viewModel.state.prompt == prompt)
    }

    @Test func aTapOnAnotherStringIsIgnored() async throws {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        drill.viewModel.tap(FretPosition(string: 5, fret: 3))
        await drainMainQueue()
        #expect(drill.viewModel.lastWrongPosition == nil)
    }

    @Test func hearingItAgainPlaysTheSameNote() throws {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.viewModel.hearAgain()
        #expect(drill.player.played == [prompt.targetNote, prompt.targetNote])
    }

    @Test func afterASuccessTheNextNoteFollowsOnItsOwn() async throws {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        let first = try #require(drill.prompt)
        drill.viewModel.tap(try #require(drill.position(of: first)))
        await drainMainQueue()
        drill.scheduler.firePending(scheduledAfter: EarDrillViewModel.secondsASuccessIsHeld)
        let second = try #require(drill.prompt)
        #expect(second.itemKey != first.itemKey)
        #expect(drill.player.played.last == second.targetNote)
    }

    @Test func withTheInstrumentItListensOnlyAfterTheNoteHasSounded() async throws {
        let drill = EarDrill(byTapping: false)
        drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.source.subject.send(prompt.targetNote)
        await drainMainQueue()
        #expect(drill.viewModel.state.prompt == prompt)
        #expect(drill.viewModel.streak == 0)
        drill.scheduler.firePending(scheduledAfter: EarDrillViewModel.secondsTheNoteSoundsBeforeListening)
        drill.source.subject.send(prompt.targetNote)
        await drainMainQueue()
        #expect(drill.viewModel.streak == 1)
    }

    @Test func skippingCountsAMissAndAsksAnotherNote() throws {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        let first = try #require(drill.prompt)
        drill.viewModel.skip()
        #expect(drill.prompt?.itemKey != first.itemKey)
        #expect(drill.earProgress.loadAll(for: guitar)[first.itemKey]?.attempts == 1)
    }

    @Test func endingGoesBackToSetup() {
        let drill = EarDrill(byTapping: true)
        drill.viewModel.start()
        drill.viewModel.stop()
        #expect(drill.viewModel.state == .idle)
    }
}
