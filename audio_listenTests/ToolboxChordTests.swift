import Testing
@testable import audio_listen

struct ToolboxChordTests {
    private let guitar = Instruments.guitar

    private func step(_ degree: Int, _ qualityId: String) -> ProgressionStep {
        ProgressionStep(degree: degree, qualityId: qualityId)
    }

    @Test func oneFiveSixFourInGResolvesToGDEmC() {
        let draft = ProgressionDraft(key: Key(tonic: .g, mode: .major), steps: CommonProgressions.major[0].steps)
        #expect(CommonProgressions.major[0].name == "I–V–vi–IV")
        #expect(draft.chordNames == ["G", "D", "Em", "C"])
    }

    @Test func triadsAreFoundByIdWithoutJoiningTheEngineCatalogue() {
        #expect(ChordQualities.byId("maj") == ChordQualities.major)
        #expect(ChordQualities.byId("m") == ChordQualities.minor)
        #expect(ChordQualities.all.count == 23)
    }

    @Test func everyChartVoicingSoundsOnlyItsChordTonesAndAllOfATriad() {
        for voicing in Voicings.lowStringTriadForms + Voicings.fifthStringForms {
            let formula = Set(ChordQualities.byId(voicing.qualityId)!.formula.map { $0 % 12 })
            for rootPitchClass in 0..<12 {
                let placed = ChordPlacement.place(voicing: voicing, rootPitchClass: rootPitchClass, instrument: guitar)
                let intervals = Set(placed.notes.map { note in
                    ((guitar.note(at: note.string, fret: note.fret)!.name.semitonesFromC - rootPitchClass) % 12 + 12) % 12
                })
                #expect(intervals == formula, "\(voicing.qualityId) on \(voicing.rootString) at root \(rootPitchClass)")
                #expect(placed.notes.allSatisfy { (0...15).contains($0.fret) })
            }
        }
    }

    @Test func everyQualityOnTheChartHasAVoicingThatStaysOnFifteenFrets() {
        for quality in ChordQualities.triads + ChordQualities.all {
            let voicings = Voicings.chartVoicings(qualityId: quality.id)
            #expect(!voicings.isEmpty, "\(quality.id)")
            for voicing in voicings {
                for rootPitchClass in 0..<12 {
                    let placed = ChordPlacement.place(voicing: voicing, rootPitchClass: rootPitchClass, instrument: guitar)
                    #expect(placed.notes.allSatisfy { (0...15).contains($0.fret) }, "\(quality.id) at root \(rootPitchClass)")
                }
            }
        }
    }

    @Test func majorAndMinorEachHaveTwoShapes() {
        #expect(Voicings.chartVoicings(qualityId: "maj").map(\.rootString) == [.e6, .a5])
        #expect(Voicings.chartVoicings(qualityId: "m").map(\.rootString) == [.e6, .a5])
    }

    @Test func fingeredShapesAreOfferedOnlyForStandardGuitarStrings() {
        #expect(Voicings.suit(Instruments.guitar))
        for instrument in Instruments.all where instrument.id != "guitar" {
            #expect(!Voicings.suit(instrument))
        }
    }

    @Test func chordTonesAcrossTheUkuleleNeckAreOnlyTheChordsNotes() {
        let notes = NeckNotes.positions(root: .c, intervals: ChordQualities.major.formula, instrument: Instruments.ukulele, frets: 0...12)
        #expect(Set(notes.map(\.name)) == [.c, .e, .g])
        #expect(notes.contains(NeckNote(position: FretPosition(string: 3, fret: 0), name: .c, isRoot: true)))
        #expect(notes.contains(NeckNote(position: FretPosition(string: 1, fret: 3), name: .c, isRoot: true)))
    }

    @Test func aChordSoundsFromABassRootUpThroughItsFormula() {
        #expect(ChordSound.midiNumbers(root: .c, quality: ChordQualities.major) == [36, 48, 52, 55])
        #expect(ChordSound.midiNumbers(root: .a, quality: ChordQualities.m7) == [45, 57, 60, 64, 67])
    }

    @Test func aPlacedChordSoundsTheNotesUnderTheFingers() {
        let placed = ChordPlacement.place(voicing: Voicings.lowStringTriadForms[0], rootPitchClass: NoteName.g.semitonesFromC, instrument: guitar)
        #expect(ChordSound.midiNumbers(of: placed, on: guitar) == [43, 50, 55, 59, 62, 67])
    }

    @Test func theKeysOwnChordsAreSixTriadsOrItsSevenths() {
        let tonic = NoteName.c
        #expect(KeyChords.triads(in: .major).map { ChordNaming.displayName(step: $0, tonic: tonic) } == ["C", "Dm", "Em", "F", "G", "Am"])
        #expect(KeyChords.triads(in: .minor).map { ChordNaming.displayName(step: $0, tonic: .a) } == ["Am", "C", "Dm", "Em", "F", "G"])
        #expect(KeyChords.sevenths(in: .major).map { ChordNaming.displayName(step: $0, tonic: tonic) } == ["Cmaj7", "Dm7", "Em7", "Fmaj7", "G7", "Am7", "Bm7♭5"])
    }

    @Test func suggestionsCycleThroughTheModesCommonProgressions() {
        let first = CommonProgressions.suggestion(after: [], in: .major)
        #expect(first == CommonProgressions.major[0])
        #expect(CommonProgressions.suggestion(after: first.steps, in: .major) == CommonProgressions.major[1])
        #expect(CommonProgressions.suggestion(after: CommonProgressions.major.last!.steps, in: .major) == CommonProgressions.major[0])
        #expect(CommonProgressions.suggestion(after: first.steps, in: .minor) == CommonProgressions.minor[0])
    }

    @Test func everySuggestionUsesKnownQualities() {
        for progression in CommonProgressions.major + CommonProgressions.minor {
            #expect(progression.steps.allSatisfy { ChordQualities.byId($0.qualityId) != nil }, "\(progression.id)")
        }
    }

    @Test func aDraftAddsRemovesAndReordersChords() {
        var draft = ProgressionDraft(key: Key(tonic: .c, mode: .major), steps: [step(0, "maj"), step(7, "maj")])
        #expect(draft.selectedIndex == 0)
        draft.add(step(9, "m"))
        #expect(draft.chordNames == ["C", "G", "Am"])
        #expect(draft.selectedIndex == 2)
        draft.moveSelected(by: -1)
        #expect(draft.chordNames == ["C", "Am", "G"])
        #expect(draft.selectedIndex == 1)
        draft.moveSelected(by: -1)
        draft.moveSelected(by: -1)
        #expect(draft.chordNames == ["Am", "C", "G"])
        #expect(!draft.canMoveSelectedEarlier)
        draft.removeSelected()
        #expect(draft.chordNames == ["C", "G"])
        #expect(draft.selectedIndex == 0)
        draft.select(1)
        draft.removeSelected()
        draft.removeSelected()
        #expect(draft.steps.isEmpty)
        #expect(draft.selectedIndex == nil)
        draft.removeSelected()
        #expect(draft.steps.isEmpty)
    }

    @Test func aDraftStopsGrowingAtItsLimit() {
        var draft = ProgressionDraft(key: Key(tonic: .c, mode: .major), steps: [])
        for _ in 0..<(ProgressionDraft.maximumLength + 3) { draft.add(step(0, "maj")) }
        #expect(draft.steps.count == ProgressionDraft.maximumLength)
        #expect(draft.isFull)
    }

    @Test func changingTheKeyRenamesTheChords() {
        var draft = ProgressionDraft(key: Key(tonic: .c, mode: .major), steps: CommonProgressions.major[0].steps)
        draft.key = Key(tonic: .g, mode: .major)
        #expect(draft.chordNames == ["G", "D", "Em", "C"])
    }
}
