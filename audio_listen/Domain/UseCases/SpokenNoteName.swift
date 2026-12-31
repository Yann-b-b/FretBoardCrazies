import Foundation

enum SpokenNoteName {
    private static let letterWords: [String: NoteName] = [
        "a": .a, "ay": .a, "hey": .a,
        "b": .b, "be": .b, "bee": .b,
        "c": .c, "see": .c, "sea": .c,
        "d": .d, "dee": .d,
        "e": .e, "ee": .e,
        "f": .f, "ef": .f, "eff": .f,
        "g": .g, "gee": .g, "jee": .g
    ]
    private static let solfegeWords: [String: NoteName] = [
        "do": .c, "doh": .c, "dough": .c,
        "re": .d, "ray": .d,
        "mi": .e, "me": .e,
        "fa": .f, "far": .f,
        "sol": .g, "so": .g, "soul": .g,
        "la": .a,
        "si": .b, "ti": .b, "tea": .b, "see": .b
    ]
    private static let sharpWords: Set<String> = ["sharp", "sharps", "diese", "dièse"]
    private static let flatWords: Set<String> = ["flat", "flats", "bemol", "bémol"]
    private static let sharpSigns: Set<Character> = ["#", "♯"]
    private static let flatSigns: Set<Character> = ["♭"]

    static func vocabulary(style: NotationStyle) -> [String] {
        let naturals: [String] = switch style {
        case .letters: ["A", "B", "C", "D", "E", "F", "G"]
        case .solfege: ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si"]
        }
        return naturals + naturals.map { "\($0) sharp" } + naturals.map { "\($0) flat" }
    }

    static func lastNoteName(in transcript: String, style: NotationStyle) -> NoteName? {
        let words = transcript.lowercased()
            .split { !($0.isLetter || sharpSigns.contains($0) || flatSigns.contains($0)) }
            .map(String.init)
        var lastHeard: NoteName?
        for (index, word) in words.enumerated() {
            guard let natural = natural(in: word, style: style) else { continue }
            let following = index + 1 < words.count ? words[index + 1] : nil
            lastHeard = natural.shifted(bySemitones: accidental(endingOf: word, following: following))
        }
        return lastHeard
    }

    private static func natural(in word: String, style: NotationStyle) -> NoteName? {
        let stem = String(word.filter { !sharpSigns.contains($0) && !flatSigns.contains($0) })
        switch style {
        case .letters: return letterWords[stem]
        case .solfege: return solfegeWords[stem]
        }
    }

    private static func accidental(endingOf word: String, following: String?) -> Int {
        if let sign = word.last, sharpSigns.contains(sign) { return 1 }
        if let sign = word.last, flatSigns.contains(sign) { return -1 }
        guard let following else { return 0 }
        if sharpWords.contains(following) { return 1 }
        if flatWords.contains(following) { return -1 }
        return 0
    }
}

private extension NoteName {
    func shifted(bySemitones semitones: Int) -> NoteName {
        let count = NoteName.allCases.count
        let wrapped = ((rawValue + semitones) % count + count) % count
        return NoteName.allCases[wrapped]
    }
}
