protocol BonusStarKeeping {
    func stars(forStop stopID: String, instrument: Instrument) -> [PathBonusMode: Int]
    func record(stars: Int, forStop stopID: String, mode: PathBonusMode, instrument: Instrument) -> Bool
    func totalStars() -> Int
}
