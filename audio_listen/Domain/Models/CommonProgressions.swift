enum CommonProgressions {
    private static func progression(_ id: String, _ name: String, _ steps: [(degree: Int, qualityId: String)]) -> Progression {
        Progression(id: id, name: name, steps: steps.map { ProgressionStep(degree: $0.degree, qualityId: $0.qualityId) })
    }

    static let major: [Progression] = [
        progression("pop-axis", "I–V–vi–IV", [(0, "maj"), (7, "maj"), (9, "m"), (5, "maj")]),
        progression("three-chord", "I–IV–V–I", [(0, "maj"), (5, "maj"), (7, "maj"), (0, "maj")]),
        progression("fifties", "I–vi–IV–V", [(0, "maj"), (9, "m"), (5, "maj"), (7, "maj")]),
        progression("minor-start", "vi–IV–I–V", [(9, "m"), (5, "maj"), (0, "maj"), (7, "maj")]),
        progression("jazz-two-five-one", "ii7–V7–Imaj7", [(2, "m7"), (7, "7"), (0, "maj7"), (0, "maj7")]),
    ]

    static let minor: [Progression] = [
        progression("minor-epic", "i–VI–III–VII", [(0, "m"), (8, "maj"), (3, "maj"), (10, "maj")]),
        progression("minor-three-chord", "i–iv–v–i", [(0, "m"), (5, "m"), (7, "m"), (0, "m")]),
        progression("andalusian", "i–VII–VI–V7", [(0, "m"), (10, "maj"), (8, "maj"), (7, "7")]),
        progression("minor-two-five-one", "iiø–V7–i7", [(2, "m7b5"), (7, "7"), (0, "m7"), (0, "m7")]),
    ]

    static func suggestions(for mode: Mode) -> [Progression] {
        mode == .major ? major : minor
    }

    static func suggestion(after steps: [ProgressionStep], in mode: Mode) -> Progression {
        let offered = suggestions(for: mode)
        guard let current = offered.firstIndex(where: { $0.steps == steps }) else { return offered[0] }
        return offered[(current + 1) % offered.count]
    }
}
