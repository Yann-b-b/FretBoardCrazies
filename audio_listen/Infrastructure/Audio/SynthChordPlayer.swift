import AVFoundation
import os

final class SynthChordPlayer: ChordAudioPlaying {
    private struct Voice {
        var frequency: Double
        var level: Float
        var decayPerSample: Float
        var overtoneLevels: SIMD4<Float>
        var isChordNote: Bool
        var samplesBeforeStart: Int
        var phase = 0.0
        var samplesSounded = 0
    }

    private enum Tone {
        static let chordNoteLevel: Float = 0.11
        static let chordDecaySeconds = 1.1
        static let chordOvertoneLevels = SIMD4<Float>(1, 0.45, 0.2, 0.08)
        static let strumSecondsBetweenNotes = 0.018
        static let clickLevel: Float = 0.28
        static let accentedClickLevel: Float = 0.4
        static let clickFrequency = 1_200.0
        static let accentedClickFrequency = 1_800.0
        static let clickDecaySeconds = 0.03
        static let replacedChordFadeSeconds = 0.04
        static let clickOvertoneLevels = SIMD4<Float>(1, 0, 0, 0)
        static let mostVoicesAtOnce = 64
        static let attackSamples = 96
        static let silentLevel: Float = 0.0005
        static let decayedToShare = 0.001
        static let referenceMidiNumber = 69
        static let referenceFrequency = 440.0
        static let semitonesPerOctave = 12.0
        static let outputLimit: Float = 0.95
    }

    private var engine: AVAudioEngine?
    private let voices: OSAllocatedUnfairLock<[Voice]> = {
        var reserved: [Voice] = []
        reserved.reserveCapacity(Tone.mostVoicesAtOnce)
        return OSAllocatedUnfairLock(initialState: reserved)
    }()
    private var sampleRate = 44_100.0

    func prepare() throws {
        #if os(iOS)
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playback, options: [.mixWithOthers])
        try audioSession.setActive(true)
        #endif
        let preparedEngine = engine ?? makeEngine()
        engine = preparedEngine
        if !preparedEngine.isRunning {
            try preparedEngine.start()
        }
    }

    func play(midiNumbers: [Int]) {
        let strumSamples = Int(Tone.strumSecondsBetweenNotes * sampleRate)
        let strummed = midiNumbers.enumerated().map { order, midiNumber in
            Voice(
                frequency: Self.frequency(ofMidiNumber: midiNumber),
                level: Tone.chordNoteLevel,
                decayPerSample: decayPerSample(over: Tone.chordDecaySeconds),
                overtoneLevels: Tone.chordOvertoneLevels,
                isChordNote: true,
                samplesBeforeStart: order * strumSamples
            )
        }
        let fadeOfReplacedChord = decayPerSample(over: Tone.replacedChordFadeSeconds)
        voices.withLock { sounding in
            for index in sounding.indices where sounding[index].isChordNote {
                sounding[index].decayPerSample = fadeOfReplacedChord
            }
            sounding.append(contentsOf: strummed.prefix(max(0, Tone.mostVoicesAtOnce - sounding.count)))
        }
    }

    func click(accented: Bool) {
        let click = Voice(
            frequency: accented ? Tone.accentedClickFrequency : Tone.clickFrequency,
            level: accented ? Tone.accentedClickLevel : Tone.clickLevel,
            decayPerSample: decayPerSample(over: Tone.clickDecaySeconds),
            overtoneLevels: Tone.clickOvertoneLevels,
            isChordNote: false,
            samplesBeforeStart: 0
        )
        voices.withLock { sounding in
            if sounding.count < Tone.mostVoicesAtOnce { sounding.append(click) }
        }
    }

    func stop() {
        voices.withLock { $0.removeAll(keepingCapacity: true) }
        engine?.pause()
    }

    private static func frequency(ofMidiNumber midiNumber: Int) -> Double {
        Tone.referenceFrequency * pow(2, Double(midiNumber - Tone.referenceMidiNumber) / Tone.semitonesPerOctave)
    }

    private func decayPerSample(over seconds: Double) -> Float {
        Float(pow(Tone.decayedToShare, 1 / (seconds * sampleRate)))
    }

    private func makeEngine() -> AVAudioEngine {
        let engine = AVAudioEngine()
        let outputFormat = engine.outputNode.inputFormat(forBus: 0)
        if outputFormat.sampleRate > 0 {
            sampleRate = outputFormat.sampleRate
        }
        guard let monoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            fatalError("A mono float format at \(sampleRate) Hz could not be made")
        }
        let voices = voices
        let sampleRate = sampleRate
        let node = AVAudioSourceNode(format: monoFormat) { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            guard let samples = buffers.first?.mData?.assumingMemoryBound(to: Float.self) else { return noErr }
            voices.withLock { sounding in
                for frame in 0..<Int(frameCount) {
                    samples[frame] = Self.nextSample(of: &sounding, sampleRate: sampleRate)
                }
                sounding.removeAll { $0.samplesSounded > Tone.attackSamples && $0.level < Tone.silentLevel }
            }
            return noErr
        }
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: monoFormat)
        return engine
    }

    private static func nextSample(of sounding: inout [Voice], sampleRate: Double) -> Float {
        var sum: Float = 0
        for index in sounding.indices {
            if sounding[index].samplesBeforeStart > 0 {
                sounding[index].samplesBeforeStart -= 1
                continue
            }
            let voice = sounding[index]
            var wave: Float = 0
            for overtone in 0..<voice.overtoneLevels.scalarCount where voice.overtoneLevels[overtone] > 0 {
                wave += voice.overtoneLevels[overtone] * Float(sin(voice.phase * Double(overtone + 1)))
            }
            let attack = min(1, Float(voice.samplesSounded) / Float(Tone.attackSamples))
            sum += wave * voice.level * attack
            sounding[index].phase += 2 * .pi * voice.frequency / sampleRate
            sounding[index].level *= voice.decayPerSample
            sounding[index].samplesSounded += 1
        }
        return min(max(sum, -Tone.outputLimit), Tone.outputLimit)
    }
}
