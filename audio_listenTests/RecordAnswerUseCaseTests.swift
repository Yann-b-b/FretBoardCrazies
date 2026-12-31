import Foundation
import Testing
@testable import audio_listen

struct RecordAnswerUseCaseTests {
    private let instrument = Instruments.guitar
    private let now = Date(timeIntervalSince1970: 1_780_000_000)
    private let prompt = DrillPrompt(direction: .findPosition, targetNote: Note(.e, octave: 2), string: 6)
    private let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!

    private var repository: UserDefaultsDrillProgressRepository {
        UserDefaultsDrillProgressRepository(defaults: defaults)
    }

    private var history: DailyHistoryStore {
        DailyHistoryStore(defaults: defaults, calendar: .current)
    }

    private var playerRecord: PlayerRecordStore {
        PlayerRecordStore(defaults: defaults, calendar: .current)
    }

    private func makeUseCase() -> RecordAnswerUseCase {
        RecordAnswerUseCase(
            instrument: instrument,
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: repository,
            dailyHistory: history,
            playerRecord: playerRecord,
            questsForDay: { _ in [] },
            sprint: nil,
            path: .learningOnly
        )
    }

    @Test func fastCorrectAnswerPromotesTheNoteAndExtendsTheCombo() {
        let outcome = makeUseCase().recordCorrect(for: prompt, reactionTime: 1.5, comboBefore: 2, afterAWrongTap: false, answeredBy: .touch, now: now)
        let stats = repository.loadAll(for: instrument)[prompt.itemKey]
        #expect(stats == ItemStats(box: 1, attempts: 1, correct: 1, lastReactionTime: 1.5, lastSeenAt: now, smoothedReactionTime: 1.5))
        #expect(outcome.combo == 3)
        #expect(outcome.recorded.record.bestCombo == 3)
    }

    @Test func aRightAnswerAfterAWrongTapKeepsTheBoxAndBreaksTheCombo() {
        let outcome = makeUseCase().recordCorrect(for: prompt, reactionTime: 1, comboBefore: 4, afterAWrongTap: true, answeredBy: .touch, now: now)
        let stats = repository.loadAll(for: instrument)[prompt.itemKey]
        #expect(stats?.box == 0)
        #expect(stats?.correct == 1)
        #expect(outcome.combo == 0)
        #expect(outcome.standing.todayCount == 1)
    }

    @Test func anAnswerAtTheThreeStarPaceOfItsMediumIsFast() {
        for medium in SprintMedium.allCases {
            let threeStarPace = 60 / Double(medium.starScores[2])
            #expect(threeStarPace <= medium.fastAnswerSeconds, "\(medium)")
        }
    }

    @Test func fourSecondsIsFastOnAnInstrumentAndSlowByTouch() {
        let played = makeUseCase().recordCorrect(for: prompt, reactionTime: 4, comboBefore: 2, afterAWrongTap: false, answeredBy: .instrument, now: now)
        #expect(played.combo == 3)
        #expect(repository.loadAll(for: instrument)[prompt.itemKey]?.box == 1)
        let tapped = makeUseCase().recordCorrect(for: prompt, reactionTime: 4, comboBefore: 2, afterAWrongTap: false, answeredBy: .touch, now: now)
        #expect(tapped.combo == 0)
        #expect(repository.loadAll(for: instrument)[prompt.itemKey]?.box == 1)
    }

    @Test func slowCorrectAnswerKeepsTheBoxAndBreaksTheCombo() {
        let slow = DrillTuning.fastReactionSeconds + 0.5
        let outcome = makeUseCase().recordCorrect(for: prompt, reactionTime: slow, comboBefore: 4, afterAWrongTap: false, answeredBy: .touch, now: now)
        let stats = repository.loadAll(for: instrument)[prompt.itemKey]
        #expect(stats?.box == 0)
        #expect(stats?.correct == 1)
        #expect(outcome.combo == 0)
    }

    @Test func correctAnswerCountsTowardsTodayInHistoryAndStanding() {
        let useCase = makeUseCase()
        #expect(useCase.standing(now: now).todayCount == 0)
        let outcome = useCase.recordCorrect(for: prompt, reactionTime: 1, comboBefore: 0, afterAWrongTap: false, answeredBy: .touch, now: now)
        #expect(outcome.standing.todayCount == 1)
        #expect(history.todayReps(for: instrument, now: now) == 1)
        #expect(playerRecord.load() == outcome.recorded.record)
        #expect(useCase.standing(now: now) == outcome.standing)
    }

    @Test func wrongTapCountsAsWrongAndLeavesTheNoteAlone() {
        let useCase = makeUseCase()
        _ = useCase.recordCorrect(for: prompt, reactionTime: 1, comboBefore: 0, afterAWrongTap: false, answeredBy: .touch, now: now)
        let statsBefore = repository.loadAll(for: instrument)[prompt.itemKey]
        useCase.recordWrongTap(now: now)
        #expect(repository.loadAll(for: instrument)[prompt.itemKey] == statsBefore)
        #expect(playerRecord.load().practice.wrong == 1)
    }

    @Test func correctAnswerStartsTheDayStreakAndTimesTheAnswer() {
        let useCase = makeUseCase()
        #expect(useCase.standing(now: now).dayStreak == 0)
        let outcome = useCase.recordCorrect(for: prompt, reactionTime: 1.5, comboBefore: 0, afterAWrongTap: false, answeredBy: .touch, now: now)
        #expect(outcome.standing.dayStreak == 1)
        #expect(useCase.standing(now: now).dayStreak == 1)
        #expect(playerRecord.load().practice == PracticeTally(correct: 1, wrong: 0, secondsPractised: 1.5, answerSeconds: 1.5, lastAnswerAt: now))
    }
}
