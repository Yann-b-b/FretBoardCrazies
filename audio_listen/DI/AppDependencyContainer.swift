//
//  AppDependencyContainer.swift
//  audio_listen
//
//  Assembles dependencies for the app (Factory / DI).
//

import Combine
import Foundation

/// Container that creates and holds app dependencies.
final class AppDependencyContainer {
    static let shared = AppDependencyContainer()

    let allowedStringsStore: GameAllowedStringsStore
    let allowedNoteNamesStore: GameAllowedNoteNamesStore
    let drillProgressRepository: DrillProgressRepositoryProtocol
    let dailyHistoryStore = DailyHistoryStore()
    let playerRecordStore = PlayerRecordStore()
    let styleSettings = StyleSettings(store: StyleSelectionStore())
    let unlockNotices: UnlockNotices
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
        let service = SimulatedSubscriptionService()
        return SubscriptionState(service: service, isSimulated: true, cancelSimulatedSubscription: service.cancelSimulatedSubscription)
        #else
        SubscriptionState(service: StoreKitSubscriptionService(), isSimulated: false)
        #endif
    }

    private init() {
        allowedStringsStore = GameAllowedStringsStore()
        allowedNoteNamesStore = GameAllowedNoteNamesStore()
        allowedNoteNamesProvider = UserDefaultsAllowedNoteNamesProvider(store: allowedNoteNamesStore)
        drillProgressRepository = UserDefaultsDrillProgressRepository()
        playerRecordStore.rebuildFromEarlierData(
            instruments: Instruments.all,
            dailyHistoryStore: dailyHistoryStore,
            progressRepository: drillProgressRepository
        )
        unlockNotices = UnlockNotices(
            playerRecordStore: playerRecordStore,
            seenStore: SeenUnlocksStore(),
            isPro: subscriptionState.$isSubscribed.eraseToAnyPublisher(),
            storedDataChanged: NotificationCenter.default
                .publisher(for: UserDefaults.didChangeNotification)
                .map { _ in }
                .eraseToAnyPublisher()
        )
    }

    var collectionAccess: CollectionAccess {
        CollectionAccess(record: playerRecordStore.load(), isPro: subscriptionState.isSubscribed)
    }

    var activeStyle: ActiveStyle {
        ActiveStyle(selection: styleSettings.selection, access: collectionAccess)
    }

    var clock: Clock { overrides.clock }

    func dailyQuestBoard() -> DailyQuestBoard {
        let now = overrides.clock.now()
        return playerRecordStore.questBoard(quests: overrides.questsForDay(now), now: now)
    }

    @MainActor
    func makeTunerViewModel() -> TunerViewModel {
        TunerViewModel(pitchDetector: overrides.makePitchDetector(), microphonePermission: overrides.microphonePermission)
    }

    @MainActor
    func makeDrillViewModel(focusItems: Set<DrillItemKey>? = nil) -> DrillViewModel {
        let instrument = currentInstrument
        let strings = UserDefaultsAllowedStringsProvider(store: allowedStringsStore, instrument: instrument)
        let names = allowedNoteNamesProvider
        let fretRangeStore = FretRangeStore()
        let isFocused = focusItems != nil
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
            playerRecordStore: playerRecordStore,
            questsForDay: overrides.questsForDay,
            clock: overrides.clock,
            scheduler: overrides.scheduler,
            allowedStrings: { isFocused ? Set(1...instrument.stringCount) : strings.allowedStrings },
            allowedNoteNames: { isFocused ? Set(NoteName.allCases) : names.allowedNoteNames },
            fretRange: { isFocused ? FretRange.firstTwelve.frets : fretRangeStore.load().frets },
            countdownEnabled: UserDefaults.standard.bool(forKey: GameSettingsKeys.countdownEnabled),
            randomUnit: overrides.randomUnit,
            startingCombo: overrides.startingCombo,
            instrument: instrument,
            focusItems: focusItems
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
