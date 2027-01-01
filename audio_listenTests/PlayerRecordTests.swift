import Foundation
import Testing
@testable import audio_listen

struct PlayerRecordTests {
    private let calendar = Calendar(identifier: .gregorian)
    private let morning = Date(timeIntervalSince1970: 1_700_000_000)
    private var nextDay: Date { morning.addingTimeInterval(24 * 60 * 60) }

    private let twoNotes = Quest(id: "two-notes", title: "Two notes", detail: "", goal: 2, measure: .correctAnswers)
    private let twoStrings = Quest(id: "two-strings", title: "Two strings", detail: "", goal: 2, measure: .differentStrings)
    private let comboOfTwo = Quest(id: "combo-two", title: "Combo", detail: "", goal: 2, measure: .bestCombo)

    private func standing(
        _ instrumentID: String = "guitar",
        belt: Belt = .white,
        masteredNotes: Int = 0,
        masteredStrings: Int = 0,
        hasFinishedPath: Bool = false
    ) -> InstrumentStanding {
        InstrumentStanding(
            instrumentID: instrumentID,
            belt: belt,
            masteredNoteCount: masteredNotes,
            masteredStringCount: masteredStrings,
            hasFinishedPath: hasFinishedPath
        )
    }

    private func answer(_ name: NoteName = .c, string: Int = 6, combo: Int = 1, isFast: Bool = true, belt: Belt = .white, masteredStrings: Int = 0) -> CorrectAnswer {
        CorrectAnswer(key: DrillItemKey(noteName: name, string: string), combo: combo, isFast: isFast, standing: standing(belt: belt, masteredStrings: masteredStrings), reactionTime: 1)
    }

    private func emptyDefaults() -> UserDefaults {
        let suiteName = "PlayerRecordTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func answersOnTheSameDayAddUp() {
        let record = PlayerRecord.none
            .recording(answer(combo: 1), quests: [], now: morning, calendar: calendar).record
            .recording(answer(combo: 2), quests: [], now: morning.addingTimeInterval(60), calendar: calendar).record
        #expect(record.totalCorrect == 2)
        #expect(record.bestDayCount == 2)
        #expect(record.bestCombo == 2)
        #expect(record.practiceDayCount == 1)
    }

    @Test func theSameDayAfterFlyingWestIsStillOnePracticeDayWithItsQuestsKept() throws {
        var paris = calendar
        paris.timeZone = try #require(TimeZone(identifier: "Europe/Paris"))
        var newYork = calendar
        newYork.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        let afterLanding = morning.addingTimeInterval(60 * 60)
        #expect(paris.component(.day, from: morning) == newYork.component(.day, from: afterLanding))
        let record = PlayerRecord.none
            .recording(answer(), quests: [twoNotes], now: morning, calendar: paris).record
            .recording(answer(), quests: [twoNotes], now: afterLanding, calendar: newYork).record
        #expect(record.practiceDayCount == 1)
        #expect(record.activity(on: afterLanding, calendar: newYork).correctCount == 2)
        #expect(record.questsCompleted == 1)
        #expect(record.dayStreak(on: afterLanding, calendar: newYork) == 1)
    }

    @Test func newDayRestartsTheDayCountButKeepsTheBestAndCountsAnotherPracticeDay() {
        let record = PlayerRecord.none
            .recording(answer(combo: 1), quests: [], now: morning, calendar: calendar).record
            .recording(answer(combo: 2), quests: [], now: morning, calendar: calendar).record
            .recording(answer(combo: 0), quests: [], now: nextDay, calendar: calendar).record
        #expect(record.activity(on: nextDay, calendar: calendar).correctCount == 1)
        #expect(record.bestDayCount == 2)
        #expect(record.bestCombo == 2)
        #expect(record.practiceDayCount == 2)
        #expect(record.totalCorrect == 3)
    }

    @Test func bestBeltAndMasteredStringsNeverGoDown() {
        let record = PlayerRecord.none
            .recording(answer(belt: .green, masteredStrings: 2), quests: [], now: morning, calendar: calendar).record
            .recording(answer(belt: .yellow, masteredStrings: 0), quests: [], now: morning, calendar: calendar).record
        #expect(record.bestBelt == .green)
        #expect(record.masteredStringCount == 2)
    }

    @Test func aQuestIsCompletedOnceAndReportedWhenItHappens() {
        let first = PlayerRecord.none.recording(answer(), quests: [twoNotes], now: morning, calendar: calendar)
        #expect(first.completedQuests.isEmpty)
        let second = first.record.recording(answer(), quests: [twoNotes], now: morning, calendar: calendar)
        #expect(second.completedQuests == [twoNotes])
        #expect(second.record.questsCompleted == 1)
        let third = second.record.recording(answer(), quests: [twoNotes], now: morning, calendar: calendar)
        #expect(third.completedQuests.isEmpty)
        #expect(third.record.questsCompleted == 1)
    }

    @Test func finishingEveryQuestOfTheDayCountsOnePerfectDay() {
        let quests = [twoNotes, twoStrings, comboOfTwo]
        var record = PlayerRecord.none
        record = record.recording(answer(string: 6, combo: 1), quests: quests, now: morning, calendar: calendar).record
        #expect(record.perfectDayCount == 0)
        record = record.recording(answer(string: 5, combo: 2), quests: quests, now: morning, calendar: calendar).record
        #expect(record.questsCompleted == 3)
        #expect(record.perfectDayCount == 1)
        record = record.recording(answer(string: 4, combo: 3), quests: quests, now: morning, calendar: calendar).record
        #expect(record.perfectDayCount == 1)
    }

    @Test func questsStartAgainTheNextDay() {
        var record = PlayerRecord.none
        for _ in 0..<2 { record = record.recording(answer(), quests: [twoNotes], now: morning, calendar: calendar).record }
        let nextMorning = record.recording(answer(), quests: [twoNotes], now: nextDay, calendar: calendar)
        #expect(nextMorning.completedQuests.isEmpty)
        #expect(nextMorning.record.today?.completedQuestIDs == [])
        #expect(nextMorning.record.questsCompleted == 1)
    }

    @Test func aDayWithNoQuestsIsNeverPerfect() {
        let record = PlayerRecord.none.recording(answer(), quests: [], now: morning, calendar: calendar).record
        #expect(record.perfectDayCount == 0)
    }

    @Test func questActivityTracksFastAnswersStringsAndNotes() {
        let record = PlayerRecord.none
            .recording(answer(.c, string: 6, isFast: true), quests: [], now: morning, calendar: calendar).record
            .recording(answer(.d, string: 5, isFast: false), quests: [], now: morning, calendar: calendar).record
            .recording(answer(.c, string: 5, isFast: true), quests: [], now: morning, calendar: calendar).record
        let activity = record.activity(on: morning, calendar: calendar)
        #expect(activity.fastAnswers == 2)
        #expect(activity.strings == [5, 6])
        #expect(activity.noteNames == [.c, .d])
        #expect(record.activity(on: nextDay, calendar: calendar) == QuestActivity())
    }

    @Test func standingsAreHighWaterMarksAndBlackBeltsAndFinishedPathsAreCountedPerInstrument() {
        let record = PlayerRecord.none
            .recordingStanding(standing("guitar", belt: .black, masteredNotes: 70, masteredStrings: 6, hasFinishedPath: true))
            .recordingStanding(standing("bass", belt: .black, masteredNotes: 44, masteredStrings: 4))
            .recordingStanding(standing("guitar", belt: .brown, masteredNotes: 60, masteredStrings: 5))
            .recordingStanding(standing("ukulele", belt: .green, masteredNotes: 9, masteredStrings: 0))
        #expect(record.bestBelt == .black)
        #expect(record.masteredNoteCount == 70)
        #expect(record.masteredStringCount == 6)
        #expect(record.blackBeltInstrumentIDs == ["guitar", "bass"])
        #expect(record.finishedPathInstrumentIDs == ["guitar"])
    }

    @Test func anAnswerReportsTheTrophiesGiftsAndFarGoalsItBroughtAbout() {
        var record = PlayerRecord.none
        record.totalCorrect = 9
        record.questsCompleted = 2
        let recorded = record.recording(
            CorrectAnswer(key: DrillItemKey(noteName: .c, string: 6), combo: 1, isFast: true, standing: standing(hasFinishedPath: true), reactionTime: 1),
            quests: [Quest(id: "one", title: "One", detail: "", goal: 1, measure: .correctAnswers)],
            now: morning,
            calendar: calendar
        )
        #expect(recorded.earnedTrophyIDs == [Achievements.firstNotes.id])
        #expect(recorded.openedGifts == [.outfit(Cosmetics.tealFeathers)])
        #expect(recorded.reachedFarGoalIDs == [FarGoals.pathFinished.id])
        let quiet = recorded.record.recording(answer(), quests: [], now: morning, calendar: calendar)
        #expect(quiet.earnedTrophyIDs.isEmpty)
        #expect(quiet.openedGifts.isEmpty)
        #expect(quiet.reachedFarGoalIDs.isEmpty)
    }

    @Test func aRecordSavedByAnEarlierBuildStillReads() throws {
        let earlier = Data(#"{"totalCorrect":120,"bestCombo":14,"bestDayCount":60,"practiceDayCount":4,"bestBeltRank":2,"masteredStringCount":1,"questsCompleted":5,"perfectDayCount":0}"#.utf8)
        let record = try JSONDecoder().decode(PlayerRecord.self, from: earlier)
        #expect(record.totalCorrect == 120)
        #expect(record.bestBelt == .orange)
        #expect(record.masteredNoteCount == 0)
        #expect(record.blackBeltInstrumentIDs.isEmpty)
        #expect(record.today == nil)
    }

    @Test func recordIsRebuiltFromHistoriesOfEveryInstrument() {
        let day = calendar.startOfDay(for: morning)
        let dayBefore = calendar.date(byAdding: .day, value: -1, to: day)!
        let guitar = [
            DailyRecord(dayStart: dayBefore, reps: 30, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0),
            DailyRecord(dayStart: day, reps: 40, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0)
        ]
        let bass = [DailyRecord(dayStart: day, reps: 25, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0)]
        let record = PlayerRecord.rebuilt(fromHistories: [guitar, bass], bestCombo: 12, now: morning, calendar: calendar)
        #expect(record.totalCorrect == 95)
        #expect(record.bestDayCount == 65)
        #expect(record.practiceDayCount == 2)
        #expect(record.bestCombo == 12)
        #expect(record.questsCompleted == 0)
        #expect(record.todayCount(on: morning, calendar: calendar) == 65)
        #expect(record.todayCount(on: nextDay, calendar: calendar) == 0)
    }

    @Test func storeKeepsOneRecordForThePlayer() {
        let store = PlayerRecordStore(defaults: emptyDefaults(), calendar: calendar)
        #expect(!store.hasStoredRecord)
        #expect(store.load() == .none)
        let recorded = store.recordCorrect(answer(combo: 4), quests: [twoNotes], now: morning)
        #expect(store.load() == recorded.record)
        #expect(store.load().bestCombo == 4)
        #expect(store.hasStoredRecord)
        #expect(store.questBoard(quests: [twoNotes], now: morning).statuses.map(\.progress) == [1])
    }

    @Test func unreadableStoredRecordReadsAsNone() {
        let defaults = emptyDefaults()
        defaults.set(Data("not json".utf8), forKey: PlayerRecordStore.userDefaultsKey)
        #expect(PlayerRecordStore(defaults: defaults).load() == .none)
        #expect(defaults.data(forKey: PlayerRecordStore.userDefaultsKey + StoredJSON.unreadableSuffix) == Data("not json".utf8))
    }

    @Test func storeRebuildsOnceFromHistoryAndTheOldPerInstrumentAchievements() throws {
        let defaults = emptyDefaults()
        let history = DailyHistoryStore(defaults: defaults, calendar: calendar)
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        for _ in 0..<3 { history.recordCorrect(for: Instruments.bass, now: morning, reactionTime: 1, masteredCount: 0) }
        defaults.set(
            try JSONSerialization.data(withJSONObject: ["bestStreak": 17, "bestDayCount": 3, "currentDayCount": 0]),
            forKey: PlayerRecordStore.legacyAchievementKeyPrefix + "bass.tapping"
        )
        let store = PlayerRecordStore(defaults: defaults, calendar: calendar)
        store.bringUpToDate(instruments: Instruments.all, dailyHistoryStore: history, progressRepository: repository, path: .learningOnly, now: morning)
        #expect(store.load().totalCorrect == 3)
        #expect(store.load().bestCombo == 17)
        #expect(store.load().practiceDayCount == 1)
        #expect(store.todayCount(now: morning) == 3)
        history.recordCorrect(for: Instruments.bass, now: morning, reactionTime: 1, masteredCount: 0)
        store.bringUpToDate(instruments: Instruments.all, dailyHistoryStore: history, progressRepository: repository, path: .learningOnly, now: morning)
        #expect(store.load().totalCorrect == 3)
    }

    @Test func storedMasteryOfAnEarlierBuildEarnsItsBeltsTrophiesAndPathWithoutAnyPractice() {
        let defaults = emptyDefaults()
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        let mastered = Dictionary(uniqueKeysWithValues: Instruments.bass.drillUniverse.map {
            ($0, ItemStats(box: DrillTuning.maxBox, attempts: 9, correct: 9, lastReactionTime: 1, lastSeenAt: morning))
        })
        repository.save(mastered, for: Instruments.bass)
        let store = PlayerRecordStore(defaults: defaults, calendar: calendar)
        store.bringUpToDate(
            instruments: Instruments.all,
            dailyHistoryStore: DailyHistoryStore(defaults: defaults, calendar: calendar),
            progressRepository: repository,
            path: .learningOnly,
            now: morning
        )
        let record = store.load()
        #expect(record.bestBelt == .black)
        #expect(record.blackBeltInstrumentIDs == ["bass"])
        #expect(record.finishedPathInstrumentIDs == ["bass"])
        #expect(record.masteredStringCount == Instruments.bass.stringCount)
        #expect(Achievements.fourStringsMastered.isEarned(in: record))
        #expect(CollectionAccess(record: record, pathStars: 0, bonusStars: 0, isPro: false).isUnlocked(Cosmetics.explorerHat))
    }

    @Test func aNewPlayerIsStoredWithNothingButTheNoteThatNoTrophyBoardIsKept() {
        let defaults = emptyDefaults()
        let store = PlayerRecordStore(defaults: defaults, calendar: calendar)
        store.bringUpToDate(
            instruments: Instruments.all,
            dailyHistoryStore: DailyHistoryStore(defaults: defaults, calendar: calendar),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults),
            path: .learningOnly,
            now: morning
        )
        var untouchedButSettled = PlayerRecord.none
        untouchedButSettled.boardIDsKeptFromTrophies = []
        #expect(store.load() == untouchedButSettled)
    }
}

struct QuestTests {
    private let calendar = Calendar(identifier: .gregorian)

    @Test func everyDayOffersThreeQuestsOneFromEachPool() {
        for dayNumber in -3..<60 {
            let quests = QuestCatalogue.dailyQuests(dayNumber: dayNumber)
            #expect(quests.count == QuestCatalogue.questsPerDay)
            #expect(QuestCatalogue.volumePool.contains(quests[0]))
            #expect(QuestCatalogue.speedPool.contains(quests[1]))
            #expect(QuestCatalogue.breadthPool.contains(quests[2]))
        }
    }

    @Test func theSameDayAlwaysOffersTheSameQuestsAndDaysDiffer() {
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        #expect(QuestCatalogue.dailyQuests(on: day, calendar: calendar) == QuestCatalogue.dailyQuests(on: day.addingTimeInterval(3600), calendar: calendar))
        let offered = Set((0..<30).map { QuestCatalogue.dailyQuests(dayNumber: $0).map(\.id) })
        #expect(offered.count > 3)
    }

    @Test func everyQuestCanBeFinishedOnAFourStringInstrumentWithinTwelveNotes() {
        for quest in QuestCatalogue.volumePool + QuestCatalogue.speedPool + QuestCatalogue.breadthPool {
            switch quest.measure {
            case .differentStrings: #expect(quest.goal <= Instruments.ukulele.stringCount)
            case .differentNotes: #expect(quest.goal <= NoteName.allCases.count)
            case .correctAnswers, .bestCombo, .fastAnswers: #expect(quest.goal > 0)
            }
        }
    }

    @Test func questIdsAreDistinct() {
        let ids = (QuestCatalogue.volumePool + QuestCatalogue.speedPool + QuestCatalogue.breadthPool).map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func progressIsCappedAtTheGoal() {
        let quest = QuestCatalogue.speedPool[0]
        let activity = QuestActivity(correctCount: 0, bestCombo: quest.goal + 5, fastAnswers: 0, strings: [], noteNames: [])
        #expect(quest.progress(in: activity) == quest.goal)
        #expect(quest.isComplete(in: activity))
    }

    @Test func everyThreeQuestsOpenAGiftAndTheGiftsNeverRunOut() {
        #expect(Gifts.opened(questsCompleted: 0) == 0)
        #expect(Gifts.opened(questsCompleted: 2) == 0)
        #expect(Gifts.opened(questsCompleted: 3) == 1)
        #expect(Gifts.opened(questsCompleted: 7) == 2)
        #expect(Gifts.questsTowardsNext(questsCompleted: 7) == 1)
        #expect(Gifts.opened(questsCompleted: 3000) == 1000)
        #expect(Gifts.questsTowardsNext(questsCompleted: 3000) == 0)
    }

    @Test func giftsHoldOutfitsFirstAndAGoldenFeatherEachAfterThat() {
        #expect(Gifts.contents(ofGift: 1) == .outfit(Cosmetics.tealFeathers))
        #expect(Gifts.contents(ofGift: Gifts.outfitCount) == Cosmetics.gift(number: Gifts.outfitCount).map(GiftContents.outfit))
        #expect(Gifts.contents(ofGift: Gifts.outfitCount + 1) == .goldenFeather(number: 1))
        #expect(Gifts.contents(ofGift: Gifts.outfitCount + 40) == .goldenFeather(number: 40))
        #expect(Gifts.goldenFeathers(giftsOpened: Gifts.outfitCount) == 0)
        #expect(Gifts.goldenFeathers(giftsOpened: Gifts.outfitCount + 40) == 40)
    }

    @Test func boardShowsTodaysProgressAndTheNextGift() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let quest = Quest(id: "two", title: "Two", detail: "", goal: 2, measure: .correctAnswers)
        var record = PlayerRecord.none
        record.questsCompleted = 4
        let answer = CorrectAnswer(
            key: DrillItemKey(noteName: .c, string: 1),
            combo: 1,
            isFast: true,
            standing: InstrumentStanding(instrumentID: "guitar", belt: .white, masteredNoteCount: 0, masteredStringCount: 0, hasFinishedPath: false),
            reactionTime: 1
        )
        record = record.recording(answer, quests: [quest], now: now, calendar: calendar).record
        let board = DailyQuestBoard(record: record, quests: [quest], now: now, calendar: calendar)
        #expect(board.statuses == [QuestStatus(quest: quest, progress: 1)])
        #expect(board.completedCount == 0)
        #expect(board.questsTowardsNextGift == 1)
        #expect(board.nextGift == .outfit(Cosmetics.daisy))
    }
}

struct FarGoalTests {
    @Test func everyFarGoalDressesRiffWithExactlyOneOutfitAndNoneNeedsPro() {
        #expect(Set(FarGoals.all.map(\.id)).count == FarGoals.all.count)
        for goal in FarGoals.all {
            let outfits = Cosmetics.all.filter { $0.unlock == .farGoal(goal.id) }
            #expect(outfits.count == 1, "\(goal.id)")
            #expect(outfits.allSatisfy { CosmeticSlot.companionWardrobe.contains($0.slot) })
        }
    }

    @Test func farGoalsLieBeyondEveryTrophyOfTheSameKind() {
        let furthestNotesTrophy = Achievements.trophies(in: .volume).map(\.goal).max() ?? 0
        let furthestDaysTrophy = Achievements.trophies(in: .days).map(\.goal).max() ?? 0
        #expect(FarGoals.all.filter { $0.track == .notes }.allSatisfy { $0.goal > furthestNotesTrophy })
        #expect(FarGoals.all.filter { $0.track == .days }.allSatisfy { $0.goal > furthestDaysTrophy })
    }

    @Test func aPlayerWithAYearOfDailyPracticeStillHasFarGoalsLeft() {
        var record = PlayerRecord.none
        record.practiceDayCount = 365
        record.totalCorrect = 365 * 60
        record.questsCompleted = 365 * 3
        record.blackBeltInstrumentIDs = ["guitar"]
        record.finishedPathInstrumentIDs = ["guitar"]
        let left = FarGoals.all.filter { !$0.isReached(in: record) }
        #expect(left.contains(FarGoals.fiftyThousandNotes))
        #expect(left.contains(FarGoals.twoBlackBelts))
        #expect(FarGoals.nearest(in: record) != nil)
    }

    @Test func eachTrackOffersItsNextUnreachedGoalInOrder() {
        var record = PlayerRecord.none
        #expect(FarGoals.next(on: .notes, in: record) == FarGoals.tenThousandNotes)
        record.totalCorrect = 26_000
        #expect(FarGoals.next(on: .notes, in: record) == FarGoals.fiftyThousandNotes)
        record.totalCorrect = 100_000
        #expect(FarGoals.next(on: .notes, in: record) == nil)
        #expect(FarGoals.hundredThousandNotes.reached(in: record) == 100_000)
    }

    @Test func theNearestFarGoalIsTheOneWithTheLargestShareDone() {
        var record = PlayerRecord.none
        record.totalCorrect = 2_000
        record.practiceDayCount = 150
        #expect(FarGoals.nearest(in: record) == FarGoals.twoHundredDays)
    }

    @Test func goldenFeathersCountGiftsOpenedAfterTheOutfitsRanOut() {
        var record = PlayerRecord.none
        record.questsCompleted = (Gifts.outfitCount + 50) * Gifts.questsPerGift
        #expect(record.goldenFeatherCount == 50)
        #expect(FarGoals.fiftyGoldenFeathers.isReached(in: record))
        #expect(CollectionAccess(record: record, pathStars: 0, bonusStars: 0, isPro: false).isUnlocked(Cosmetics.medal))
    }
}
