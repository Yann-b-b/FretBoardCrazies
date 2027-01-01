import Combine
import Foundation

enum IntervalFinderState: Equatable {
    case idle
    case demo(IntervalDemo)
    case asked(IntervalQuestion)
    case found(IntervalQuestion, at: FretPosition)
    case finished(RightFirstTimeResult)

    var question: IntervalQuestion? {
        switch self {
        case .idle, .demo, .finished: nil
        case .asked(let question), .found(let question, _): question
        }
    }
}

@MainActor
final class IntervalFinderViewModel: ObservableObject {
    static let secondsASuccessIsHeld: TimeInterval = 1.5

    @Published private(set) var state = IntervalFinderState.idle
    @Published private(set) var lastWrongPosition: FretPosition?
    @Published private(set) var questionNumber = 0
    @Published private(set) var rightFirstTime = 0

    let instrument: Instrument
    let questionCount: Int
    let demo: IntervalDemo?

    private let stopID: String
    private let questions: [IntervalQuestion]
    private let scheduler: DrillScheduler
    private let randomUnit: () -> Double
    private let bonusStars: BonusStarKeeping
    private let lessons: PathLessonKeeping
    private let notePlayer: NotePlaying
    private let playsNotesOnTap: () -> Bool
    private var hasMissedThisQuestion = false
    private var advanceToken: AnyCancellable?

    init(
        instrument: Instrument,
        stopID: String,
        pool: IntervalPool,
        questionCount: Int,
        scheduler: DrillScheduler,
        randomUnit: @escaping () -> Double,
        bonusStars: BonusStarKeeping,
        lessons: PathLessonKeeping,
        notePlayer: NotePlaying,
        playsNotesOnTap: @escaping () -> Bool
    ) {
        self.instrument = instrument
        self.stopID = stopID
        questions = pool.questions
        self.questionCount = questionCount
        self.scheduler = scheduler
        self.randomUnit = randomUnit
        self.bonusStars = bonusStars
        self.lessons = lessons
        self.notePlayer = notePlayer
        self.playsNotesOnTap = playsNotesOnTap
        demo = IntervalDemo.make(from: pool)
    }

    private var demoSeenID: String {
        IntervalDemo.seenID(stopID: stopID, instrumentFamilyID: instrument.familyID)
    }

    func start() {
        if let demo, !lessons.seenIDs().contains(demoSeenID) {
            state = .demo(demo)
            return
        }
        beginAsking()
    }

    func showDemo() {
        guard let demo else { return }
        state = .demo(demo)
    }

    func beginAsking() {
        lessons.markSeen(demoSeenID)
        questionNumber = 0
        rightFirstTime = 0
        notePlayer.prepare()
        askNext()
    }

    func tap(_ position: FretPosition) {
        guard case .asked(let question) = state else { return }
        if playsNotesOnTap(), let note = instrument.note(at: position.string, fret: position.fret) {
            notePlayer.play(note, on: instrument)
        }
        guard question.answers.contains(position) else {
            lastWrongPosition = position
            hasMissedThisQuestion = true
            return
        }
        if !hasMissedThisQuestion {
            rightFirstTime += 1
        }
        lastWrongPosition = nil
        state = .found(question, at: position)
        advanceToken = scheduler.scheduleAfter(Self.secondsASuccessIsHeld) { [weak self] in self?.askNext() }
    }

    func next() {
        guard case .found = state else { return }
        askNext()
    }

    func stop() {
        advanceToken = nil
        notePlayer.stop()
        lastWrongPosition = nil
        state = .idle
    }

    private func askNext() {
        advanceToken = nil
        lastWrongPosition = nil
        hasMissedThisQuestion = false
        let askedBefore = state.question
        let candidates = questions.filter { $0 != askedBefore }
        guard questionNumber < questionCount, !candidates.isEmpty else {
            finish()
            return
        }
        let index = min(Int(randomUnit() * Double(candidates.count)), candidates.count - 1)
        questionNumber += 1
        let question = candidates[index]
        state = .asked(question)
        if playsNotesOnTap() {
            notePlayer.play(question.rootNote, on: instrument)
        }
    }

    private func finish() {
        notePlayer.stop()
        let stars = BonusStars.stars(forRightFirstTime: rightFirstTime)
        state = .finished(RightFirstTimeResult(
            rightFirstTime: rightFirstTime,
            questionCount: questionCount,
            award: bonusStars.award(stars, forStop: stopID, mode: .intervalFinder, instrument: instrument)
        ))
    }
}
