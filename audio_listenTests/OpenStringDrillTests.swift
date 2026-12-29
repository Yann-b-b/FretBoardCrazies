import Testing
@testable import audio_listen

struct OpenStringDrillTests {
    private func openStrings(of instrument: Instrument) -> Set<DrillItemKey> {
        Set(instrument.strings.indices.map { DrillItemKey(noteName: instrument.strings[$0].openNote.name, string: $0 + 1) })
    }

    @Test(arguments: Instruments.all.map(\.id))
    func theFirstStageOfEveryOpenStringPathIsAnOpenStringDrill(instrumentID: String) throws {
        let instrument = try #require(Instruments.all.first { $0.id == instrumentID })
        #expect(OpenStringDrill(items: openStrings(of: instrument), instrument: instrument) != nil)
    }

    @Test func aDrillWithAFrettedNoteOrNoFocusNamesItsStrings() {
        let guitar = Instruments.guitar
        let withAFrettedNote = openStrings(of: guitar).union([DrillItemKey(noteName: .f, string: 6)])
        #expect(OpenStringDrill(items: withAFrettedNote, instrument: guitar) == nil)
        #expect(OpenStringDrill(items: nil, instrument: guitar) == nil)
        #expect(OpenStringDrill(items: [], instrument: guitar) == nil)
    }

    @Test func onlyNotesThatShareANameAreCalledLowOrHigh() throws {
        let guitar = Instruments.guitar
        let drill = try #require(OpenStringDrill(items: openStrings(of: guitar), instrument: guitar))
        let lowE = guitar.strings[5].openNote
        let highE = guitar.strings[0].openNote
        #expect(drill.register(of: lowE) == .low)
        #expect(drill.register(of: highE) == .high)
        #expect(drill.register(of: guitar.strings[4].openNote) == nil)

        let lowStringsOnly = try #require(OpenStringDrill(items: [DrillItemKey(noteName: .e, string: 6), DrillItemKey(noteName: .a, string: 5)], instrument: guitar))
        #expect(lowStringsOnly.register(of: lowE) == nil)
    }
}
