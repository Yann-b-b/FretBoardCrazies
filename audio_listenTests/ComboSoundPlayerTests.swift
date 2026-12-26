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
        player.play(combo: 2)
        device.release(sounds: 1)
        #expect(device.waitUntilPlayed(sounds: 1))
        #expect(!device.blockedItsCaller)
        #expect(device.played == ["combo-hit-1"])
    }

    @Test func enteringAHigherTierPlaysItsStingerBeforeTheHit() {
        let device = SlowAudioDevice()
        let player = ComboSoundPlayer(playSound: device.play)
        device.release(sounds: 3)
        player.play(combo: ComboTier.tier2Threshold - 1)
        player.play(combo: ComboTier.tier2Threshold)
        #expect(device.waitUntilPlayed(sounds: 3))
        #expect(device.played == ["combo-hit-1", "combo-tierup-2", "combo-hit-2"])
    }

    @Test func aComboBelowTwoIsSilent() {
        let device = SlowAudioDevice()
        let player = ComboSoundPlayer(playSound: device.play)
        device.release(sounds: 1)
        player.play(combo: 1)
        player.play(combo: 2)
        #expect(device.waitUntilPlayed(sounds: 1))
        #expect(device.played == ["combo-hit-1"])
    }
}
