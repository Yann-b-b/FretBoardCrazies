import Foundation

struct PlayerStanding: Equatable {
    let beltRank: BeltRank
    let todayCount: Int
    let dayStreak: Int
    let questBoard: DailyQuestBoard
    let sessionTally: SessionTally?
}

struct CorrectAnswerOutcome: Equatable {
    let combo: Int
    let standing: PlayerStanding
    let recorded: RecordedAnswer
    let reachedSessionGoal: Int?
}

struct RecordAnswerUseCase {
    private let instrument: Instrument
    private let updateStats: UpdateItemStatsUseCase
    private let progressRepository: DrillProgressRepositoryProtocol
    private let dailyHistory: DailyHistoryRecording
    private let playerRecord: PlayerRecordKeeping
    private let questsForDay: (Date) -> [Quest]
    private let session: DrillSession?
    private let path: PathProgressBuilder

    init(
        instrument: Instrument,
        updateStats: UpdateItemStatsUseCase,
        progressRepository: DrillProgressRepositoryProtocol,
        dailyHistory: DailyHistoryRecording,
        playerRecord: PlayerRecordKeeping,
        questsForDay: @escaping (Date) -> [Quest],
        session: DrillSession?,
        path: PathProgressBuilder
    ) {
        self.instrument = instrument
        self.updateStats = updateStats
        self.progressRepository = progressRepository
        self.dailyHistory = dailyHistory
        self.playerRecord = playerRecord
        self.questsForDay = questsForDay
        self.session = session
        self.path = path
    }

    func standing(now: Date) -> PlayerStanding {
        PlayerStanding(
            beltRank: beltRank(for: progressRepository.loadAll(for: instrument)),
            todayCount: playerRecord.todayCount(now: now),
            dayStreak: playerRecord.dayStreak(now: now),
            questBoard: playerRecord.questBoard(quests: questsForDay(now), now: now),
            sessionTally: session?.countProgress?.tally
        )
    }

    func recordCorrect(for prompt: DrillPrompt, reactionTime: TimeInterval, comboBefore: Int, now: Date) -> CorrectAnswerOutcome {
        let isFast = reactionTime <= DrillTuning.fastReactionSeconds
        let combo = isFast ? comboBefore + 1 : 0
        var all = progressRepository.loadAll(for: instrument)
        let current = all[prompt.itemKey] ?? ItemStats.unseen(at: now)
        all[prompt.itemKey] = updateStats.applyCorrect(to: current, reactionTime: reactionTime, now: now)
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
        let reachedSessionGoal = session?.countProgress.flatMap { $0.recordCorrect() ? $0.tally.goal : nil }
        session?.sprintProgress?.recordCorrect(now: now)
        return CorrectAnswerOutcome(
            combo: combo,
            standing: PlayerStanding(
                beltRank: beltRank(for: all),
                todayCount: recorded.record.todayCount(on: now, calendar: .current),
                dayStreak: playerRecord.dayStreak(now: now),
                questBoard: playerRecord.questBoard(quests: quests, now: now),
                sessionTally: session?.countProgress?.tally
            ),
            recorded: recorded,
            reachedSessionGoal: reachedSessionGoal
        )
    }

    func recordWrongTap(now: Date) {
        playerRecord.recordMiss(now: now)
    }

    func recordMiss(for prompt: DrillPrompt, now: Date) {
        var all = progressRepository.loadAll(for: instrument)
        let current = all[prompt.itemKey] ?? ItemStats.unseen(at: now)
        all[prompt.itemKey] = updateStats.applyMiss(to: current, now: now)
        progressRepository.save(all, for: instrument)
        playerRecord.recordMiss(now: now)
    }

    private func beltRank(for stats: [DrillItemKey: ItemStats]) -> BeltRank {
        BeltRank.from(stats: stats, maxBox: DrillTuning.maxBox, universeSize: DrillTuning.universeSize(for: instrument))
    }
}
