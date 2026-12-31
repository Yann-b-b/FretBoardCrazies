import SwiftUI

struct DrillView: View {
    @StateObject private var viewModel: DrillViewModel
    private let allowedStringsStore: GameAllowedStringsStore
    private let allowedNoteNamesStore: GameAllowedNoteNamesStore
    private let instrument: Instrument
    private let focus: DrillFocus?

    @State private var allowedStrings: Set<Int> = []
    @State private var allowedNoteNames: Set<NoteName> = []
    @State private var comboSound = ComboSoundPlayer()
    @State private var beltBurst = false
    @State private var beltPulse = false
    @State private var isChoosingNote = false
    @AppStorage(GameSettingsKeys.touchMode) private var touchModeOutsideSprints = false
    @AppStorage(GameSettingsKeys.handsFree) private var handsFreeEnabled = false
    @AppStorage(GameSettingsKeys.spaceMode) private var spaceMode = SpaceMode.standard
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @Environment(\.soundEffectsEnabled) private var soundEffectsEnabled
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private static let compactFretboardMinHeight: CGFloat = 120
    private static let regularFretboardMinHeight: CGFloat = 220
    private static let regularFretboardMaxHeight: CGFloat = 320

    private var compact: Bool { verticalSizeClass == .compact }
    private var fretboardMinHeight: CGFloat { compact ? Self.compactFretboardMinHeight : Self.regularFretboardMinHeight }
    private var fretboardMaxHeight: CGFloat { compact ? .infinity : Self.regularFretboardMaxHeight }

    init(viewModel: DrillViewModel, allowedStringsStore: GameAllowedStringsStore, allowedNoteNamesStore: GameAllowedNoteNamesStore, instrument: Instrument = Instruments.guitar, focus: DrillFocus? = nil) {
        self.focus = focus
        _viewModel = StateObject(wrappedValue: viewModel)
        self.allowedStringsStore = allowedStringsStore
        self.allowedNoteNamesStore = allowedNoteNamesStore
        self.instrument = instrument
        _allowedStrings = State(initialValue: allowedStringsStore.load(for: instrument))
        _allowedNoteNames = State(initialValue: allowedNoteNamesStore.load())
    }

    var body: some View {
        VStack(spacing: compact ? Spacing.small : Spacing.large) {
            DrillHeader(
                title: focus?.title ?? "Fretboard Drill",
                tuningName: instrument.tuningName,
                sprint: viewModel.sprint?.standing,
                sprintPassScore: viewModel.sprint?.medium.passScore,
                speedMeter: viewModel.state == .idle ? nil : viewModel.speedMeter,
                comboCount: viewModel.comboCount,
                beltRank: viewModel.beltRank,
                todayCount: viewModel.todayCount,
                beltPulse: beltPulse,
                beltBurst: beltBurst
            )
            if let error = viewModel.errorMessage, !viewModel.isMicrophoneAccessDenied {
                Text(error)
                    .font(Typeface.body)
                    .foregroundStyle(Palette.accent)
                    .multilineTextAlignment(.center)
                    .spacePlate()
            }
            content
        }
        .environment(\.spacePlateOpacity, spaceStep > 0 ? 1 : 0)
        .environment(\.jigglingCombo, viewModel.comboCount)
        .padding(.horizontal, compact ? Spacing.medium : Spacing.xLarge)
        .padding(.vertical, compact ? Spacing.small : Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: compact ? .top : .center)
        .hostingQuestList()
        .background {
            PaperBackdrop(assetName: "bg-drill")
            SpaceBackdrop(depth: Double(spaceStep))
                .animation(spaceFade, value: spaceStep)
        }
        .onAppear {
            allowedStrings = allowedStringsStore.load(for: instrument)
            allowedNoteNames = allowedNoteNamesStore.load()
        }
        .onChange(of: viewModel.comboCount) { oldValue, newValue in
            if newValue > oldValue, soundEffectsEnabled, viewModel.playsComboSounds {
                comboSound.play(combo: newValue)
            }
        }
        .onChange(of: viewModel.state) { _, newState in
            if case .success = newState { return }
            endHeldBeltCelebration()
        }
        .onChange(of: viewModel.beltRank.belt) { oldBelt, newBelt in
            guard newBelt.outranks(oldBelt) else { return }
            celebrateBeltPromotion()
        }
        .onChange(of: handsFreeEnabled) { _, _ in viewModel.handsFreeWasSwitched() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.leaveHandsFreeDrill() }
        }
        .onDisappear { viewModel.leaveDrill() }
        .sensoryFeedback(trigger: viewModel.state, stateFeedback)
        .sensoryFeedback(trigger: viewModel.lastWrongPosition) { _, wrongPosition in
            wrongPosition == nil ? nil : .error
        }
    }

    private var touchMode: Bool {
        viewModel.sprint.map { $0.medium.inputMode == .tapping } ?? touchModeOutsideSprints
    }

    private var isFreePractice: Bool {
        viewModel.sprint == nil
    }

    private var spaceStep: Int {
        guard isFreePractice, spaceMode.isOn, viewModel.state != .idle else { return 0 }
        return SpaceDepth.step(forCombo: viewModel.comboCount)
    }

    private var spaceFade: Animation? {
        ambientMotionEnabled ? .easeInOut(duration: SpaceBackdrop.fadeSeconds) : nil
    }

    private func stateFeedback(from oldState: DrillState, to newState: DrillState) -> SensoryFeedback? {
        switch (oldState, newState) {
        case (_, .success): .success
        case (.idle, .countdown), (.idle, .playing): .impact(weight: .medium)
        case (_, .idle): .impact(weight: .light)
        default: nil
        }
    }

    private func celebrateBeltPromotion() {
        guard ambientMotionEnabled else {
            beltBurst = true
            beltPulse = true
            return
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            beltBurst = true
            beltPulse = true
        }
        Task {
            do {
                try await Task.sleep(for: .seconds(1))
            } catch {
                return
            }
            withAnimation(.easeOut(duration: 0.4)) {
                beltBurst = false
                beltPulse = false
            }
        }
    }

    private func endHeldBeltCelebration() {
        guard !ambientMotionEnabled else { return }
        beltBurst = false
        beltPulse = false
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            if let result = viewModel.sprint?.result, let focus, let onSprintAgain = focus.onSprintAgain {
                SprintResultCard(result: result, returnTitle: focus.returnTitle, onAgain: onSprintAgain, onReturn: focus.onReturn)
            } else {
                setup
            }
        case .countdown(_, let prompt), .playing(_, let prompt), .success(_, let prompt):
            promptView(prompt, success: answeredSuccess)
            controlRow { roundStatus }
        }
    }

    private var answeredSuccess: DrillAnswerFeedback.Success? {
        guard case .success(let reactionTime, _) = viewModel.state else { return nil }
        return DrillAnswerFeedback.Success(reactionTime: reactionTime, announcement: viewModel.announcement)
    }

    @ViewBuilder
    private var roundStatus: some View {
        if case .countdown(let remaining, _) = viewModel.state {
            DrillCountdownStatus(remaining: remaining)
        } else {
            listeningStatus
        }
    }

    private var listeningStatus: some View {
        DrillListeningStatus(touchMode: touchMode, detectedNote: viewModel.detectedNote, handsFreePhase: handsFreePhase)
    }

    @ViewBuilder
    private var setup: some View {
        if let focus {
            DrillFocusRow(focus: focus)
        } else {
            DrillSetupRow(
                questBoard: viewModel.questBoard,
                instrument: instrument,
                allowedStrings: allowedStrings,
                allowedNoteNames: allowedNoteNames,
                onChooseStrings: chooseStrings,
                onChooseNoteNames: chooseNoteNames,
                isChoosingNote: $isChoosingNote
            )
        }
        FretboardView(heatmap: focus?.heatmap ?? [:], namesHeatmapNotes: focus != nil, minHeight: fretboardMinHeight, instrument: instrument)
            .frame(maxHeight: fretboardMaxHeight)
            .overlay {
                if viewModel.isMicrophoneAccessDenied {
                    MicrophoneAccessNotice()
                        .padding(Spacing.large)
                }
            }
        Button(action: viewModel.start) {
            Label(sprintIsUnderWay ? "Continue" : "Start", systemImage: "play.fill")
        }
        .buttonStyle(.sticker)
        .keyboardShortcut(.space, modifiers: [])
        .disabled(focus == nil && allowedStrings.isEmpty)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .leading) { DayRunLine(dayStreak: viewModel.dayStreak, practisedToday: viewModel.todayCount > 0) }
        .overlay(alignment: .trailing) {
            if focus == nil {
                DrillModeSwitch()
            }
        }
    }

    private var handsFreePhase: HandsFreePhase? {
        guard viewModel.isHandsFree else { return nil }
        return viewModel.isSpeaking ? .speaking : .listening
    }

    private var sprintIsUnderWay: Bool {
        viewModel.sprint?.run != nil
    }

    private func chooseStrings(_ strings: Set<Int>) {
        allowedStrings = strings
        allowedStringsStore.save(strings, for: instrument)
    }

    private func chooseNoteNames(_ names: Set<NoteName>) {
        allowedNoteNames = names
        allowedNoteNamesStore.save(names)
    }

    private func promptView(_ prompt: DrillPrompt, success: DrillAnswerFeedback.Success?) -> some View {
        DrillPromptView(
            prompt: prompt,
            reveal: success != nil,
            upcomingPrompt: viewModel.upcomingPrompt,
            feedback: DrillAnswerFeedback(companionExpression: companionExpression, success: success),
            wrongPosition: viewModel.lastWrongPosition,
            instrument: instrument,
            openStringDrill: viewModel.openStringDrill,
            namesString: !viewModel.coversASingleFreePracticeString,
            fretboardMinHeight: fretboardMinHeight,
            fretboardMaxHeight: fretboardMaxHeight,
            sparksCombo: viewModel.sprint == nil ? viewModel.comboCount : 0,
            onTap: touchMode ? { viewModel.submitTouch($0) } : nil
        )
    }

    private var companionExpression: CompanionExpression {
        if case .success = viewModel.state { return .cheer }
        return viewModel.lastWrongPosition == nil ? .idle : .oops
    }

    private func controlRow(@ViewBuilder status: () -> some View) -> some View {
        DrillControlRow(
            onSkip: viewModel.skip,
            onEnd: viewModel.stop,
            onNext: viewModel.start,
            showsNext: viewModel.sprint == nil,
            status: status
        )
    }
}
