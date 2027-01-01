import Foundation

extension AppDependencyContainer {
    @MainActor
    func makeFindThemAllViewModel(stopID: String, noteNames: [NoteName]) -> FindThemAllViewModel {
        let instrument = currentInstrument
        return FindThemAllViewModel(
            instrument: instrument,
            hunt: FindThemAllHunt(stopID: stopID, noteNames: noteNames),
            clock: LaunchOverrides.current.clock,
            bonusStars: bonusStarStore,
            lessons: PathLessonStore(),
            notePlayer: makeNotePlayer(soundingFor: .tapping),
            playsNotesOnTap: { TapSoundStore().playsNotesOnTap }
        )
    }

    @MainActor
    func makeIntervalFinderViewModel(stopID: String, pool: IntervalPool) -> IntervalFinderViewModel {
        IntervalFinderViewModel(
            instrument: currentInstrument,
            stopID: stopID,
            pool: pool,
            questionCount: BonusStars.quizQuestionCount,
            scheduler: LaunchOverrides.current.scheduler,
            randomUnit: LaunchOverrides.current.randomUnit,
            bonusStars: bonusStarStore,
            lessons: PathLessonStore(),
            notePlayer: makeNotePlayer(soundingFor: .tapping),
            playsNotesOnTap: { TapSoundStore().playsNotesOnTap }
        )
    }

    @MainActor
    func makeEarDrillViewModel(bonusRun: PathBonusRun?) -> EarDrillViewModel {
        let instrument = currentInstrument
        var round: EarBonusRound?
        var roundItems: [DrillItemKey]?
        if let bonusRun, case .byEar(let pool) = bonusRun.stop.kind {
            round = EarBonusRound(stopID: bonusRun.stop.id, mode: bonusRun.mode, questionCount: BonusStars.quizQuestionCount, noteNames: pool.noteNames)
            roundItems = pool.items
        }
        return EarDrillViewModel(
            instrument: instrument,
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0, instrument: instrument),
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: UserDefaultsDrillProgressRepository(keyPrefix: GameSettingsKeys.earProgressPrefix),
            clock: LaunchOverrides.current.clock,
            scheduler: LaunchOverrides.current.scheduler,
            scope: drillInputFactory.makeScope(focusItems: roundItems, instrument: instrument),
            randomUnit: LaunchOverrides.current.randomUnit,
            notePlayer: makeEarNotePlayer(),
            spokenNotes: LaunchOverrides.current.makeSpokenNoteListener(LaunchOverrides.current.microphonePermission),
            questionSound: LaunchOverrides.current.questionSoundSession,
            spokenAnswerStore: SpokenAnswerStore(),
            round: round,
            bonusStars: bonusStarStore
        )
    }
}
