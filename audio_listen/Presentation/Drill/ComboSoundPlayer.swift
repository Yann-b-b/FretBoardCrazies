import AVFoundation
import os

final class ComboSoundPlayer {
    private static let hitFiles: [ComboTier: String] = [
        .one: "combo-hit-1",
        .two: "combo-hit-2",
        .three: "combo-hit-3",
        .four: "combo-hit-4"
    ]

    private static let tierUpFiles: [ComboTier: String] = [
        .two: "combo-tierup-2",
        .three: "combo-tierup-3",
        .four: "combo-tierup-4"
    ]

    private let playSound: (String) -> Void
    private let playbackQueue = DispatchQueue(label: "com.yannbaglinbunod.fretboardmastery.combo-sounds", qos: .userInitiated)
    private var lastTier: ComboTier = .none

    init(playSound: @escaping (String) -> Void = BundledSoundBank().play) {
        self.playSound = playSound
    }

    func play(combo: Int) {
        let sounds = soundNames(reaching: combo)
        guard !sounds.isEmpty else { return }
        playbackQueue.async { [playSound] in
            sounds.forEach(playSound)
        }
    }

    private func soundNames(reaching combo: Int) -> [String] {
        let tier = ComboTier.tier(for: combo)
        let tierUp = tier.rawValue > lastTier.rawValue ? Self.tierUpFiles[tier] : nil
        lastTier = tier
        return [tierUp, Self.hitFiles[tier]].compactMap { $0 }
    }
}

final class BundledSoundBank {
    private var players: [String: AVAudioPlayer] = [:]
    private let logger = Logger(subsystem: "com.yannbaglinbunod.fretboardmastery", category: "ComboSoundPlayer")

    func play(named name: String) {
        guard let player = player(named: name) else { return }
        player.currentTime = 0
        player.play()
    }

    private func player(named name: String) -> AVAudioPlayer? {
        if let existing = players[name] { return existing }
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else {
            logger.error("Combo sound \(name, privacy: .public).wav is missing from the app bundle")
            return nil
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            players[name] = player
            return player
        } catch {
            logger.error("Combo sound \(name, privacy: .public).wav failed to load: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}
