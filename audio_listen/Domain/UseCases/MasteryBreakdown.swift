import Foundation

struct MasteryShare: Equatable, Identifiable {
    let id: Int
    let mastered: Int
    let total: Int
    let averageReaction: TimeInterval?

    var fraction: Double { total == 0 ? 0 : Double(mastered) / Double(total) }
    var isComplete: Bool { total > 0 && mastered == total }
}

enum MasteryBreakdown {
    static func byString(stats: [DrillItemKey: ItemStats], universe: [DrillItemKey], stringCount: Int, maxBox: Int) -> [MasteryShare] {
        (1...max(stringCount, 1)).map { string in
            share(id: string, of: universe.filter { $0.string == string }, stats: stats, maxBox: maxBox)
        }
    }

    static func byNote(stats: [DrillItemKey: ItemStats], universe: [DrillItemKey], maxBox: Int) -> [MasteryShare] {
        NoteName.allCases.map { name in
            share(id: name.rawValue, of: universe.filter { $0.noteName == name }, stats: stats, maxBox: maxBox)
        }
    }

    static func masteredStringCount(stats: [DrillItemKey: ItemStats], universe: [DrillItemKey], stringCount: Int, maxBox: Int) -> Int {
        byString(stats: stats, universe: universe, stringCount: stringCount, maxBox: maxBox).count(where: \.isComplete)
    }

    private static func share(id: Int, of keys: [DrillItemKey], stats: [DrillItemKey: ItemStats], maxBox: Int) -> MasteryShare {
        let known = keys.compactMap { stats[$0] }
        let reactions = known.compactMap(\.lastReactionTime)
        return MasteryShare(
            id: id,
            mastered: known.count { $0.box >= maxBox },
            total: keys.count,
            averageReaction: reactions.isEmpty ? nil : reactions.reduce(0, +) / Double(reactions.count)
        )
    }
}
