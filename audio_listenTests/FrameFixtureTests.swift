#if DEBUG
import Combine
import Foundation
import Testing
@testable import audio_listen

@MainActor
struct FrameFixtureTests {
    private static let walkerJSON = """
        {"progress":"midway","startingCombo":13,"nameNoteOnly":true,"microphone":"denied",\
        "pitches":[{"midiNumber":45,"centsOffset":-18,"amplitude":0.12}]}
        """

    private func fixture(_ json: String) throws -> FrameFixture {
        try JSONDecoder().decode(FrameFixture.self, from: Data(json.utf8))
    }

    private func fixture(
        startingCombo: Int = 0,
        nameNoteOnly: Bool = false,
        microphone: String = "granted",
        pitches: String = "[]"
    ) throws -> FrameFixture {
        try fixture("""
            {"progress":"empty","startingCombo":\(startingCombo),"nameNoteOnly":\(nameNoteOnly),\
            "microphone":"\(microphone)","pitches":\(pitches)}
            """)
    }

    @Test func readsTheVariableTheFrameWalkerSets() {
        #expect(FrameFixture.environmentVariable == "FRAME_FIXTURE")
    }

    @Test func decodesTheJSONTheFrameWalkerSends() throws {
        let decoded = try fixture(Self.walkerJSON)
        #expect(decoded.progress == .midway)
        #expect(decoded.startingCombo == 13)
        #expect(decoded.nameNoteOnly)
        #expect(decoded.microphone == .denied)
        #expect(decoded.pitches.count == 1)
        #expect(decoded.pitches[0].midiNumber == 45)
        #expect(decoded.pitches[0].centsOffset == -18)
        #expect(decoded.pitches[0].amplitude == 0.12)
    }

    @Test func everyProgressSeedTheWalkerCanAskForDecodes() throws {
        for name in ["empty", "nearYellowBelt", "midway", "mastered"] {
            let json = """
                {"progress":"\(name)","startingCombo":0,"nameNoteOnly":false,"microphone":"granted","pitches":[]}
                """
            #expect(try fixture(json).progress.rawValue == name)
        }
    }

    @Test func anUnknownProgressSeedIsRejected() {
        #expect(throws: DecodingError.self) {
            try fixture("""
                {"progress":"blackBelt","startingCombo":0,"nameNoteOnly":false,"microphone":"granted","pitches":[]}
                """)
        }
    }

    @Test func aFixtureMissingAFieldIsRejected() {
        #expect(throws: DecodingError.self) {
            try fixture(#"{"progress":"empty","startingCombo":0}"#)
        }
    }

    @Test func overridesCarryTheStartingCombo() throws {
        #expect(try fixture(startingCombo: 49).overrides.startingCombo == 49)
    }

    @Test func overridesHoldTheSuccessStateLongEnoughToCapture() throws {
        let overrides = try fixture().overrides
        #expect(overrides.successHoldSeconds == FrameFixture.successHoldSeconds)
        #expect(overrides.successHoldSeconds > LaunchOverrides().successHoldSeconds)
    }

    @Test func overridesStillAmbientMotionHideTheHomeIndicatorAndSilenceComboSounds() throws {
        let overrides = try fixture().overrides
        #expect(!overrides.ambientMotionEnabled)
        #expect(overrides.homeIndicatorHidden)
        #expect(!overrides.comboSoundsEnabled)
    }

    @Test func nameNoteOnlyForcesNameNotePrompts() throws {
        #expect(try fixture(nameNoteOnly: true).overrides.nameNoteProbability == 1)
        #expect(try fixture(nameNoteOnly: false).overrides.nameNoteProbability == nil)
    }

    @Test func microphoneChoiceBecomesAFixedPermissionThatNeverPrompts() async throws {
        let granted = try fixture(microphone: "granted").overrides.microphonePermission
        let denied = try fixture(microphone: "denied").overrides.microphonePermission
        #expect(granted.status == .granted)
        #expect(await granted.request() == .granted)
        #expect(denied.status == .denied)
        #expect(await denied.request() == .denied)
    }

    @Test func anUnavailableMicrophoneIsGrantedButItsDetectorFailsToStart() async throws {
        let overrides = try fixture(microphone: "unavailable").overrides
        #expect(overrides.microphonePermission.status == .granted)
        #expect(await overrides.microphonePermission.request() == .granted)
        let detector = overrides.makePitchDetector()
        #expect(throws: (any Error).self) { try detector.start() }
    }

    @Test func aGrantedOrDeniedMicrophoneLeavesTheDetectorAbleToStart() throws {
        for microphone in ["granted", "denied"] {
            let detector = try fixture(microphone: microphone).overrides.makePitchDetector()
            try detector.start()
            detector.stop()
        }
    }

    @Test func anUnknownMicrophoneStateIsRejected() {
        #expect(throws: DecodingError.self) { try fixture(microphone: "muted") }
    }

    @Test func theClockIsFrozenOnTheSameDateForEveryLaunch() throws {
        let frozenDay = Calendar.current.dateComponents([.year, .month, .day], from: FrameFixture.frozenNow)
        #expect(frozenDay == DateComponents(year: 2026, month: 12, day: 24))
        #expect(try fixture().overrides.clock.now() == FrameFixture.frozenNow)
        #expect(try fixture(startingCombo: 5).overrides.clock.now() == FrameFixture.frozenNow)
    }

    @Test func randomUnitsStayInRangeAndRepeatAcrossLaunches() throws {
        let firstLaunch = try fixture().overrides.randomUnit
        let secondLaunch = try fixture().overrides.randomUnit
        let firstValues = (0..<200).map { _ in firstLaunch() }
        let secondValues = (0..<200).map { _ in secondLaunch() }
        #expect(firstValues == secondValues)
        #expect(firstValues.allSatisfy { (0..<1).contains($0) })
        #expect(Set(firstValues).count > 150)
    }

    @Test func scriptedDetectorReplaysItsPitchesInOrderAndLoops() async throws {
        let pitches = """
            [{"midiNumber":45,"centsOffset":0,"amplitude":0.2},{"midiNumber":52,"centsOffset":22,"amplitude":0.24}]
            """
        let detector = try fixture(pitches: pitches).overrides.makePitchDetector()
        var received: [DetectedPitch] = []
        let subscription = detector.currentPitch.sink { received.append($0) }
        try detector.start()
        var remainingPolls = 400
        while received.count < 3, remainingPolls > 0 {
            remainingPolls -= 1
            try await Task.sleep(for: .milliseconds(10))
        }
        detector.stop()
        subscription.cancel()

        #expect(received.count >= 3)
        #expect(received.prefix(3).map(\.note) == [Note(.a, octave: 2), Note(.e, octave: 3), Note(.a, octave: 2)])
        #expect(abs(received[0].frequency - 110) < 0.001)
        #expect(abs(received[0].centsFromNote) < 0.001)
        #expect(received[0].amplitude == 0.2)
        #expect(abs(received[1].centsFromNote - 22) < 0.001)
        #expect(received[1].amplitude == 0.24)
    }

    @Test func scriptedDetectorIsSilentAfterStop() async throws {
        let detector = try fixture(pitches: #"[{"midiNumber":45,"centsOffset":0,"amplitude":0.2}]"#).overrides.makePitchDetector()
        var receivedCount = 0
        let subscription = detector.currentPitch.sink { _ in receivedCount += 1 }
        try detector.start()
        detector.stop()
        try await Task.sleep(for: .milliseconds(400))
        subscription.cancel()
        #expect(receivedCount == 0)
    }

    @Test func aFixtureWithoutPitchesGivesASilentMicrophone() async throws {
        let detector = try fixture().overrides.makePitchDetector()
        var receivedCount = 0
        let subscription = detector.currentPitch.sink { _ in receivedCount += 1 }
        try detector.start()
        try await Task.sleep(for: .milliseconds(400))
        detector.stop()
        subscription.cancel()
        #expect(receivedCount == 0)
    }
}

struct LaunchOverridesTests {
    @Test func anOrdinaryLaunchChangesNothing() {
        let overrides = LaunchOverrides()
        #expect(overrides.startingCombo == 0)
        #expect(overrides.successHoldSeconds == 1.0)
        #expect(overrides.nameNoteProbability == nil)
        #expect(overrides.ambientMotionEnabled)
        #expect(!overrides.homeIndicatorHidden)
        #expect(overrides.comboSoundsEnabled)
    }

    @Test func anOrdinaryLaunchUsesTheRealClockAndRealRandomness() {
        let overrides = LaunchOverrides()
        #expect(abs(overrides.clock.now().timeIntervalSinceNow) < 5)
        let values = (0..<50).map { _ in overrides.randomUnit() }
        #expect(values.allSatisfy { (0..<1).contains($0) })
        #expect(Set(values).count > 1)
    }

    @Test func theTestHostLaunchesWithoutAFrameFixture() {
        #expect(FrameFixture.current == nil)
        #expect(LaunchOverrides.current.startingCombo == 0)
    }
}
#endif
