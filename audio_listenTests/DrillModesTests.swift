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

    private func makeViewModel(notes: Set<NoteName> = [.a], playsNotesOnTap: Bool = true) -> FindThemAllViewModel {
        FindThemAllViewModel(
            instrument: guitar,
            standing: newPlayerStanding,
            frets: { firstTwelve },
            allowedNoteNames: { notes },
            clock: clock,
            randomUnit: { 0 },
            bests: bests,
            notePlayer: player,
            playsNotesOnTap: { playsNotesOnTap }
        )
    }

    @Test func tapsAreSilentWhenNotesOnTapIsTurnedOff() throws {
        let viewModel = makeViewModel(playsNotesOnTap: false)
        viewModel.start()
        viewModel.tap(try #require(viewModel.state.round?.targets.first))
        #expect(player.played.isEmpty)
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

private final class SpokenNotes: SpokenNoteListening {
    let subject = PassthroughSubject<NoteName, Never>()
    var isAllowed = true
    var startError: Error?
    private(set) var isStarted = false
    private(set) var timesForgotten = 0
    let problemSubject = PassthroughSubject<String, Never>()
    private(set) var timesAccessWasRequested = 0
    var noteNames: AnyPublisher<NoteName, Never> { subject.eraseToAnyPublisher() }
    var problems: AnyPublisher<String, Never> { problemSubject.eraseToAnyPublisher() }
    func requestAccess() async -> Bool {
        timesAccessWasRequested += 1
        return isAllowed
    }
    func start() throws {
        if let startError { throw startError }
        isStarted = true
    }
    func forgetWhatWasSaid() { timesForgotten += 1 }
    func stop() { isStarted = false }
}

private struct NoRecognition: Error {}

private final class QuestionSound: QuestionSoundSession {
    private(set) var soundsWhenSilenced = false
    func soundEvenWhenSilenced() { soundsWhenSilenced = true }
    func followTheSilentSwitch() { soundsWhenSilenced = false }
}

@MainActor
private struct EarDrill {
    let clock = FakeClock()
    let scheduler = FakeScheduler()
    let player = PlayedNotes()
    let spoken = SpokenNotes()
    let questionSound = QuestionSound()
    let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    let earProgress: UserDefaultsDrillProgressRepository
    let spokenAnswerStore: SpokenAnswerStore
    let viewModel: EarDrillViewModel

    init(allowedNoteNames: Set<NoteName> = [.a, .g]) {
        earProgress = UserDefaultsDrillProgressRepository(defaults: defaults, keyPrefix: GameSettingsKeys.earProgressPrefix)
        spokenAnswerStore = SpokenAnswerStore(defaults: defaults)
        viewModel = EarDrillViewModel(
            instrument: guitar,
            standing: newPlayerStanding,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0, instrument: guitar),
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: earProgress,
            clock: clock,
            scheduler: scheduler,
            scope: DrillScope(focusItems: nil, allowedStrings: { [6] }, allowedNoteNames: { allowedNoteNames }, fretRange: { firstTwelve }),
            randomUnit: { 0 },
            notePlayer: player,
            spokenNotes: spoken,
            questionSound: questionSound,
            spokenAnswerStore: spokenAnswerStore
        )
    }

    var prompt: DrillPrompt? { viewModel.state.prompt }

    func aWrongName(for prompt: DrillPrompt) -> NoteName {
        prompt.targetNote.name == .c ? .d : .c
    }
}

@MainActor
struct EarDrillViewModelTests {
    @Test func startingPlaysTheAskedNote() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        #expect(drill.player.played == [prompt.targetNote])
    }

    @Test func theQuestionSoundsEvenWhenThePhoneIsSilencedUntilTheRunEnds() async {
        let drill = EarDrill()
        await drill.viewModel.start()
        #expect(drill.questionSound.soundsWhenSilenced)
        drill.viewModel.stop()
        #expect(!drill.questionSound.soundsWhenSilenced)
    }

    @Test func withNothingToAskItNeitherStartsNorAsksForTheMicrophone() async {
        let drill = EarDrill(allowedNoteNames: [])
        drill.spokenAnswerStore.save(true)
        await drill.viewModel.start()
        #expect(drill.viewModel.state == .idle)
        #expect(drill.viewModel.errorMessage != nil)
        #expect(drill.spoken.timesAccessWasRequested == 0)
    }

    @Test func aRightNameAfterAWrongOneStillSucceeds() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.viewModel.answer(drill.aWrongName(for: prompt))
        drill.viewModel.answer(prompt.targetNote.name)
        #expect(drill.viewModel.streak == 1)
        #expect(drill.earProgress.loadAll(for: guitar)[prompt.itemKey]?.attempts == 1)
    }

    @Test func skippingAfterARightAnswerKeepsTheStreak() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        drill.viewModel.answer(try #require(drill.prompt).targetNote.name)
        drill.viewModel.skip()
        #expect(drill.viewModel.streak == 1)
    }

    @Test func endingCancelsTheNoteThatWouldHaveFollowed() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        drill.viewModel.answer(try #require(drill.prompt).targetNote.name)
        drill.viewModel.stop()
        drill.scheduler.firePending(scheduledAfter: EarDrillViewModel.secondsASuccessIsHeld)
        #expect(drill.viewModel.state == .idle)
    }

    @Test func aNameSpokenAfterTheRunEndedIsIgnored() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        await drill.viewModel.toggleSpokenAnswers()
        let prompt = try #require(drill.prompt)
        drill.viewModel.stop()
        drill.spoken.subject.send(prompt.targetNote.name)
        #expect(drill.viewModel.state == .idle)
        #expect(drill.viewModel.streak == 0)
    }

    @Test func aListenerThatStopsOnItsOwnTurnsTheSwitchOffAndSaysSo() async {
        let drill = EarDrill()
        await drill.viewModel.start()
        await drill.viewModel.toggleSpokenAnswers()
        drill.spoken.problemSubject.send(SpokenAnswerCopy.stoppedListening)
        #expect(!drill.viewModel.isHearingSpokenAnswers)
        #expect(drill.viewModel.spokenAnswerProblem == SpokenAnswerCopy.stoppedListening)
        #expect(drill.questionSound.soundsWhenSilenced)
    }

    @Test func aRememberedVoiceChoiceThatIsNowRefusedIsForgotten() async {
        let drill = EarDrill()
        drill.spokenAnswerStore.save(true)
        drill.spoken.isAllowed = false
        await drill.viewModel.start()
        #expect(!drill.viewModel.isHearingSpokenAnswers)
        #expect(!drill.spokenAnswerStore.load())
        #expect(drill.viewModel.state != .idle)
    }

    @Test func pickingTheRightNameIsASuccessAndIsKeptApartFromNoteMastery() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.clock.advance(by: 2)
        drill.viewModel.answer(prompt.targetNote.name)
        #expect(drill.viewModel.state == .success(prompt, reactionTime: 2))
        #expect(drill.viewModel.streak == 1)
        #expect(drill.earProgress.loadAll(for: guitar)[prompt.itemKey]?.attempts == 1)
        #expect(UserDefaultsDrillProgressRepository(defaults: drill.defaults).loadAll(for: guitar).isEmpty)
    }

    @Test func aWrongNameIsMarkedAndTheQuestionStays() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        let wrong = drill.aWrongName(for: prompt)
        drill.viewModel.answer(wrong)
        #expect(drill.viewModel.wrongAnswers == [wrong])
        #expect(drill.viewModel.state.prompt == prompt)
        #expect(drill.viewModel.streak == 0)
    }

    @Test func wrongNamesAreClearedForTheNextNote() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        drill.viewModel.answer(drill.aWrongName(for: try #require(drill.prompt)))
        drill.viewModel.skip()
        #expect(drill.viewModel.wrongAnswers.isEmpty)
    }

    @Test func hearingItAgainPlaysTheSameNote() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.viewModel.hearAgain()
        #expect(drill.player.played == [prompt.targetNote, prompt.targetNote])
    }

    @Test func afterASuccessTheNextNoteFollowsOnItsOwn() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let first = try #require(drill.prompt)
        drill.viewModel.answer(first.targetNote.name)
        drill.scheduler.firePending(scheduledAfter: EarDrillViewModel.secondsASuccessIsHeld)
        let second = try #require(drill.prompt)
        #expect(second.itemKey != first.itemKey)
        #expect(drill.player.played.last == second.targetNote)
    }

    @Test func spokenAnswersAreOffUntilTurnedOn() async {
        let drill = EarDrill()
        await drill.viewModel.start()
        #expect(!drill.viewModel.isHearingSpokenAnswers)
        #expect(!drill.spoken.isStarted)
    }

    @Test func aSpokenNameAnswersOnceSpokenAnswersAreOn() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        await drill.viewModel.toggleSpokenAnswers()
        #expect(drill.viewModel.isHearingSpokenAnswers)
        let prompt = try #require(drill.prompt)
        drill.spoken.subject.send(prompt.targetNote.name)
        #expect(drill.viewModel.streak == 1)
    }

    @Test func spokenAnswersStayOnForTheNextRun() async {
        let drill = EarDrill()
        await drill.viewModel.start()
        await drill.viewModel.toggleSpokenAnswers()
        drill.viewModel.stop()
        #expect(!drill.spoken.isStarted)
        await drill.viewModel.start()
        #expect(drill.viewModel.isHearingSpokenAnswers)
        #expect(drill.spoken.isStarted)
    }

    @Test func turningSpokenAnswersOffStopsListeningAndIsRemembered() async {
        let drill = EarDrill()
        await drill.viewModel.start()
        await drill.viewModel.toggleSpokenAnswers()
        await drill.viewModel.toggleSpokenAnswers()
        #expect(!drill.viewModel.isHearingSpokenAnswers)
        #expect(!drill.spoken.isStarted)
        #expect(!drill.spokenAnswerStore.load())
    }

    @Test func whatWasSaidIsForgottenForEachNewNote() async {
        let drill = EarDrill()
        await drill.viewModel.start()
        let forgottenAfterTheFirstNote = drill.spoken.timesForgotten
        drill.viewModel.skip()
        #expect(drill.spoken.timesForgotten == forgottenAfterTheFirstNote + 1)
    }

    @Test func refusedAccessSaysHowToTurnItOnAndKeepsTheButtons() async {
        let drill = EarDrill()
        drill.spoken.isAllowed = false
        await drill.viewModel.start()
        await drill.viewModel.toggleSpokenAnswers()
        #expect(!drill.viewModel.isHearingSpokenAnswers)
        #expect(drill.viewModel.spokenAnswerProblem == SpokenAnswerCopy.denied)
        #expect(drill.viewModel.state != .idle)
    }

    @Test func aListenerThatCannotStartIsReported() async {
        let drill = EarDrill()
        drill.spoken.startError = NoRecognition()
        await drill.viewModel.start()
        await drill.viewModel.toggleSpokenAnswers()
        #expect(!drill.viewModel.isHearingSpokenAnswers)
        #expect(drill.viewModel.spokenAnswerProblem != nil)
    }

    @Test func skippingCountsAMissAndAsksAnotherNote() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let first = try #require(drill.prompt)
        drill.viewModel.skip()
        #expect(drill.prompt?.itemKey != first.itemKey)
        #expect(drill.earProgress.loadAll(for: guitar)[first.itemKey]?.attempts == 1)
    }

    @Test func endingGoesBackToSetup() async {
        let drill = EarDrill()
        await drill.viewModel.start()
        drill.viewModel.stop()
        #expect(drill.viewModel.state == .idle)
    }
}

struct SpokenNoteNameTests {
    @Test func aLetterIsHeardAsItsNote() {
        #expect(SpokenNoteName.lastNoteName(in: "G", style: .letters) == .g)
    }

    @Test func wordsThatSoundLikeLettersCount() {
        #expect(SpokenNoteName.lastNoteName(in: "see", style: .letters) == .c)
        #expect(SpokenNoteName.lastNoteName(in: "Bee", style: .letters) == .b)
        #expect(SpokenNoteName.lastNoteName(in: "eff", style: .letters) == .f)
    }

    @Test func sharpAndFlatMoveTheNote() {
        #expect(SpokenNoteName.lastNoteName(in: "F sharp", style: .letters) == .fSharp)
        #expect(SpokenNoteName.lastNoteName(in: "B flat", style: .letters) == .aSharp)
        #expect(SpokenNoteName.lastNoteName(in: "C flat", style: .letters) == .b)
        #expect(SpokenNoteName.lastNoteName(in: "F#", style: .letters) == .fSharp)
    }

    @Test func theLastNoteSaidWins() {
        #expect(SpokenNoteName.lastNoteName(in: "B, D sharp", style: .letters) == .dSharp)
    }

    @Test func otherWordsAreNotNotes() {
        #expect(SpokenNoteName.lastNoteName(in: "um what", style: .letters) == nil)
        #expect(SpokenNoteName.lastNoteName(in: "", style: .letters) == nil)
    }

    @Test func solfegeNamesAreHeardOnlyInSolfege() {
        #expect(SpokenNoteName.lastNoteName(in: "sol", style: .solfege) == .g)
        #expect(SpokenNoteName.lastNoteName(in: "si bémol", style: .solfege) == .aSharp)
        #expect(SpokenNoteName.lastNoteName(in: "sol", style: .letters) == nil)
    }

    @Test func everyWordOfTheVocabularyIsHeardAsANote() {
        for style in NotationStyle.allCases {
            for phrase in SpokenNoteName.vocabulary(style: style) {
                #expect(SpokenNoteName.lastNoteName(in: phrase, style: style) != nil, "\(phrase)")
            }
        }
    }
}
