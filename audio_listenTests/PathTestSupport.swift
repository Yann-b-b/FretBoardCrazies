import Foundation
@testable import audio_listen

final class SprintBestsInTests: SprintBestKeeping {
    private var bests: [String: Int] = [:]

    func best(forStage stageID: Int, instrument: Instrument) -> Int {
        bests["\(instrument.id).\(stageID)"] ?? 0
    }

    @discardableResult
    func record(score: Int, forStage stageID: Int, instrument: Instrument) -> Bool {
        guard score > best(forStage: stageID, instrument: instrument) else { return false }
        bests["\(instrument.id).\(stageID)"] = score
        return true
    }

    func everyBest() -> [Int] { Array(bests.values) }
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
