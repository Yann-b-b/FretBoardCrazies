import Foundation

struct PathChapter: Equatable {
    let title: String
    let shortTitle: String
}

enum PathStageKind: Equatable {
    case region
    case boss
}

enum PathPassRule: String {
    case learnThenStars
    case sprintOnly
    case either
}

enum PathStageIdentity {
    static let rootsFirstOrderOffset = 1000

    static func id(ofRootsFirstStage number: Int) -> Int {
        rootsFirstOrderOffset + number
    }
}

struct PathStage: Identifiable, Equatable {
    let id: Int
    let index: Int
    let chapter: PathChapter
    let kind: PathStageKind
    let strings: [Int]
    let items: [DrillItemKey]
    let positions: [FretPosition]
    let label: String?
    let reason: PathStageReason?
    let asksInOrder: Bool

    var number: Int { index + 1 }
}

enum PathStars {
    static let scores = [SprintRun.target / 3, SprintRun.target * 2 / 3, SprintRun.target]

    static func stars(forBest best: Int) -> Int {
        scores.count { best >= $0 }
    }
}

enum GuidedPath {
    static func stages(for instrument: Instrument) -> [PathStage] {
        let family = Instruments.all.first { $0.id == instrument.familyID } ?? instrument
        let isInTheTuningTheOrderWasWrittenFor = instrument.strings == family.strings
        let universe = Set(instrument.drillUniverse)
        return PathOrders.plans(for: family).enumerated().map { index, plan in
            let placed = plan.positions.compactMap { position -> (position: FretPosition, item: DrillItemKey)? in
                guard let name = instrument.note(at: position.string, fret: position.fret)?.name else { return nil }
                let item = DrillItemKey(noteName: name, string: position.string)
                return universe.contains(item) ? (position, item) : nil
            }
            var seenItems = Set<DrillItemKey>()
            var seenStrings = Set<Int>()
            return PathStage(
                id: plan.id,
                index: index,
                chapter: plan.chapter,
                kind: plan.kind,
                strings: placed.map(\.position.string).filter { seenStrings.insert($0).inserted },
                items: placed.map(\.item).filter { seenItems.insert($0).inserted },
                positions: placed.map(\.position),
                label: isInTheTuningTheOrderWasWrittenFor || plan.kind == .region ? plan.label : nil,
                reason: isInTheTuningTheOrderWasWrittenFor ? plan.reason : nil,
                asksInOrder: plan.asksInOrder
            )
        }
    }
}

enum PathStageStatus: Equatable {
    case complete
    case current
    case open
    case locked
}

struct PathProgress: Equatable {
    static let learnedBox = 2
    static let shareNeededToMoveOn = 0.75

    let stages: [PathStage]
    let learnedCounts: [Int]
    let sprintBests: [Int: Int]
    let rule: PathPassRule

    init(stages: [PathStage], stats: [DrillItemKey: ItemStats], sprintBests: [Int: Int], rule: PathPassRule) {
        self.stages = stages
        self.sprintBests = sprintBests
        self.rule = rule
        learnedCounts = stages.map { stage in stage.items.count { (stats[$0]?.box ?? 0) >= Self.learnedBox } }
    }

    static func learnedNeeded(in stage: PathStage) -> Int {
        Int((Double(stage.items.count) * shareNeededToMoveOn).rounded(.up))
    }

    func sprintBest(of stage: PathStage) -> Int {
        sprintBests[stage.id] ?? 0
    }

    func stars(of stage: PathStage) -> Int {
        PathStars.stars(forBest: sprintBest(of: stage))
    }

    func hasReachedSprintTarget(_ stage: PathStage) -> Bool {
        sprintBest(of: stage) >= SprintRun.target
    }

    func hasLearned(_ stage: PathStage) -> Bool {
        learnedCounts[stage.index] >= Self.learnedNeeded(in: stage)
    }

    func isComplete(_ stage: PathStage) -> Bool {
        if hasReachedSprintTarget(stage) { return true }
        switch rule {
        case .sprintOnly: return false
        case .learnThenStars, .either: return hasLearned(stage)
        }
    }

    var currentStage: PathStage? {
        stages.first { !isComplete($0) }
    }

    var furthestStage: PathStage? {
        guard currentStage != nil else { return nil }
        guard let lastComplete = stages.last(where: isComplete) else { return stages.first }
        return stages.first { $0.index > lastComplete.index } ?? currentStage
    }

    var isFinished: Bool {
        !stages.isEmpty && currentStage == nil
    }

    var completedCount: Int {
        stages.count { isComplete($0) }
    }

    var unlockedItems: [DrillItemKey] {
        var seen = Set<DrillItemKey>()
        return stages.filter(isComplete).flatMap(\.items).filter { seen.insert($0).inserted }
    }

    func status(of stage: PathStage) -> PathStageStatus {
        if isComplete(stage) { return .complete }
        if stage == currentStage { return .current }
        guard let furthestStage else { return .locked }
        return stage.index <= furthestStage.index ? .open : .locked
    }
}

struct PathProgressBuilder {
    let sprintBests: SprintBestKeeping
    let rule: PathPassRule

    func progress(for instrument: Instrument, stats: [DrillItemKey: ItemStats]) -> PathProgress {
        let stages = GuidedPath.stages(for: instrument)
        let bests = Dictionary(uniqueKeysWithValues: stages.map { ($0.id, sprintBests.best(forStage: $0.id, instrument: instrument)) })
        return PathProgress(stages: stages, stats: stats, sprintBests: bests, rule: rule)
    }
}
