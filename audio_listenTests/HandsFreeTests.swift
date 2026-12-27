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
    let box = SettingsBox()
    let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    let sprint: SprintProgress?
    let viewModel: DrillViewModel

    init(nameNoteProbability: Double = 0, sprints: Bool = false) {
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
                session: sprint.map(DrillSession.sprint),
                path: .learningOnly
            ),
            clock: clock,
            scheduler: scheduler,
            allowedStrings: { Set([6]) },
            allowedNoteNames: { [.e, .a] },
            fretRange: { 0...11 },
            pacing: sprints ? .sprint : .session(countdownEnabled: false),
            randomUnit: { 0.0 },
            sprint: sprint,
            handsFree: HandsFreeCoordinator(speaker: speaker, settings: { box.settings }, notationStyle: { box.style })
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
        prompt.map { SpokenPrompt.text(for: $0, style: box.style) }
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

    @Test func promptIsTheNoteThenTheString() {
        #expect(SpokenPrompt.text(for: lowA, style: .letters) == "A, sixth string")
    }

    @Test func promptUsesSolfegeNamesWhenThePlayerDoes() {
        #expect(SpokenPrompt.text(for: lowA, style: .solfege) == "la, sixth string")
    }

    @Test func sharpIsSpokenAsAWord() {
        let prompt = DrillPrompt(direction: .findPosition, targetNote: Note(.cSharp, octave: 4), string: 2)
        #expect(SpokenPrompt.text(for: prompt, style: .letters) == "C sharp, second string")
        #expect(SpokenPrompt.text(for: prompt, style: .solfege) == "do sharp, second string")
    }

    @Test func everyStringOfEveryInstrumentHasASpokenName() {
        for instrument in Instruments.all {
            for string in 1...instrument.stringCount {
                #expect(!SpokenPrompt.stringName(string).contains("\(string)"))
            }
        }
    }

    @Test func aStringPastTheNamedOnesIsSpokenByNumber() {
        #expect(SpokenPrompt.stringName(9) == "string 9")
    }

    @Test func wrongNoteIsNamedWithoutItsOctave() {
        #expect(SpokenPrompt.wrongNote(Note(.fSharp, octave: 3), style: .letters) == "That was F sharp")
        #expect(SpokenPrompt.wrongNote(Note(.g, octave: 3), style: .solfege) == "That was sol")
    }

    @Test func rightCarriesAnAnnouncementWhenThereIsOne() {
        #expect(SpokenPrompt.right(followedBy: nil) == "Right")
        #expect(SpokenPrompt.right(followedBy: "Quest done") == "Right. Quest done")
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

    @Test func rightAnswerSaysRightThenTheNextPrompt() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let first = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.play(first?.targetNote)
        #expect(drill.speaker.spoken.last == "Right")
        #expect(drill.scheduler.requestedDelays.isEmpty)
        #expect(drill.reactionTimeShown != nil)
        drill.speaker.finishSpeaking()
        #expect(drill.promptOnScreen != nil)
        #expect(drill.promptOnScreen != first)
        #expect(drill.speaker.spoken.last == drill.spokenText(for: drill.promptOnScreen))
    }

    @Test func wrongNoteIsNamedOnceAndListeningWaitsForIt() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.playWrongNote(Note(.c, octave: 5))
        #expect(drill.speaker.spoken.last == "That was C")
        #expect(drill.viewModel.isSpeaking)
        await drill.play(prompt?.targetNote)
        #expect(drill.promptOnScreen == prompt)
        drill.speaker.finishSpeaking()
        await drill.playWrongNote(Note(.c, octave: 5))
        await drill.playWrongNote(Note(.d, octave: 5))
        #expect(drill.speaker.spoken.count == 2)
        #expect(!drill.viewModel.isSpeaking)
        await drill.play(prompt?.targetNote)
        #expect(drill.reactionTimeShown != nil)
    }

    @Test func wrongNoteIsNamedAgainOnTheNextPrompt() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.speaker.finishSpeaking()
        await drill.playWrongNote()
        drill.speaker.finishSpeaking()
        drill.viewModel.skip()
        drill.speaker.finishSpeaking()
        await drill.playWrongNote()
        #expect(drill.speaker.spoken.filter { $0 == "That was C" }.count == 2)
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

    @Test func turningItOffWhileRightIsBeingSaidMovesOn() async {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        let first = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.play(first?.targetNote)
        drill.box.settings.isEnabled = false
        drill.viewModel.handsFreeWasSwitched()
        #expect(!drill.speaker.isSpeaking)
        #expect(drill.promptOnScreen != nil)
        #expect(drill.promptOnScreen != first)
    }

    @Test func nothingIsSpokenWhenHandsFreeIsOff() async {
        let drill = HandsFreeDrill()
        drill.box.settings.isEnabled = false
        drill.viewModel.start()
        let prompt = drill.promptOnScreen
        await drill.playWrongNote()
        await drill.play(prompt?.targetNote)
        #expect(drill.speaker.spoken.isEmpty)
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

    @Test func skippingSaysTheNextPromptInsteadOfTheOldOne() {
        let drill = HandsFreeDrill()
        drill.viewModel.start()
        drill.viewModel.skip()
        #expect(drill.speaker.spoken.count == 2)
        #expect(drill.speaker.spoken.last == drill.spokenText(for: drill.promptOnScreen))
        drill.speaker.finishSpeaking()
        #expect(!drill.viewModel.isSpeaking)
    }

    @Test func sprintGoesStraightToTheNextPromptWithoutSayingRight() async {
        let drill = HandsFreeDrill(sprints: true)
        drill.viewModel.start()
        let first = drill.promptOnScreen
        drill.speaker.finishSpeaking()
        await drill.play(first?.targetNote)
        #expect(!drill.speaker.spoken.contains("Right"))
        #expect(drill.promptOnScreen != first)
        #expect(drill.speaker.spoken.last == drill.spokenText(for: drill.promptOnScreen))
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
struct HandsFreeCoordinatorTests {
    private let speaker = FakePromptSpeaker()
    private let box = SettingsBox()

    private func makeCoordinator() -> HandsFreeCoordinator {
        let box = box
        return HandsFreeCoordinator(speaker: speaker, settings: { box.settings }, notationStyle: { box.style })
    }

    @Test func announcementIsSpokenInItsShortFormAfterRight() {
        let coordinator = makeCoordinator()
        coordinator.sayRight(announcement: .sessionGoalReached(goal: 30)) {}
        coordinator.sayRight(announcement: .trophyEarned(title: "First steps")) {}
        #expect(speaker.spoken == ["Right. Goal of 30 reached", "Right. Trophy earned"])
    }

    @Test func aStoppedUtteranceNeverReportsThatItFinished() {
        var finishedCount = 0
        var lateFinish: (() -> Void)?
        let lateSpeaker = LateFinishingSpeaker { lateFinish = $0 }
        let coordinator = HandsFreeCoordinator(speaker: lateSpeaker, settings: { HandsFreeSettings(isEnabled: true, rate: .normal) }, notationStyle: { .letters })
        coordinator.sayRight(announcement: nil) { finishedCount += 1 }
        coordinator.stop()
        lateFinish?()
        #expect(finishedCount == 0)
        #expect(!coordinator.isSpeaking)
    }

    @Test func speakingIsReportedWhileAnUtteranceIsUnderWay() {
        let coordinator = makeCoordinator()
        var reports: [Bool] = []
        coordinator.onSpeakingChange = { reports.append($0) }
        coordinator.sayRight(announcement: nil) {}
        speaker.finishSpeaking()
        #expect(reports == [true, false])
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
