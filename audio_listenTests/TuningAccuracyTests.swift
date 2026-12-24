import Foundation
import Testing
@testable import audio_listen

struct TuningAccuracyTests {
    private let a2 = Note(.a, octave: 2)

    private func pitch(centsFromA2 cents: Double) -> DetectedPitch {
        DetectedPitch(note: a2, frequency: a2.frequency * pow(2, cents / 1200), amplitude: 0.2)
    }

    @Test func exactFrequencyIsZeroCentsAway() {
        #expect(abs(pitch(centsFromA2: 0).centsFromNote) < 0.001)
    }

    @Test func flatFrequencyReportsNegativeCents() {
        #expect(abs(pitch(centsFromA2: -18).centsFromNote + 18) < 0.001)
    }

    @Test func sharpFrequencyReportsPositiveCents() {
        #expect(abs(pitch(centsFromA2: 22).centsFromNote - 22) < 0.001)
    }

    @Test func silentPitchIsZeroCentsAway() {
        #expect(DetectedPitch(note: a2, frequency: 0, amplitude: 0).centsFromNote == 0)
    }

    @Test func withinToleranceIsInTune() {
        #expect(TuningAccuracy.from(cents: TuningAccuracy.inTuneToleranceCents) == .inTune)
        #expect(TuningAccuracy.from(cents: -TuningAccuracy.inTuneToleranceCents) == .inTune)
    }

    @Test func belowToleranceIsFlat() {
        #expect(TuningAccuracy.from(cents: -5.1) == .flat)
    }

    @Test func aboveToleranceIsSharp() {
        #expect(TuningAccuracy.from(cents: 5.1) == .sharp)
    }
}
