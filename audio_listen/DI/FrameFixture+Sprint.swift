#if DEBUG
import Foundation

extension FrameFixture {
    struct Sprint: Decodable {
        let secondsLeft: Int
        let correctCount: Int
        let best: Int
    }

    var startingSprintRun: SprintRun? {
        sprint.map { sprint in
            SprintRun(
                startedAt: Self.referenceDate.addingTimeInterval(TimeInterval(sprint.secondsLeft) - SprintRun.seconds),
                correctCount: sprint.correctCount
            )
        }
    }

    func seedSprintBest(for instrument: Instrument, stats: [DrillItemKey: ItemStats]) {
        guard let sprint, sprint.best > 0 else { return }
        guard let stageTheFixtureSprints = pathProgressBuilder.progress(for: instrument, stats: stats).currentStage else {
            fatalError("A sprint fixture needs a Path with a stage still to finish")
        }
        _ = SprintBestStore().record(score: sprint.best, forStage: stageTheFixtureSprints.id, medium: .touch, instrument: instrument)
    }
}
#endif
