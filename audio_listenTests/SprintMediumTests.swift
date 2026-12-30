import Foundation
import Testing
@testable import audio_listen

struct SprintMediumTests {
    private let guitar = Instruments.guitar
    private var stages: [PathStage] { GuidedPath.stages(for: guitar) }

    @Test func aTappingPlayerIsOfferedOnlyTheTouchSprint() {
        #expect(SprintMedium.offered(toPlayerUsing: .tapping) == [.touch])
    }

    @Test func aPlayerWithTheInstrumentIsOfferedItFirstThenHandsFreeThenTouch() {
        #expect(SprintMedium.offered(toPlayerUsing: .instrument) == [.instrument, .handsFree, .touch])
    }

    @Test func onlyTheTouchSprintIsAnsweredByTappingAndOnlyHandsFreeAsksAloud() {
        #expect(SprintMedium.allCases.filter { $0.inputMode == .tapping } == [.touch])
        #expect(SprintMedium.allCases.filter(\.asksAloud) == [.handsFree])
    }

    @Test func touchStarsComeAtFifteenTwentyTwoAndThirty() {
        #expect(SprintMedium.touch.starScores == [15, 22, 30])
        #expect(SprintMedium.touch.passScore == 15)
        #expect([0, 14, 15, 21, 22, 29, 30, 60].map { PathStars.stars(forBest: $0, in: .touch) } == [0, 0, 1, 1, 2, 2, 3, 3])
        #expect([0, 15, 22, 30].map { PathStars.scoreForNextStar(afterBest: $0, in: .touch) } == [15, 22, 30, nil])
    }

    @Test func everyMediumHasThreeRisingStarScoresAndTheSlowerMediumsAskForFewer() {
        for medium in SprintMedium.allCases {
            #expect(medium.starScores.count == PathStars.perSprint)
            #expect(medium.starScores == medium.starScores.sorted())
            #expect(Set(medium.starScores).count == PathStars.perSprint)
        }
        #expect(SprintMedium.instrument.passScore < SprintMedium.touch.passScore)
        #expect(SprintMedium.handsFree.passScore < SprintMedium.instrument.passScore)
    }

    @Test func theStoreKeepsOneBestForEachMediumAndAddsTheirStars() throws {
        let suiteName = "SprintMediumTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = SprintBestStore(defaults: defaults)
        #expect(store.record(score: 30, forStage: 2001, medium: .touch, instrument: guitar))
        #expect(store.record(score: 11, forStage: 2001, medium: .instrument, instrument: guitar))
        #expect(store.record(score: 6, forStage: 2001, medium: .handsFree, instrument: Instruments.bass))
        #expect(!store.record(score: 20, forStage: 2001, medium: .touch, instrument: guitar))
        defaults.set(15, forKey: "sprintBest.guitar.1001")
        #expect(store.bests(forStage: 2001, instrument: guitar) == [.touch: 30, .instrument: 11])
        #expect(store.best(forStage: 2001, medium: .handsFree, instrument: guitar) == 0)
        #expect(store.totalStars() == 3 + 2 + 1)
    }

    @Test func aStageIsPassedByReachingTheFirstStarInAnyMedium() {
        let stage = stages[1]
        let short = PathProgress(stages: stages, stats: [:], sprintBests: [stage.id: [.touch: 14, .instrument: 7]])
        #expect(!short.isComplete(stage))
        let playedOnTheInstrument = PathProgress(stages: stages, stats: [:], sprintBests: [stage.id: [.touch: 14, .instrument: 8]])
        #expect(playedOnTheInstrument.isComplete(stage))
        #expect(playedOnTheInstrument.stars(of: stage, in: .instrument) == 1)
        #expect(playedOnTheInstrument.stars(of: stage, in: .touch) == 0)
        #expect(!playedOnTheInstrument.hasPassedSprint(of: stage, in: .touch))
    }

    @Test func aFinishedSprintRecordsUnderItsOwnMediumAndPassesAtThatMediumsFirstStar() {
        let bests = SprintBestsInTests()
        let start = Date(timeIntervalSince1970: 1_780_000_000)
        let sprint = SprintProgress(stageID: 2002, medium: .handsFree, instrument: guitar, bests: bests, run: SprintRun(startedAt: start, correctCount: 9))
        sprint.finish(now: start.addingTimeInterval(60))
        #expect(sprint.result?.reachedTarget == true)
        #expect(sprint.result?.medium == .handsFree)
        #expect(sprint.result?.totalStars == 2)
        #expect(bests.bests(forStage: 2002, instrument: guitar) == [.handsFree: 9])
    }
}

struct SprintReviewTests {
    private let guitar = Instruments.guitar
    private var stages: [PathStage] { GuidedPath.stages(for: guitar) }

    @Test func theFirstStageAndEveryBossAreSprintedWithoutReviewNotes() {
        #expect(SprintReview.reviewItems(for: stages[0], in: stages, stats: [:]).isEmpty)
        for boss in stages where boss.kind == .boss {
            #expect(SprintReview.reviewItems(for: boss, in: stages, stats: [:]).isEmpty)
        }
    }

    @Test func aRegionIsSprintedWithAtLeastThreeEarlierNotesThatAreNotItsOwn() {
        for stage in stages.dropFirst() where stage.kind == .region {
            let review = SprintReview.reviewItems(for: stage, in: stages, stats: [:])
            let earlier = Set(stages.prefix(stage.index).filter { $0.kind == .region }.flatMap(\.items))
            #expect(review.count == SprintReview.reviewCount(forStageOf: stage.items.count), "stage \(stage.number)")
            #expect(review.count >= 3)
            #expect(Set(review).count == review.count)
            #expect(Set(review).isSubset(of: earlier))
            #expect(Set(review).isDisjoint(with: stage.items))
        }
    }

    @Test func reviewNotesAreAboutAThirdOfALargeStagesSprint() {
        #expect(SprintReview.reviewCount(forStageOf: 3) == 3)
        #expect(SprintReview.reviewCount(forStageOf: 6) == 3)
        #expect(SprintReview.reviewCount(forStageOf: 8) == 4)
        #expect(SprintReview.reviewCount(forStageOf: 10) == 5)
    }

    @Test func theNewestEarlierStageIsReviewedFirstAndWeakNotesBeforeLearnedOnes() {
        let stage = stages[2]
        let unseen = SprintReview.reviewItems(for: stage, in: stages, stats: [:])
        #expect(unseen == Array(stages[1].items.prefix(3)))
        let learnedNote = ItemStats(box: PathProgress.learnedBox, attempts: 4, correct: 3, lastReactionTime: 1.2, lastSeenAt: Date(timeIntervalSince1970: 1_700_000_000))
        let stats = Dictionary(uniqueKeysWithValues: stages[1].items.map { ($0, learnedNote) })
        let afterLearningStageTwo = SprintReview.reviewItems(for: stage, in: stages, stats: stats)
        #expect(Set(afterLearningStageTwo).isDisjoint(with: stages[1].items))
        #expect(Set(afterLearningStageTwo).isSubset(of: Set(stages[0].items)))
    }
}
