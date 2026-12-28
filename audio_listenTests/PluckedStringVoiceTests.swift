import Foundation
import Testing
@testable import audio_listen

private enum Listening {
    static let sampleRate = 44_100.0
    static let seconds = 0.25
    static let searchedCentsEachWay = 30.0
    static let centsPerOctave = 1_200.0

    static func samples(of note: Note, on instrument: Instrument, seconds: Double = seconds, sampleRate: Double = sampleRate) -> [Float] {
        var voice = PluckedStringVoice(
            frequency: note.frequency,
            timbre: PluckedStringTimbre.timbre(of: instrument),
            sampleRate: sampleRate
        )
        return (0..<Int(seconds * sampleRate)).map { _ in voice.nextSample() }
    }

    static func strength(of frequency: Double, in samples: [Float], sampleRate: Double) -> Double {
        var inPhase = 0.0
        var quadrature = 0.0
        let radiansPerSample = 2 * Double.pi * frequency / sampleRate
        let count = Double(samples.count)
        for (index, sample) in samples.enumerated() {
            let window = 0.5 - 0.5 * cos(2 * Double.pi * Double(index) / count)
            let weighted = Double(sample) * window
            inPhase += weighted * cos(radiansPerSample * Double(index))
            quadrature += weighted * sin(radiansPerSample * Double(index))
        }
        return (inPhase * inPhase + quadrature * quadrature).squareRoot()
    }

    static func centsOffPitch(of samples: [Float], expected: Double, sampleRate: Double = sampleRate) -> Double {
        var lowestCents = -searchedCentsEachWay
        var highestCents = searchedCentsEachWay
        let coarseSteps = 60
        let coarse = (0...coarseSteps).map { lowestCents + (highestCents - lowestCents) * Double($0) / Double(coarseSteps) }
        let coarseStrengths = coarse.map { strength(of: frequency(expected, offBy: $0), in: samples, sampleRate: sampleRate) }
        let strongest = zip(coarse, coarseStrengths).max { $0.1 < $1.1 }?.0 ?? 0
        lowestCents = strongest - 1
        highestCents = strongest + 1
        for _ in 0..<30 {
            let lowerThird = lowestCents + (highestCents - lowestCents) / 3
            let upperThird = highestCents - (highestCents - lowestCents) / 3
            let lowerStrength = strength(of: frequency(expected, offBy: lowerThird), in: samples, sampleRate: sampleRate)
            let upperStrength = strength(of: frequency(expected, offBy: upperThird), in: samples, sampleRate: sampleRate)
            if lowerStrength < upperStrength {
                lowestCents = lowerThird
            } else {
                highestCents = upperThird
            }
        }
        return (lowestCents + highestCents) / 2
    }

    static func frequency(_ frequency: Double, offBy cents: Double) -> Double {
        frequency * pow(2, cents / centsPerOctave)
    }

    static func loudness(of samples: ArraySlice<Float>) -> Double {
        (samples.reduce(0.0) { $0 + Double($1) * Double($1) } / Double(samples.count)).squareRoot()
    }
}

struct PluckedStringPitchTests {
    private static let equalTemperedCases: [(instrument: Instrument, string: Int, fret: Int, hertz: Double)] = [
        (Instruments.guitar, 6, 0, 82.4069),
        (Instruments.guitar, 5, 0, 110.0),
        (Instruments.guitar, 5, 3, 130.8128),
        (Instruments.guitar, 1, 12, 659.2551),
        (Instruments.bass, 4, 0, 41.2034),
        (Instruments.bass, 1, 7, 146.8324),
        (Instruments.ukulele, 1, 0, 440.0),
        (Instruments.ukulele, 3, 2, 293.6648),
        (Instruments.banjo, 5, 5, 391.9954),
        (Instruments.banjo, 4, 12, 293.6648),
        (Instruments.mandolin, 1, 12, 1_318.5102),
        (Instruments.mandolin, 4, 0, 195.9977)
    ]

    @Test func everyStringAndFretSoundsItsEqualTemperedPitch() throws {
        for testCase in Self.equalTemperedCases {
            let note = try #require(testCase.instrument.note(at: testCase.string, fret: testCase.fret))
            let samples = Listening.samples(of: note, on: testCase.instrument)
            let cents = Listening.centsOffPitch(of: samples, expected: testCase.hertz)
            #expect(abs(cents) < 1, "\(testCase.instrument.name) string \(testCase.string) fret \(testCase.fret) is \(cents) cents off")
        }
    }

    @Test func retunedStringsSoundTheRetunedPitch() throws {
        let dropD = try #require(Tunings.common(for: Instruments.guitar).first { $0.id == "drop-d" })
        let retuned = Instruments.guitar.retuned(to: dropD)
        let lowDHertz = 73.4162
        let fifthFretGHertz = 97.9989
        let open = try #require(retuned.note(at: 6, fret: 0))
        let fifthFret = try #require(retuned.note(at: 6, fret: 5))
        #expect(abs(Listening.centsOffPitch(of: Listening.samples(of: open, on: retuned), expected: lowDHertz)) < 1)
        #expect(abs(Listening.centsOffPitch(of: Listening.samples(of: fifthFret, on: retuned), expected: fifthFretGHertz)) < 1)
    }

    @Test func pitchHoldsAtTheSampleRateOfAPhoneSpeaker() throws {
        let phoneSampleRate = 48_000.0
        let note = Note(.a, octave: 2)
        let samples = Listening.samples(of: note, on: Instruments.guitar, sampleRate: phoneSampleRate)
        #expect(abs(Listening.centsOffPitch(of: samples, expected: 110, sampleRate: phoneSampleRate)) < 1)
    }

    @Test func aSemitoneOffIsHeardAsOffPitch() {
        let samples = Listening.samples(of: Note(.a, octave: 2), on: Instruments.guitar)
        let aSharpHertz = 116.5409
        #expect(abs(Listening.centsOffPitch(of: samples, expected: aSharpHertz)) > 20)
    }
}

struct PluckedStringShapeTests {
    private let note = Note(.g, octave: 3)

    @Test func everyInstrumentIsHeardAndStaysWithinFullScale() throws {
        for instrument in Instruments.all {
            for string in 1...instrument.stringCount {
                let open = try #require(instrument.note(at: string, fret: instrument.strings[string - 1].startFret))
                let samples = Listening.samples(of: open, on: instrument)
                let peak = samples.map(abs).max() ?? 0
                #expect(peak > 0.05, "\(instrument.name) string \(string) is close to silent")
                let loudestAllowed = PluckedStringTimbre.timbre(of: instrument).level + 0.0001
                #expect(Double(peak) <= loudestAllowed)
                let everySampleIsANumber = samples.allSatisfy { $0.isFinite }
                #expect(everySampleIsANumber)
            }
        }
    }

    @Test func theNoteStartsWithoutAClickAndDiesAway() {
        for instrument in Instruments.all {
            let samples = Listening.samples(of: note, on: instrument, seconds: 2)
            let tenthOfASecond = Int(Listening.sampleRate / 10)
            #expect(abs(samples[0]) < 0.001)
            #expect(Listening.loudness(of: samples.suffix(tenthOfASecond)) < Listening.loudness(of: samples.prefix(tenthOfASecond)) / 4)
        }
    }

    @Test func everyInstrumentHasItsOwnTimbre() {
        let timbres = Instruments.all.map(PluckedStringTimbre.timbre(of:))
        for (index, timbre) in timbres.enumerated() {
            #expect(!timbres.dropFirst(index + 1).contains(timbre))
        }
    }

    @Test func theSameNoteSoundsDifferentOnEveryInstrument() {
        let buffers = Instruments.all.map { Listening.samples(of: note, on: $0, seconds: 0.5) }
        for (index, buffer) in buffers.enumerated() {
            for other in buffers.dropFirst(index + 1) {
                let difference = zip(buffer, other).map { Double($0 - $1) }
                let differenceLoudness = (difference.reduce(0) { $0 + $1 * $1 } / Double(difference.count)).squareRoot()
                #expect(differenceLoudness > Listening.loudness(of: buffer[...]) / 10)
            }
        }
    }

    @Test func aRetunedInstrumentKeepsItsFamilyTimbre() throws {
        let dropD = try #require(Tunings.common(for: Instruments.bass).first { $0.id == "drop-d" })
        #expect(PluckedStringTimbre.timbre(of: Instruments.bass.retuned(to: dropD)) == .bass)
    }

    @Test func banjoDiesAwayFasterThanGuitarAndBassRingsLongest() {
        func shareLeftAfterHalfASecond(_ instrument: Instrument) -> Double {
            let samples = Listening.samples(of: note, on: instrument, seconds: 0.6)
            let twentiethOfASecond = Int(Listening.sampleRate / 20)
            return Listening.loudness(of: samples.suffix(twentiethOfASecond)) / Listening.loudness(of: samples.prefix(twentiethOfASecond))
        }
        let banjo = shareLeftAfterHalfASecond(Instruments.banjo)
        let ukulele = shareLeftAfterHalfASecond(Instruments.ukulele)
        let guitar = shareLeftAfterHalfASecond(Instruments.guitar)
        let bass = shareLeftAfterHalfASecond(Instruments.bass)
        #expect(banjo < ukulele)
        #expect(ukulele < guitar)
        #expect(guitar < bass)
    }

    @Test func banjoIsBrighterThanUkulele() {
        func shareOfSoundAboveTheFundamental(_ instrument: Instrument) -> Double {
            let samples = Listening.samples(of: note, on: instrument, seconds: 0.25)
            let fundamental = Listening.strength(of: note.frequency, in: samples, sampleRate: Listening.sampleRate)
            let overtones = (2...8).map { Listening.strength(of: note.frequency * Double($0), in: samples, sampleRate: Listening.sampleRate) }
            return overtones.reduce(0, +) / fundamental
        }
        #expect(shareOfSoundAboveTheFundamental(Instruments.banjo) > 2 * shareOfSoundAboveTheFundamental(Instruments.ukulele))
    }

    @Test func aFadedVoiceIsDropped() {
        var voice = PluckedStringVoice(frequency: 220, timbre: .banjo, sampleRate: Listening.sampleRate)
        #expect(!voice.hasFadedOut)
        voice.fadeOut(overSeconds: 0.04, sampleRate: Listening.sampleRate)
        for _ in 0..<Int(Listening.sampleRate * 0.05) { _ = voice.nextSample() }
        #expect(voice.hasFadedOut)
    }
}

struct PluckedNoteMixTests {
    private func voice() -> PluckedStringVoice {
        PluckedStringVoice(frequency: 110, timbre: .bass, sampleRate: Listening.sampleRate)
    }

    @Test func theMixNeverLeavesFullScaleHoweverManyNotesRing() {
        var sounding: [PluckedStringVoice] = []
        for _ in 0..<40 {
            PluckedNotePlayer.add(voice(), to: &sounding, sampleRate: Listening.sampleRate)
            for _ in 0..<64 {
                let sample = PluckedNotePlayer.nextSample(of: &sounding)
                #expect(abs(sample) <= 0.95)
            }
        }
        #expect(sounding.count <= 12)
    }

    @Test func olderNotesAreFadedOnceFourAreRinging() {
        var sounding: [PluckedStringVoice] = []
        for _ in 0..<6 {
            PluckedNotePlayer.add(voice(), to: &sounding, sampleRate: Listening.sampleRate)
        }
        for _ in 0..<Int(Listening.sampleRate * 0.05) { _ = PluckedNotePlayer.nextSample(of: &sounding) }
        #expect(sounding.filter(\.hasFadedOut).count == 2)
    }
}
