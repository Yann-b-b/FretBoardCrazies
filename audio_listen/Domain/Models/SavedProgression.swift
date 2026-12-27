import Foundation

struct SavedProgression: Codable, Equatable, Identifiable {
    static let freeLimit = 1
    static let nameSeparator = " – "

    let id: UUID
    var key: Key
    var steps: [ProgressionStep]

    var name: String {
        steps.map { ChordNaming.displayName(step: $0, tonic: key.tonic) }.joined(separator: Self.nameSeparator)
    }

    static func canSave(_ progression: SavedProgression, alongside saved: [SavedProgression], isPro: Bool) -> Bool {
        isPro || saved.contains { $0.id == progression.id } || saved.count < freeLimit
    }
}

enum SavedProgressionError: Error, Equatable {
    case proRequired
    case nothingToSave
    case unreadable(String)
}
