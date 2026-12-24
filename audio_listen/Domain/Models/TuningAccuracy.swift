import Foundation

enum TuningAccuracy: Equatable {
    case flat
    case inTune
    case sharp

    static let inTuneToleranceCents = 5.0

    static func from(cents: Double) -> TuningAccuracy {
        if cents < -inTuneToleranceCents { return .flat }
        if cents > inTuneToleranceCents { return .sharp }
        return .inTune
    }
}

extension DetectedPitch {
    var centsFromNote: Double {
        guard frequency > 0 else { return 0 }
        return 1200 * log2(frequency / note.frequency)
    }
}
