protocol SprintBestKeeping {
    func bests(forStage stageID: Int, instrument: Instrument) -> [SprintMedium: Int]
    func record(score: Int, forStage stageID: Int, medium: SprintMedium, instrument: Instrument) -> Bool
    func totalStars() -> Int
}

extension SprintBestKeeping {
    func best(forStage stageID: Int, medium: SprintMedium, instrument: Instrument) -> Int {
        bests(forStage: stageID, instrument: instrument)[medium] ?? 0
    }
}
