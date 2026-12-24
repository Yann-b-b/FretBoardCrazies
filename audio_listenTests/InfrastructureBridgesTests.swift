import Combine
import Foundation
import Testing
@testable import audio_listen

private func isolatedDefaults() -> UserDefaults {
    let suiteName = "InfrastructureBridgesTests-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defaults.removePersistentDomain(forName: suiteName)
    return defaults
}

private final class CountingPitchDetector: PitchDetectorProtocol {
    private(set) var startCount = 0
    private(set) var stopCount = 0
    var startError: Error?
    var currentPitch: AnyPublisher<DetectedPitch, Never> { Empty().eraseToAnyPublisher() }

    func start() throws {
        if let startError { throw startError }
        startCount += 1
    }

    func stop() { stopCount += 1 }
}

struct AllowedTargetsProviderTests {
    @Test func stringsProviderReadsTheStoreForItsOwnInstrument() {
        let store = GameAllowedStringsStore(defaults: isolatedDefaults())
        store.save([6, 5], for: Instruments.guitar)
        store.save([4], for: Instruments.bass)
        #expect(UserDefaultsAllowedStringsProvider(store: store, instrument: Instruments.guitar).allowedStrings == [6, 5])
        #expect(UserDefaultsAllowedStringsProvider(store: store, instrument: Instruments.bass).allowedStrings == [4])
    }

    @Test func stringsProviderSeesAChoiceSavedAfterItWasCreated() {
        let store = GameAllowedStringsStore(defaults: isolatedDefaults())
        let provider = UserDefaultsAllowedStringsProvider(store: store, instrument: Instruments.guitar)
        #expect(provider.allowedStrings == Instruments.guitar.defaultStringChoice.strings)
        store.save([1], for: Instruments.guitar)
        #expect(provider.allowedStrings == [1])
    }

    @Test func noteNamesProviderDefaultsToEveryNoteAndFollowsTheStore() {
        let store = GameAllowedNoteNamesStore(defaults: isolatedDefaults())
        let provider = UserDefaultsAllowedNoteNamesProvider(store: store)
        #expect(provider.allowedNoteNames == Set(NoteName.allCases))
        store.save([.a, .fSharp])
        #expect(provider.allowedNoteNames == [.a, .fSharp])
    }
}

struct NotationSettingsTests {
    @Test func startsFromTheStoredStyle() {
        let defaults = isolatedDefaults()
        NotationStyleStore(defaults: defaults, preferredLanguageCode: "en").save(.solfege)
        let settings = NotationSettings(store: NotationStyleStore(defaults: defaults, preferredLanguageCode: "en"))
        #expect(settings.style == .solfege)
    }

    @Test func startsFromTheLanguagePreferenceWhenNothingIsStored() {
        let english = NotationSettings(store: NotationStyleStore(defaults: isolatedDefaults(), preferredLanguageCode: "en"))
        let french = NotationSettings(store: NotationStyleStore(defaults: isolatedDefaults(), preferredLanguageCode: "fr"))
        #expect(english.style == .preferred(forLanguageCode: "en"))
        #expect(french.style == .preferred(forLanguageCode: "fr"))
    }

    @Test func changingTheStylePersistsItForTheNextLaunch() {
        let defaults = isolatedDefaults()
        let settings = NotationSettings(store: NotationStyleStore(defaults: defaults, preferredLanguageCode: "en"))
        settings.style = .solfege
        #expect(NotationStyleStore(defaults: defaults, preferredLanguageCode: "en").load() == .solfege)
        settings.style = .letters
        #expect(NotationStyleStore(defaults: defaults, preferredLanguageCode: "fr").load() == .letters)
    }

    @Test func changingTheStyleNotifiesObservers() {
        let settings = NotationSettings(store: NotationStyleStore(defaults: isolatedDefaults(), preferredLanguageCode: "en"))
        var notifications = 0
        let subscription = settings.objectWillChange.sink { notifications += 1 }
        settings.style = .solfege
        subscription.cancel()
        #expect(notifications == 1)
    }
}

struct SystemClockTests {
    @Test func reportsTheCurrentTime() {
        let before = Date.now
        let reported = SystemClock().now()
        let after = Date.now
        #expect(before <= reported)
        #expect(reported <= after)
    }
}

@MainActor
struct TimerDrillSchedulerTests {
    private static let interval: TimeInterval = 0.02

    private func wait(milliseconds: Int) async {
        try? await Task.sleep(for: .milliseconds(milliseconds))
    }

    @Test func aDelayedActionRunsOnceAfterItsDelay() async {
        var runs = 0
        let token = TimerDrillScheduler().scheduleAfter(Self.interval) { runs += 1 }
        #expect(runs == 0)
        await wait(milliseconds: 200)
        #expect(runs == 1)
        withExtendedLifetime(token) {}
    }

    @Test func aCancelledDelayedActionNeverRuns() async {
        var runs = 0
        let token = TimerDrillScheduler().scheduleAfter(Self.interval) { runs += 1 }
        token.cancel()
        await wait(milliseconds: 200)
        #expect(runs == 0)
    }

    @Test func aRepeatingActionKeepsTickingUntilCancelled() async {
        var ticks = 0
        let token = TimerDrillScheduler().scheduleRepeating(every: Self.interval) { ticks += 1 }
        var remainingPolls = 400
        while ticks < 3, remainingPolls > 0 {
            remainingPolls -= 1
            await wait(milliseconds: 5)
        }
        #expect(ticks >= 3)
        token.cancel()
        let ticksAtCancel = ticks
        await wait(milliseconds: 200)
        #expect(ticks == ticksAtCancel)
    }
}

struct InputSourceLifecycleTests {
    private struct EngineFailure: Error {}

    @Test func micSourceStartsAndStopsItsDetector() throws {
        let detector = CountingPitchDetector()
        let source = MicNoteSource(detector: detector)
        try source.start()
        source.stop()
        #expect(detector.startCount == 1)
        #expect(detector.stopCount == 1)
    }

    @Test func micSourcePassesOnADetectorFailure() {
        let detector = CountingPitchDetector()
        detector.startError = EngineFailure()
        #expect(throws: EngineFailure.self) {
            try MicNoteSource(detector: detector).start()
        }
    }

    @Test func touchSourceStartsWithoutAMicrophoneAndStillEmitsAfterStop() throws {
        let source = TouchInputSource(instrument: Instruments.bass)
        var received: [Note] = []
        let subscription = source.notes.sink { received.append($0) }
        try source.start()
        source.submit(FretPosition(string: 4, fret: 0))
        source.stop()
        subscription.cancel()
        #expect(received == [Note(.e, octave: 1)])
    }

    @Test func touchSourceUsesItsInstrumentsTuning() {
        let source = TouchInputSource(instrument: Instruments.ukulele)
        var received: [Note] = []
        let subscription = source.notes.sink { received.append($0) }
        source.submit(FretPosition(string: 1, fret: 2))
        subscription.cancel()
        #expect(received.map(\.name) == [.b])
    }
}

struct ComboSoundResourcesTests {
    private static let soundNames = [
        "combo-hit-1", "combo-hit-2", "combo-hit-3", "combo-hit-4",
        "combo-tierup-2", "combo-tierup-3", "combo-tierup-4"
    ]

    @Test(arguments: soundNames)
    func everyComboSoundShipsInTheAppBundle(name: String) {
        #expect(Bundle.main.url(forResource: name, withExtension: "wav") != nil)
    }

    @Test func playingThroughEveryComboTierAndBackDoesNotFail() {
        let player = ComboSoundPlayer()
        for combo in [0, 1, 5, 15, 25, 50, 51, 0, 2] {
            player.play(combo: combo)
        }
    }
}
