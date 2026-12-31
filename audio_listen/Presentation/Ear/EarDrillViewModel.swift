import Combine
import Foundation

enum EarDrillState: Equatable {
    case idle
    case asked(DrillPrompt, since: Date)
    case success(DrillPrompt, reactionTime: TimeInterval)
    case finished(EarRoundResult)

    var prompt: DrillPrompt? {
        switch self {
        case .idle, .finished: nil
        case .asked(let prompt, _), .success(let prompt, _): prompt
        }
    }
}

struct EarBonusRound: Equatable {
    let stopID: String
    let mode: PathBonusMode
    let questionCount: Int
    let noteNames: [NoteName]

    var isAnsweredOnlyBySpeaking: Bool { mode == .earBySaying }
}

struct EarRoundResult: Equatable {
    let rightFirstTime: Int
    let questionCount: Int
    let stars: Int
    let bestStars: Int
    let isNewBest: Bool
    let feathersJustUnlocked: [Cosmetic]
}

@MainActor
final class EarDrillViewModel: ObservableObject {
    static let secondsASuccessIsHeld: TimeInterval = 1.5

    @Published private(set) var state = EarDrillState.idle
    @Published private(set) var wrongAnswers: Set<NoteName> = []
    @Published private(set) var streak = 0
    @Published private(set) var errorMessage: String?
    @Published private(set) var isHearingSpokenAnswers = false
    @Published private(set) var spokenAnswerProblem: String?
    @Published private(set) var questionNumber = 0
    @Published private(set) var rightFirstTime = 0

    let instrument: Instrument
    let round: EarBonusRound?

    private let selectNextPrompt: SelectNextPromptUseCase
    private let updateStats: UpdateItemStatsUseCase
    private let progressRepository: DrillProgressRepositoryProtocol
    private let clock: Clock
    private let scheduler: DrillScheduler
    private let onlyItems: Set<DrillItemKey>?
    private let allowedStrings: () -> Set<Int>
    private let allowedNoteNames: () -> Set<NoteName>
    private let fretRange: () -> ClosedRange<Int>
    private let randomUnit: () -> Double
    private let notePlayer: NotePlaying
    private let spokenNotes: SpokenNoteListening
    private let questionSound: QuestionSoundSession
    private let spokenAnswerStore: SpokenAnswerStore
    private let bonusStars: BonusStarKeeping

    private var spokenSubscriptions: Set<AnyCancellable> = []
    private var advanceToken: AnyCancellable?

    init(
        instrument: Instrument,
        selectNextPrompt: SelectNextPromptUseCase,
        updateStats: UpdateItemStatsUseCase,
        progressRepository: DrillProgressRepositoryProtocol,
        clock: Clock,
        scheduler: DrillScheduler,
        scope: DrillScope,
        randomUnit: @escaping () -> Double,
        notePlayer: NotePlaying,
        spokenNotes: SpokenNoteListening,
        questionSound: QuestionSoundSession,
        spokenAnswerStore: SpokenAnswerStore,
        round: EarBonusRound?,
        bonusStars: BonusStarKeeping
    ) {
        self.instrument = instrument
        self.selectNextPrompt = selectNextPrompt
        self.updateStats = updateStats
        self.progressRepository = progressRepository
        self.clock = clock
        self.scheduler = scheduler
        onlyItems = scope.focusItems
        allowedStrings = scope.allowedStrings
        allowedNoteNames = scope.allowedNoteNames
        fretRange = scope.fretRange
        self.randomUnit = randomUnit
        self.notePlayer = notePlayer
        self.spokenNotes = spokenNotes
        self.questionSound = questionSound
        self.spokenAnswerStore = spokenAnswerStore
        self.round = round
        self.bonusStars = bonusStars
    }

    func start() async {
        errorMessage = nil
        spokenAnswerProblem = nil
        questionNumber = 0
        rightFirstTime = 0
        questionSound.soundEvenWhenSilenced()
        notePlayer.prepare()
        askNext()
        guard state != .idle else { return }
        if let round {
            if round.isAnsweredOnlyBySpeaking {
                await hearSpokenAnswers()
            }
        } else if spokenAnswerStore.load() {
            await hearSpokenAnswers()
        }
    }

    func toggleSpokenAnswers() async {
        guard isHearingSpokenAnswers else {
            await hearSpokenAnswers()
            return
        }
        stopHearingSpokenAnswers()
        rememberSpokenAnswers(false)
    }

    func listenAgain() async {
        guard !isHearingSpokenAnswers else { return }
        await hearSpokenAnswers()
    }

    func next() {
        askNext()
    }

    func hearAgain() {
        guard case .asked(let prompt, _) = state else { return }
        notePlayer.play(prompt.targetNote, on: instrument)
    }

    var answerChoices: [NoteName] {
        guard let round else { return NoteName.allCases }
        return NoteName.allCases.filter(round.noteNames.contains)
    }

    var referenceNote: Note? { instrument.lowestOpenNote }

    func hearTheReference() {
        guard case .asked = state, let referenceNote else { return }
        notePlayer.play(referenceNote, on: instrument)
    }

    func answer(_ name: NoteName) {
        guard case .asked(let prompt, let since) = state else { return }
        guard name == prompt.targetNote.name else {
            wrongAnswers.insert(name)
            streak = 0
            return
        }
        let now = clock.now()
        let reactionTime = now.timeIntervalSince(since)
        record(prompt) { updateStats.applyCorrect(to: $0, reactionTime: reactionTime, now: now) }
        if wrongAnswers.isEmpty {
            rightFirstTime += 1
        }
        streak += 1
        state = .success(prompt, reactionTime: reactionTime)
        advanceToken = scheduler.scheduleAfter(Self.secondsASuccessIsHeld) { [weak self] in self?.askNext() }
    }

    func stop() {
        advanceToken = nil
        notePlayer.stop()
        wrongAnswers = []
        streak = 0
        state = .idle
        stopHearingSpokenAnswers()
        questionSound.followTheSilentSwitch()
    }

    private func askNext() {
        advanceToken = nil
        if let round, questionNumber >= round.questionCount {
            finish(round)
            return
        }
        wrongAnswers = []
        let frets = fretRange()
        let prompt = selectNextPrompt.next(
            allowedStrings: allowedStrings(),
            allowedNoteNames: allowedNoteNames(),
            maxFretInclusive: frets.upperBound,
            minFretInclusive: frets.lowerBound,
            excluding: state.prompt?.itemKey,
            onlyItems: onlyItems,
            stats: progressRepository.loadAll(for: instrument),
            now: clock.now(),
            randomUnit: randomUnit
        )
        guard let prompt else {
            errorMessage = "Select at least one string and note to practice."
            stop()
            return
        }
        spokenNotes.forgetWhatWasSaid()
        questionNumber += 1
        state = .asked(prompt, since: clock.now())
        notePlayer.play(prompt.targetNote, on: instrument)
    }

    private func hearSpokenAnswers() async {
        spokenAnswerProblem = nil
        guard await spokenNotes.requestAccess() else {
            spokenAnswerProblem = SpokenAnswerCopy.denied
            rememberSpokenAnswers(false)
            return
        }
        guard state.prompt != nil else { return }
        do {
            try spokenNotes.start()
        } catch {
            spokenAnswerProblem = error.localizedDescription
            rememberSpokenAnswers(false)
            questionSound.soundEvenWhenSilenced()
            return
        }
        spokenNotes.noteNames
            .sink { [weak self] name in self?.answer(name) }
            .store(in: &spokenSubscriptions)
        spokenNotes.problems
            .sink { [weak self] problem in self?.stopHearingSpokenAnswers(because: problem) }
            .store(in: &spokenSubscriptions)
        isHearingSpokenAnswers = true
        rememberSpokenAnswers(true)
    }

    private func rememberSpokenAnswers(_ isOn: Bool) {
        guard round == nil else { return }
        spokenAnswerStore.save(isOn)
    }

    private func finish(_ round: EarBonusRound) {
        let stars = BonusStars.stars(forEarRoundWithRightFirstTime: rightFirstTime)
        let earlierBest = bonusStars.stars(forStop: round.stopID, instrument: instrument)[round.mode] ?? 0
        let totalBefore = bonusStars.totalStars()
        let isNewBest = bonusStars.record(stars: stars, forStop: round.stopID, mode: round.mode, instrument: instrument)
        notePlayer.stop()
        wrongAnswers = []
        state = .finished(EarRoundResult(
            rightFirstTime: rightFirstTime,
            questionCount: round.questionCount,
            stars: stars,
            bestStars: max(earlierBest, stars),
            isNewBest: isNewBest,
            feathersJustUnlocked: Cosmetics.unlocked(byBonusStarsRisingFrom: totalBefore, to: bonusStars.totalStars())
        ))
        stopHearingSpokenAnswers()
        questionSound.followTheSilentSwitch()
    }

    private func stopHearingSpokenAnswers(because problem: String? = nil) {
        spokenSubscriptions.removeAll()
        spokenNotes.stop()
        isHearingSpokenAnswers = false
        spokenAnswerProblem = problem
        if state.prompt != nil {
            questionSound.soundEvenWhenSilenced()
        }
    }

    private func record(_ prompt: DrillPrompt, _ update: (ItemStats) -> ItemStats) {
        var all = progressRepository.loadAll(for: instrument)
        all[prompt.itemKey] = update(all[prompt.itemKey] ?? ItemStats.unseen(at: clock.now()))
        progressRepository.save(all, for: instrument)
    }
}
