import Foundation

enum SpokenPrompt {
    private static let stringOrdinals = ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth"]

    static func text(for prompt: DrillPrompt, style: NotationStyle) -> String {
        "\(noteName(prompt.targetNote.name, style: style)), \(stringName(prompt.string))"
    }

    static func noteName(_ name: NoteName, style: NotationStyle) -> String {
        name.displayName(style: style).replacingOccurrences(of: "#", with: " sharp")
    }

    static func stringName(_ string: Int) -> String {
        guard stringOrdinals.indices.contains(string - 1) else { return "string \(string)" }
        return "\(stringOrdinals[string - 1]) string"
    }
}
