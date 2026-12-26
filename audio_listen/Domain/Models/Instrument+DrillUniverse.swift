import Foundation

extension Instrument {
    var drillUniverse: [DrillItemKey] {
        SelectNextPromptUseCase(instrument: self).candidates(
            allowedStrings: Set(1...max(stringCount, 1)),
            allowedNoteNames: Set(NoteName.allCases),
            maxFretInclusive: GameTargetFretBounds.limitedMaxFretInclusive
        )
    }

    func masteredNoteCount(in stats: [DrillItemKey: ItemStats], maxBox: Int = DrillTuning.maxBox) -> Int {
        drillUniverse.count { (stats[$0]?.box ?? 0) >= maxBox }
    }

    func lowestFret(of key: DrillItemKey) -> Int? {
        (0...GameTargetFretBounds.limitedMaxFretInclusive).first { note(at: key.string, fret: $0)?.name == key.noteName }
    }

    func stringLabel(_ string: Int, style: NotationStyle) -> String {
        singleStringChoices(style: style).first { $0.strings == [string] }?.label ?? "String \(string)"
    }
}
