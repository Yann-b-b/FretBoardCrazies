struct PathStageNaming {
    private static let mostStringsNamedOneByOne = 2

    let instrument: Instrument
    let style: NotationStyle
    let lastStageIndex: Int

    func strings(of stage: PathStage) -> String {
        stage.strings.map { instrument.stringLabel($0, style: style) }.joined(separator: ", ")
    }

    func title(of stage: PathStage) -> String {
        switch stage.kind {
        case .boss:
            return stage.index == lastStageIndex ? "Final boss" : "Boss"
        case .region:
            if let label = stage.label { return shown(label) }
            let noun = stage.strings.count == 1 ? "string" : "strings"
            return stage.strings.count > Self.mostStringsNamedOneByOne ? "\(stage.strings.count) strings" : "\(strings(of: stage)) \(noun)"
        }
    }

    func stopName(of stage: PathStage) -> String {
        switch stage.kind {
        case .boss:
            return "Boss"
        case .region:
            if let label = stage.label { return shown(label) }
            return stage.strings.count > Self.mostStringsNamedOneByOne ? "\(stage.strings.count) strings" : strings(of: stage)
        }
    }

    func bossScope(of stage: PathStage) -> String {
        if let label = stage.label { return "\(shown(label))." }
        return "\(stage.items.count) notes on the \(strings(of: stage)) \(stage.strings.count == 1 ? "string" : "strings")."
    }

    func whatOpens(_ stage: PathStage) -> String {
        stage.index > 0 ? "Opens when stage \(stage.index) is finished." : "Open from the start."
    }

    func spokenName(of stage: PathStage) -> String {
        "Stage \(stage.number), \(title(of: stage)), \(stage.chapter.title)"
    }

    func shown(_ text: String) -> String {
        PathStageText.display(text, style: style)
    }

    func shownAsSentence(_ text: String) -> String {
        PathStageText.sentence(text, style: style)
    }
}
