import AVFoundation
import os

final class BundledSoundBank {
    private var players: [String: AVAudioPlayer] = [:]
    private let logger = Logger(subsystem: "com.yannbaglinbunod.fretboardmastery", category: "BundledSoundBank")

    func play(named name: String) {
        guard let player = player(named: name) else { return }
        player.currentTime = 0
        player.play()
    }

    private func player(named name: String) -> AVAudioPlayer? {
        if let existing = players[name] { return existing }
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else {
            logger.error("Sound \(name, privacy: .public).wav is missing from the app bundle")
            return nil
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            players[name] = player
            return player
        } catch {
            logger.error("Sound \(name, privacy: .public).wav failed to load: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}
