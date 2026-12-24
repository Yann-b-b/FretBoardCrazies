//
//  AppDependencyContainer.swift
//  audio_listen
//
//  Assembles dependencies for the app (Factory / DI).
//

import Foundation

/// Container that creates and holds app dependencies.
final class AppDependencyContainer {
    static let shared = AppDependencyContainer()

    let allowedStringsStore: GameAllowedStringsStore
    let allowedNoteNamesStore: GameAllowedNoteNamesStore
    let drillProgressRepository: DrillProgressRepositoryProtocol
    let dailyHistoryStore = DailyHistoryStore()
    let achievementStore = AchievementProgressStore()
    let notationSettings = NotationSettings(store: NotationStyleStore())
    let subscriptionState = AppDependencyContainer.makeSubscriptionState()
    let progressionSelectionStore = ProgressionSelectionStore()

    private let selectedInstrumentStore = SelectedInstrumentStore()
    private let inputModeStore = InputModeStore()
    private let allowedNoteNamesProvider: AllowedNoteNamesProviding
    private let overrides = LaunchOverrides.current

    var currentInstrument: Instrument { selectedInstrumentStore.selectedInstrument }

    private static func makeSubscriptionState() -> SubscriptionState {
        #if DEBUG
        SubscriptionState(service: SimulatedSubscriptionService(), isSimulated: true)
        #else
        SubscriptionState(service: StoreKitSubscriptionService(), isSimulated: false)
        #endif
    }

    private init() {
        allowedStringsStore = GameAllowedStringsStore()
        allowedNoteNamesStore = GameAllowedNoteNamesStore()
        allowedNoteNamesProvider = UserDefaultsAllowedNoteNamesProvider(store: allowedNoteNamesStore)
        drillProgressRepository = UserDefaultsDrillProgressRepository()
    }

    @MainActor
    func makeTunerViewModel() -> TunerViewModel {
        TunerViewModel(pitchDetector: overrides.makePitchDetector(), microphonePermission: overrides.microphonePermission)
    }

    @MainActor
    func makeDrillViewModel() -> DrillViewModel {
        let instrument = currentInstrument
        let strings = UserDefaultsAllowedStringsProvider(store: allowedStringsStore, instrument: instrument)
        let names = allowedNoteNamesProvider
        let fretRangeStore = FretRangeStore()
        let touchMode = UserDefaults.standard.bool(forKey: GameSettingsKeys.touchMode)

        let input: NoteInputSource
        let microphonePermission: MicrophonePermissionRequesting?
        let touchSubmit: ((FretPosition) -> Void)?
        let nameNoteProbability: Double
        if touchMode {
            let touch = TouchInputSource(instrument: instrument)
            input = touch
            microphonePermission = nil
            touchSubmit = { [weak touch] position in touch?.submit(position) }
            nameNoteProbability = 0
        } else {
            input = MicNoteSource(detector: overrides.makePitchDetector())
            microphonePermission = overrides.microphonePermission
            touchSubmit = nil
            nameNoteProbability = overrides.nameNoteProbability ?? 0.25
        }

        return DrillViewModel(
            input: input,
            microphonePermission: microphonePermission,
            touchSubmit: touchSubmit,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: nameNoteProbability, instrument: instrument),
            updateStats: UpdateItemStatsUseCase(),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: drillProgressRepository,
            dailyHistoryStore: dailyHistoryStore,
            achievementStore: achievementStore,
            inputMode: touchMode ? .tapping : .instrument,
            clock: overrides.clock,
            scheduler: TimerDrillScheduler(),
            allowedStrings: { strings.allowedStrings },
            allowedNoteNames: { names.allowedNoteNames },
            fretRange: { fretRangeStore.load().frets },
            countdownEnabled: UserDefaults.standard.bool(forKey: GameSettingsKeys.countdownEnabled),
            randomUnit: overrides.randomUnit,
            startingCombo: overrides.startingCombo,
            successHoldSeconds: overrides.successHoldSeconds,
            instrument: instrument
        )
    }

    @MainActor
    func makeRootViewModel() -> RootViewModel {
        RootViewModel(inputModeStore: inputModeStore)
    }

    @MainActor
    func makeProgressionSession() -> ProgressionSession {
        ProgressionSession(
            progression: progressionSelectionStore.progression,
            tonic: progressionSelectionStore.tonic,
            rootString: progressionSelectionStore.rootString,
            displayMode: progressionSelectionStore.displayMode
        )
    }
}
