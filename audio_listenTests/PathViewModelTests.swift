import Foundation
import Testing
@testable import audio_listen

struct PathViewModelTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let sprintBests = SprintBestsInTests()
    private let lessons = PathLessonsInTests()
    private let bonusStars = BonusStarsInTests()
    private let lookedAtMemory = PathLookedAtMemory()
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
            bonusProgressBuilder: PathBonusProgressBuilder(stars: bonusStars),
            lessons: lessons,
            lookedAtMemory: lookedAtMemory,
            makeSprintProgress: { SprintProgress(stageID: $0, medium: $1, instrument: instrument, bests: bests, run: nil) }
        )
    }

    private func seenID(_ stage: PathStage) -> String {
        PathStageReason.seenID(ofStage: stage.id, instrumentFamilyID: Instruments.guitar.familyID)
    }

    @Test func aNewPlayerRestsOnTheFirstStageAndIsShownWhyItComesNow() {
        let viewModel = makeViewModel()
        #expect(viewModel.selectedStage == viewModel.stages[0])
        #expect(viewModel.stageWhoseReasonIsOnShow == viewModel.stages[0])
    }

    @Test func theStageLookedAtIsKeptWhenThePathIsOpenedAgain() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        learn(Array(stages.prefix(2)), on: Instruments.guitar)
        makeViewModel().select(stages[0])
        #expect(makeViewModel().selectedStage == stages[0])
    }

    @Test func theBonusStopLookedAtIsKeptWhenThePathIsOpenedAgain() throws {
        let first = makeViewModel()
        let stop = try #require(first.bonus.stops.first)
        first.select(stop)
        let again = makeViewModel()
        #expect(again.selectedBonusStop == stop)
        #expect(again.selectedStage == stop.boss)
    }

    @Test func finishingTheCurrentStageMovesOnFromTheStageLookedAt() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        learn(Array(stages.prefix(2)), on: Instruments.guitar)
        makeViewModel().select(stages[0])
        learn([stages[2]], on: Instruments.guitar)
        let reopened = makeViewModel()
        #expect(reopened.selectedStage == reopened.progress.currentStage)
        #expect(reopened.selectedStage != stages[0])
    }

    @Test func anotherInstrumentDoesNotInheritTheStageLookedAt() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        makeViewModel().select(stages[5])
        let bass = makeViewModel(Instruments.bass)
        #expect(bass.selectedStage == bass.stages[0])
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
        let sprint = viewModel.sprintDrill(for: finalBoss, in: .touch)
        #expect(sprint.asksInOrder)
        #expect(sprint.items == finalBoss.items)
        #expect(sprint.detail.contains("one note per string in turn"))
        #expect(!viewModel.sprintDrill(for: viewModel.stages[4], in: .touch).asksInOrder)
    }

    @Test func aSprintOnALockedStageIsATestOutKeyedByTheStagesIdentity() {
        let viewModel = makeViewModel()
        let lockedBoss = viewModel.stages[6]
        let testOut = viewModel.sprintDrill(for: lockedBoss, in: .touch)
        #expect(testOut.items == lockedBoss.items)
        #expect(testOut.sprint?.stageID == lockedBoss.id)
        #expect(testOut.detail.contains("passes it early"))
        #expect(!viewModel.sprintDrill(for: viewModel.stages[0], in: .touch).detail.contains("passes it early"))

        sprintBests.record(score: TouchSprint.passScore, forStage: lockedBoss.id, instrument: Instruments.guitar)
        viewModel.reload()
        #expect(viewModel.progress.status(of: lockedBoss) == .complete)
        #expect(viewModel.selectedStage == viewModel.stages[0])
    }

    @Test func practiseTheseNotesOpensFreePracticeOnEverythingUnlocked() {
        learn(Array(GuidedPath.stages(for: Instruments.guitar)[0...1]), on: Instruments.guitar)
        let viewModel = makeViewModel()
        let drill = viewModel.unlockedNotesDrill()
        #expect(drill.origin == .path)
        #expect(drill.sprint == nil)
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
        #expect(regionDrill.sprint == nil)
        #expect(regionDrill.items == region.items)
        #expect(regionDrill.title == "Stage 2 free play")
        #expect(viewModel.stageFreePlayDrill(for: boss).items == boss.items)
    }

    @Test func thePathIsBuiltFromTheInstrumentItIsGiven() throws {
        let dropD = try #require(Tunings.common(for: Instruments.guitar).first { $0.id != "standard" })
        let retuned = Instruments.guitar.retuned(to: dropD)
        learn([GuidedPath.stages(for: Instruments.guitar)[0]], on: Instruments.guitar)
        sprintBests.record(score: TouchSprint.passScore, forStage: GuidedPath.stages(for: Instruments.guitar)[1].id, instrument: Instruments.guitar)
        let viewModel = makeViewModel(retuned)
        #expect(viewModel.instrument.id == retuned.id)
        #expect(viewModel.stages == GuidedPath.stages(for: retuned))
        #expect(viewModel.progress.completedCount == 0)
        #expect(makeViewModel(Instruments.bass).stages == GuidedPath.stages(for: Instruments.bass))
    }

    @Test func aRegionsSprintAsksItsNotesAndReviewNotesInTheChosenMedium() {
        let viewModel = makeViewModel()
        let stage = viewModel.stages[2]
        let drill = viewModel.sprintDrill(for: stage, in: .handsFree)
        #expect(drill.title == "Hands-free sprint")
        #expect(drill.sprint?.medium == .handsFree)
        #expect(Array(drill.items.prefix(stage.items.count)) == stage.items)
        #expect(drill.items.count == stage.items.count + 3)
        #expect(drill.detail.contains("its 3 notes plus 3 earlier"))
        #expect(drill.detail.contains("6 right passes"))
        #expect(viewModel.stageFreePlayDrill(for: stage).items == stage.items)
    }

    @Test func aReturningPlayerRestsOnTheFirstUnfinishedStage() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        learn(Array(stages[0...3]), on: Instruments.guitar)
        let viewModel = makeViewModel()
        #expect(viewModel.progress.completedCount == 4)
        #expect(viewModel.selectedStage == stages[4])
        #expect(viewModel.progress.furthestStage == stages[4])
        #expect(viewModel.stageWhoseReasonIsOnShow == stages[4])
    }

    @Test func everyIntervalStopIsOpenToANewPlayer() {
        let viewModel = makeViewModel()
        let intervalStops = viewModel.bonus.stops.filter { $0.modes == [.intervalFinder] }
        #expect(intervalStops.count == 3)
        #expect(intervalStops.allSatisfy(viewModel.isOpen))
    }

    @Test func aBonusStopOpensOnceItsBossIsFinishedAndNeverCountsAsAStage() throws {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let locked = makeViewModel()
        let earStop = try #require(locked.bonus.stops.first)
        #expect(earStop.boss == stages[3])
        #expect(!locked.isOpen(earStop))
        learn(Array(stages[0...3]), on: Instruments.guitar)
        let open = makeViewModel()
        #expect(open.isOpen(earStop))
        #expect(open.progress.completedCount == 4)
        #expect(open.stages.count == stages.count)
    }

    @Test func selectingABonusStopKeepsItsBossSelectedAndAStageClearsIt() throws {
        let viewModel = makeViewModel()
        let earStop = try #require(viewModel.bonus.stops.first)
        viewModel.select(earStop)
        #expect(viewModel.selectedBonusStop == earStop)
        #expect(viewModel.selectedStage == earStop.boss)
        #expect(viewModel.stageWhoseReasonIsOnShow == nil)
        viewModel.reload()
        #expect(viewModel.selectedBonusStop == earStop)
        viewModel.select(viewModel.stages[0])
        #expect(viewModel.selectedBonusStop == nil)
    }

    @Test func bonusStarsAreReadPerModeAndAddedUp() throws {
        let earStop = try #require(makeViewModel().bonus.stops.first)
        _ = bonusStars.record(stars: 2, forStop: earStop.id, mode: .earByTapping, instrument: Instruments.guitar)
        _ = bonusStars.record(stars: 1, forStop: earStop.id, mode: .earBySaying, instrument: Instruments.guitar)
        let viewModel = makeViewModel()
        #expect(viewModel.bonus.stars(of: earStop, in: .earByTapping) == 2)
        #expect(viewModel.bonus.stars(of: earStop, in: .earBySaying) == 1)
        #expect(viewModel.bonus.totalStars == 3)
    }

    @Test func aBonusRunSaysHowItsStarsAreEarned() throws {
        let viewModel = makeViewModel()
        let earStop = try #require(viewModel.bonus.stops.first)
        let run = viewModel.bonusRun(for: earStop, in: .earBySaying, style: .letters)
        #expect(run.title == "By ear")
        #expect(run.detail == "Hear E or A, then say its name. 6, 8, and 10 of 10 right first time earn the stars.")
        let findStop = try #require(viewModel.bonus.stops.first { $0.modes == [.findThemAll] })
        #expect(viewModel.bonusRun(for: findStop, in: .findThemAll, style: .letters).detail == "Tap every place of 7 notes, one note at a time. Stars for finishing, for 2 wrong taps or fewer, and for none inside 63 seconds.")
    }
}
