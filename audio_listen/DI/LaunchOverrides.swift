import Foundation

struct LaunchOverrides {
    var clock: Clock = SystemClock()
    var startingCombo = 0
    var successHoldSeconds: TimeInterval = 1.0
    var randomUnit: () -> Double = { Double.random(in: 0..<1) }
    var nameNoteProbability: Double?
    var ambientMotionEnabled = true
    var homeIndicatorHidden = false
    var comboSoundsEnabled = true
    var microphonePermission: MicrophonePermissionRequesting = SystemMicrophonePermission()
    var makePitchDetector: () -> PitchDetectorProtocol = {
        DebouncedPitchDetector(wrapping: AudioKitPitchAdapter(), stabilityDuration: 0.10)
    }

    static var current: LaunchOverrides {
        #if DEBUG
        FrameFixture.current?.overrides ?? LaunchOverrides()
        #else
        LaunchOverrides()
        #endif
    }
}
