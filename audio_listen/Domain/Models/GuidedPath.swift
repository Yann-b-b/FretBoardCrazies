import Foundation

enum PathChapter: Int, CaseIterable, Equatable {
    case lowNaturals
    case highNaturals
    case sharps

    static let lastLowFret = 5

    var title: String {
        switch self {
        case .lowNaturals: "Natural notes, frets 0–\(Self.lastLowFret)"
        case .highNaturals: "Natural notes up the neck"
        case .sharps: "Sharps"
        }
    }

    var shortTitle: String {
        switch self {
        case .lowNaturals: "Low frets"
        case .highNaturals: "Up the neck"
        case .sharps: "Sharps"
        }
    }
}

struct PathStage: Identifiable, Equatable {
    let index: Int
    let chapter: PathChapter
    let string: Int
    let items: [DrillItemKey]

    var id: Int { index }
    var number: Int { index + 1 }
}

enum GuidedPath {
    static let smallestStage = 2

    static func stages(for instrument: Instrument) -> [PathStage] {
        let strings = instrument.stringsByPitch.map(\.number)
        let groupsByString = Dictionary(uniqueKeysWithValues: strings.map { ($0, groups(onString: $0, of: instrument)) })
        var stages: [PathStage] = []
        for chapter in PathChapter.allCases {
            for string in strings {
                guard let items = groupsByString[string]?[chapter], !items.isEmpty else { continue }
                stages.append(PathStage(index: stages.count, chapter: chapter, string: string, items: items))
            }
        }
        return stages
    }

    private static func groups(onString string: Int, of instrument: Instrument) -> [PathChapter: [DrillItemKey]] {
        let placed = instrument.drillUniverse
            .filter { $0.string == string }
            .compactMap { key in instrument.lowestFret(of: key).map { (key: key, fret: $0) } }
            .sorted { $0.fret < $1.fret }
        let naturals = placed.filter { $0.key.noteName.isNatural }
        var low = naturals.filter { $0.fret <= PathChapter.lastLowFret }.map(\.key)
        var high = naturals.filter { $0.fret > PathChapter.lastLowFret }.map(\.key)
        if low.count < smallestStage {
            high = low + high
            low = []
        } else if high.count < smallestStage {
            low += high
            high = []
        }
        return [
            .lowNaturals: low,
            .highNaturals: high,
            .sharps: placed.filter { !$0.key.noteName.isNatural }.map(\.key)
        ]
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

    init(stages: [PathStage], stats: [DrillItemKey: ItemStats]) {
        self.stages = stages
        learnedCounts = stages.map { stage in stage.items.count { (stats[$0]?.box ?? 0) >= Self.learnedBox } }
    }

    static func learnedNeeded(in stage: PathStage) -> Int {
        Int((Double(stage.items.count) * shareNeededToMoveOn).rounded(.up))
    }

    func isComplete(_ stage: PathStage) -> Bool {
        learnedCounts[stage.index] >= Self.learnedNeeded(in: stage)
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

    func status(of stage: PathStage) -> PathStageStatus {
        if isComplete(stage) { return .complete }
        if stage == currentStage { return .current }
        guard let furthestStage else { return .locked }
        return stage.index <= furthestStage.index ? .open : .locked
    }
}
