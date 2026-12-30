enum SprintReview {
    static let fewestReviewNotes = 3

    static func reviewCount(forStageOf noteCount: Int) -> Int {
        max(fewestReviewNotes, (noteCount + 1) / 2)
    }

    static func reviewItems(for stage: PathStage, in stages: [PathStage], stats: [DrillItemKey: ItemStats]) -> [DrillItemKey] {
        guard stage.kind == .region else { return [] }
        let ownItems = Set(stage.items)
        var seen = Set<DrillItemKey>()
        let earlierNewestFirst = stages
            .filter { $0.kind == .region && $0.index < stage.index }
            .reversed()
            .flatMap(\.items)
            .filter { !ownItems.contains($0) && seen.insert($0).inserted }
        let weakestFirst = earlierNewestFirst.enumerated().sorted { first, second in
            let firstBox = stats[first.element]?.box ?? 0
            let secondBox = stats[second.element]?.box ?? 0
            return firstBox == secondBox ? first.offset < second.offset : firstBox < secondBox
        }
        return weakestFirst.prefix(reviewCount(forStageOf: stage.items.count)).map(\.element)
    }
}
