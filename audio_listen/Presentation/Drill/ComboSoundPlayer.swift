import Foundation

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
