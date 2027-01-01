import Foundation

struct Tuning: Equatable, Codable, Identifiable {
    static let standardID = "standard"
    static let customIDPrefix = "custom-"

    let id: String
    let name: String
    let openMidiNumbers: [Int]

    var isStandard: Bool { id == Self.standardID }
    var isCustom: Bool { id.hasPrefix(Self.customIDPrefix) }
}

enum TuningError: Error, Equatable {
    case wrongStringCount(expected: Int, actual: Int)
    case outOfRange(string: Int)
    case alreadyListed(name: String)
}
