enum Scales {
    static let major = Scale(id: "major", name: "Major", intervals: [0, 2, 4, 5, 7, 9, 11])
    static let naturalMinor = Scale(id: "natural-minor", name: "Natural minor", intervals: [0, 2, 3, 5, 7, 8, 10])
    static let majorPentatonic = Scale(id: "major-pentatonic", name: "Major pentatonic", intervals: [0, 2, 4, 7, 9])
    static let minorPentatonic = Scale(id: "minor-pentatonic", name: "Minor pentatonic", intervals: [0, 3, 5, 7, 10])
    static let blues = Scale(id: "blues", name: "Blues", intervals: [0, 3, 5, 6, 7, 10])
    static let dorian = Scale(id: "dorian", name: "Dorian", intervals: [0, 2, 3, 5, 7, 9, 10])
    static let mixolydian = Scale(id: "mixolydian", name: "Mixolydian", intervals: [0, 2, 4, 5, 7, 9, 10])

    static let all: [Scale] = [major, naturalMinor, majorPentatonic, minorPentatonic, blues, dorian, mixolydian]

    static func byId(_ id: String) -> Scale? {
        all.first { $0.id == id }
    }
}
