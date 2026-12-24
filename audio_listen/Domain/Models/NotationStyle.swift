import Foundation

enum NotationStyle: String, CaseIterable, Codable {
    case letters
    case solfege

    static let solfegeLanguageCodes: Set<String> = ["fr", "it", "es", "pt", "ro"]

    static func preferred(forLanguageCode languageCode: String?) -> NotationStyle {
        guard let languageCode, solfegeLanguageCodes.contains(languageCode) else { return .letters }
        return .solfege
    }
}

extension NoteName {
    private static let solfegeNames = ["do", "do#", "ré", "ré#", "mi", "fa", "fa#", "sol", "sol#", "la", "la#", "si"]

    func displayName(style: NotationStyle) -> String {
        switch style {
        case .letters: displayName
        case .solfege: Self.solfegeNames[rawValue]
        }
    }
}

extension Note {
    func displayName(style: NotationStyle) -> String {
        name.displayName(style: style) + "\(octave)"
    }
}
