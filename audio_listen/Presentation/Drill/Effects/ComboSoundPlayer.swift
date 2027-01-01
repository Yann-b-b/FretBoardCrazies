import Foundation

final class ComboSoundPlayer {
    private static let smallMilestoneSound = "combo-tierup-2"
    private static let mediumMilestoneSound = "combo-tierup-3"
    private static let largeMilestoneSound = "combo-tierup-4"
    private static let firstMediumMilestone = 25
    private static let firstLargeMilestone = 100

    private let playSound: (String) -> Void
    private let playbackQueue = DispatchQueue(label: "com.yannbaglinbunod.fretboardmastery.combo-sounds", qos: .userInitiated)

    init(playSound: @escaping (String) -> Void = BundledSoundBank().play) {
        self.playSound = playSound
    }

    func play(combo: Int) {
        guard let sound = Self.soundName(reaching: combo) else { return }
        playbackQueue.async { [playSound] in
            playSound(sound)
        }
    }

    static func soundName(reaching combo: Int) -> String? {
        guard ComboMilestones.isMilestone(combo) else { return nil }
        if combo >= firstLargeMilestone { return largeMilestoneSound }
        if combo >= firstMediumMilestone { return mediumMilestoneSound }
        return smallMilestoneSound
    }
}
