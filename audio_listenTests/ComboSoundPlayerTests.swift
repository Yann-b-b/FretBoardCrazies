import Foundation
import Testing
@testable import audio_listen

private final class SlowAudioDevice: @unchecked Sendable {
    private static let longestWaitSeconds = 5.0

    private let released = DispatchSemaphore(value: 0)
    private let finished = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var playedNames: [String] = []
    private var callerWaitedForTheDevice = false

    var played: [String] { lock.withLock { playedNames } }
    var blockedItsCaller: Bool { lock.withLock { callerWaitedForTheDevice } }

    func play(named name: String) {
        let wasReleased = released.wait(timeout: .now() + Self.longestWaitSeconds) == .success
        lock.withLock {
            callerWaitedForTheDevice = callerWaitedForTheDevice || !wasReleased
            playedNames.append(name)
        }
        finished.signal()
    }

    func release(sounds count: Int) {
        for _ in 0..<count { released.signal() }
    }

    func waitUntilPlayed(sounds count: Int) -> Bool {
        (0..<count).allSatisfy { _ in finished.wait(timeout: .now() + Self.longestWaitSeconds) == .success }
    }
}

struct ComboSoundPlayerTests {
    @Test func askingForASoundDoesNotWaitForTheAudioDevice() {
        let device = SlowAudioDevice()
        let player = ComboSoundPlayer(playSound: device.play)
        player.play(combo: ComboMilestones.firstMilestone)
        device.release(sounds: 1)
        #expect(device.waitUntilPlayed(sounds: 1))
        #expect(!device.blockedItsCaller)
        #expect(device.played == ["combo-tierup-2"])
    }

    @Test func onlyAMilestoneMakesASound() {
        let silentCombos = (1...60).filter { !ComboMilestones.isMilestone($0) }
        #expect(silentCombos.allSatisfy { ComboSoundPlayer.soundName(reaching: $0) == nil })
        #expect(ComboMilestones.all == [5, 10, 25, 50, 100, 200, 300, 400, 500, 750, 1000, 2000])
        #expect(ComboMilestones.all.allSatisfy { ComboSoundPlayer.soundName(reaching: $0) != nil })
    }

    @Test func biggerMilestonesSoundBigger() {
        #expect(ComboSoundPlayer.soundName(reaching: 5) == "combo-tierup-2")
        #expect(ComboSoundPlayer.soundName(reaching: 10) == "combo-tierup-2")
        #expect(ComboSoundPlayer.soundName(reaching: 25) == "combo-tierup-3")
        #expect(ComboSoundPlayer.soundName(reaching: 50) == "combo-tierup-3")
        #expect(ComboSoundPlayer.soundName(reaching: 100) == "combo-tierup-4")
        #expect(ComboSoundPlayer.soundName(reaching: 2000) == "combo-tierup-4")
    }
}
