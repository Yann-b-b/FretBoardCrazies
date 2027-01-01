import Foundation

struct HandsFreeSettings: Equatable {
    static let secondsBeforeAnUnansweredPromptIsRepeated: TimeInterval = 6

    var isEnabled: Bool
    var rate: SpeechRate
}
