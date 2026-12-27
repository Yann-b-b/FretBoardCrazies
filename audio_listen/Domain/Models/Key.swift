enum Mode: String, Hashable, Codable, CaseIterable {
    case major
    case minor
}

struct Key: Hashable, Codable {
    let tonic: NoteName
    let mode: Mode
}

struct ChordSymbol: Hashable {
    let degree: Int
    let qualityId: String
}
