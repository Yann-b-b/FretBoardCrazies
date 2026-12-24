import Foundation

struct NotationStyleStore {
    static let userDefaultsKey = "notationStyle"

    private let defaults: UserDefaults
    private let preferredLanguageCode: String?

    init(
        defaults: UserDefaults = .standard,
        preferredLanguageCode: String? = Locale.preferredLanguages.first.flatMap { Locale(identifier: $0).language.languageCode?.identifier }
    ) {
        self.defaults = defaults
        self.preferredLanguageCode = preferredLanguageCode
    }

    func load() -> NotationStyle {
        guard let stored = defaults.string(forKey: Self.userDefaultsKey), let style = NotationStyle(rawValue: stored) else {
            return .preferred(forLanguageCode: preferredLanguageCode)
        }
        return style
    }

    func save(_ style: NotationStyle) {
        defaults.set(style.rawValue, forKey: Self.userDefaultsKey)
    }
}
