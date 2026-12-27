import Foundation

struct InstrumentStanding: Equatable {
    let instrumentID: String
    let belt: Belt
    let masteredNoteCount: Int
    let masteredStringCount: Int
    let hasFinishedPath: Bool

    static func from(stats: [DrillItemKey: ItemStats], instrument: Instrument, path: PathProgressBuilder, maxBox: Int = DrillTuning.maxBox) -> InstrumentStanding {
        let universe = instrument.drillUniverse
        return InstrumentStanding(
            instrumentID: instrument.id,
            belt: BeltRank.from(stats: stats, maxBox: maxBox, universeSize: DrillTuning.universeSize(for: instrument)).belt,
            masteredNoteCount: universe.count { (stats[$0]?.box ?? 0) >= maxBox },
            masteredStringCount: MasteryBreakdown.masteredStringCount(
                stats: stats,
                universe: universe,
                stringCount: instrument.stringCount,
                maxBox: maxBox
            ),
            hasFinishedPath: path.progress(for: instrument, stats: stats).isFinished
        )
    }
}
