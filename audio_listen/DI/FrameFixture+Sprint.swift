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

    func seedSprintBests(for instrument: Instrument) {
        guard let sprint, sprint.best > 0 else { return }
        let store = SprintBestStore()
        for stage in GuidedPath.stages(for: instrument) {
            _ = store.record(score: sprint.best, forStage: stage.id, instrument: instrument)
        }
    }
}
#endif
