import Combine
import Foundation
import Testing
@testable import audio_listen

private final class FakePromptSpeaker: PromptSpeaking {
    private(set) var spoken: [String] = []
    private(set) var rates: [SpeechRate] = []
    private(set) var stopCount = 0
    private var whenFinished: (() -> Void)?

    var isSpeaking: Bool { whenFinished != nil }

    func speak(_ text: String, rate: SpeechRate, whenFinished: @escaping () -> Void) {
        spoken.append(text)
        rates.append(rate)
        self.whenFinished = whenFinished
    }

    func stop() {
        stopCount += 1
        whenFinished = nil
    }

    func finishSpeaking() {
        let finished = whenFinished
        whenFinished = nil
        finished?()
    }
}

private final class FakeAnswerCuePlayer: AnswerCuePlaying {
    private(set) var played: [AnswerCue] = []

    func play(_ cue: AnswerCue) {
        played.append(cue)
    }
}

private final class HandsFreeNoteSource: NoteInputSource {
    let subject = PassthroughSubject<Note, Never>()
    var notes: AnyPublisher<Note, Never> { subject.eraseToAnyPublisher() }
    func start() throws {}
    func stop() {}
}

private final class SettingsBox {
    var settings = HandsFreeSettings(isEnabled: true, rate: .normal)
    var style = NotationStyle.letters
}

@MainActor
private struct HandsFreeDrill {
    let source = HandsFreeNoteSource()
    let clock = FakeClock()
    let scheduler = FakeScheduler()
    let speaker = FakePromptSpeaker()
    let cuePlayer = FakeAnswerCuePlayer()
    let box = SettingsBox()
    let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    let sprint: SprintProgress?
    let viewModel: DrillViewModel

    init(nameNoteProbability: Double = 0, sprints: Bool = false, strings: Set<Int> = [6], focusItems: Set<DrillItemKey>? = nil) {
        let box = box
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        let sprint = sprints ? SprintProgress(stageID: 1, instrument: Instruments.guitar, bests: SprintBestStore(defaults: defaults), run: nil) : nil
        self.sprint = sprint
        viewModel = DrillViewModel(
            input: source,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: nameNoteProbability),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: repository,
            recordAnswer: RecordAnswerUseCase(
                instrument: Instruments.guitar,
                updateStats: UpdateItemStatsUseCase(),
                progressRepository: repository,
                dailyHistory: DailyHistoryStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                playerRecord: PlayerRecordStore(defaults: defaults, calendar: Calendar(identifier: .gregorian)),
                questsForDay: { _ in [] },
                sprint: sprint,
                path: .learningOnly
            ),
            clock: clock,
            scheduler: scheduler,
            allowedStrings: { strings },
            allowedNoteNames: { [.e, .a] },
            fretRange: { 0...11 },
            pacing: sprints ? .sprint : .session(countdownEnabled: false),
            randomUnit: { 0.0 },
            focusItems: focusItems,
            sprint: sprint,
            handsFree: HandsFreeCoordinator(speaker: speaker, settings: { box.settings }, notationStyle: { box.style }),
            answerCuePlayer: cuePlayer
        )
    }

    var promptOnScreen: DrillPrompt? {
        if case .playing(_, let prompt) = viewModel.state { return prompt }
        return nil
    }

    var reactionTimeShown: TimeInterval? {
        if case .success(let reactionTime, _) = viewModel.state { return reactionTime }
        return nil
    }

    func spokenText(for prompt: DrillPrompt?) -> String? {
        prompt.map { SpokenPrompt.text(for: $0, style: box.style, mentioning: viewModel.stringMention(for: $0)) }
    }

    func play(_ note: Note?) async {
        guard let note else { return }
        source.subject.send(note)
        await drainMainQueue()
    }

    func playWrongNote(_ note: Note = Note(.c, octave: 5)) async {
        await play(note)
    }
}

@MainActor
private func drainMainQueue() async {
    await withCheckedContinuation { continuation in
        DispatchQueue.main.async { continuation.resume() }
    }
}

struct SpokenPromptTests {
    private let lowA = DrillPrompt(direction: .findPosition, targetNote: Note(.a, octave: 2), string: 6)

    @Test func promptIsTheNoteThenTheStringNumber() {
        #expect(SpokenPrompt.text(for: lowA, style: .letters, mentioning: .number(6)) == "A, 6")
    }

    @Test func promptUsesSolfegeNamesWhenThePlayerDoes() {
        #expect(SpokenPrompt.text(for: lowA, style: .solfege, mentioning: .number(6)) == "la, 6")
    }

    @Test func sharpIsSpokenAsAWord() {
        let prompt = DrillPrompt(direction: .findPosition, targetNote: Note(.cSharp, octave: 4), string: 2)
        #expect(SpokenPrompt.text(for: prompt, style: .letters, mentioning: .number(2)) == "C sharp, 2")
        #expect(SpokenPrompt.text(for: prompt, style: .solfege, mentioning: .number(2)) == "do sharp, 2")
    }

    @Test func promptIsTheNoteAloneWhenTheStringGoesUnmentioned() {
        #expect(SpokenPrompt.text(for: lowA, style: .letters, mentioning: .none) == "A")
    }

    @Test func openStringsThatShareANameAreToldApartByRegister() {
        #expect(SpokenPrompt.text(for: lowA, style: .letters, mentioning: .register(.low)) == "low A")
        #expect(SpokenPrompt.text(for: lowA, style: .letters, mentioning: .register(.high)) == "high A")
    }
}

struct HandsFreeSettingsStoreTests {
    private let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!

    @Test func handsFreeIsOffAtNormalRateUntilChosen() {
        #expect(HandsFreeSettingsStore(defaults: defaults).load() == HandsFreeSettings(isEnabled: false, rate: .normal))
    }

    @Test func chosenSettingsComeBack() {
        let store = HandsFreeSettingsStore(defaults: defaults)
        store.save(HandsFreeSettings(isEnabled: true, rate: .slow))
        #expect(store.load() == HandsFreeSettings(isEnabled: true, rate: .slow))
    }

    @Test func everyRateHasItsOwnSpeed() {
        let speeds = SpeechRate.allCases.map(SpeechPromptSpeaker.utteranceRate(for:))
        #expect(speeds == speeds.sorted())
        #expect(Set(speeds).count == SpeechRate.allCases.count)
    }
}

@MainActor
struct HandsFreeDrillTests {
    @Test func freePracticeOnOneStringSaysTheNoteAlone() {
        let drill = HandsFreeDrill(strings: [6])
        drill.viewModel.start()
        #expect(drill.speaker.spoken.first.map { ["E", "A"].contains($0) } == true)
    }

    @Test func freePracticeOnSeveralStringsSaysTheNoteThenTheStringNumber() {
        let drill = HandsFreeDrill(strings: [5, 6])
        drill.viewModel.start()
        #expect(drill.speaker.spoken.first.map { ["E, 6", "A, 6", "E, 5", "A, 5"].contains($0) } == true)
    }

    @Test func aStageOnOneStringStillSaysTheStringNumber() {
        let drill = HandsFreeDrill(focusItems: [DrillItemKey(noteName: .a, string: 6)])
        drill.viewModel.start()
        #expect(drill.speaker.spoken == ["A, 6"])
    }

    @Test func openStringsAreSpokenWithoutTheirString() {
        let openStrings = Set(Instruments.guitar.strings.enumerated().map { DrillItemKey(noteName: $1.openNote.name, string: $0 + 1) })
        let drill = HandsFreeDrill(strings: Set(1...6), focusItems: openStrings)
        drill.viewModel.start()
        #expect(drill.speaker.spoken.first.map { ["low E", "A", "D", "G", "B", "high E"].contains($0) } == true)
    }

    @Test func promptIsSpokenWhenItAppears() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        #expect(drill.promptOnScreen != nil)
        #expect(drill.speaker.spoken == [drill.spokenText(for: drill.promptOnScreen)])
        #expect(drill.viewModel.isSpeaking)
    }

    @Test func promptIsSpokenAtTheChosenRateAndInTheChosenNames() {
        let drill = HandsFreeDrill()
        drill.box.settings.rate = .fast
        drill.box.style = .solfege
        drill.viewModel.start()
        #expect(drill.speaker.rates == [.fast])
        #expect(drill.speaker.spoken.first?.hasPrefix("mi") == true || drill.speaker.spoken.first?.hasPrefix("la") == true)
    }

    @Test func nothingIsHeardUntilTheSpeechHasFinished() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        await drill.play(prompt?.targetNote)
        #expect(drill.promptOnScreen == prompt)
        #expect(drill.viewModel.detectedNote == nil)
        drill.speaker.finishSpeaking()
        #expect(!drill.viewModel.isSpeaking)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown != nil)
    }

    @Test func reactionTimeIsMeasuredFromTheEndOfTheSpeech() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.clock.advance(by: 2)
        drill.speaker.finishSpeaking()
        drill.clock.advance(by: 0.75)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown == 0.75)
    }

    @Test func rightAnswerIsNotSpokenAndTheNextPromptFollowsTheUsualHold() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let first = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.play(first?.targetNote)
        #expect(drill.speaker.spoken.count == 1)
        #expect(!drill.viewModel.isSpeaking)
        #expect(drill.reactionTimeShown != nil)
        #expect(drill.scheduler.requestedDelays.last == DrillPacing.sessionHoldAfterCorrectSeconds)
        drill.scheduler.firePendingAfter()
        #expect(drill.promptOnScreen != nil)
        #expect(drill.promptOnScreen != first)
        #expect(drill.speaker.spoken == [drill.spokenText(for: first), drill.spokenText(for: drill.promptOnScreen)])
    }

    @Test func wrongNoteIsNotSpokenAndListeningGoesOnAfterItsCue() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.playWrongNote(Note(.c, octave: 5))
        #expect(drill.viewModel.detectedNote == Note(.c, octave: 5))
        #expect(drill.speaker.spoken.count == 1)
        #expect(!drill.viewModel.isSpeaking)
        drill.scheduler.firePending(scheduledAfter: AnswerCue.wrong.secondsHeldFromListening)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown != nil)
        #expect(drill.speaker.spoken.count == 1)
    }

    @Test func unansweredPromptIsSaidOnceMoreAfterSixSeconds() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        #expect(drill.scheduler.requestedDelays.isEmpty)
        drill.speaker.finishSpeaking()
        #expect(drill.scheduler.requestedDelays == [6])
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.spoken == [drill.spokenText(for: prompt), drill.spokenText(for: prompt)])
        #expect(drill.viewModel.isSpeaking)
        await drill.play(prompt?.targetNote)
        #expect(drill.promptOnScreen == prompt)
        drill.speaker.finishSpeaking()
        #expect(!drill.viewModel.isSpeaking)
        #expect(drill.scheduler.requestedDelays == [6])
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.spoken.count == 2)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown != nil)
    }

    @Test func reactionTimeOfARepeatedPromptStillCountsFromItsFirstSaying() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        drill.clock.advance(by: 6)
        drill.scheduler.firePendingAfter()
        drill.clock.advance(by: 1.5)
        drill.speaker.finishSpeaking()
        drill.clock.advance(by: 0.5)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown == 8)
    }

    @Test func aWrongNoteDoesNotCountAsAnAnswerSoThePromptIsStillRepeated() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.playWrongNote()
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.spoken == [drill.spokenText(for: prompt), drill.spokenText(for: prompt)])
    }

    @Test func anAnsweredPromptIsNotRepeated() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let first = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.play(first?.targetNote)
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.spoken.filter { $0 == drill.spokenText(for: first) }.count == 1)
    }

    @Test func aPromptPassedWithNextIsNotRepeated() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let first = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        drill.viewModel.start()
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.spoken == [drill.spokenText(for: first), drill.spokenText(for: drill.promptOnScreen)])
    }

    @Test func anEndedDrillRepeatsNothing() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.speaker.finishSpeaking()
        drill.viewModel.stop()
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.spoken.count == 1)
        #expect(drill.viewModel.state == .idle)
    }

    @Test func turningHandsFreeOffBeforeTheSixSecondsLeavesThePromptUnrepeated() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.speaker.finishSpeaking()
        drill.box.settings.isEnabled = false
        drill.viewModel.handsFreeWasSwitched()
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.spoken.count == 1)
    }

    @Test func endStopsTheSpeechAtOnce() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.viewModel.stop()
        #expect(!drill.speaker.isSpeaking)
        #expect(!drill.viewModel.isSpeaking)
        #expect(drill.viewModel.state == .idle)
    }

    @Test func leavingTheDrillStopsTheSpeechAndTheDrill() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.viewModel.leaveHandsFreeDrill()
        #expect(!drill.speaker.isSpeaking)
        #expect(drill.viewModel.state == .idle)
    }

    @Test func leavingADrillThatIsNotHandsFreeChangesNothing() {
        let drill = HandsFreeDrill()
        drill.box.settings.isEnabled = false
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.viewModel.leaveHandsFreeDrill()
        #expect(drill.promptOnScreen == prompt)
    }

    @Test func turningItOffStopsTheSpeechAndListensAtOnce() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.box.settings.isEnabled = false
        drill.viewModel.handsFreeWasSwitched()
        #expect(!drill.speaker.isSpeaking)
        #expect(!drill.viewModel.isSpeaking)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown != nil)
        #expect(drill.scheduler.requestedDelays == [DrillPacing.sessionHoldAfterCorrectSeconds])
    }

    @Test func nothingIsSpokenWhenHandsFreeIsOff() async {
        let drill = HandsFreeDrill()
        drill.box.settings.isEnabled = false
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        await drill.playWrongNote()
        await drill.play(prompt?.targetNote)
        #expect(drill.speaker.spoken.isEmpty)
        #expect(!drill.scheduler.requestedDelays.contains(HandsFreeSettings.secondsBeforeAnUnansweredPromptIsRepeated))
        #expect(!drill.viewModel.isHandsFree)
        #expect(drill.reactionTimeShown != nil)
    }

    @Test func nameTheNotePromptsAreAskedAsFindTheNote() {
        let drill = HandsFreeDrill(nameNoteProbability: 1)
        drill.viewModel.start()
        #expect(drill.promptOnScreen?.direction == .findPosition)
    }

    @Test func nameTheNotePromptsStayWhenHandsFreeIsOff() {
        let drill = HandsFreeDrill(nameNoteProbability: 1)
        drill.box.settings.isEnabled = false
        drill.viewModel.start()
        #expect(drill.promptOnScreen?.direction == .nameNote)
    }

    @Test func nextSaysTheNextPromptInsteadOfTheOldOne() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.viewModel.start()
        #expect(drill.speaker.spoken.count == 2)
        #expect(drill.speaker.spoken.last == drill.spokenText(for: drill.promptOnScreen))
        drill.speaker.finishSpeaking()
        #expect(!drill.viewModel.isSpeaking)
    }

    @Test func sprintGoesStraightToTheNextPrompt() async {
        let drill = HandsFreeDrill(sprints: true)
        drill.viewModel.start()
        let first = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.play(first?.targetNote)
        #expect(drill.promptOnScreen != first)
        #expect(drill.speaker.spoken == [drill.spokenText(for: first), drill.spokenText(for: drill.promptOnScreen)])
        #expect(drill.sprint?.correctCount == 1)
    }

    @Test func sprintTimeUpStopsTheSpeech() {
        let drill = HandsFreeDrill(sprints: true)
        drill.viewModel.start()
        drill.clock.advance(by: SprintRun.seconds)
        drill.scheduler.fireRepeatingTick()
        #expect(!drill.speaker.isSpeaking)
        #expect(drill.viewModel.state == .idle)
    }
}

@MainActor
struct HandsFreeAnswerCueTests {
    private let wrongNote = Note(.c, octave: 5)
    private let otherWrongNote = Note(.d, octave: 5)

    private func listeningDrill() -> HandsFreeDrill {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.speaker.finishSpeaking()
        return drill
    }

    @Test func aRightAnswerSoundsTheRightCueEvenOnTheFirstOfARun() async {
        let drill = listeningDrill()
        await drill.play(drill.promptOnScreen?.targetNote)
        #expect(drill.cuePlayer.played == [.right])
        #expect(drill.viewModel.comboCount < 2)
    }

    @Test func aWrongNoteSoundsTheWrongCue() async {
        let drill = listeningDrill()
        await drill.play(wrongNote)
        #expect(drill.cuePlayer.played == [.wrong])
    }

    @Test func nothingIsHeardWhileTheWrongCueSounds() async {
        let drill = listeningDrill()
        let prompt = drill.promptOnScreen
        await drill.play(wrongNote)
        await drill.play(prompt?.targetNote)
        #expect(drill.promptOnScreen == prompt)
        #expect(drill.cuePlayer.played == [.wrong])
        #expect(drill.scheduler.requestedDelays.contains(AnswerCue.wrong.secondsHeldFromListening))
    }

    @Test func listeningGoesOnOnceTheWrongCueIsOver() async {
        let drill = listeningDrill()
        let prompt = drill.promptOnScreen
        await drill.play(wrongNote)
        drill.clock.advance(by: AnswerCue.wrong.secondsHeldFromListening)
        drill.scheduler.firePending(scheduledAfter: AnswerCue.wrong.secondsHeldFromListening)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown != nil)
        #expect(drill.cuePlayer.played == [.wrong, .right])
    }

    @Test func aWrongNoteStillRingingIsNotCuedTwice() async {
        let drill = listeningDrill()
        await drill.play(wrongNote)
        drill.clock.advance(by: AnswerCue.wrong.secondsHeldFromListening)
        drill.scheduler.firePending(scheduledAfter: AnswerCue.wrong.secondsHeldFromListening)
        await drill.play(wrongNote)
        drill.clock.advance(by: 0.3)
        await drill.play(wrongNote)
        #expect(drill.cuePlayer.played == [.wrong])
    }

    @Test func aDifferentWrongNoteIsCuedAgain() async {
        let drill = listeningDrill()
        await drill.play(wrongNote)
        drill.clock.advance(by: AnswerCue.wrong.secondsHeldFromListening)
        drill.scheduler.firePending(scheduledAfter: AnswerCue.wrong.secondsHeldFromListening)
        await drill.play(otherWrongNote)
        #expect(drill.cuePlayer.played == [.wrong, .wrong])
    }

    @Test func theWrongCueDoesNotStartListeningOverASpokenRepeat() async {
        let drill = listeningDrill()
        let prompt = drill.promptOnScreen
        await drill.play(wrongNote)
        drill.scheduler.firePendingAfter()
        #expect(drill.speaker.isSpeaking)
        await drill.play(prompt?.targetNote)
        #expect(drill.promptOnScreen == prompt)
    }

    @Test func noCueSoundsWhenHandsFreeIsOff() async {
        let drill = HandsFreeDrill()
        drill.box.settings = HandsFreeSettings(isEnabled: false, rate: .normal)
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        await drill.play(wrongNote)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown != nil)
        #expect(drill.cuePlayer.played.isEmpty)
    }

    @Test func comboSoundsGiveWayToTheCuesOnlyWhileHandsFreeIsOn() {
        let drill = HandsFreeDrill()
        #expect(!drill.viewModel.playsComboSounds)
        drill.box.settings = HandsFreeSettings(isEnabled: false, rate: .normal)
        #expect(drill.viewModel.playsComboSounds)
    }

    @Test func eachCueHasItsOwnBundledSound() {
        #expect(BundledAnswerCuePlayer.fileName(of: .right) != BundledAnswerCuePlayer.fileName(of: .wrong))
        #expect(AnswerCue.right.secondsHeldFromListening == 0)
        #expect(AnswerCue.wrong.secondsHeldFromListening > 0)
    }
}

struct WrongNoteCueGateTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)
    private let noteC = Note(.c, octave: 3)
    private let noteD = Note(.d, octave: 3)

    @Test func theFirstWrongNoteIsCued() {
        var gate = WrongNoteCueGate()
        let isCued = gate.wrongNoteDeservesCue(noteC, at: start)
        #expect(isCued)
    }

    @Test func theSameNoteHeardAgainWithinASecondIsOneRingingNote() {
        var gate = WrongNoteCueGate()
        _ = gate.wrongNoteDeservesCue(noteC, at: start)
        let cuedSoonAfter = gate.wrongNoteDeservesCue(noteC, at: start.addingTimeInterval(0.4))
        #expect(!cuedSoonAfter)
        let cuedWhileStillRinging = gate.wrongNoteDeservesCue(noteC, at: start.addingTimeInterval(1.2))
        #expect(!cuedWhileStillRinging)
    }

    @Test func theSameNoteAfterASecondOfSilenceIsANewAnswer() {
        var gate = WrongNoteCueGate()
        _ = gate.wrongNoteDeservesCue(noteC, at: start)
        let isCued = gate.wrongNoteDeservesCue(noteC, at: start.addingTimeInterval(WrongNoteCueGate.secondsOfSilenceBeforeTheSameNoteCountsAgain))
        #expect(isCued)
    }

    @Test func anotherWrongNoteIsCuedAtOnce() {
        var gate = WrongNoteCueGate()
        _ = gate.wrongNoteDeservesCue(noteC, at: start)
        let isCued = gate.wrongNoteDeservesCue(noteD, at: start.addingTimeInterval(0.1))
        #expect(isCued)
    }

    @Test func theLastRightNoteStillRingingWhenListeningResumesIsNotAWrongAnswer() {
        var gate = WrongNoteCueGate()
        gate.heardRightNote(noteC, at: start)
        gate.listeningResumed(at: start.addingTimeInterval(3))
        let ringingRightNoteIsCued = gate.wrongNoteDeservesCue(noteC, at: start.addingTimeInterval(3.5))
        #expect(!ringingRightNoteIsCued)
        let otherNoteIsCued = gate.wrongNoteDeservesCue(noteD, at: start.addingTimeInterval(3.6))
        #expect(otherNoteIsCued)
    }

    @Test func resumingWithNothingHeardBeforeChangesNothing() {
        var gate = WrongNoteCueGate()
        gate.listeningResumed(at: start)
        let isCued = gate.wrongNoteDeservesCue(noteC, at: start.addingTimeInterval(0.1))
        #expect(isCued)
    }
}

@MainActor
struct HandsFreeCoordinatorTests {
    private let speaker = FakePromptSpeaker()
    private let box = SettingsBox()
    private let prompt = DrillPrompt(direction: .findPosition, targetNote: Note(.a, octave: 2), string: 6)

    private func makeCoordinator() -> HandsFreeCoordinator {
        let box = box
        return HandsFreeCoordinator(speaker: speaker, settings: { box.settings }, notationStyle: { box.style })
    }

    @Test func aStoppedUtteranceNeverReportsThatItFinished() {
        var finishedCount = 0
        var lateFinish: (() -> Void)?
        let lateSpeaker = LateFinishingSpeaker { lateFinish = $0 }
        let coordinator = HandsFreeCoordinator(speaker: lateSpeaker, settings: { HandsFreeSettings(isEnabled: true, rate: .normal) }, notationStyle: { .letters })
        coordinator.sayPrompt(prompt, mentioning: .number(6)) { finishedCount += 1 }
        coordinator.stop()
        lateFinish?()
        #expect(finishedCount == 0)
        #expect(!coordinator.isSpeaking)
    }

    @Test func speakingIsReportedWhileAnUtteranceIsUnderWay() {
        let coordinator = makeCoordinator()
        var reports: [Bool] = []
        coordinator.onSpeakingChange = { reports.append($0) }
        coordinator.sayPrompt(prompt, mentioning: .number(6)) {}
        speaker.finishSpeaking()
        #expect(reports == [true, false])
    }

    @Test func onlyTheNoteAndItsStringNumberAreEverSpoken() {
        let coordinator = makeCoordinator()
        coordinator.sayPrompt(prompt, mentioning: .number(6)) {}
        #expect(speaker.spoken == ["A, 6"])
    }

    @Test func theSilentSpeakerFinishesAtOnce() {
        var finished = false
        SilentPromptSpeaker().speak("A, sixth string", rate: .normal) { finished = true }
        #expect(finished)
    }
}

private final class LateFinishingSpeaker: PromptSpeaking {
    private let keep: (@escaping () -> Void) -> Void

    init(keep: @escaping (@escaping () -> Void) -> Void) {
        self.keep = keep
    }

    func speak(_ text: String, rate: SpeechRate, whenFinished: @escaping () -> Void) {
        keep(whenFinished)
    }

    func stop() {}
}
