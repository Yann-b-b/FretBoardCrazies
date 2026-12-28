struct PathStageReason: Equatable {
    let whyNow: String
    let whyItMatters: String?
    let goodTimeToLearn: String?

    var hasMoreToRead: Bool {
        whyItMatters != nil || goodTimeToLearn != nil
    }

    static func seenID(ofStage stageID: Int, instrumentFamilyID: String) -> String {
        "why-\(instrumentFamilyID)-\(stageID)"
    }
}

enum PathStageText {
    private static let opening: Character = "{"
    private static let closing: Character = "}"
    private static let naturalsByLetter: [Character: NoteName] = ["C": .c, "D": .d, "E": .e, "F": .f, "G": .g, "A": .a, "B": .b]

    static func display(_ text: String, style: NotationStyle) -> String {
        var shown = ""
        var remaining = text[...]
        while let open = remaining.firstIndex(of: opening), let close = remaining[open...].firstIndex(of: closing) {
            shown += remaining[..<open]
            shown += noteName(String(remaining[remaining.index(after: open)..<close]), style: style)
            remaining = remaining[remaining.index(after: close)...]
        }
        return shown + remaining
    }

    static func sentence(_ text: String, style: NotationStyle) -> String {
        let shown = display(text, style: style)
        return shown.prefix(1).uppercased() + shown.dropFirst()
    }

    private static func noteName(_ written: String, style: NotationStyle) -> String {
        guard let letter = written.first, let natural = naturalsByLetter[letter] else { return written }
        return natural.displayName(style: style) + written.dropFirst()
    }
}
