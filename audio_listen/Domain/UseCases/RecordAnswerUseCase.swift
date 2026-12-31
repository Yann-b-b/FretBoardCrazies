import Foundation

struct PlayerStanding: Equatable {
    let beltRank: BeltRank
    let todayCount: Int
    let dayStreak: Int
    let questBoard: DailyQuestBoard
}

struct CorrectAnswerOutcome: Equatable {
    let combo: Int
    let standing: PlayerStanding
    let recorded: RecordedAnswer
}

struct RecordAnswerUseCase {
    private let instrument: Instrument
    private let updateStats: UpdateItemStatsUseCase
    private let progressRepository: DrillProgressRepositoryProtocol
    private let dailyHistory: DailyHistoryRecording
    private let playerRecord: PlayerRecordKeeping
    private let questsForDay: (Date) -> [Quest]
    private let sprint: SprintProgress?
    private let path: PathProgressBuilder

    init(
        instrument: Instrument,
        updateStats: UpdateItemStatsUseCase,
        progressRepository: DrillProgressRepositoryProtocol,
        dailyHistory: DailyHistoryRecording,
        playerRecord: PlayerRecordKeeping,
        questsForDay: @escaping (Date) -> [Quest],
        sprint: SprintProgress?,
        path: PathProgressBuilder
    ) {
        self.instrument = instrument
        self.updateStats = updateStats
        self.progressRepository = progressRepository
        self.dailyHistory = dailyHistory
        self.playerRecord = playerRecord
        self.questsForDay = questsForDay
        self.sprint = sprint
        self.path = path
    }

    func standing(now: Date) -> PlayerStanding {
        PlayerStanding(
            beltRank: beltRank(for: progressRepository.loadAll(for: instrument)),
            todayCount: playerRecord.todayCount(now: now),
            dayStreak: playerRecord.dayStreak(now: now),
            questBoard: playerRecord.questBoard(quests: questsForDay(now), now: now)
        )
    }

    func recordCorrect(for prompt: DrillPrompt, reactionTime: TimeInterval, comboBefore: Int, afterAWrongTap: Bool, answeredBy medium: SprintMedium, now: Date) -> CorrectAnswerOutcome {
        let updateStats = UpdateItemStatsUseCase(maxBox: updateStats.maxBox, fastReactionSeconds: medium.fastAnswerSeconds)
        let isFast = !afterAWrongTap && reactionTime <= medium.fastAnswerSeconds
        let combo = isFast ? comboBefore + 1 : 0
        var all = progressRepository.loadAll(for: instrument)
        let current = all[prompt.itemKey] ?? ItemStats.unseen(at: now)
        all[prompt.itemKey] = afterAWrongTap
            ? updateStats.applyCorrectAfterAWrongTry(to: current, reactionTime: reactionTime, now: now)
            : updateStats.applyCorrect(to: current, reactionTime: reactionTime, now: now)
        progressRepository.save(all, for: instrument)
        let mastered = all.values.count { $0.box >= DrillTuning.maxBox }
        dailyHistory.recordCorrect(for: instrument, now: now, reactionTime: reactionTime, masteredCount: mastered)
        let answer = CorrectAnswer(
            key: prompt.itemKey,
            combo: combo,
            isFast: isFast,
            standing: InstrumentStanding.from(stats: all, instrument: instrument, path: path),
            reactionTime: reactionTime
        )
        let quests = questsForDay(now)
        let recorded = playerRecord.recordCorrect(answer, quests: quests, now: now)
        if !afterAWrongTap { sprint?.recordCorrect(now: now) }
        return CorrectAnswerOutcome(
            combo: combo,
            standing: PlayerStanding(
                beltRank: beltRank(for: all),
                todayCount: recorded.record.todayCount(on: now, calendar: .current),
                dayStreak: playerRecord.dayStreak(now: now),
                questBoard: playerRecord.questBoard(quests: quests, now: now)
            ),
            recorded: recorded
        )
    }

    func recordWrongTap(now: Date) {
        playerRecord.recordMiss(now: now)
    }

    private func beltRank(for stats: [DrillItemKey: ItemStats]) -> BeltRank {
        BeltRank.from(stats: stats, maxBox: DrillTuning.maxBox, universeSize: DrillTuning.universeSize(for: instrument))
    }
}
