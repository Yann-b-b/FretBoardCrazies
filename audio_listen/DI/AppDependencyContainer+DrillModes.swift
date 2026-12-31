import Foundation

extension AppDependencyContainer {
    private func standing(for instrument: Instrument) -> PlayerStanding {
        makeRecordAnswerUseCase(instrument: instrument, sprint: nil).standing(now: LaunchOverrides.current.clock.now())
    }

    @MainActor
    func makeFindThemAllViewModel(stopID: String, noteNames: [NoteName]) -> FindThemAllViewModel {
        let instrument = currentInstrument
        return FindThemAllViewModel(
            instrument: instrument,
            standing: standing(for: instrument),
            hunt: FindThemAllHunt(stopID: stopID, noteNames: noteNames),
            clock: LaunchOverrides.current.clock,
            bonusStars: bonusStarStore,
            lessons: PathLessonStore(),
            notePlayer: makeNotePlayer(soundingFor: .tapping),
            playsNotesOnTap: { TapSoundStore().playsNotesOnTap }
        )
    }

    @MainActor
    func makeEarDrillViewModel(bonusRun: PathBonusRun?) -> EarDrillViewModel {
        let instrument = currentInstrument
        var roundItems: [DrillItemKey]?
        if case .byEar(let items) = bonusRun?.stop.kind {
            roundItems = items
        }
        return EarDrillViewModel(
            instrument: instrument,
            standing: standing(for: instrument),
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
            round: bonusRun.map { EarBonusRound(stopID: $0.stop.id, mode: $0.mode, questionCount: BonusStars.earQuestionCount) },
            bonusStars: bonusStarStore
        )
    }
}
