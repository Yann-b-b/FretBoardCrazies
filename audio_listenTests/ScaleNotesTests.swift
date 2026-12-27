import Testing
@testable import audio_listen

struct ScaleNotesTests {
    private let guitar = Instruments.guitar

    @Test func cMajorHasItsSevenNaturalNotes() {
        #expect(ScaleNotes.noteNames(root: .c, scale: Scales.major) == [.c, .d, .e, .f, .g, .a, .b])
    }

    @Test func theSevenScalesAreOffered() {
        #expect(Scales.all.map(\.id) == ["major", "natural-minor", "major-pentatonic", "minor-pentatonic", "blues", "dorian", "mixolydian"])
    }

    @Test func everyScaleStartsOnItsRootAndStaysInsideAnOctave() {
        for scale in Scales.all {
            #expect(scale.intervals.first == 0)
            #expect(scale.intervals == scale.intervals.sorted())
            #expect(scale.intervals.allSatisfy { (0..<12).contains($0) })
        }
    }

    @Test func aMinorPentatonicOnGuitarWithinTheFirstTwelveFrets() {
        let notes = ScaleNotes.acrossNeck(root: .a, scale: Scales.minorPentatonic, instrument: guitar, frets: 0...12)
        let fretsByString = Dictionary(grouping: notes, by: \.position.string).mapValues { $0.map(\.position.fret).sorted() }
        #expect(fretsByString == [
            1: [0, 3, 5, 8, 10, 12],
            2: [1, 3, 5, 8, 10],
            3: [0, 2, 5, 7, 9, 12],
            4: [0, 2, 5, 7, 10, 12],
            5: [0, 3, 5, 7, 10, 12],
            6: [0, 3, 5, 8, 10, 12],
        ])
    }

    @Test func rootsAreMarkedAndNamed() {
        let notes = ScaleNotes.acrossNeck(root: .a, scale: Scales.minorPentatonic, instrument: guitar, frets: 0...12)
        let roots = Set(notes.filter(\.isRoot).map(\.position))
        #expect(roots == [
            FretPosition(string: 6, fret: 5), FretPosition(string: 5, fret: 0), FretPosition(string: 5, fret: 12),
            FretPosition(string: 4, fret: 7), FretPosition(string: 3, fret: 2), FretPosition(string: 2, fret: 10),
            FretPosition(string: 1, fret: 5),
        ])
        #expect(notes.allSatisfy { guitar.note(at: $0.position.string, fret: $0.position.fret)?.name == $0.name })
    }

    @Test func aMinorPentatonicHasFivePositionsStartingAtTheRootOnTheLowString() {
        let windows = ScaleNotes.positionWindows(root: .a, scale: Scales.minorPentatonic, instrument: guitar, lastFret: 15)
        #expect(windows == [5...9, 8...12, 10...14, 0...4, 3...7])
    }

    @Test func everyPositionHoldsEveryNoteOfTheScaleOnEveryInstrument() {
        for instrument in Instruments.all {
            let lastFret = min(instrument.fretCount, 15)
            for scale in Scales.all {
                let names = Set(ScaleNotes.noteNames(root: .d, scale: scale))
                for window in ScaleNotes.positionWindows(root: .d, scale: scale, instrument: instrument, lastFret: lastFret) {
                    let inWindow = ScaleNotes.acrossNeck(root: .d, scale: scale, instrument: instrument, frets: window)
                    #expect(Set(inWindow.map(\.name)) == names, "\(instrument.id) \(scale.id) \(window)")
                    #expect(window.upperBound <= lastFret)
                }
            }
        }
    }

    @Test func theBanjoDroneStringHasNoNotesBelowItsFirstFret() {
        let notes = ScaleNotes.acrossNeck(root: .g, scale: Scales.major, instrument: Instruments.banjo, frets: 0...12)
        #expect(notes.filter { $0.position.string == 5 }.allSatisfy { $0.position.fret >= Instruments.banjoDroneStartFret })
    }

    @Test func theMatchingScaleFollowsTheKey() {
        #expect(ScaleNotes.matching(key: Key(tonic: .g, mode: .major), pentatonic: true) == Scales.majorPentatonic)
        #expect(ScaleNotes.matching(key: Key(tonic: .a, mode: .minor), pentatonic: true) == Scales.minorPentatonic)
        #expect(ScaleNotes.matching(key: Key(tonic: .g, mode: .major), pentatonic: false) == Scales.major)
        #expect(ScaleNotes.matching(key: Key(tonic: .a, mode: .minor), pentatonic: false) == Scales.naturalMinor)
    }
}
