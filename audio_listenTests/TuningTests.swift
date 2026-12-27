import XCTest
@testable import audio_listen

final class TuningTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    private let dropD = Tuning(id: "drop-d", name: "Drop D", openMidiNumbers: [64, 59, 55, 50, 45, 38])
    private let openC = [64, 60, 55, 48, 43, 36]

    override func setUp() {
        super.setUp()
        suiteName = "test.tunings.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    private func midiNumbers(of instrument: Instrument) -> [Int] {
        instrument.strings.map(\.openNote.midiNumber)
    }

    private func blackBeltStanding(for instrument: Instrument) -> InstrumentStanding {
        InstrumentStanding(instrumentID: instrument.id, belt: .black, masteredNoteCount: 72, masteredStringCount: 6, hasFinishedPath: true)
    }

    func testStandardTuningLeavesIdAndEveryNoteUnchanged() {
        for instrument in Instruments.all {
            let standard = Tunings.standard(for: instrument)
            XCTAssertEqual(standard.id, Tuning.standardID)
            XCTAssertEqual(instrument.retuned(to: standard), instrument)
        }
    }

    func testStandardTuningIsFirstOfTheCommonTunings() {
        for instrument in Instruments.all {
            XCTAssertEqual(Tunings.common(for: instrument).first, Tunings.standard(for: instrument))
        }
    }

    func testDropDLowersStringSixByTwoSemitones() throws {
        let guitar = Instruments.guitar
        let tuning = try XCTUnwrap(Tunings.common(for: guitar).first { $0.id == "drop-d" })
        let retuned = guitar.retuned(to: tuning)

        XCTAssertEqual(retuned.id, "guitar@drop-d")
        XCTAssertEqual(retuned.familyID, "guitar")
        XCTAssertEqual(retuned.name, "Guitar")
        XCTAssertEqual(retuned.tuningName, "Drop D")
        XCTAssertEqual(retuned.strings[5].openNote.midiNumber, guitar.strings[5].openNote.midiNumber - 2)
        XCTAssertEqual(Array(midiNumbers(of: retuned).prefix(5)), Array(midiNumbers(of: guitar).prefix(5)))
        XCTAssertEqual(retuned.note(at: 6, fret: 2), Note(.e, octave: 2))
    }

    func testFamilyIDOfAnUntunedInstrumentIsItsId() {
        XCTAssertEqual(Instruments.bass.familyID, "bass")
        XCTAssertNil(Instruments.bass.tuningName)
    }

    func testRetuningBackToStandardRestoresTheFamilyInstrument() {
        let guitar = Instruments.guitar
        let retuned = guitar.retuned(to: dropD)
        XCTAssertEqual(retuned.retuned(to: Tunings.standard(for: retuned)), guitar)
    }

    func testRetuningKeepsTheBanjoDroneStartFret() throws {
        let banjo = Instruments.banjo
        let doubleC = try XCTUnwrap(Tunings.common(for: banjo).first { $0.id == "double-c" })
        let retuned = banjo.retuned(to: doubleC)
        XCTAssertEqual(retuned.strings[4].startFret, Instruments.banjoDroneStartFret)
        XCTAssertEqual(retuned.strings.map(\.openNote), [
            Note(.d, octave: 4), Note(.c, octave: 4), Note(.g, octave: 3), Note(.c, octave: 3), Note(.g, octave: 4)
        ])
    }

    func testCommonTuningsPerInstrument() {
        func ids(_ instrument: Instrument) -> [String] { Tunings.common(for: instrument).map(\.id) }
        XCTAssertEqual(ids(Instruments.guitar), ["standard", "drop-d", "d-standard", "dadgad", "open-g", "open-d", "half-step-down"])
        XCTAssertEqual(ids(Instruments.bass), ["standard", "drop-d"])
        XCTAssertEqual(ids(Instruments.ukulele), ["standard", "low-g"])
        XCTAssertEqual(ids(Instruments.banjo), ["standard", "double-c"])
        XCTAssertEqual(ids(Instruments.mandolin), ["standard"])
        XCTAssertEqual(Tunings.standard(for: Instruments.banjo).name, "Open G")
    }

    func testCommonTuningsSpellTheirNotes() {
        func openNotes(_ id: String) -> [Int]? {
            Tunings.common(for: Instruments.guitar).first { $0.id == id }?.openMidiNumbers
        }
        XCTAssertEqual(openNotes("d-standard"), [62, 57, 53, 48, 43, 38])
        XCTAssertEqual(openNotes("dadgad"), [62, 57, 55, 50, 45, 38])
        XCTAssertEqual(openNotes("open-g"), [62, 59, 55, 50, 43, 38])
        XCTAssertEqual(openNotes("open-d"), [62, 57, 54, 50, 45, 38])
        XCTAssertEqual(openNotes("half-step-down"), [63, 58, 54, 49, 44, 39])
        XCTAssertEqual(Tunings.common(for: Instruments.ukulele).last?.openMidiNumbers, [69, 64, 60, 55])
    }

    func testEveryCommonTuningHasOneNotePerString() {
        for instrument in Instruments.all {
            for tuning in Tunings.common(for: instrument) {
                XCTAssertEqual(tuning.openMidiNumbers.count, instrument.stringCount, "\(instrument.id) \(tuning.id)")
            }
        }
    }

    func testCommonTuningsOfARetunedInstrumentAreItsFamilys() {
        let retuned = Instruments.guitar.retuned(to: dropD)
        XCTAssertEqual(Tunings.common(for: retuned), Tunings.common(for: Instruments.guitar))
    }

    func testCustomTuningIsNamedAfterItsNotesFromTheLowestString() throws {
        let custom = try Tunings.custom(openMidiNumbers: openC, for: Instruments.guitar, existing: Tunings.common(for: Instruments.guitar))
        XCTAssertEqual(custom.name, "C G C G C E")
        XCTAssertEqual(custom.id, "custom-64-60-55-48-43-36")
        XCTAssertTrue(custom.isCustom)
        XCTAssertFalse(dropD.isCustom)
        XCTAssertEqual(Instruments.guitar.retuned(to: custom).id, "guitar@custom-64-60-55-48-43-36")
    }

    func testCustomTuningMustHaveOneNotePerString() {
        XCTAssertThrowsError(try Tunings.custom(openMidiNumbers: [64, 59, 55], for: Instruments.guitar, existing: [])) { error in
            XCTAssertEqual(error as? TuningError, .wrongStringCount(expected: 6, actual: 3))
        }
    }

    func testCustomTuningStaysWithinTwelveSemitonesOfStandard() {
        XCTAssertNoThrow(try Tunings.custom(openMidiNumbers: [76, 59, 55, 50, 45, 40], for: Instruments.guitar, existing: []))
        XCTAssertThrowsError(try Tunings.custom(openMidiNumbers: [77, 59, 55, 50, 45, 40], for: Instruments.guitar, existing: [])) { error in
            XCTAssertEqual(error as? TuningError, .outOfRange(string: 1))
        }
    }

    func testCustomTuningNeverGoesBelowTheLowestAllowedNote() {
        XCTAssertEqual(Tunings.lowestAllowedMidiNumber, 28)
        XCTAssertEqual(Tunings.allowedMidiNumbers(forString: 6, of: Instruments.guitar), 28...52)
        XCTAssertEqual(Tunings.allowedMidiNumbers(forString: 4, of: Instruments.bass), 28...40)
        XCTAssertThrowsError(try Tunings.custom(openMidiNumbers: [43, 38, 33, 27], for: Instruments.bass, existing: [])) { error in
            XCTAssertEqual(error as? TuningError, .outOfRange(string: 4))
        }
    }

    func testCustomTuningCannotRepeatOneAlreadyListed() {
        XCTAssertThrowsError(
            try Tunings.custom(openMidiNumbers: dropD.openMidiNumbers, for: Instruments.guitar, existing: Tunings.common(for: Instruments.guitar))
        ) { error in
            XCTAssertEqual(error as? TuningError, .alreadyListed(name: "Drop D"))
        }
    }

    func testProgressSavedUnderOneTuningIsNotVisibleUnderAnother() {
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        let guitar = Instruments.guitar
        let retuned = guitar.retuned(to: dropD)
        let key = DrillItemKey(noteName: .d, string: 6)
        let stats = ItemStats(box: 3, attempts: 5, correct: 4, lastReactionTime: 1.2, lastSeenAt: Date(timeIntervalSince1970: 1_700_000_000))

        repository.save([key: stats], for: retuned)

        XCTAssertEqual(repository.loadAll(for: retuned), [key: stats])
        XCTAssertTrue(repository.loadAll(for: guitar).isEmpty)
        XCTAssertTrue(repository.loadAll(for: guitar.retuned(to: Tunings.common(for: guitar)[3])).isEmpty)
    }

    func testProgressSavedBeforeTuningsStillLoadsInStandardTuning() {
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        let key = DrillItemKey(noteName: .g, string: 3)
        let stats = ItemStats(box: 2, attempts: 3, correct: 2, lastReactionTime: 1.0, lastSeenAt: Date(timeIntervalSince1970: 1_700_000_000))
        repository.save([key: stats], for: Instruments.guitar)

        let selected = SelectedInstrumentStore(defaults: defaults).selectedInstrument

        XCTAssertEqual(UserDefaultsDrillProgressRepository.userDefaultsKey(for: selected), "audio_listen_drill_progress.guitar")
        XCTAssertEqual(repository.loadAll(for: selected), [key: stats])
    }

    func testDailyHistoryIsKeptPerTuning() {
        let retuned = Instruments.guitar.retuned(to: dropD)
        XCTAssertNotEqual(DailyHistoryStore.userDefaultsKey(for: retuned), DailyHistoryStore.userDefaultsKey(for: Instruments.guitar))
    }

    func testAllowedStringsAreSharedByEveryTuningOfAnInstrument() {
        let store = GameAllowedStringsStore(defaults: defaults)
        let retuned = Instruments.guitar.retuned(to: dropD)

        store.save([1, 2], for: Instruments.guitar)

        XCTAssertEqual(store.load(for: retuned), [1, 2])
        XCTAssertEqual(GameAllowedStringsStore.userDefaultsKey(for: retuned), "audio_listen_allowed_strings.guitar")
    }

    func testBlackBeltInTwoTuningsCountsAsOneInstrumentForTheFarGoals() {
        let guitar = Instruments.guitar
        let record = PlayerRecord.none
            .recordingStanding(blackBeltStanding(for: guitar))
            .recordingStanding(blackBeltStanding(for: guitar.retuned(to: dropD)))

        XCTAssertEqual(record.blackBeltInstrumentIDs, ["guitar"])
        XCTAssertEqual(record.finishedPathInstrumentIDs, ["guitar"])
    }

    func testBlackBeltEarnedOnlyInAnotherTuningCountsForItsInstrument() {
        let retunedBass = Instruments.bass.retuned(to: Tunings.common(for: Instruments.bass)[1])
        let stats = Dictionary(uniqueKeysWithValues: retunedBass.drillUniverse.map {
            ($0, ItemStats(box: DrillTuning.maxBox, attempts: 6, correct: 6, lastReactionTime: 1, lastSeenAt: Date(timeIntervalSince1970: 0)))
        })
        let record = PlayerRecord.none.recordingStanding(InstrumentStanding.from(stats: stats, instrument: retunedBass, path: .learningOnly))
        XCTAssertEqual(record.blackBeltInstrumentIDs, ["bass"])
    }

    func testStoreSelectsStandardUntilAnotherTuningIsChosen() {
        let store = TuningStore(defaults: defaults)
        XCTAssertEqual(store.selectedTuning(for: Instruments.guitar), Tunings.standard(for: Instruments.guitar))
    }

    func testStoreRemembersTheTuningOfEachInstrumentSeparately() {
        let store = TuningStore(defaults: defaults)
        store.select(dropD, for: Instruments.guitar)

        XCTAssertEqual(store.selectedTuning(for: Instruments.guitar), dropD)
        XCTAssertEqual(store.selectedTuning(for: Instruments.bass), Tunings.standard(for: Instruments.bass))
    }

    func testSelectedInstrumentIsHandedOutRetuned() {
        TuningStore(defaults: defaults).select(dropD, for: Instruments.guitar)
        let instruments = SelectedInstrumentStore(defaults: defaults)

        XCTAssertEqual(instruments.selectedInstrument.id, "guitar@drop-d")
        XCTAssertEqual(instruments.selectedInstrument.strings[5].openNote, Note(.d, octave: 2))

        instruments.save("bass")
        XCTAssertEqual(instruments.selectedInstrument, Instruments.bass)

        instruments.save("guitar")
        XCTAssertEqual(instruments.selectedInstrument.id, "guitar@drop-d")
    }

    func testSwitchingTuningAndBackRestoresProgress() {
        let tunings = TuningStore(defaults: defaults)
        let instruments = SelectedInstrumentStore(defaults: defaults)
        let repository = UserDefaultsDrillProgressRepository(defaults: defaults)
        let key = DrillItemKey(noteName: .a, string: 5)
        let stats = ItemStats(box: 4, attempts: 9, correct: 8, lastReactionTime: 0.9, lastSeenAt: Date(timeIntervalSince1970: 1_700_000_000))
        repository.save([key: stats], for: instruments.selectedInstrument)

        tunings.select(dropD, for: Instruments.guitar)
        XCTAssertTrue(repository.loadAll(for: instruments.selectedInstrument).isEmpty)

        tunings.select(Tunings.standard(for: Instruments.guitar), for: Instruments.guitar)
        XCTAssertEqual(repository.loadAll(for: instruments.selectedInstrument), [key: stats])
    }

    func testStoreAddsListsAndDeletesCustomTunings() throws {
        let store = TuningStore(defaults: defaults)
        let guitar = Instruments.guitar

        let custom = try store.addCustomTuning(openMidiNumbers: openC, for: guitar)

        XCTAssertEqual(store.tunings(for: guitar), Tunings.common(for: guitar) + [custom])
        XCTAssertEqual(store.tunings(for: Instruments.bass), Tunings.common(for: Instruments.bass))
        XCTAssertEqual(TuningStore(defaults: defaults).tunings(for: guitar).last, custom)

        store.delete(custom, for: guitar)
        XCTAssertEqual(store.tunings(for: guitar), Tunings.common(for: guitar))
    }

    func testStoreRefusesACustomTuningAlreadyAdded() throws {
        let store = TuningStore(defaults: defaults)
        _ = try store.addCustomTuning(openMidiNumbers: openC, for: Instruments.guitar)
        XCTAssertThrowsError(try store.addCustomTuning(openMidiNumbers: openC, for: Instruments.guitar)) { error in
            XCTAssertEqual(error as? TuningError, .alreadyListed(name: "C G C G C E"))
        }
    }

    func testDeletingTheSelectedCustomTuningFallsBackToStandard() throws {
        let store = TuningStore(defaults: defaults)
        let guitar = Instruments.guitar
        let custom = try store.addCustomTuning(openMidiNumbers: openC, for: guitar)
        store.select(custom, for: guitar)
        XCTAssertEqual(SelectedInstrumentStore(defaults: defaults).selectedInstrument.id, "guitar@custom-64-60-55-48-43-36")

        store.delete(custom, for: guitar)

        XCTAssertEqual(store.selectedTuning(for: guitar), Tunings.standard(for: guitar))
        XCTAssertEqual(SelectedInstrumentStore(defaults: defaults).selectedInstrument, guitar)
    }

    func testCommonTuningsCannotBeDeleted() {
        let store = TuningStore(defaults: defaults)
        store.delete(dropD, for: Instruments.guitar)
        XCTAssertEqual(store.tunings(for: Instruments.guitar), Tunings.common(for: Instruments.guitar))
    }

    func testStoredCustomTuningWithTheWrongStringCountIsIgnored() throws {
        let stray = [Tuning(id: "custom-40-35", name: "B E", openMidiNumbers: [40, 35])]
        defaults.set(try JSONEncoder().encode(stray), forKey: TuningStore.customTuningsKey(for: Instruments.guitar))
        XCTAssertEqual(TuningStore(defaults: defaults).tunings(for: Instruments.guitar), Tunings.common(for: Instruments.guitar))
    }

    func testEveryTuningOfAnInstrumentIsListedForBringingTheRecordUpToDate() throws {
        let store = TuningStore(defaults: defaults)
        _ = try store.addCustomTuning(openMidiNumbers: openC, for: Instruments.guitar)

        let ids = store.instrumentsInEveryTuning(of: [Instruments.guitar, Instruments.mandolin]).map(\.id)

        XCTAssertEqual(ids, [
            "guitar", "guitar@drop-d", "guitar@d-standard", "guitar@dadgad", "guitar@open-g", "guitar@open-d",
            "guitar@half-step-down", "guitar@custom-64-60-55-48-43-36", "mandolin"
        ])
    }

    func testStringTunerPicksTheNearestOpenStringAndMeasuresFromIt() throws {
        let retuned = Instruments.guitar.retuned(to: dropD)
        let slightlyFlatLowD = Note(.d, octave: 2).frequency * pow(2, -15.0 / 1200)

        let reading = try XCTUnwrap(StringTuner.reading(frequency: slightlyFlatLowD, instrument: retuned))

        XCTAssertEqual(reading.string, 6)
        XCTAssertEqual(reading.note, Note(.d, octave: 2))
        XCTAssertEqual(reading.cents, -15, accuracy: 0.001)
    }

    func testStringTunerMeasuresAStringStillAtItsOldPitchAgainstItsNewNote() throws {
        let retuned = Instruments.guitar.retuned(to: dropD)
        let reading = try XCTUnwrap(StringTuner.reading(frequency: Note(.e, octave: 2).frequency, instrument: retuned))
        XCTAssertEqual(reading.string, 6)
        XCTAssertEqual(reading.cents, 200, accuracy: 0.001)
    }

    func testStringTunerHasNoReadingWithoutASound() {
        XCTAssertNil(StringTuner.reading(frequency: 0, instrument: Instruments.guitar))
    }
}
