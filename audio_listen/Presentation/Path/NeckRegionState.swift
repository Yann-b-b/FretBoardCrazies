enum NeckRegionState: Equatable {
    case lit
    case open
    case fogged
}

extension PathProgress {
    func neckState(of stage: PathStage) -> NeckRegionState {
        if isComplete(stage) { return .lit }
        if status(of: stage) != .locked || isInsideAPassedBoss(stage) { return .open }
        return .fogged
    }

    private func isInsideAPassedBoss(_ stage: PathStage) -> Bool {
        stages.contains { boss in
            boss.kind == .boss && boss.id != stage.id && isComplete(boss) && Set(boss.items).isSuperset(of: stage.items)
        }
    }
}
