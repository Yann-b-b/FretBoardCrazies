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

    private func answer(_ name: NoteName = .c, string: Int = 6, combo: Int = 1, isFast: Bool = true, belt: Belt = .white, masteredStrings: Int = 0) -> CorrectAnswer {
        CorrectAnswer(key: DrillItemKey(noteName: name, string: string), combo: combo, isFast: isFast, belt: belt, masteredStringCount: masteredStrings)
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

    @Test func recordIsRebuiltFromHistoriesOfEveryInstrument() {
        let day = calendar.startOfDay(for: morning)
        let dayBefore = calendar.date(byAdding: .day, value: -1, to: day)!
        let guitar = [
            DailyRecord(dayStart: dayBefore, reps: 30, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0),
            DailyRecord(dayStart: day, reps: 40, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0)
        ]
        let bass = [DailyRecord(dayStart: day, reps: 25, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0)]
        let record = PlayerRecord.rebuilt(fromHistories: [guitar, bass], bestCombo: 12, bestBelt: .orange, masteredStringCount: 1, calendar: calendar)
        #expect(record.totalCorrect == 95)
        #expect(record.bestDayCount == 65)
        #expect(record.practiceDayCount == 2)
        #expect(record.bestCombo == 12)
        #expect(record.bestBelt == .orange)
        #expect(record.masteredStringCount == 1)
        #expect(record.questsCompleted == 0)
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
        store.rebuildFromEarlierData(instruments: Instruments.all, dailyHistoryStore: history, progressRepository: repository)
        #expect(store.load().totalCorrect == 3)
        #expect(store.load().bestCombo == 17)
        #expect(store.load().practiceDayCount == 1)
        history.recordCorrect(for: Instruments.bass, now: morning, reactionTime: 1, masteredCount: 0)
        store.rebuildFromEarlierData(instruments: Instruments.all, dailyHistoryStore: history, progressRepository: repository)
        #expect(store.load().totalCorrect == 3)
    }

    @Test func aNewPlayerGetsNoRebuiltRecord() {
        let defaults = emptyDefaults()
        let store = PlayerRecordStore(defaults: defaults, calendar: calendar)
        store.rebuildFromEarlierData(
            instruments: Instruments.all,
            dailyHistoryStore: DailyHistoryStore(defaults: defaults, calendar: calendar),
            progressRepository: UserDefaultsDrillProgressRepository(defaults: defaults)
        )
        #expect(!store.hasStoredRecord)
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

    @Test func everyThreeQuestsOpenAGiftUntilTheGiftsRunOut() {
        #expect(Gifts.opened(questsCompleted: 0) == 0)
        #expect(Gifts.opened(questsCompleted: 2) == 0)
        #expect(Gifts.opened(questsCompleted: 3) == 1)
        #expect(Gifts.opened(questsCompleted: 7) == 2)
        #expect(Gifts.questsTowardsNext(questsCompleted: 7) == 1)
        #expect(Gifts.opened(questsCompleted: 1000) == Gifts.count)
        #expect(Gifts.questsTowardsNext(questsCompleted: 1000) == nil)
    }

    @Test func boardShowsTodaysProgressAndTheNextGift() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let quest = Quest(id: "two", title: "Two", detail: "", goal: 2, measure: .correctAnswers)
        var record = PlayerRecord.none
        record.questsCompleted = 4
        let answer = CorrectAnswer(key: DrillItemKey(noteName: .c, string: 1), combo: 1, isFast: true, belt: .white, masteredStringCount: 0)
        record = record.recording(answer, quests: [quest], now: now, calendar: calendar).record
        let board = DailyQuestBoard(record: record, quests: [quest], now: now, calendar: calendar)
        #expect(board.statuses == [QuestStatus(quest: quest, progress: 1)])
        #expect(board.completedCount == 0)
        #expect(board.questsTowardsNextGift == 1)
        #expect(board.nextGift == Cosmetics.gift(number: 2))
    }
}
