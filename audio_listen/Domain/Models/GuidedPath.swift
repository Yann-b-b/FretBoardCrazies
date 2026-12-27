import Foundation

enum PathChapter: Int, CaseIterable, Equatable {
    case lowNaturals
    case highNaturals
    case sharps
    case wholeNeck

    static let lastLowFret = 5
    static let taughtByString: [PathChapter] = [.lowNaturals, .highNaturals, .sharps]

    var title: String {
        switch self {
        case .lowNaturals: "Natural notes, frets 0–\(Self.lastLowFret)"
        case .highNaturals: "Natural notes up the neck"
        case .sharps: "Sharps"
        case .wholeNeck: "The whole neck"
        }
    }

    var shortTitle: String {
        switch self {
        case .lowNaturals: "Low frets"
        case .highNaturals: "Up the neck"
        case .sharps: "Sharps"
        case .wholeNeck: "Whole neck"
        }
    }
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
    static let idsPerChapter = 100
    static let bossOffset = 50

    static func region(in chapter: PathChapter, string: Int) -> Int {
        chapter.rawValue * idsPerChapter + string
    }

    static func boss(in chapter: PathChapter, number: Int) -> Int {
        chapter.rawValue * idsPerChapter + bossOffset + number
    }
}

struct PathStage: Identifiable, Equatable {
    let id: Int
    let index: Int
    let chapter: PathChapter
    let kind: PathStageKind
    let strings: [Int]
    let items: [DrillItemKey]
    let lessonID: String?

    var number: Int { index + 1 }
}

enum PathStars {
    static let scores = [SprintRun.target / 3, SprintRun.target * 2 / 3, SprintRun.target]

    static func stars(forBest best: Int) -> Int {
        scores.count { best >= $0 }
    }
}

enum GuidedPath {
    static let smallestStage = 2
    static let mostRegionsBeforeABoss = 3

    private struct Draft {
        let id: Int
        let chapter: PathChapter
        let kind: PathStageKind
        let strings: [Int]
        let items: [DrillItemKey]
    }

    static func stages(for instrument: Instrument) -> [PathStage] {
        let strings = instrument.stringsByPitch.map(\.number)
        let groupsByString = Dictionary(uniqueKeysWithValues: strings.map { ($0, groups(onString: $0, of: instrument)) })
        var drafts: [Draft] = []
        for chapter in PathChapter.taughtByString {
            let regions = strings.compactMap { string -> Draft? in
                guard let items = groupsByString[string]?[chapter], !items.isEmpty else { return nil }
                return Draft(id: PathStageIdentity.region(in: chapter, string: string), chapter: chapter, kind: .region, strings: [string], items: items)
            }
            for (blockIndex, block) in bossBlocks(of: regions).enumerated() {
                drafts += block
                if block.count > 1 {
                    drafts.append(boss(over: block, id: PathStageIdentity.boss(in: chapter, number: blockIndex + 1), chapter: chapter))
                }
            }
        }
        let everyRegion = drafts.filter { $0.kind == .region }
        if everyRegion.count > 1 {
            drafts.append(boss(over: everyRegion, id: PathStageIdentity.boss(in: .wholeNeck, number: 1), chapter: .wholeNeck))
        }
        return withLessons(drafts)
    }

    private static func boss(over regions: [Draft], id: Int, chapter: PathChapter) -> Draft {
        var seenStrings = Set<Int>()
        let strings = regions.flatMap(\.strings).filter { seenStrings.insert($0).inserted }
        return Draft(id: id, chapter: chapter, kind: .boss, strings: strings, items: regions.flatMap(\.items))
    }

    private static func bossBlocks(of regions: [Draft]) -> [[Draft]] {
        guard !regions.isEmpty else { return [] }
        let blockCount = (regions.count + mostRegionsBeforeABoss - 1) / mostRegionsBeforeABoss
        let smallestBlock = regions.count / blockCount
        let largerBlocks = regions.count % blockCount
        var blocks: [[Draft]] = []
        var start = 0
        for blockIndex in 0..<blockCount {
            let size = smallestBlock + (blockIndex < largerBlocks ? 1 : 0)
            blocks.append(Array(regions[start..<start + size]))
            start += size
        }
        return blocks
    }

    private static func withLessons(_ drafts: [Draft]) -> [PathStage] {
        var openingLessons = PathLessons.forTheOpeningRegions.map(\.id)[...]
        var bossLesson: String? = PathLessons.boss.id
        var sharpsLesson: String? = PathLessons.sharps.id
        return drafts.enumerated().map { index, draft in
            let lessonID: String?
            switch (draft.kind, draft.chapter) {
            case (.boss, _):
                lessonID = bossLesson
                bossLesson = nil
            case (.region, .sharps):
                lessonID = sharpsLesson
                sharpsLesson = nil
            case (.region, _):
                lessonID = openingLessons.popFirst()
            }
            return PathStage(id: draft.id, index: index, chapter: draft.chapter, kind: draft.kind, strings: draft.strings, items: draft.items, lessonID: lessonID)
        }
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
