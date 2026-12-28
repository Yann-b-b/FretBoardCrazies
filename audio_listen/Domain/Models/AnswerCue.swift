import Foundation

enum AnswerCue: Equatable {
    case right
    case wrong

    var secondsHeldFromListening: TimeInterval {
        switch self {
        case .right: 0
        case .wrong: 0.5
        }
    }
}
