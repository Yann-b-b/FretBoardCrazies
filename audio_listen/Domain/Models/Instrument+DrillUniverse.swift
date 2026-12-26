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
}
