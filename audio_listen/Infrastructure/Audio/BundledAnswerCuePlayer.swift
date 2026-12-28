import Foundation

final class BundledAnswerCuePlayer: AnswerCuePlaying {
    private let playSound: (String) -> Void
    private let playbackQueue = DispatchQueue(label: "com.yannbaglinbunod.fretboardmastery.answer-cues", qos: .userInitiated)

    init(playSound: @escaping (String) -> Void = BundledSoundBank().play) {
        self.playSound = playSound
    }

    func play(_ cue: AnswerCue) {
        let name = Self.fileName(of: cue)
        playbackQueue.async { [playSound] in playSound(name) }
    }

    static func fileName(of cue: AnswerCue) -> String {
        switch cue {
        case .right: "answer-right"
        case .wrong: "answer-wrong"
        }
    }
}
