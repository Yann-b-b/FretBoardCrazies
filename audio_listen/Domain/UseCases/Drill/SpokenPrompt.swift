import Foundation

enum PromptStringMention: Equatable {
    case number(Int)
    case register(OpenStringDrill.Register)
    case none
}

enum SpokenPrompt {
    static func text(for prompt: DrillPrompt, style: NotationStyle, mentioning mention: PromptStringMention) -> String {
        let note = noteName(prompt.targetNote.name, style: style)
        switch mention {
        case .number(let string): return "\(note), \(string)"
        case .register(.low): return "low \(note)"
        case .register(.high): return "high \(note)"
        case .none: return note
        }
    }

    static func noteName(_ name: NoteName, style: NotationStyle) -> String {
        name.displayName(style: style).replacingOccurrences(of: "#", with: " sharp")
    }
}
