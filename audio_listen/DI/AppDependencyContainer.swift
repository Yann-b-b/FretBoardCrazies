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
    let celebratedTrophyStore = CelebratedTrophyStore()
    let styleSettings = StyleSettings(store: StyleSelectionStore())
    let unlockNotices: UnlockNotices
    let notationSettings = NotationSettings(store: NotationStyleStore())
    let subscriptionState = AppDependencyContainer.makeSubscriptionState()
    let progressionSelectionStore = ProgressionSelectionStore()
    let sprintBestStore = SprintBestStore()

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
        playerRecordStore.bringUpToDate(
            instruments: Instruments.all,
            dailyHistoryStore: dailyHistoryStore,
            progressRepository: drillProgressRepository,
            now: overrides.clock.now()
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

    let lastOpenTabStore = LastOpenTabStore()

    var startingTab: AppTab {
        AppTab.opening(overridden: overrides.startingTab, lastOpenName: lastOpenTabStore.load())
    }

    func makePathSessionProgress() -> SessionProgress {
        let chosenGoal = SessionGoal(rawValue: UserDefaults.standard.integer(forKey: GameSettingsKeys.sessionGoal)) ?? .standard
        return SessionProgress(tally: SessionTally(goal: chosenGoal.correctAnswers, correctCount: overrides.startingSessionCount))
    }

    func dailyQuestBoard() -> DailyQuestBoard {
        let now = overrides.clock.now()
        return playerRecordStore.questBoard(quests: overrides.questsForDay(now), now: now)
    }

    @MainActor
    func makeTunerViewModel() -> TunerViewModel {
        TunerViewModel(pitchDetector: overrides.makePitchDetector(), microphonePermission: overrides.microphonePermission)
    }

    @MainActor
    func makeDrillViewModel(focusedDrill: FocusedDrill? = nil) -> DrillViewModel {
        let instrument = currentInstrument
        let input = drillInputFactory.makeInput(mode: selectedInputMode, instrument: instrument)
        let scope = drillInputFactory.makeScope(focusItems: focusedDrill?.items, instrument: instrument)
        let sprint = focusedDrill?.session?.sprintProgress
        let countdownEnabled = UserDefaults.standard.bool(forKey: GameSettingsKeys.countdownEnabled)

        return DrillViewModel(
            input: input.source,
            microphonePermission: input.microphonePermission,
            touchSubmit: input.touchSubmit,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: input.nameNoteProbability, instrument: instrument),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: drillProgressRepository,
            recordAnswer: makeRecordAnswerUseCase(instrument: instrument, session: focusedDrill?.session),
            clock: overrides.clock,
            scheduler: overrides.scheduler,
            allowedStrings: scope.allowedStrings,
            allowedNoteNames: scope.allowedNoteNames,
            fretRange: scope.fretRange,
            pacing: sprint == nil ? .session(countdownEnabled: countdownEnabled) : .sprint,
            randomUnit: overrides.randomUnit,
            startingCombo: overrides.startingCombo,
            instrument: instrument,
            focusItems: scope.focusItems,
            sprint: sprint
        )
    }

    var selectedInputMode: InputMode {
        UserDefaults.standard.bool(forKey: GameSettingsKeys.touchMode) ? .tapping : .instrument
    }

    var drillInputFactory: DrillInputFactory {
        DrillInputFactory(
            overrides: overrides,
            allowedStringsStore: allowedStringsStore,
            allowedNoteNames: allowedNoteNamesProvider,
            fretRangeStore: FretRangeStore()
        )
    }

    func makeSprintProgress(stageID: Int) -> SprintProgress {
        SprintProgress(stageID: stageID, instrument: currentInstrument, bests: sprintBestStore, run: overrides.startingSprintRun)
    }

    func makeRecordAnswerUseCase(instrument: Instrument, session: DrillSession?) -> RecordAnswerUseCase {
        RecordAnswerUseCase(
            instrument: instrument,
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: drillProgressRepository,
            dailyHistory: dailyHistoryStore,
            playerRecord: playerRecordStore,
            questsForDay: overrides.questsForDay,
            session: session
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
