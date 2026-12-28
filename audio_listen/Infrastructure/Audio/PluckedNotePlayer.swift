import AVFoundation
import os

final class PluckedNotePlayer: NotePlaying {
    private enum Mix {
        static let mostVoicesRinging = 4
        static let mostVoicesKept = 12
        static let replacedVoiceFadeSeconds = 0.04
        static let outputLimit: Float = 0.95
    }

    private var engine: AVAudioEngine?
    private let voices: OSAllocatedUnfairLock<[PluckedStringVoice]> = {
        var reserved: [PluckedStringVoice] = []
        reserved.reserveCapacity(Mix.mostVoicesKept)
        return OSAllocatedUnfairLock(initialState: reserved)
    }()
    private var sampleRate = 44_100.0
    private let logger = Logger(subsystem: "com.yannbaglinbunod.fretboardmastery", category: "PluckedNotePlayer")

    func prepare() {
        let preparedEngine = engine ?? makeEngine()
        engine = preparedEngine
        guard !preparedEngine.isRunning else { return }
        do {
            try preparedEngine.start()
        } catch {
            logger.error("The note engine could not start: \(error.localizedDescription, privacy: .public)")
        }
    }

    func play(_ note: Note, on instrument: Instrument) {
        prepare()
        let plucked = PluckedStringVoice(
            frequency: note.frequency,
            timbre: PluckedStringTimbre.timbre(of: instrument),
            sampleRate: sampleRate
        )
        let sampleRate = sampleRate
        voices.withLock { sounding in
            Self.add(plucked, to: &sounding, sampleRate: sampleRate)
        }
    }

    func stop() {
        voices.withLock { $0.removeAll(keepingCapacity: true) }
        engine?.pause()
    }

    static func add(_ plucked: PluckedStringVoice, to sounding: inout [PluckedStringVoice], sampleRate: Double) {
        if sounding.count >= Mix.mostVoicesKept {
            sounding.removeFirst(sounding.count - Mix.mostVoicesKept + 1)
        }
        sounding.append(plucked)
        for index in sounding.indices.dropLast(Mix.mostVoicesRinging) {
            sounding[index].fadeOut(overSeconds: Mix.replacedVoiceFadeSeconds, sampleRate: sampleRate)
        }
    }

    static func nextSample(of sounding: inout [PluckedStringVoice]) -> Float {
        var sum: Float = 0
        for index in sounding.indices {
            sum += sounding[index].nextSample()
        }
        return min(max(sum, -Mix.outputLimit), Mix.outputLimit)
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
        let node = AVAudioSourceNode(format: monoFormat) { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            guard let samples = buffers.first?.mData?.assumingMemoryBound(to: Float.self) else { return noErr }
            voices.withLock { sounding in
                for frame in 0..<Int(frameCount) {
                    samples[frame] = Self.nextSample(of: &sounding)
                }
                sounding.removeAll(where: \.hasFadedOut)
            }
            return noErr
        }
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: monoFormat)
        return engine
    }
}
