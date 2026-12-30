import Foundation
import Testing
@testable import audio_listen

@MainActor
struct AppDependencyContainerTests {
    private let container = AppDependencyContainer.shared

    @Test func theContainerIsShared() {
        #expect(AppDependencyContainer.shared === container)
    }

    @Test func theCurrentInstrumentIsOneOfTheCatalogue() {
        #expect(Instruments.all.contains { $0.id == container.currentInstrument.id })
    }

    @Test func theAppStartsOnTheWelcomeScreen() {
        #expect(container.makeRootViewModel().route == .welcome)
    }

    @Test func eachScreenGetsItsOwnViewModel() {
        #expect(container.makeRootViewModel() !== container.makeRootViewModel())
        #expect(container.makeTunerViewModel() !== container.makeTunerViewModel())
        #expect(container.makeDrillViewModel() !== container.makeDrillViewModel())
    }

    @Test func aNewTunerIsIdle() {
        let tuner = container.makeTunerViewModel()
        #expect(!tuner.isListening)
        #expect(tuner.currentNote == nil)
        #expect(tuner.errorMessage == nil)
    }

    @Test func aNewDrillIsIdleAndReflectsTheStoredProgress() {
        let drill = container.makeDrillViewModel()
        let instrument = container.currentInstrument
        let storedRank = BeltRank.from(
            stats: container.drillProgressRepository.loadAll(for: instrument),
            maxBox: DrillTuning.maxBox,
            universeSize: DrillTuning.universeSize(for: instrument)
        )
        #expect(drill.state == .idle)
        #expect(drill.errorMessage == nil)
        #expect(drill.beltRank == storedRank)
        #expect(drill.todayCount == container.dailyHistoryStore.todayReps(for: instrument, now: .now))
    }

    @Test func inTouchModeTheDrillStartsWithoutAskingForTheMicrophone() {
        let defaults = UserDefaults.standard
        let storedTouchMode = defaults.object(forKey: GameSettingsKeys.touchMode)
        defer { defaults.set(storedTouchMode, forKey: GameSettingsKeys.touchMode) }
        defaults.set(true, forKey: GameSettingsKeys.touchMode)

        let drill = container.makeDrillViewModel()
        drill.start()
        defer { drill.stop() }

        #expect(drill.state != .idle)
        #expect(drill.errorMessage == nil)
        #expect(!drill.isMicrophoneAccessDenied)
    }

    @Test func theProgressionSessionStartsFromTheStoredSelection() {
        let session = container.makeProgressionSession()
        let stored = container.progressionSelectionStore
        #expect(session.progression.id == stored.progression.id)
        #expect(session.tonic == stored.tonic)
        #expect(session.rootString == stored.rootString)
        #expect(session.index == 0)
    }

    @Test func debugBuildsUseTheSimulatedSubscription() {
        #if DEBUG
        #expect(container.subscriptionState.isSimulated)
        #else
        #expect(!container.subscriptionState.isSimulated)
        #endif
    }
}
