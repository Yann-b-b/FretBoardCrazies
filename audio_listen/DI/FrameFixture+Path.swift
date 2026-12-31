#if DEBUG
import Foundation

extension FrameFixture {
    struct PathOptions: Decodable {
        let unseenLessons: Bool
        let opensOnNeck: Bool
        let testedOutStageNumbers: [Int]
        let sprintBestsFromStageOne: [Int]
        let earStarsAfterFirstBossByTappingThenSaying: [Int]
    }

    var pathProgressBuilder: PathProgressBuilder {
        PathProgressBuilder(sprintBests: SprintBestStore())
    }

    func seedPath(for instrument: Instrument) {
        if path?.unseenLessons != true {
            let lessons = PathLessonStore()
            lessons.markSeen(FindThemAllDemo.seenID(instrumentFamilyID: instrument.familyID))
            for stage in GuidedPath.stages(for: instrument) {
                lessons.markSeen(PathStageReason.seenID(ofStage: stage.id, instrumentFamilyID: instrument.familyID))
            }
        }
        if path?.opensOnNeck == true {
            UserDefaults.standard.set(PathMapStyle.neck.rawValue, forKey: GameSettingsKeys.pathMapStyle)
        }
        let testedOut = Set(path?.testedOutStageNumbers ?? [])
        let bests = SprintBestStore()
        for stage in GuidedPath.stages(for: instrument) where testedOut.contains(stage.number) {
            _ = bests.record(score: SprintMedium.touch.passScore, forStage: stage.id, medium: .touch, instrument: instrument)
        }
        for (stage, best) in zip(GuidedPath.stages(for: instrument), path?.sprintBestsFromStageOne ?? []) {
            _ = bests.record(score: best, forStage: stage.id, medium: .touch, instrument: instrument)
        }
        let bonusStops = GuidedPath.bonusStops(after: GuidedPath.stages(for: instrument), on: instrument)
        if let firstEarStop = bonusStops.first {
            for (mode, stars) in zip(firstEarStop.modes, path?.earStarsAfterFirstBossByTappingThenSaying ?? []) {
                _ = BonusStarStore().record(stars: stars, forStop: firstEarStop.id, mode: mode, instrument: instrument)
            }
        }
    }
}
#endif
