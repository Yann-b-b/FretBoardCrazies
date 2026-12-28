import Foundation
import Testing
@testable import audio_listen

private struct PathTestClock: Clock {
    let date: Date
    func now() -> Date { date }
}

struct PathViewModelTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let sprintBests = SprintBestsInTests()
    private let lessons = PathLessonsInTests()
    private let defaults: UserDefaults
    private let repository: UserDefaultsDrillProgressRepository

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "PathViewModelTests-\(UUID().uuidString)"))
        repository = UserDefaultsDrillProgressRepository(defaults: defaults)
    }

    private func learn(_ stages: [PathStage], on instrument: Instrument) {
        let learnedNote = ItemStats(box: PathProgress.learnedBox, attempts: 4, correct: 3, lastReactionTime: 1.2, lastSeenAt: now)
        var stats = repository.loadAll(for: instrument)
        for item in stages.flatMap(\.items) { stats[item] = learnedNote }
        repository.save(stats, for: instrument)
    }

    private func makeViewModel(_ instrument: Instrument = Instruments.guitar) -> PathViewModel {
        let bests = sprintBests
        return PathViewModel(
            instrument: instrument,
            progressRepository: repository,
            progressBuilder: PathProgressBuilder(sprintBests: bests),
            lessons: lessons,
            clock: PathTestClock(date: now),
            makeSessionProgress: { SessionProgress(tally: SessionTally(goal: SessionGoal.standard.correctAnswers)) },
            makeSprintProgress: { SprintProgress(stageID: $0, instrument: instrument, bests: bests, run: nil) }
        )
    }

    private func seenID(_ stage: PathStage) -> String {
        PathStageReason.seenID(ofStage: stage.id, instrumentFamilyID: Instruments.guitar.familyID)
    }

    @Test func aNewPlayerRestsOnTheFirstStageAndIsShownWhyItComesNow() {
        let viewModel = makeViewModel()
        #expect(viewModel.selectedStage == viewModel.stages[0])
        #expect(viewModel.stageWhoseReasonIsOnShow == viewModel.stages[0])
        #expect(viewModel.sessionGoal == SessionGoal.standard.correctAnswers)
    }

    @Test func aDismissedReasonIsRememberedAndCanBeReadAgainFromItsStage() {
        let viewModel = makeViewModel()
        viewModel.dismissReason()
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)
        #expect(lessons.seen == [seenID(viewModel.stages[0])])
        viewModel.reload()
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)
        #expect(makeViewModel().stageWhoseReasonIsOnShow == nil)

        viewModel.showReason(for: viewModel.stages[0])
        #expect(viewModel.stageWhoseReasonIsOnShow == viewModel.stages[0])
        viewModel.dismissReason()
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)
    }

    @Test func aReasonIsShownUnaskedOnlyWhenThePlayerArrivesAtItsStage() {
        let viewModel = makeViewModel()
        viewModel.dismissReason()
        let lockedSecondStage = viewModel.stages[1]
        viewModel.select(lockedSecondStage)
        #expect(viewModel.selectedStage == lockedSecondStage)
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)

        learn([viewModel.stages[0]], on: Instruments.guitar)
        viewModel.reload()
        #expect(viewModel.selectedStage == viewModel.stages[1])
        #expect(viewModel.stageWhoseReasonIsOnShow == viewModel.stages[1])
        viewModel.select(viewModel.stages[0])
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)
        viewModel.select(viewModel.stages[1])
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)
    }

    @Test(arguments: ["bass", "ukulele", "banjo", "mandolin"])
    func everyOtherInstrumentOpensItsFirstReasonCardLikeTheGuitar(instrumentID: String) throws {
        let viewModel = makeViewModel(try #require(Instruments.all.first { $0.id == instrumentID }))
        let firstStage = viewModel.stages[0]
        #expect(firstStage.reason?.whyItMatters != nil)
        #expect(viewModel.stageWhoseReasonIsOnShow == firstStage)
        viewModel.dismissReason()
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)
        viewModel.showReason(for: firstStage)
        #expect(viewModel.stageWhoseReasonIsOnShow == firstStage)
    }

    @Test func aStageWithNothingMoreToReadOpensNoReasonCard() throws {
        let dropD = try #require(Tunings.common(for: Instruments.guitar).first { $0.id == "drop-d" })
        let retuned = makeViewModel(Instruments.guitar.retuned(to: dropD))
        #expect(retuned.stageWhoseReasonIsOnShow == nil)
    }

    @Test func theFinalBossAsksOneNoteOnEveryStringInOrder() throws {
        let viewModel = makeViewModel()
        let finalBoss = try #require(viewModel.stages.last)
        let sprint = viewModel.sprintDrill(for: finalBoss)
        #expect(sprint.asksInOrder)
        #expect(sprint.items == finalBoss.items)
        #expect(sprint.detail.contains("one note on each string in turn"))
        #expect(!viewModel.sprintDrill(for: viewModel.stages[4]).asksInOrder)
        #expect(!viewModel.sessionDrill().asksInOrder)

        learn(Array(viewModel.stages.dropLast()), on: Instruments.guitar)
        for stage in viewModel.stages.dropLast() { sprintBests.record(score: SprintRun.target, forStage: stage.id, instrument: Instruments.guitar) }
        var stats = repository.loadAll(for: Instruments.guitar)
        for item in finalBoss.items.prefix(40) { stats[item] = ItemStats(box: 1, attempts: 3, correct: 1, lastReactionTime: 2, lastSeenAt: now) }
        repository.save(stats, for: Instruments.guitar)
        viewModel.reload()
        #expect(viewModel.progress.currentStage == finalBoss)
        let session = viewModel.sessionDrill()
        #expect(session.asksInOrder)
        #expect(session.items == finalBoss.items)
    }

    @Test func theSessionDrillIsACountedSessionOnTheCurrentStage() {
        let viewModel = makeViewModel()
        let drill = viewModel.sessionDrill()
        #expect(drill.origin == .path)
        #expect(drill.items == viewModel.session.items)
        #expect(drill.session?.countProgress?.tally.goal == SessionGoal.standard.correctAnswers)
        #expect(drill.detail.contains("stage 1"))
    }

    @Test func aSprintOnALockedStageIsATestOutKeyedByTheStagesIdentity() {
        let viewModel = makeViewModel()
        let lockedBoss = viewModel.stages[4]
        let testOut = viewModel.sprintDrill(for: lockedBoss)
        #expect(testOut.items == lockedBoss.items)
        #expect(testOut.session?.sprintProgress?.stageID == lockedBoss.id)
        #expect(testOut.detail.contains("passes this stage early"))
        #expect(!viewModel.sprintDrill(for: viewModel.stages[0]).detail.contains("passes this stage early"))

        sprintBests.record(score: SprintRun.target, forStage: lockedBoss.id, instrument: Instruments.guitar)
        viewModel.reload()
        #expect(viewModel.progress.status(of: lockedBoss) == .complete)
        #expect(viewModel.selectedStage == viewModel.stages[0])
    }

    @Test func practiseTheseNotesOpensFreePracticeOnEverythingUnlocked() {
        learn(Array(GuidedPath.stages(for: Instruments.guitar)[0...1]), on: Instruments.guitar)
        let viewModel = makeViewModel()
        let drill = viewModel.unlockedNotesDrill()
        #expect(drill.origin == .path)
        #expect(drill.session == nil)
        var seen = Set<DrillItemKey>()
        #expect(drill.items == (viewModel.stages[0].items + viewModel.stages[1].items).filter { seen.insert($0).inserted })
        #expect(drill.items == viewModel.progress.unlockedItems)
        #expect(drill.detail.contains("\(drill.items.count) notes"))
    }

    @Test func freePlayOnAStageAsksOnlyThatStagesNotesUntimed() {
        let viewModel = makeViewModel()
        let region = viewModel.stages[1]
        let boss = viewModel.stages[3]
        let regionDrill = viewModel.stageFreePlayDrill(for: region)
        #expect(regionDrill.origin == .path)
        #expect(regionDrill.session == nil)
        #expect(regionDrill.items == region.items)
        #expect(regionDrill.title == "Stage 2 free play")
        #expect(viewModel.stageFreePlayDrill(for: boss).items == boss.items)
    }

    @Test func thePathIsBuiltFromTheInstrumentItIsGiven() throws {
        let dropD = try #require(Tunings.common(for: Instruments.guitar).first { $0.id != "standard" })
        let retuned = Instruments.guitar.retuned(to: dropD)
        learn([GuidedPath.stages(for: Instruments.guitar)[0]], on: Instruments.guitar)
        sprintBests.record(score: SprintRun.target, forStage: GuidedPath.stages(for: Instruments.guitar)[1].id, instrument: Instruments.guitar)
        let viewModel = makeViewModel(retuned)
        #expect(viewModel.instrument.id == retuned.id)
        #expect(viewModel.stages == GuidedPath.stages(for: retuned))
        #expect(viewModel.progress.completedCount == 0)
        #expect(makeViewModel(Instruments.bass).stages == GuidedPath.stages(for: Instruments.bass))
    }

    @Test func aReturningPlayerRestsOnTheFirstUnfinishedStage() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        learn(Array(stages[0...3]), on: Instruments.guitar)
        let viewModel = makeViewModel()
        #expect(viewModel.progress.completedCount == 5)
        #expect(viewModel.selectedStage == stages[5])
        #expect(viewModel.progress.furthestStage == stages[5])
        #expect(viewModel.stageWhoseReasonIsOnShow == stages[5])
    }
}
