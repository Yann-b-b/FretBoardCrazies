import Foundation

enum PathBonusMode: String, CaseIterable, Identifiable {
    case earByTapping
    case earBySaying
    case findThemAll

    var id: String { rawValue }

    var title: String {
        switch self {
        case .earByTapping: "Tap it"
        case .earBySaying: "Say it"
        case .findThemAll: "Find them all"
        }
    }

    var systemImage: String {
        switch self {
        case .earByTapping: "ear.fill"
        case .earBySaying: "mic.fill"
        case .findThemAll: "scope"
        }
    }
}

struct PathBonusStop: Identifiable, Equatable {
    enum Kind: Equatable {
        case byEar(EarNotePool)
        case findThemAll(noteNames: [NoteName])
    }

    let kind: Kind
    let boss: PathStage

    var id: String {
        switch kind {
        case .byEar: "\(boss.id).ear"
        case .findThemAll(let noteNames): "\(boss.id).find.\(noteNames.allSatisfy(\.isNatural) ? "naturals" : "sharps")"
        }
    }

    var modes: [PathBonusMode] {
        switch kind {
        case .byEar: [.earByTapping, .earBySaying]
        case .findThemAll: [.findThemAll]
        }
    }

    var title: String {
        switch kind {
        case .byEar: "By ear"
        case .findThemAll: "Find them all"
        }
    }

    var stopName: String {
        switch kind {
        case .byEar: "By ear"
        case .findThemAll: "Find all"
        }
    }
}

enum BonusStars {
    static let perStop = 3
    static let earQuestionCount = 10
    static let earRightFirstTimeForEachStar = [6, 8, 10]
    static let mostWrongTapsForTwoStars = 2
    static let secondsANoteForThreeStars: TimeInterval = 9

    static func stars(forEarRoundWithRightFirstTime rightFirstTime: Int) -> Int {
        earRightFirstTimeForEachStar.count { rightFirstTime >= $0 }
    }

    static func secondsAllowedForThreeStars(noteCount: Int) -> TimeInterval {
        secondsANoteForThreeStars * TimeInterval(noteCount)
    }

    static func stars(forFindingAllWith wrongTaps: Int, seconds: TimeInterval, noteCount: Int) -> Int {
        if wrongTaps > mostWrongTapsForTwoStars { return 1 }
        if wrongTaps > 0 { return 2 }
        return seconds <= secondsAllowedForThreeStars(noteCount: noteCount) ? 3 : 2
    }
}

extension GuidedPath {
    private static let naturalNotes = PathNeck.fourthsOrder.filter(\.isNatural)
    private static let sharpsAndFlats = PathNeck.fourthsOrder.filter { !$0.isNatural }

    static func bonusStops(after stages: [PathStage], on instrument: Instrument) -> [PathBonusStop] {
        let bosses = stages.filter { $0.kind == .boss }
        let earStops = bosses.enumerated().map { ordinal, boss in
            PathBonusStop(kind: .byEar(EarNotePool.forStop(ordinal, of: bosses.count, after: boss, in: stages, on: instrument)), boss: boss)
        }
        let findStops = [naturalNotes, sharpsAndFlats].compactMap { noteNames -> PathBonusStop? in
            guard let boss = firstBoss(in: stages, byWhichEveryPlaceIsTaughtOf: noteNames, on: instrument) else { return nil }
            return PathBonusStop(kind: .findThemAll(noteNames: noteNames), boss: boss)
        }
        return (earStops + findStops).sorted { ($0.boss.index, $0.id) < ($1.boss.index, $1.id) }
    }

    private static func firstBoss(in stages: [PathStage], byWhichEveryPlaceIsTaughtOf noteNames: [NoteName], on instrument: Instrument) -> PathStage? {
        var stillToTeach = Set(instrument.drillUniverse.filter { noteNames.contains($0.noteName) })
        guard !stillToTeach.isEmpty else { return nil }
        for stage in stages {
            stillToTeach.subtract(stage.items)
            if stillToTeach.isEmpty, stage.kind == .boss { return stage }
        }
        return nil
    }
}

struct PathBonusProgress: Equatable {
    let stops: [PathBonusStop]
    let starsByStopID: [String: [PathBonusMode: Int]]

    func stops(after stage: PathStage) -> [PathBonusStop] {
        stops.filter { $0.boss.id == stage.id }
    }

    func stars(of stop: PathBonusStop, in mode: PathBonusMode) -> Int {
        starsByStopID[stop.id]?[mode] ?? 0
    }

    var totalStars: Int {
        starsByStopID.values.reduce(0) { $0 + $1.values.reduce(0, +) }
    }
}

struct PathBonusProgressBuilder {
    let stars: BonusStarKeeping

    func progress(for instrument: Instrument, stages: [PathStage]) -> PathBonusProgress {
        let stops = GuidedPath.bonusStops(after: stages, on: instrument)
        return PathBonusProgress(
            stops: stops,
            starsByStopID: Dictionary(uniqueKeysWithValues: stops.map { ($0.id, stars.stars(forStop: $0.id, instrument: instrument)) })
        )
    }
}
