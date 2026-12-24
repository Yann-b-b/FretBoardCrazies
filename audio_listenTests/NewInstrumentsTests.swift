import Testing
@testable import audio_listen

struct NewInstrumentsTests {
    @Test func ukuleleIsReentrantGCEA() {
        let ukulele = Instruments.ukulele
        #expect(ukulele.note(at: 4, fret: 0) == Note(.g, octave: 4))
        #expect(ukulele.note(at: 3, fret: 0) == Note(.c, octave: 4))
        #expect(ukulele.note(at: 2, fret: 0) == Note(.e, octave: 4))
        #expect(ukulele.note(at: 1, fret: 0) == Note(.a, octave: 4))
    }

    @Test func ukuleleStringChoicesRunFromLowestPitchNotLowestString() {
        #expect(Instruments.ukulele.singleStringChoices.map(\.label) == ["C", "E", "G", "A"])
    }

    @Test func banjoIsOpenGWithAShortFifthString() {
        let banjo = Instruments.banjo
        #expect(banjo.stringCount == 5)
        #expect(banjo.note(at: 4, fret: 0) == Note(.d, octave: 3))
        #expect(banjo.note(at: 1, fret: 0) == Note(.d, octave: 4))
        #expect(banjo.note(at: 5, fret: 4) == nil)
        #expect(banjo.note(at: 5, fret: Instruments.banjoDroneStartFret) == Note(.g, octave: 4))
        #expect(banjo.note(at: 5, fret: 7) == Note(.a, octave: 4))
    }

    @Test func banjoLabelsTellItsTwoDsAndTwoGsApart() {
        #expect(Instruments.banjo.singleStringChoices.map(\.label) == ["Low D", "Low G", "B", "High D", "High G"])
    }

    @Test func mandolinIsTunedInFifths() {
        let mandolin = Instruments.mandolin
        #expect(mandolin.note(at: 4, fret: 0) == Note(.g, octave: 3))
        #expect(mandolin.note(at: 3, fret: 0) == Note(.d, octave: 4))
        #expect(mandolin.note(at: 2, fret: 0) == Note(.a, octave: 4))
        #expect(mandolin.note(at: 1, fret: 0) == Note(.e, octave: 5))
    }

    @Test func everyInstrumentHasAUniqueIdentifier() {
        #expect(Set(Instruments.all.map(\.id)).count == Instruments.all.count)
    }
}
