import Combine
import Foundation

final class SprintProgress: ObservableObject {
    static let tickSeconds: TimeInterval = 0.2

    let stageID: Int
    let medium: SprintMedium
    @Published private(set) var run: SprintRun?
    @Published private(set) var secondsLeft = Int(SprintRun.seconds)
    @Published private(set) var result: SprintResult?

    private let instrument: Instrument
    private let bests: SprintBestKeeping

    init(stageID: Int, medium: SprintMedium, instrument: Instrument, bests: SprintBestKeeping, run: SprintRun?) {
        self.stageID = stageID
        self.medium = medium
        self.instrument = instrument
        self.bests = bests
        self.run = run
    }

    var correctCount: Int { run?.correctCount ?? 0 }
    var standing: SprintStanding { SprintStanding(secondsLeft: secondsLeft, correctCount: correctCount) }
    var best: Int { bests.best(forStage: stageID, medium: medium, instrument: instrument) }
    var hasPassed: Bool { correctCount >= medium.passScore }
    var isFinished: Bool { result != nil }

    func begin(now: Date) {
        if run == nil {
            run = SprintRun(startedAt: now, correctCount: 0)
        }
        finishIfOver(now: now)
    }

    @discardableResult
    func recordCorrect(now: Date) -> Bool {
        guard var counting = run, !isFinished, !counting.isOver(now: now) else { return false }
        counting.recordCorrect()
        run = counting
        return true
    }

    @discardableResult
    func finishIfOver(now: Date) -> Bool {
        guard let run else { return false }
        guard !isFinished else { return true }
        let wholeSecondsLeft = Int(run.remaining(now: now).rounded(.up))
        if secondsLeft != wholeSecondsLeft {
            secondsLeft = wholeSecondsLeft
        }
        guard run.isOver(now: now) else { return false }
        finish(now: now)
        return true
    }

    func finish(now: Date) {
        guard let run, !isFinished else { return }
        secondsLeft = 0
        let earlierBest = best
        let totalStarsBefore = bests.totalStars()
        let isNewBest = bests.record(score: run.correctCount, forStage: stageID, medium: medium, instrument: instrument)
        result = SprintResult(
            score: run.correctCount,
            best: max(earlierBest, run.correctCount),
            isNewBest: isNewBest,
            reachedTarget: hasPassed,
            endedEarly: !run.isOver(now: now),
            totalStarsBefore: totalStarsBefore,
            totalStars: bests.totalStars(),
            medium: medium
        )
    }
}
