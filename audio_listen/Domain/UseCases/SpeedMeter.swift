struct SpeedMeter: Equatable {
    static let fullAtCombo = 12

    let combo: Int

    var level: Double {
        min(1, Double(max(combo, 0)) / Double(Self.fullAtCombo))
    }

    var isBlazing: Bool { level == 1 }
}
