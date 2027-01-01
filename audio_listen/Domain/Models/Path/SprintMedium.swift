import Foundation

enum SprintMedium: String, CaseIterable, Identifiable {
    case touch
    case instrument
    case handsFree

    var id: String { rawValue }

    var title: String {
        switch self {
        case .touch: "Touch"
        case .instrument: "Instrument"
        case .handsFree: "Hands-free"
        }
    }

    var summary: String {
        switch self {
        case .touch: "See the note, tap it on the fretboard"
        case .instrument: "See the note, play it on your instrument"
        case .handsFree: "Hear the note, play it without looking"
        }
    }

    var systemImage: String {
        switch self {
        case .touch: InputMode.tapping.systemImage
        case .instrument: InputMode.instrument.systemImage
        case .handsFree: "ear.fill"
        }
    }

    var inputMode: InputMode {
        switch self {
        case .touch: .tapping
        case .instrument, .handsFree: .instrument
        }
    }

    var asksAloud: Bool { self == .handsFree }

    var starScores: [Int] {
        switch self {
        case .touch: [15, 22, 30]
        case .instrument: [8, 11, 15]
        case .handsFree: [6, 9, 12]
        }
    }

    var passScore: Int { starScores[0] }

    var fastAnswerSeconds: TimeInterval {
        switch self {
        case .touch: DrillTuning.fastReactionSeconds
        case .instrument: 4
        case .handsFree: 5
        }
    }

    var answersThatScore: String {
        switch self {
        case .touch: "right first time"
        case .instrument, .handsFree: "right"
        }
    }

    static func offered(toPlayerUsing mode: InputMode) -> [SprintMedium] {
        switch mode {
        case .tapping: [.touch]
        case .instrument: [.instrument, .handsFree, .touch]
        }
    }
}
