enum ComboTier: Int {
    case none, one, two, three, four

    static let tier2Threshold = 15
    static let tier3Threshold = 25
    static let tier4Threshold = 50

    static func tier(for combo: Int) -> ComboTier {
        if combo >= tier4Threshold { return .four }
        if combo >= tier3Threshold { return .three }
        if combo >= tier2Threshold { return .two }
        if combo >= 2 { return .one }
        return .none
    }
}

enum FlameSize {
    case small, large
}

struct ComboVisual {
    let flameSize: FlameSize
    let rainbow: Bool
}

enum ComboEscalation {
    static func visual(for combo: Int) -> ComboVisual {
        let tier = ComboTier.tier(for: combo)
        return ComboVisual(
            flameSize: (tier == .none || tier == .one) ? .small : .large,
            rainbow: tier == .four
        )
    }
}
