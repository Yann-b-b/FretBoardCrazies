import Foundation

extension AppDependencyContainer {
    private func standing(for instrument: Instrument) -> PlayerStanding {
        makeRecordAnswerUseCase(instrument: instrument, sprint: nil).standing(now: LaunchOverrides.current.clock.now())
    }

    @MainActor
    func makeFindThemAllViewModel() -> FindThemAllViewModel {
        let instrument = currentInstrument
        let scope = drillInputFactory.makeScope(focusItems: nil, instrument: instrument)
        return FindThemAllViewModel(
            instrument: instrument,
            standing: standing(for: instrument),
            frets: scope.fretRange,
            allowedNoteNames: scope.allowedNoteNames,
            clock: LaunchOverrides.current.clock,
            randomUnit: LaunchOverrides.current.randomUnit,
            bests: FindThemAllBestStore(),
            notePlayer: makeNotePlayer(soundingFor: .tapping),
            playsNotesOnTap: { TapSoundStore().playsNotesOnTap }
        )
    }

    @MainActor
    func makeEarDrillViewModel() -> EarDrillViewModel {
        let instrument = currentInstrument
        return EarDrillViewModel(
            instrument: instrument,
            standing: standing(for: instrument),
            selectNextPrompt: SelectNextPromptUseCase(nameNoteProbability: 0, instrument: instrument),
            updateStats: UpdateItemStatsUseCase(),
            progressRepository: UserDefaultsDrillProgressRepository(keyPrefix: GameSettingsKeys.earProgressPrefix),
            clock: LaunchOverrides.current.clock,
            scheduler: LaunchOverrides.current.scheduler,
            scope: drillInputFactory.makeScope(focusItems: nil, instrument: instrument),
            randomUnit: LaunchOverrides.current.randomUnit,
            notePlayer: makeEarNotePlayer(),
            spokenNotes: LaunchOverrides.current.makeSpokenNoteListener(LaunchOverrides.current.microphonePermission),
            questionSound: LaunchOverrides.current.questionSoundSession,
            spokenAnswerStore: SpokenAnswerStore()
        )
    }
}
