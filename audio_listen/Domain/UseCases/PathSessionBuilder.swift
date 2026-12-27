import Foundation

struct PathSession: Equatable {
    static let mostNewNotes = 3
    static let mostReviews = 5
    static let mostWeakSpots = 3

    let stage: PathStage?
    let newItems: [DrillItemKey]
    let stageItems: [DrillItemKey]
    let reviewItems: [DrillItemKey]
    let weakItems: [DrillItemKey]

    var items: [DrillItemKey] { newItems + stageItems + reviewItems + weakItems }
    var isEmpty: Bool { items.isEmpty }
}

enum PathSessionBuilder {
    static func sprint(for stage: PathStage) -> PathSession {
        PathSession(stage: stage, newItems: [], stageItems: stage.items, reviewItems: [], weakItems: [])
    }

    static func build(progress: PathProgress, stats: [DrillItemKey: ItemStats], universe: [DrillItemKey], now: Date) -> PathSession {
        let stage = progress.currentStage
        let isAttempted = { (key: DrillItemKey) in (stats[key]?.attempts ?? 0) > 0 }
        let newItems = Array((stage?.items ?? []).filter { !isAttempted($0) }.prefix(PathSession.mostNewNotes))
        let stageItems = (stage?.items ?? []).filter(isAttempted)
        var chosen = Set(newItems + stageItems)

        var seenEarlier = Set<DrillItemKey>()
        let earlierItems = progress.stages.prefix(stage?.index ?? progress.stages.count)
            .flatMap(\.items)
            .filter { seenEarlier.insert($0).inserted }
        let reviewItems = Array(
            ReviewSchedule.dueItems(stats: stats, universe: earlierItems, now: now)
                .filter { !chosen.contains($0) }
                .prefix(PathSession.mostReviews)
        )
        chosen.formUnion(reviewItems)

        let weakItems = Array(
            WeakSpots.items(stats: stats, universe: universe, maxBox: DrillTuning.maxBox, limit: universe.count)
                .filter { !chosen.contains($0) }
                .prefix(PathSession.mostWeakSpots)
        )
        return PathSession(stage: stage, newItems: newItems, stageItems: stageItems, reviewItems: reviewItems, weakItems: weakItems)
    }
}
