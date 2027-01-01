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
    let practiceReminder: PracticeReminder
    let sprintBestStore = SprintBestStore()
    let bonusStarStore = BonusStarStore()
    let pathProgressBuilder = PathProgressBuilder(sprintBests: SprintBestStore())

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
            instruments: TuningStore().instrumentsInEveryTuning(of: Instruments.all),
            dailyHistoryStore: dailyHistoryStore,
            progressRepository: drillProgressRepository,
            path: pathProgressBuilder,
            now: overrides.clock.now()
        )
        practiceReminder = PracticeReminder(
            settingsStore: ReminderSettingsStore(),
            scheduler: overrides.reminderScheduler,
            playerRecord: playerRecordStore,
            clock: overrides.clock
        )
        practiceReminder.refresh()
        unlockNotices = UnlockNotices(
            playerRecordStore: playerRecordStore,
            seenStore: SeenUnlocksStore(),
            pathStars: sprintBestStore.totalStars,
            bonusStars: bonusStarStore.totalStars,
            isPro: subscriptionState.$isSubscribed.eraseToAnyPublisher(),
            storedDataChanged: NotificationCenter.default
                .publisher(for: UserDefaults.didChangeNotification)
                .map { _ in }
                .eraseToAnyPublisher()
        )
    }

    var collectionAccess: CollectionAccess {
        CollectionAccess(record: playerRecordStore.load(), pathStars: sprintBestStore.totalStars(), bonusStars: bonusStarStore.totalStars(), isPro: subscriptionState.isSubscribed)
    }

    var activeStyle: ActiveStyle {
        ActiveStyle(selection: styleSettings.selection, access: collectionAccess)
    }

    var clock: Clock { overrides.clock }

    let lastOpenTabStore = LastOpenTabStore()
    let pathLookedAtMemory = PathLookedAtMemory()

    var startingTab: AppTab {
        AppTab.opening(overridden: overrides.startingTab, lastOpenName: lastOpenTabStore.load())
    }

    func makePathViewModel() -> PathViewModel {
        PathViewModel(
            instrument: currentInstrument,
            progressRepository: drillProgressRepository,
            progressBuilder: pathProgressBuilder,
            bonusProgressBuilder: PathBonusProgressBuilder(stars: bonusStarStore),
            lessons: PathLessonStore(),
            lookedAtMemory: pathLookedAtMemory,
            makeSprintProgress: makeSprintProgress
        )
    }

    func practiceTotals() -> PracticeTotals {
        PracticeTotals(tally: playerRecordStore.load().practice)
    }

    func dailyQuestBoard() -> DailyQuestBoard {
        let now = overrides.clock.now()
        return playerRecordStore.questBoard(quests: overrides.questsForDay(now), now: now)
    }

    @MainActor
    func makeTunerViewModel() -> TunerViewModel {
        let instrument = currentInstrument
        return TunerViewModel(
            pitchDetector: overrides.makePitchDetector(),
            microphonePermission: overrides.microphonePermission,
            retunedInstrument: instrument.tuningName == nil ? nil : instrument
        )
    }

    @MainActor
    func makeDrillViewModel(focusedDrill: FocusedDrill? = nil) -> DrillViewModel {
        let instrument = currentInstrument
        let input = drillInputFactory.makeInput(mode: inputMode(for: focusedDrill), instrument: instrument)
        let scope = drillInputFactory.makeScope(focusItems: focusedDrill?.items, instrument: instrument)
        let sprint = focusedDrill?.sprint
        let countdownEnabled = UserDefaults.standard.bool(forKey: GameSettingsKeys.countdownEnabled)

        return DrillViewModel(
            input: input.source,
            microphonePermission: input.microphonePermission,
            touchSubmit: input.touchSubmit,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: input.nameNoteProbability, instrument: instrument),
            validateNote: ValidateNoteUseCase(),
            stateMachine: DrillStateMachine(),
            progressRepository: drillProgressRepository,
            recordAnswer: makeRecordAnswerUseCase(instrument: instrument, sprint: sprint),
            clock: overrides.clock,
            scheduler: overrides.scheduler,
            allowedStrings: scope.allowedStrings,
            allowedNoteNames: scope.allowedNoteNames,
            fretRange: scope.fretRange,
            pacing: sprint == nil ? .session(countdownEnabled: countdownEnabled) : .sprint,
            randomUnit: overrides.randomUnit,
            startingCombo: overrides.startingCombo,
            startingComboOfLaterRuns: overrides.startingComboOfLaterRuns,
            startingFastAnswers: overrides.startingFastAnswers,
            instrument: instrument,
            focusItems: scope.focusItems,
            promptSequence: focusedDrill.flatMap { $0.asksInOrder ? PromptSequence(items: $0.items) : nil },
            sprint: sprint,
            handsFree: makeHandsFreeCoordinator(for: focusedDrill),
            notePlayer: makeNotePlayer(for: focusedDrill),
            playsNotesOnTap: { TapSoundStore().playsNotesOnTap },
            answerCuePlayer: makeAnswerCuePlayer()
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

    func inputMode(for focusedDrill: FocusedDrill?) -> InputMode {
        focusedDrill?.sprint?.medium.inputMode ?? selectedInputMode
    }

    func makeSprintProgress(stageID: Int, medium: SprintMedium) -> SprintProgress {
        SprintProgress(stageID: stageID, medium: medium, instrument: currentInstrument, bests: sprintBestStore, run: overrides.startingSprintRun)
    }

    func makeRecordAnswerUseCase(instrument: Instrument, sprint: SprintProgress?) -> RecordAnswerUseCase {
        RecordAnswerUseCase(
            instrument: instrument,
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: drillProgressRepository,
            dailyHistory: dailyHistoryStore,
            playerRecord: ReminderRefreshingPlayerRecord(playerRecord: playerRecordStore, reminder: practiceReminder),
            questsForDay: overrides.questsForDay,
            sprint: sprint,
            path: pathProgressBuilder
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
