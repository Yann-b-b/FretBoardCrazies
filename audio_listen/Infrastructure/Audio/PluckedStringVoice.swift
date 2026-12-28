import Foundation

struct PluckedStringVoice {
    private struct Partial {
        var latestSample: Double
        var sampleBeforeLatest: Double
        let feedbackOfLatest: Double
        let feedbackOfSampleBeforeLatest: Double
    }

    private enum Shape {
        static let mostHarmonics = 24
        static let highestFrequencyShareOfSampleRate = 0.45
        static let decayedToShare = 0.001
        static let sustainReferenceFrequency = 110.0
        static let sustainShareKeptPerOctave = 0.85
        static let centsPerOctave = 1_200.0
        static let inaudibleLevel = 0.0005
    }

    private var partials: [Partial]
    private var levelOfSlowestFade: Double
    private let slowestDecayPerSample: Double
    private var gain = 1.0
    private var gainChangePerSample = 1.0

    init(frequency: Double, timbre: PluckedStringTimbre, sampleRate: Double) {
        let stringFrequencies = Self.stringFrequencies(around: frequency, detunedByCents: timbre.courseDetuneCents)
        let highestFrequency = sampleRate * Shape.highestFrequencyShareOfSampleRate
        let harmonics = (1...Shape.mostHarmonics).filter { Double($0) * frequency <= highestFrequency || $0 == 1 }
        let shares = harmonics.map { harmonic in
            sin(Double(harmonic) * .pi * timbre.pluckPositionAlongString) / pow(Double(harmonic), timbre.harmonicRolloff)
        }
        let levelPerShare = timbre.level / (shares.map(abs).reduce(0, +) * Double(stringFrequencies.count))
        let sustainSeconds = timbre.sustainSeconds
            * pow(Shape.sustainShareKeptPerOctave, log2(frequency / Shape.sustainReferenceFrequency))
        let decaysPerSample = harmonics.map { harmonic in
            let secondsToFade = sustainSeconds / (1 + timbre.highHarmonicDamping * Double(harmonic * harmonic - 1))
            return pow(Shape.decayedToShare, 1 / (secondsToFade * sampleRate))
        }
        partials = stringFrequencies.flatMap { stringFrequency in
            harmonics.indices.map { index in
                Self.partial(
                    radiansPerSample: 2 * .pi * stringFrequency * Double(harmonics[index]) / sampleRate,
                    level: shares[index] * levelPerShare,
                    decayPerSample: decaysPerSample[index]
                )
            }
        }
        levelOfSlowestFade = timbre.level
        slowestDecayPerSample = decaysPerSample[0]
    }

    var hasFadedOut: Bool {
        levelOfSlowestFade * gain < Shape.inaudibleLevel
    }

    mutating func nextSample() -> Float {
        var sum = 0.0
        for index in partials.indices {
            let partial = partials[index]
            let sample = partial.feedbackOfLatest * partial.latestSample
                - partial.feedbackOfSampleBeforeLatest * partial.sampleBeforeLatest
            partials[index].sampleBeforeLatest = partial.latestSample
            partials[index].latestSample = sample
            sum += sample
        }
        let heard = sum * gain
        gain *= gainChangePerSample
        levelOfSlowestFade *= slowestDecayPerSample
        return Float(heard)
    }

    mutating func fadeOut(overSeconds seconds: Double, sampleRate: Double) {
        gainChangePerSample = pow(Shape.decayedToShare, 1 / (seconds * sampleRate))
    }

    private static func stringFrequencies(around frequency: Double, detunedByCents cents: Double) -> [Double] {
        guard cents > 0 else { return [frequency] }
        let ratio = pow(2, cents / 2 / Shape.centsPerOctave)
        return [frequency / ratio, frequency * ratio]
    }

    private static func partial(radiansPerSample: Double, level: Double, decayPerSample: Double) -> Partial {
        Partial(
            latestSample: level / decayPerSample * sin(-radiansPerSample),
            sampleBeforeLatest: level / (decayPerSample * decayPerSample) * sin(-2 * radiansPerSample),
            feedbackOfLatest: 2 * decayPerSample * cos(radiansPerSample),
            feedbackOfSampleBeforeLatest: decayPerSample * decayPerSample
        )
    }
}
