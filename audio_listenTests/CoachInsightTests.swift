import Foundation
import Testing
@testable import audio_listen

struct CoachInsightTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let calendar = Calendar(identifier: .gregorian)

    private func key(_ name: NoteName, _ string: Int) -> DrillItemKey {
        DrillItemKey(noteName: name, string: string)
    }

    private func stats(box: Int, attempts: Int = 3, reaction: TimeInterval? = 1) -> ItemStats {
        ItemStats(box: box, attempts: attempts, correct: reaction == nil ? 0 : 1, lastReactionTime: reaction, lastSeenAt: now)
    }

    @Test func weakSpotsRankLowestBoxThenSlowestReaction() {
        let universe = [key(.c, 1), key(.d, 1), key(.e, 1), key(.f, 1)]
        let all = [
            key(.c, 1): stats(box: 2, reaction: 1.0),
            key(.d, 1): stats(box: 1, reaction: 1.5),
            key(.e, 1): stats(box: 1, reaction: 2.5),
            key(.f, 1): stats(box: 1, reaction: nil)
        ]
        #expect(WeakSpots.items(stats: all, universe: universe, maxBox: 4) == [key(.f, 1), key(.e, 1), key(.d, 1), key(.c, 1)])
    }

    @Test func weakSpotsLeaveOutUnseenAndMasteredItems() {
        let universe = [key(.c, 1), key(.d, 1), key(.e, 1)]
        let all = [key(.c, 1): stats(box: 4), key(.d, 1): stats(box: 0, attempts: 0, reaction: nil), key(.e, 1): stats(box: 3)]
        #expect(WeakSpots.items(stats: all, universe: universe, maxBox: 4) == [key(.e, 1)])
    }

    @Test func weakSpotsIgnoreItemsOutsideTheUniverseAndStopAtTheLimit() {
        let universe = NoteName.allCases.map { key($0, 1) }
        var all = Dictionary(uniqueKeysWithValues: universe.map { ($0, stats(box: 1)) })
        all[key(.c, 9)] = stats(box: 0)
        let items = WeakSpots.items(stats: all, universe: universe, maxBox: 4)
        #expect(items.count == WeakSpots.limit)
        #expect(!items.contains(key(.c, 9)))
    }

    @Test func weakSpotsNeverIncludeANoteThePlayerHasNotMet() {
        let universe = Instruments.guitar.drillUniverse
        let met = Array(universe.prefix(3))
        let all = Dictionary(uniqueKeysWithValues: met.map { ($0, stats(box: 1)) })
        let items = WeakSpots.items(stats: all, universe: universe, maxBox: 4)
        #expect(Set(items) == Set(met))
        #expect(WeakSpots.items(stats: [:], universe: universe, maxBox: 4).isEmpty)
    }

    @Test func breakdownCountsMasteredNotesAndAveragesReactionPerString() {
        let universe = [key(.c, 1), key(.d, 1), key(.c, 2), key(.d, 2)]
        let all = [
            key(.c, 1): stats(box: 4, reaction: 1.0),
            key(.d, 1): stats(box: 2, reaction: 2.0),
            key(.c, 2): stats(box: 0, attempts: 2, reaction: nil)
        ]
        let rows = MasteryBreakdown.byString(stats: all, universe: universe, stringCount: 2, maxBox: 4)
        #expect(rows == [
            MasteryShare(id: 1, mastered: 1, total: 2, averageReaction: 1.5),
            MasteryShare(id: 2, mastered: 0, total: 2, averageReaction: nil)
        ])
        #expect(rows[0].fraction == 0.5)
    }

    @Test func breakdownByNoteCountsEachNoteAcrossStrings() {
        let universe = [key(.c, 1), key(.d, 1), key(.c, 2), key(.d, 2)]
        let all = [key(.c, 1): stats(box: 4, reaction: 1.0), key(.c, 2): stats(box: 4, reaction: 2.0), key(.d, 1): stats(box: 4, reaction: 3.0)]
        let rows = MasteryBreakdown.byNote(stats: all, universe: universe, maxBox: 4)
        #expect(rows.count == NoteName.allCases.count)
        #expect(rows[NoteName.c.rawValue] == MasteryShare(id: NoteName.c.rawValue, mastered: 2, total: 2, averageReaction: 1.5))
        #expect(rows[NoteName.d.rawValue] == MasteryShare(id: NoteName.d.rawValue, mastered: 1, total: 2, averageReaction: 3.0))
        #expect(rows[NoteName.e.rawValue].total == 0)
        #expect(!rows[NoteName.e.rawValue].isComplete)
    }

    @Test func aStringCountsAsMasteredOnlyWhenEveryNoteOnItIs() {
        let universe = [key(.c, 1), key(.d, 1), key(.c, 2), key(.d, 2)]
        var all = [key(.c, 1): stats(box: 4), key(.d, 1): stats(box: 4), key(.c, 2): stats(box: 4)]
        #expect(MasteryBreakdown.masteredStringCount(stats: all, universe: universe, stringCount: 2, maxBox: 4) == 1)
        all[key(.d, 2)] = stats(box: 4)
        #expect(MasteryBreakdown.masteredStringCount(stats: all, universe: universe, stringCount: 2, maxBox: 4) == 2)
    }

    private func seen(daysAgo: Int, box: Int = 2, attempts: Int = 3) -> ItemStats {
        ItemStats(box: box, attempts: attempts, correct: 1, lastReactionTime: 1, lastSeenAt: calendar.date(byAdding: .day, value: -daysAgo, to: now)!)
    }

    @Test func rustyNotesAreMetNotesNotPlayedForAWeekOldestFirst() {
        let universe = [key(.c, 1), key(.d, 1), key(.e, 1), key(.f, 1), key(.g, 1)]
        let all = [
            key(.c, 1): seen(daysAgo: 8),
            key(.d, 1): seen(daysAgo: 30, box: 4),
            key(.e, 1): seen(daysAgo: 6),
            key(.f, 1): seen(daysAgo: 40, attempts: 0),
            key(.a, 9): seen(daysAgo: 90)
        ]
        #expect(RustyNotes.items(stats: all, universe: universe, now: now, calendar: calendar) == [key(.d, 1), key(.c, 1)])
    }

    @Test func rustyNotesStopAtTheLimitAndAreEmptyForANewPlayer() {
        let universe = NoteName.allCases.map { key($0, 1) }
        let all = Dictionary(uniqueKeysWithValues: universe.map { ($0, seen(daysAgo: 10)) })
        #expect(RustyNotes.items(stats: all, universe: universe, now: now, calendar: calendar).count == RustyNotes.limit)
        #expect(RustyNotes.items(stats: [:], universe: universe, now: now, calendar: calendar).isEmpty)
    }

    private func day(_ daysAgo: Int, reps: Int, reactionSum: Double, mastered: Int) -> DailyRecord {
        let dayStart = calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now))!
        return DailyRecord(dayStart: dayStart, reps: reps, reactionSum: reactionSum, reactionCount: reps, masteredSnapshot: mastered)
    }

    @Test func weeklyReportComparesTheLastSevenDaysWithTheSevenBefore() {
        let history = [
            day(20, reps: 99, reactionSum: 99, mastered: 1),
            day(13, reps: 10, reactionSum: 20, mastered: 4),
            day(7, reps: 30, reactionSum: 60, mastered: 6),
            day(6, reps: 20, reactionSum: 30, mastered: 8),
            day(0, reps: 40, reactionSum: 60, mastered: 11)
        ]
        let report = WeeklyReport(history: history, now: now, calendar: calendar)
        #expect(report.thisWeek == WeekSummary(records: [history[3], history[4]]))
        #expect(report.thisWeek.notes == 60)
        #expect(report.thisWeek.daysPractised == 2)
        #expect(report.thisWeek.averageReaction == 1.5)
        #expect(report.lastWeek.notes == 40)
        #expect(report.lastWeek.averageReaction == 2.0)
        #expect(report.notesChange == 20)
        #expect(report.reactionChange == -0.5)
        #expect(report.newlyMastered == 5)
    }

    @Test func weeklyReportOfAnEmptyHistoryIsAllZeroWithNoComparison() {
        let report = WeeklyReport(history: [], now: now, calendar: calendar)
        #expect(report.thisWeek.notes == 0)
        #expect(report.thisWeek.averageReaction == nil)
        #expect(report.reactionChange == nil)
        #expect(report.newlyMastered == 0)
    }

    @Test func coachTipPointsAtTheStringWithTheSmallestMasteredShare() {
        let shares = [
            MasteryShare(id: 1, mastered: 12, total: 12, averageReaction: 1),
            MasteryShare(id: 2, mastered: 3, total: 12, averageReaction: 1),
            MasteryShare(id: 3, mastered: 3, total: 12, averageReaction: 1),
            MasteryShare(id: 4, mastered: 9, total: 12, averageReaction: 1)
        ]
        let played = [key(.c, 1): stats(box: 1)]
        #expect(CoachTip.tip(stats: played, strings: shares) == .weakestString(string: 2, mastered: 3, total: 12))
        #expect(CoachTip.tip(stats: [:], strings: shares) == .startDrilling)
        #expect(CoachTip.tip(stats: played, strings: [shares[0]]) == .everythingMastered)
    }

    @Test func freeTrendShowsOnlyTheLastSevenDays() {
        let today = calendar.startOfDay(for: now)
        let history = (0..<20).reversed().map { daysAgo in
            DailyRecord(dayStart: calendar.date(byAdding: .day, value: -daysAgo, to: today)!, reps: daysAgo, reactionSum: 0, reactionCount: 0, masteredSnapshot: 0)
        }
        let free = TrendWindow.visible(history, isSubscribed: false, now: now, calendar: calendar)
        #expect(free.map(\.reps) == [6, 5, 4, 3, 2, 1, 0])
        #expect(TrendWindow.visible(history, isSubscribed: true, now: now, calendar: calendar) == history)
        #expect(TrendWindow.hiddenDayCount(history, isSubscribed: false, now: now, calendar: calendar) == 13)
    }

    @Test func promptsCanBeLimitedToChosenItems() {
        let only: Set<DrillItemKey> = [key(.g, 6), key(.a, 5)]
        let useCase = SelectNextPromptUseCase(nameNoteProbability: 0)
        var roll = 0.0
        for _ in 0..<40 {
            roll = (roll + 0.137).truncatingRemainder(dividingBy: 1)
            let fixedRoll = roll
            let prompt = useCase.next(
                allowedStrings: Set(1...6),
                allowedNoteNames: Set(NoteName.allCases),
                maxFretInclusive: 11,
                onlyItems: only,
                stats: [:],
                now: now,
                randomUnit: { fixedRoll }
            )
            #expect(prompt.map { only.contains($0.itemKey) } == true)
        }
    }

    @Test func limitingToItemsNobodyCanReachGivesNoPrompt() {
        let prompt = SelectNextPromptUseCase().next(
            allowedStrings: [6],
            allowedNoteNames: Set(NoteName.allCases),
            maxFretInclusive: 11,
            onlyItems: [key(.c, 9)],
            stats: [:],
            now: now,
            randomUnit: { 0 }
        )
        #expect(prompt == nil)
    }
}
