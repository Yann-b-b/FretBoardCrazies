import Foundation

enum SpokenPrompt {
    static let right = "Right"

    private static let stringOrdinals = ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth"]

    static func text(for prompt: DrillPrompt, style: NotationStyle) -> String {
        "\(noteName(prompt.targetNote.name, style: style)), \(stringName(prompt.string))"
    }

    static func wrongNote(_ note: Note, style: NotationStyle) -> String {
        "That was \(noteName(note.name, style: style))"
    }

    static func right(followedBy announcement: String?) -> String {
        guard let announcement else { return right }
        return "\(right). \(announcement)"
    }

    static func noteName(_ name: NoteName, style: NotationStyle) -> String {
        name.displayName(style: style).replacingOccurrences(of: "#", with: " sharp")
    }

    static func stringName(_ string: Int) -> String {
        guard stringOrdinals.indices.contains(string - 1) else { return "string \(string)" }
        return "\(stringOrdinals[string - 1]) string"
    }
}
