import Foundation
import Testing
@testable import audio_listen

private final class NotesPlayedByTaps: NotePlaying {
    private(set) var played: [Note] = []
    func prepare() {}
    func play(_ note: Note, on instrument: Instrument) { played.append(note) }
    func stop() {}
}

private let guitar = Instruments.guitar

struct IntervalTests {
    @Test func theCircleOfFifthsRunsClockwiseFromC() {
        #expect(CircleOfFifths.noteNames == [.c, .g, .d, .a, .e, .b, .fSharp, .cSharp, .gSharp, .dSharp, .aSharp, .f])
    }

    @Test func theLeftSideOfTheCircleIsSpeltInFlats() {
        let names = CircleOfFifths.noteNames.indices.map { CircleOfFifths.displayName(atStep: $0, style: .letters) }
        #expect(names == ["C", "G", "D", "A", "E", "B", "F#", "D♭", "A♭", "E♭", "B♭", "F"])
        #expect(CircleOfFifths.displayName(atStep: 10, style: .solfege) == "si♭")
    }

    @Test func eachIntervalIsAFixedWayRoundTheCircle() {
        #expect(Interval.fifth.stepsClockwiseOnTheCircleOfFifths == 1)
        #expect(Interval.fourth.stepsClockwiseOnTheCircleOfFifths == -1)
        #expect(Interval.majorThird.stepsClockwiseOnTheCircleOfFifths == 4)
        #expect(Interval.minorThird.stepsClockwiseOnTheCircleOfFifths == -3)
        #expect(Interval.octave.stepsClockwiseOnTheCircleOfFifths == 0)
    }

    @Test func theWayRoundIsSaidInWords() {
        #expect(Interval.fifth.wayRoundTheCircleOfFifths == "1 step clockwise")
        #expect(Interval.minorThird.wayRoundTheCircleOfFifths == "3 steps anticlockwise")
        #expect(Interval.octave.wayRoundTheCircleOfFifths == "the same note, higher")
    }

    @Test func steppingRoundTheCircleFromARootLandsOnTheIntervalsNote() {
        for interval in Interval.allCases {
            for (rootStep, root) in CircleOfFifths.noteNames.enumerated() {
                let count = CircleOfFifths.noteNames.count
                let landed = CircleOfFifths.noteNames[(rootStep + interval.stepsClockwiseOnTheCircleOfFifths + count) % count]
                #expect(landed.rawValue == (root.rawValue + interval.semitones) % count)
            }
        }
    }
}

struct IntervalQuestionTests {
    @Test func theFifthAboveCOnTheAStringIsEveryPlaceOfThatG() throws {
        let questions = IntervalQuestion.all(from: [DrillItemKey(noteName: .c, string: 5)], asking: [.fifth], on: guitar, frets: IntervalPool.frets)
        let question = try #require(questions.first)
        #expect(questions.count == 1)
        #expect(question.root == FretPosition(string: 5, fret: 3))
        #expect(question.targetNote.name == .g)
        #expect(question.answers == [FretPosition(string: 5, fret: 10), FretPosition(string: 4, fret: 5), FretPosition(string: 3, fret: 0)])
    }

    @Test func theNearestAnswerAndItsShapeAreReadFromTheRoot() throws {
        let question = try #require(IntervalQuestion.all(from: [DrillItemKey(noteName: .c, string: 5)], asking: [.fifth], on: guitar, frets: IntervalPool.frets).first)
        let nearest = try #require(question.nearestAnswer)
        #expect(nearest == FretPosition(string: 4, fret: 5))
        #expect(question.shape(to: nearest).inWords == "next string, 2 frets up")
        #expect(question.shape(to: FretPosition(string: 5, fret: 10)).inWords == "same string, 7 frets up")
        #expect(question.shape(to: FretPosition(string: 3, fret: 0)).inWords == "2 strings over, 3 frets back")
    }

    @Test func theShapeShiftsOneFretWhereTheTuningDoes() throws {
        let fromTheGString = try #require(IntervalQuestion.all(from: [DrillItemKey(noteName: .a, string: 3)], asking: [.fourth], on: guitar, frets: IntervalPool.frets).first)
        #expect(fromTheGString.shape(to: try #require(fromTheGString.nearestAnswer)).inWords == "next string, 1 fret up")
        let fromTheDString = try #require(IntervalQuestion.all(from: [DrillItemKey(noteName: .e, string: 4)], asking: [.fourth], on: guitar, frets: IntervalPool.frets).first)
        #expect(fromTheDString.shape(to: try #require(fromTheDString.nearestAnswer)).inWords == "next string, same fret")
    }

    @Test func anIntervalThatLeavesTheNeckIsNotAsked() {
        let highA = DrillItemKey(noteName: .a, string: 1)
        let questions = IntervalQuestion.all(from: [highA], asking: [.fifth, .octave], on: guitar, frets: IntervalPool.frets)
        #expect(questions.map(\.interval) == [.fifth])
    }

    @Test func everyAnswerOnEveryInstrumentHoldsTheAskedPitch() {
        for instrument in Instruments.all {
            let stops = GuidedPath.bonusStops(after: GuidedPath.stages(for: instrument), on: instrument)
            for stop in stops {
                guard case .intervals(let pool) = stop.kind else { continue }
                #expect(!pool.questions.isEmpty)
                for question in pool.questions {
                    #expect(question.targetNote.midiNumber == question.rootNote.midiNumber + question.interval.semitones)
                    for answer in question.answers {
                        #expect(instrument.note(at: answer.string, fret: answer.fret) == question.targetNote)
                    }
                }
            }
        }
    }
}

struct IntervalStopTests {
    private var intervalStops: [PathBonusStop] {
        GuidedPath.bonusStops(after: GuidedPath.stages(for: guitar), on: guitar).filter {
            if case .intervals = $0.kind { return true }
            return false
        }
    }

    private func intervals(of stop: PathBonusStop) -> [Interval] {
        guard case .intervals(let pool) = stop.kind else { return [] }
        return pool.intervals
    }

    @Test func guitarHasThreeStopsThatAddIntervalsAlongTheBosses() {
        #expect(intervalStops.map(\.boss.number) == [7, 15, 24])
        #expect(intervalStops.map(intervals) == [
            [.fifth, .octave],
            [.fifth, .octave, .majorThird, .minorThird],
            [.fifth, .octave, .majorThird, .minorThird, .fourth]
        ])
    }

    @Test func eachStopNamesTheIntervalsItAddsAndDemonstratesTheFirst() {
        let pools = intervalStops.compactMap { stop -> IntervalPool? in
            guard case .intervals(let pool) = stop.kind else { return nil }
            return pool
        }
        #expect(pools.map(\.newIntervals) == [[.fifth, .octave], [.majorThird, .minorThird], [.fourth]])
        #expect(pools.map { IntervalDemo.make(from: $0)?.question.interval } == [.fifth, .majorThird, .fourth])
    }

    @Test func aStopIsAnsweredByTappingAndNamedForThePath() throws {
        let stop = try #require(intervalStops.first)
        #expect(stop.modes == [.intervalFinder])
        #expect(stop.title == "Interval finder")
        #expect(stop.stopName == "Intervals")
        #expect(stop.id == "\(stop.boss.id).intervals")
    }

    @Test func aStopAsksOnlyFromRootsThePathHasTaughtByItsBoss() throws {
        let stop = try #require(intervalStops.first)
        guard case .intervals(let pool) = stop.kind else { return }
        let stages = GuidedPath.stages(for: guitar)
        let taught = Set(stages.filter { $0.index <= stop.boss.index }.flatMap(\.items))
        for question in pool.questions {
            #expect(taught.contains(DrillItemKey(noteName: question.rootNote.name, string: question.root.string)))
        }
    }

    @Test func fewBossesStillEndOnEveryInterval() {
        #expect(IntervalPool.bossOrdinalsOfTheStops(among: 1) == [0])
        #expect(IntervalPool.intervals(atBossOrdinal: 0, among: 1) == Array(IntervalPool.intervalsAddedAtEachStop.joined()))
        #expect(IntervalPool.bossOrdinalsOfTheStops(among: 2) == [0, 1])
        #expect(IntervalPool.intervals(atBossOrdinal: 0, among: 2) == [.fifth, .octave, .majorThird, .minorThird])
        #expect(IntervalPool.bossOrdinalsOfTheStops(among: 0).isEmpty)
    }

    @Test func theRulesNameTwoIntervalsAndCountMore() throws {
        let first = try #require(intervalStops.first)
        let last = try #require(intervalStops.last)
        #expect(PathViewModel.rules(of: first, in: .intervalFinder, style: .letters) == "A note is shown; tap the fifth or octave above it. 6, 8, and 10 of 10 right first time earn the stars.")
        #expect(PathViewModel.rules(of: last, in: .intervalFinder, style: .letters) == "A note is shown; tap one of 5 intervals above it. 6, 8, and 10 of 10 right first time earn the stars.")
    }
}

@MainActor
struct IntervalFinderViewModelTests {
    private let scheduler = FakeScheduler()
    private let player = NotesPlayedByTaps()
    private let bonusStars = BonusStarsInTests()
    private static let stopID = "stop"
    private let seenDemo = PathLessonsInTests(seen: [IntervalDemo.seenID(stopID: IntervalFinderViewModelTests.stopID, instrumentFamilyID: guitar.familyID)])
    private static let roots = [DrillItemKey(noteName: .c, string: 5), DrillItemKey(noteName: .g, string: 6)]

    private func makeViewModel(questionCount: Int = 3, lessons: PathLessonsInTests? = nil, playsNotesOnTap: Bool = true) -> IntervalFinderViewModel {
        let intervals: [Interval] = [.fifth, .octave]
        let questions = IntervalQuestion.all(from: Self.roots, asking: intervals, on: guitar, frets: IntervalPool.frets)
        return IntervalFinderViewModel(
            instrument: guitar,
            stopID: Self.stopID,
            pool: IntervalPool(intervals: intervals, newIntervals: intervals, questions: questions),
            questionCount: questionCount,
            scheduler: scheduler,
            randomUnit: { 0 },
            bonusStars: bonusStars,
            lessons: lessons ?? seenDemo,
            notePlayer: player,
            playsNotesOnTap: { playsNotesOnTap }
        )
    }

    private func rightPlace(for viewModel: IntervalFinderViewModel) throws -> FretPosition {
        try #require(viewModel.state.question?.answers.min { ($0.string, $0.fret) < ($1.string, $1.fret) })
    }

    private func wrongPlace(for viewModel: IntervalFinderViewModel) throws -> FretPosition {
        let answers = try #require(viewModel.state.question?.answers)
        return try #require((0...12).map { FretPosition(string: 6, fret: $0) }.first { !answers.contains($0) })
    }

    private func answerRightAndMoveOn(_ viewModel: IntervalFinderViewModel) throws {
        viewModel.tap(try rightPlace(for: viewModel))
        viewModel.next()
    }

    @Test func theFirstRoundOpensOnTheDemoAndLaterOnesDoNot() {
        let unseen = PathLessonsInTests()
        let first = makeViewModel(lessons: unseen)
        first.start()
        guard case .demo(let demo) = first.state else {
            Issue.record("The first round did not open on the demo")
            return
        }
        #expect(demo.question.interval == .fifth)
        first.beginAsking()
        #expect(first.state.question != nil)
        let later = makeViewModel(lessons: unseen)
        later.start()
        #expect(later.state.question != nil)
    }

    @Test func aRightTapFirstTimeCountsAndShowsWhereItWasFound() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        let question = try #require(viewModel.state.question)
        let place = try rightPlace(for: viewModel)
        viewModel.tap(place)
        #expect(viewModel.state == .found(question, at: place))
        #expect(viewModel.rightFirstTime == 1)
    }

    @Test func anyPlaceOfTheAskedPitchIsRight() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        let question = try #require(viewModel.state.question)
        let place = try #require(question.answers.max { ($0.string, $0.fret) < ($1.string, $1.fret) })
        viewModel.tap(place)
        #expect(viewModel.state == .found(question, at: place))
    }

    @Test func aWrongTapIsShownAndTheQuestionStays() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        let question = try #require(viewModel.state.question)
        let wrong = try wrongPlace(for: viewModel)
        viewModel.tap(wrong)
        #expect(viewModel.state == .asked(question))
        #expect(viewModel.lastWrongPosition == wrong)
        #expect(viewModel.rightFirstTime == 0)
    }

    @Test func aRightTapAfterAWrongOneDoesNotCountAsFirstTime() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        viewModel.tap(try wrongPlace(for: viewModel))
        viewModel.tap(try rightPlace(for: viewModel))
        #expect(viewModel.rightFirstTime == 0)
        #expect(viewModel.lastWrongPosition == nil)
    }

    @Test func theDemoIsSeenOncePerStop() {
        let lessons = PathLessonsInTests(seen: [IntervalDemo.seenID(stopID: "another stop", instrumentFamilyID: guitar.familyID)])
        let viewModel = makeViewModel(lessons: lessons)
        viewModel.start()
        guard case .demo = viewModel.state else {
            Issue.record("A stop whose demo was not seen did not open on it")
            return
        }
    }

    @Test func theNextQuestionFollowsOnItsOwnAndIsNeverTheSameOneAgain() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        let first = try #require(viewModel.state.question)
        viewModel.tap(try rightPlace(for: viewModel))
        #expect(scheduler.requestedDelays.last == IntervalFinderViewModel.secondsASuccessIsHeld)
        scheduler.firePendingAfter()
        let second = try #require(viewModel.state.question)
        #expect(second != first)
        #expect(viewModel.questionNumber == 2)
    }

    @Test func nextDoesNothingWhileTheQuestionIsStillOpen() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        let question = try #require(viewModel.state.question)
        viewModel.next()
        #expect(viewModel.state == .asked(question))
        #expect(viewModel.questionNumber == 1)
    }

    @Test func theRoundEndsAfterItsQuestionsWithStarsForRightFirstTime() throws {
        let viewModel = makeViewModel(questionCount: 10)
        viewModel.start()
        for _ in 0..<8 { try answerRightAndMoveOn(viewModel) }
        for _ in 0..<2 {
            viewModel.tap(try wrongPlace(for: viewModel))
            try answerRightAndMoveOn(viewModel)
        }
        #expect(viewModel.state == .finished(RightFirstTimeResult(
            rightFirstTime: 8,
            questionCount: 10,
            award: BonusStarAward(stars: 2, bestStars: 2, isNewBest: true, feathersJustUnlocked: [Cosmetics.emberFeathers])
        )))
        #expect(bonusStars.stars(forStop: Self.stopID, instrument: guitar) == [.intervalFinder: 2])
    }

    @Test func startingAgainBeginsAFreshCount() throws {
        let viewModel = makeViewModel(questionCount: 1)
        viewModel.start()
        try answerRightAndMoveOn(viewModel)
        viewModel.start()
        #expect(viewModel.questionNumber == 1)
        #expect(viewModel.rightFirstTime == 0)
    }

    @Test func everyTapSoundsTheNoteUnderItUnlessTurnedOff() throws {
        let sounding = makeViewModel()
        sounding.start()
        let place = try rightPlace(for: sounding)
        sounding.tap(place)
        let root = try #require(sounding.state.question?.rootNote)
        #expect(player.played == [root, try #require(guitar.note(at: place.string, fret: place.fret))])
        let silent = makeViewModel(playsNotesOnTap: false)
        silent.start()
        silent.tap(try rightPlace(for: silent))
        #expect(player.played.count == 2)
    }

    @Test func tapsAfterTheQuestionIsFoundChangeNothing() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        viewModel.tap(try rightPlace(for: viewModel))
        let found = viewModel.state
        viewModel.tap(FretPosition(string: 6, fret: 1))
        #expect(viewModel.state == found)
        #expect(viewModel.lastWrongPosition == nil)
    }

    @Test func endingGoesBackToSetupAndCancelsTheQuestionThatWouldHaveFollowed() throws {
        let viewModel = makeViewModel()
        viewModel.start()
        viewModel.tap(try rightPlace(for: viewModel))
        viewModel.stop()
        scheduler.firePendingAfter()
        #expect(viewModel.state == .idle)
    }
}
