protocol SprintBestKeeping {
    func best(forStage stageID: Int, instrument: Instrument) -> Int
    func record(score: Int, forStage stageID: Int, instrument: Instrument) -> Bool
}
