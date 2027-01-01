struct PathLookedAt: Equatable {
    let instrumentID: String
    let currentStageIndexWhenChosen: Int?
    let stageIndex: Int
    let bonusStopID: String?
}

final class PathLookedAtMemory {
    var lookedAt: PathLookedAt?
}
