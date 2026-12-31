import Foundation
@testable import audio_listen

final class SprintBestsInTests: SprintBestKeeping {
    private var stored: [String: [SprintMedium: Int]] = [:]

    func bests(forStage stageID: Int, instrument: Instrument) -> [SprintMedium: Int] {
        stored["\(instrument.id).\(stageID)"] ?? [:]
    }

    @discardableResult
    func record(score: Int, forStage stageID: Int, medium: SprintMedium, instrument: Instrument) -> Bool {
        guard score > best(forStage: stageID, medium: medium, instrument: instrument) else { return false }
        stored["\(instrument.id).\(stageID)", default: [:]][medium] = score
        return true
    }

    func totalStars() -> Int {
        stored.values.reduce(0) { $0 + PathStars.total(forBests: $1) }
    }
}

extension SprintBestKeeping {
    @discardableResult
    func record(score: Int, forStage stageID: Int, instrument: Instrument) -> Bool {
        record(score: score, forStage: stageID, medium: .touch, instrument: instrument)
    }

    func best(forStage stageID: Int, instrument: Instrument) -> Int {
        best(forStage: stageID, medium: .touch, instrument: instrument)
    }
}

extension SprintProgress {
    convenience init(stageID: Int, instrument: Instrument, bests: SprintBestKeeping, run: SprintRun?) {
        self.init(stageID: stageID, medium: .touch, instrument: instrument, bests: bests, run: run)
    }
}

extension SprintResult {
    init(score: Int, best: Int, isNewBest: Bool, reachedTarget: Bool, endedEarly: Bool, totalStarsBefore: Int, totalStars: Int) {
        self.init(
            score: score,
            best: best,
            isNewBest: isNewBest,
            reachedTarget: reachedTarget,
            endedEarly: endedEarly,
            totalStarsBefore: totalStarsBefore,
            totalStars: totalStars,
            medium: .touch
        )
    }
}

extension PathProgress {
    init(stages: [PathStage], stats: [DrillItemKey: ItemStats], touchSprintBests: [Int: Int]) {
        self.init(stages: stages, stats: stats, sprintBests: touchSprintBests.mapValues { [.touch: $0] })
    }

    func sprintBest(of stage: PathStage) -> Int { sprintBest(of: stage, in: .touch) }
    func stars(of stage: PathStage) -> Int { stars(of: stage, in: .touch) }
}

enum TouchSprint {
    static let passScore = SprintMedium.touch.passScore
}

final class PathLessonsInTests: PathLessonKeeping {
    private(set) var seen: Set<String>

    init(seen: Set<String> = []) {
        self.seen = seen
    }

    func seenIDs() -> Set<String> { seen }

    func markSeen(_ id: String) {
        seen.insert(id)
    }
}

extension PathProgressBuilder {
    static var learningOnly: PathProgressBuilder {
        PathProgressBuilder(sprintBests: SprintBestsInTests())
    }
}

final class BonusStarsInTests: BonusStarKeeping {
    private var starsByStopID: [String: [PathBonusMode: Int]] = [:]

    func stars(forStop stopID: String, instrument: Instrument) -> [PathBonusMode: Int] {
        starsByStopID[stopID] ?? [:]
    }

    func record(stars: Int, forStop stopID: String, mode: PathBonusMode, instrument: Instrument) -> Bool {
        guard stars > (starsByStopID[stopID]?[mode] ?? 0) else { return false }
        starsByStopID[stopID, default: [:]][mode] = stars
        return true
    }

    func totalStars() -> Int {
        starsByStopID.values.reduce(0) { $0 + $1.values.reduce(0, +) }
    }
}
