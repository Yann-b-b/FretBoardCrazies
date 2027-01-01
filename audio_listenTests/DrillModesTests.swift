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
}

@MainActor
struct FindThemAllViewModelTests {
    private let clock = FakeClock()
    private let player = PlayedNotes()
    private let bonusStars = BonusStarsInTests()
    private let lessons = PathLessonsInTests(seen: [FindThemAllDemo.seenID(instrumentFamilyID: guitar.familyID)])
    private static let stopID = "stop"

    private func makeViewModel(notes: [NoteName] = [.a, .c], lessons: PathLessonsInTests? = nil, playsNotesOnTap: Bool = true) -> FindThemAllViewModel {
        FindThemAllViewModel(
            instrument: guitar,
            hunt: FindThemAllHunt(stopID: Self.stopID, noteNames: notes),
            clock: clock,
            bonusStars: bonusStars,
            lessons: lessons ?? self.lessons,
            notePlayer: player,
            playsNotesOnTap: { playsNotesOnTap }
        )
    }

    private func findEveryPlace(with viewModel: FindThemAllViewModel) {
        for place in viewModel.state.round?.targets ?? [] { viewModel.tap(place) }
    }

    private func aPlaceThatIsWrong(for viewModel: FindThemAllViewModel) throws -> FretPosition {
        let targets = try #require(viewModel.state.round?.targets)
        return try #require((0...12).map { FretPosition(string: 6, fret: $0) }.first { !targets.contains($0) })
    }

    private func result(of viewModel: FindThemAllViewModel) throws -> FindThemAllResult {
        guard case .finished(let result) = viewModel.state else {
            throw FindThemAllIsNotFinished()
        }
        return result
    }

    @Test func theFirstHuntOpensOnTheDemoAndLaterOnesDoNot() {
        let unseen = PathLessonsInTests()
        let viewModel = makeViewModel(lessons: unseen)
        viewModel.start()
        #expect(viewModel.state == .demo(viewModel.demo!))
        viewModel.beginFinding()
        #expect(viewModel.state.round?.noteName == .a)
        viewModel.stop()
        viewModel.start()
        #expect(viewModel.state.round?.noteName == .a)
    }

    @Test func theDemoCanBeShownAgain() {
        let viewModel = makeViewModel()
        viewModel.showDemo()
        #expect(viewModel.state == .demo(viewModel.demo!))
    }

    @Test func notesAreAskedInTheirGivenOrderAndCountPlacesUpToFretTwelve() {
        let viewModel = makeViewModel()
        viewModel.start()
        #expect(viewModel.state.round?.noteName == .a)
        #expect(viewModel.state.round?.targets.count == 7)
        #expect(viewModel.noteNumber == 1)
        findEveryPlace(with: viewModel)
        #expect(viewModel.state.round?.noteName == .c)
        #expect(viewModel.noteNumber == 2)
    }

    @Test func tapsAreSilentWhenNotesOnTapIsTurnedOff() throws {
        let viewModel = makeViewModel(playsNotesOnTap: false)
        viewModel.start()
        viewModel.tap(try #require(viewModel.state.round?.targets.first))
        #expect(player.played.isEmpty)
    }

    @Test func everyTapSoundsTheNoteUnderIt() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        viewModel.tap(FretPosition(string: 6, fret: 5))
        #expect(player.played.map(\.name) == [.a])
    }

    @Test func aWrongTapIsShownCountedAndClearedByTheNextRightTap() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        let wrong = try aPlaceThatIsWrong(for: viewModel)
        viewModel.tap(wrong)
        #expect(viewModel.lastWrongPosition == wrong)
        #expect(viewModel.wrongTaps == 1)
        viewModel.tap(FretPosition(string: 6, fret: 5))
        #expect(viewModel.lastWrongPosition == nil)
        #expect(viewModel.wrongTaps == 1)
    }

    @Test func aCleanQuickHuntEarnsThreeStarsAndKeepsThem() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: 8)
        findEveryPlace(with: viewModel)
        clock.advance(by: 8)
        findEveryPlace(with: viewModel)
        #expect(try result(of: viewModel) == FindThemAllResult(noteCount: 2, wrongTaps: 0, seconds: 16, award: BonusStarAward(stars: 3, bestStars: 3, isNewBest: true, feathersJustUnlocked: [Cosmetics.emberFeathers])))
        #expect(bonusStars.stars(forStop: Self.stopID, instrument: guitar) == [.findThemAll: 3])
    }

    @Test func aCleanButSlowHuntEarnsTwoStars() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: 30)
        findEveryPlace(with: viewModel)
        findEveryPlace(with: viewModel)
        #expect(try result(of: viewModel).award.stars == 2)
    }

    @Test func manyWrongTapsLeaveOneStarAndAnEarlierBestStands() throws {
        _ = bonusStars.record(stars: 2, forStop: Self.stopID, mode: .findThemAll, instrument: guitar)
        let viewModel = makeViewModel()
        viewModel.start()
        let wrong = try aPlaceThatIsWrong(for: viewModel)
        for _ in 0...BonusStars.mostWrongTapsForTwoStars { viewModel.tap(wrong) }
        findEveryPlace(with: viewModel)
        findEveryPlace(with: viewModel)
        let result = try result(of: viewModel)
        #expect(result.award.stars == 1)
        #expect(result.award.bestStars == 2)
        #expect(!result.award.isNewBest)
    }

    @Test func tapsAfterTheHuntEndedChangeNothing() throws {
        let viewModel = makeViewModel(notes: [.a])
        viewModel.start()
        findEveryPlace(with: viewModel)
        let finished = viewModel.state
        viewModel.tap(FretPosition(string: 6, fret: 5))
        #expect(viewModel.state == finished)
    }

    @Test func endingGoesBackToSetup() {
        let viewModel = makeViewModel()
        viewModel.start()
        viewModel.stop()
        #expect(viewModel.state == .idle)
    }
}

private struct FindThemAllIsNotFinished: Error {}

struct FindThemAllDemoTests {
    @Test func theGuitarDemoMovesEveryCUpTwoFretsToD() throws {
        let demo = try #require(FindThemAllDemo.make(for: guitar, lastFret: 12))
        #expect(demo.baseNote == .c)
        #expect(demo.movedNote == .d)
        #expect(demo.fretsMoved == 2)
        #expect(Set(demo.movedPlaces) == [
            FretPosition(string: 6, fret: 10), FretPosition(string: 5, fret: 5), FretPosition(string: 4, fret: 12),
            FretPosition(string: 3, fret: 7), FretPosition(string: 2, fret: 3), FretPosition(string: 1, fret: 10)
        ])
    }

    @Test func everyInstrumentHasADemoWhoseMovedPlacesAreTheMovedNote() throws {
        for instrument in Instruments.all {
            let demo = try #require(FindThemAllDemo.make(for: instrument, lastFret: 12), "\(instrument.id)")
            #expect(demo.movedPlaces.count == instrument.stringCount)
            for place in demo.movedPlaces {
                #expect(instrument.note(at: place.string, fret: place.fret)?.name == demo.movedNote)
            }
        }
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
    let bonusStars = BonusStarsInTests()
    let viewModel: EarDrillViewModel

    static let stopID = "stop"

    init(allowedNoteNames: Set<NoteName> = [.a, .g], roundAnsweredBy mode: PathBonusMode? = nil, questionCount: Int = 3) {
        earProgress = UserDefaultsDrillProgressRepository(defaults: defaults, keyPrefix: GameSettingsKeys.earProgressPrefix)
        spokenAnswerStore = SpokenAnswerStore(defaults: defaults)
        viewModel = EarDrillViewModel(
            instrument: guitar,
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
            spokenAnswerStore: spokenAnswerStore,
            round: mode.map { EarBonusRound(stopID: Self.stopID, mode: $0, questionCount: questionCount, noteNames: [.a, .e]) },
            bonusStars: bonusStars
        )
    }

    var prompt: DrillPrompt? { viewModel.state.prompt }

    func aWrongName(for prompt: DrillPrompt) -> NoteName {
        prompt.targetNote.name == .c ? .d : .c
    }

    func answerRight() throws {
        let prompt = try #require(prompt)
        viewModel.answer(prompt.targetNote.name)
        scheduler.firePendingAfter()
    }

    func result() throws -> RightFirstTimeResult {
        guard case .finished(let result) = viewModel.state else { throw EarRoundIsNotFinished() }
        return result
    }
}

private struct EarRoundIsNotFinished: Error {}

@MainActor
struct EarBonusRoundTests {
    @Test func aRoundOffersOnlyItsOwnNotesAndFreePracticeOffersAllTwelve() {
        #expect(EarDrill(roundAnsweredBy: .earByTapping).viewModel.answerChoices == [.e, .a])
        #expect(EarDrill().viewModel.answerChoices == NoteName.allCases)
    }

    @Test func theReferenceIsTheLowestOpenStringAndSoundsOnlyWhileAQuestionIsOpen() async throws {
        let drill = EarDrill()
        drill.viewModel.hearTheReference()
        #expect(drill.player.played.isEmpty)
        await drill.viewModel.start()
        drill.viewModel.hearTheReference()
        #expect(drill.player.played.last == guitar.note(at: 6, fret: 0))
        #expect(drill.viewModel.wrongAnswers.isEmpty)
    }

    @Test func theRoundEndsAfterItsQuestionsWithStarsForRightFirstTime() async throws {
        let drill = EarDrill(roundAnsweredBy: .earByTapping, questionCount: BonusStars.quizQuestionCount)
        await drill.viewModel.start()
        for _ in 1...8 { try drill.answerRight() }
        for _ in 1...2 {
            let prompt = try #require(drill.prompt)
            drill.viewModel.answer(drill.aWrongName(for: prompt))
            try drill.answerRight()
        }
        #expect(try drill.result() == RightFirstTimeResult(rightFirstTime: 8, questionCount: 10, award: BonusStarAward(stars: 2, bestStars: 2, isNewBest: true, feathersJustUnlocked: [Cosmetics.emberFeathers])))
        #expect(drill.bonusStars.stars(forStop: EarDrill.stopID, instrument: guitar) == [.earByTapping: 2])
        #expect(!drill.questionSound.soundsWhenSilenced)
    }

    @Test func theQuestionNumberCountsUp() async throws {
        let drill = EarDrill(roundAnsweredBy: .earByTapping)
        await drill.viewModel.start()
        #expect(drill.viewModel.questionNumber == 1)
        try drill.answerRight()
        #expect(drill.viewModel.questionNumber == 2)
    }

    @Test func aTappedRoundNeverListensEvenWhenVoiceWasLeftOnInFreePractice() async {
        let drill = EarDrill(roundAnsweredBy: .earByTapping)
        drill.spokenAnswerStore.save(true)
        await drill.viewModel.start()
        #expect(!drill.viewModel.isHearingSpokenAnswers)
        #expect(drill.spoken.timesAccessWasRequested == 0)
    }

    @Test func aSpokenRoundListensFromTheStartAndLeavesTheFreePracticeChoiceAlone() async throws {
        let drill = EarDrill(roundAnsweredBy: .earBySaying)
        await drill.viewModel.start()
        #expect(drill.viewModel.isHearingSpokenAnswers)
        #expect(!drill.spokenAnswerStore.load())
        let prompt = try #require(drill.prompt)
        drill.spoken.subject.send(prompt.targetNote.name)
        #expect(drill.viewModel.rightFirstTime == 1)
    }

    @Test func aSpokenRoundThatIsRefusedSaysSoAndCanListenAgainOnceAllowed() async {
        let drill = EarDrill(roundAnsweredBy: .earBySaying)
        drill.spoken.isAllowed = false
        await drill.viewModel.start()
        #expect(drill.viewModel.spokenAnswerProblem == SpokenAnswerCopy.denied)
        drill.spoken.isAllowed = true
        await drill.viewModel.listenAgain()
        #expect(drill.viewModel.isHearingSpokenAnswers)
        #expect(drill.viewModel.spokenAnswerProblem == nil)
    }

    @Test func startingAgainAfterARoundBeginsAFreshCount() async throws {
        let drill = EarDrill(roundAnsweredBy: .earByTapping, questionCount: 1)
        await drill.viewModel.start()
        try drill.answerRight()
        _ = try drill.result()
        await drill.viewModel.start()
        #expect(drill.viewModel.questionNumber == 1)
        #expect(drill.viewModel.rightFirstTime == 0)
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
        #expect(drill.earProgress.loadAll(for: guitar)[prompt.itemKey]?.box == 0)
    }

    @Test func aRightNameFirstTimeMovesTheNoteUpABox() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.viewModel.answer(prompt.targetNote.name)
        #expect(drill.earProgress.loadAll(for: guitar)[prompt.itemKey]?.box == 1)
    }

    @Test func nextDoesNothingWhileTheQuestionIsStillOpen() async throws {
        let drill = EarDrill(roundAnsweredBy: .earByTapping)
        await drill.viewModel.start()
        let prompt = try #require(drill.prompt)
        drill.viewModel.next()
        #expect(drill.prompt == prompt)
        #expect(drill.viewModel.questionNumber == 1)
    }

    @Test func movingOnAfterARightAnswerKeepsTheStreak() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        drill.viewModel.answer(try #require(drill.prompt).targetNote.name)
        drill.viewModel.next()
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
        drill.viewModel.answer(try #require(drill.prompt).targetNote.name)
        drill.viewModel.next()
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

    @Test func whatWasSaidIsForgottenForEachNewNote() async throws {
        let drill = EarDrill()
        await drill.viewModel.start()
        let forgottenAfterTheFirstNote = drill.spoken.timesForgotten
        drill.viewModel.answer(try #require(drill.prompt).targetNote.name)
        drill.viewModel.next()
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
