import AVFoundation
import os

struct SystemQuestionSoundSession: QuestionSoundSession {
    private let logger = Logger(subsystem: "com.yannbaglinbunod.fretboardmastery", category: "QuestionSoundSession")

    func soundEvenWhenSilenced() {
        #if os(iOS)
        setCategory(.playback)
        #endif
    }

    func followTheSilentSwitch() {
        #if os(iOS)
        setCategory(.ambient)
        #endif
    }

    #if os(iOS)
    private func setCategory(_ category: AVAudioSession.Category) {
        do {
            try AVAudioSession.sharedInstance().setCategory(category)
        } catch {
            logger.error("The audio session could not change to \(category.rawValue, privacy: .public): \(error.localizedDescription, privacy: .public)")
        }
    }
    #endif
}

struct UnchangedQuestionSoundSession: QuestionSoundSession {
    func soundEvenWhenSilenced() {}
    func followTheSilentSwitch() {}
}
