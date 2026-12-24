import Foundation
import Testing
@testable import audio_listen

struct DrillTuningTests {
    @Test func valuesAreStable() {
        #expect(DrillTuning.maxBox == 4)
        #expect(DrillTuning.fastReactionSeconds == 3.0)
    }

    @Test func universeSizeScalesWithStringCount() {
        #expect(DrillTuning.universeSize(for: Instruments.guitar) == 72)
        #expect(DrillTuning.universeSize(for: Instruments.bass) == 48)
    }

    @Test func universeCountsOnlyNotesTheBanjoDroneStringCanReach() {
        let fullStrings = 4 * 12
        let droneNotes = GameTargetFretBounds.limitedMaxFretInclusive - Instruments.banjoDroneStartFret + 1
        #expect(DrillTuning.universeSize(for: Instruments.banjo) == fullStrings + droneNotes)
    }

    @Test func fourStringInstrumentsHaveFortyEightItems() {
        #expect(DrillTuning.universeSize(for: Instruments.ukulele) == 48)
        #expect(DrillTuning.universeSize(for: Instruments.mandolin) == 48)
    }
}
