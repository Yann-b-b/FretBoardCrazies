import Foundation

struct PathChapter: Equatable {
    let title: String
    let shortTitle: String
}

enum PathStageKind: Equatable {
    case region
    case boss
}

enum PathStageIdentity {
    static let rootsFirstOrderOffset = 1000
    static let linkedStringsOrderOffset = 2000

    static func id(ofLinkedStringsStage number: Int) -> Int {
        linkedStringsOrderOffset + number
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
    static let perSprint = 3

    static func stars(forBest best: Int, in medium: SprintMedium) -> Int {
        medium.starScores.count { best >= $0 }
    }

    static func scoreForNextStar(afterBest best: Int, in medium: SprintMedium) -> Int? {
        medium.starScores.first { best < $0 }
    }

    static func total(forBests bests: [SprintMedium: Int]) -> Int {
        bests.reduce(0) { $0 + stars(forBest: $1.value, in: $1.key) }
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
    let sprintBests: [Int: [SprintMedium: Int]]

    init(stages: [PathStage], stats: [DrillItemKey: ItemStats], sprintBests: [Int: [SprintMedium: Int]]) {
        self.stages = stages
        self.sprintBests = sprintBests
        learnedCounts = stages.map { stage in stage.items.count { (stats[$0]?.box ?? 0) >= Self.learnedBox } }
    }

    static func learnedNeeded(in stage: PathStage) -> Int {
        Int((Double(stage.items.count) * shareNeededToMoveOn).rounded(.up))
    }

    func sprintBest(of stage: PathStage, in medium: SprintMedium) -> Int {
        sprintBests[stage.id]?[medium] ?? 0
    }

    func stars(of stage: PathStage, in medium: SprintMedium) -> Int {
        PathStars.stars(forBest: sprintBest(of: stage, in: medium), in: medium)
    }

    func hasPassedSprint(of stage: PathStage, in medium: SprintMedium) -> Bool {
        sprintBest(of: stage, in: medium) >= medium.passScore
    }

    func hasReachedSprintTarget(_ stage: PathStage) -> Bool {
        SprintMedium.allCases.contains { hasPassedSprint(of: stage, in: $0) }
    }

    func hasLearned(_ stage: PathStage) -> Bool {
        learnedCounts[stage.index] >= Self.learnedNeeded(in: stage)
    }

    func isComplete(_ stage: PathStage) -> Bool {
        hasReachedSprintTarget(stage) || hasLearned(stage)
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

    func progress(for instrument: Instrument, stats: [DrillItemKey: ItemStats]) -> PathProgress {
        let stages = GuidedPath.stages(for: instrument)
        let bests = Dictionary(uniqueKeysWithValues: stages.map { ($0.id, sprintBests.bests(forStage: $0.id, instrument: instrument)) })
        return PathProgress(stages: stages, stats: stats, sprintBests: bests)
    }
}
