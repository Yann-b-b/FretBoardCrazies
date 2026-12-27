#if DEBUG
import Foundation

extension FrameFixture {
    struct PathOptions: Decodable {
        let unseenLessons: Bool
        let testedOutStageNumbers: [Int]
        let sprintBestsFromStageOne: [Int]
    }

    var pathProgressBuilder: PathProgressBuilder {
        PathProgressBuilder(sprintBests: SprintBestStore(), rule: ReleaseScope.pathPassRule)
    }

    func seedPath(for instrument: Instrument) {
        if path?.unseenLessons != true {
            let lessons = PathLessonStore()
            PathLessons.all.forEach { lessons.markSeen($0.id) }
        }
        let testedOut = Set(path?.testedOutStageNumbers ?? [])
        let bests = SprintBestStore()
        for stage in GuidedPath.stages(for: instrument) where testedOut.contains(stage.number) {
            _ = bests.record(score: SprintRun.target, forStage: stage.id, instrument: instrument)
        }
        for (stage, best) in zip(GuidedPath.stages(for: instrument), path?.sprintBestsFromStageOne ?? []) {
            _ = bests.record(score: best, forStage: stage.id, instrument: instrument)
        }
    }
}
#endif
