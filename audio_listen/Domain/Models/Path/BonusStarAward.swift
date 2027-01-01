struct BonusStarAward: Equatable {
    let stars: Int
    let bestStars: Int
    let isNewBest: Bool
    let feathersJustUnlocked: [Cosmetic]
}

struct RightFirstTimeResult: Equatable {
    let rightFirstTime: Int
    let questionCount: Int
    let award: BonusStarAward
}

extension BonusStarKeeping {
    func award(_ stars: Int, forStop stopID: String, mode: PathBonusMode, instrument: Instrument) -> BonusStarAward {
        let earlierBest = self.stars(forStop: stopID, instrument: instrument)[mode] ?? 0
        let totalBefore = totalStars()
        let isNewBest = record(stars: stars, forStop: stopID, mode: mode, instrument: instrument)
        return BonusStarAward(
            stars: stars,
            bestStars: max(earlierBest, stars),
            isNewBest: isNewBest,
            feathersJustUnlocked: Cosmetics.unlocked(byBonusStarsRisingFrom: totalBefore, to: totalStars())
        )
    }
}
