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
    @State private var checkPop = false
    @State private var beltBurst = false
    @State private var beltPulse = false
    @State private var wigglePhase = false
    @State private var rainbowPhase = 0.0
    @State private var isChoosingNote = false
    @Environment(\.activeStyle) private var activeStyle
    @EnvironmentObject private var notation: NotationSettings
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @Environment(\.soundEffectsEnabled) private var soundEffectsEnabled
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private static let allNotesTag = -1
    private static let noteChoicesPerRow = 6
    private static let comboMaxScale = 1.25
    private static let compactFretboardMinHeight: CGFloat = 120
    private static let regularFretboardMinHeight: CGFloat = 220
    private static let regularFretboardMaxHeight: CGFloat = 320

    private var compact: Bool { verticalSizeClass == .compact }
    private var fretboardMinHeight: CGFloat { compact ? Self.compactFretboardMinHeight : Self.regularFretboardMinHeight }
    private var fretboardMaxHeight: CGFloat { compact ? .infinity : Self.regularFretboardMaxHeight }
    private var headerHeight: CGFloat { compact ? 44 : 72 }
    private var beltHeight: CGFloat { compact ? 36 : 60 }
    private var burstHeight: CGFloat { compact ? 80 : 160 }
    private var flameHeight: CGFloat { compact ? 34 : 60 }
    private var correctHeight: CGFloat { compact ? 40 : 64 }
    private var companionHeight: CGFloat { compact ? 46 : 72 }
    private var promptHeight: CGFloat { compact ? 44 : 72 }
    private var promptNoteSize: CGFloat { compact ? 40 : 64 }
    private var countdownSize: CGFloat { compact ? 36 : 56 }

    private var selectedStringChoice: StringChoice {
        stringChoices.first { $0.strings == allowedStrings } ?? singleStringChoices.first ?? instrument.defaultStringChoice
    }

    private var singleStringChoices: [StringChoice] { instrument.singleStringChoices(style: notation.style) }
    private var cumulativeStringChoices: [StringChoice] { instrument.cumulativeStringChoices(style: notation.style) }
    private var stringChoices: [StringChoice] { singleStringChoices + cumulativeStringChoices }

    private var focusedNoteName: NoteName? {
        allowedNoteNames.count == 1 ? allowedNoteNames.first : nil
    }

    private var stringChoiceSelection: Binding<String> {
        Binding(
            get: { selectedStringChoice.id },
            set: { id in
                guard let choice = stringChoices.first(where: { $0.id == id }) else { return }
                allowedStrings = choice.strings
                allowedStringsStore.save(choice.strings, for: instrument)
            }
        )
    }

    private var noteChoiceSelection: Binding<Int> {
        Binding(
            get: { focusedNoteName?.rawValue ?? Self.allNotesTag },
            set: { raw in
                let names = NoteName(rawValue: raw).map { Set([$0]) } ?? Set(NoteName.allCases)
                allowedNoteNames = names
                allowedNoteNamesStore.save(names)
            }
        )
    }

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
            header
            if let error = viewModel.errorMessage, !viewModel.isMicrophoneAccessDenied {
                Text(error)
                    .font(Typeface.body)
                    .foregroundStyle(Palette.accent)
                    .multilineTextAlignment(.center)
            }
            content
        }
        .padding(.horizontal, compact ? Spacing.medium : Spacing.xLarge)
        .padding(.vertical, compact ? Spacing.small : Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: compact ? .top : .center)
        .hostingQuestList()
        .background { PaperBackdrop(assetName: "bg-drill") }
        .onAppear {
            allowedStrings = allowedStringsStore.load(for: instrument)
            allowedNoteNames = allowedNoteNamesStore.load()
        }
        .onChange(of: viewModel.comboCount) { oldValue, newValue in
            if newValue > oldValue, soundEffectsEnabled {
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
        .sensoryFeedback(trigger: viewModel.state, stateFeedback)
        .sensoryFeedback(trigger: viewModel.lastWrongPosition) { _, wrongPosition in
            wrongPosition == nil ? nil : .error
        }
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

    private var header: some View {
        HStack(spacing: Spacing.medium) {
            Text(focus?.title ?? "Fretboard Drill")
                .screenTitleStyle()
            if let tally = viewModel.sessionTally {
                SessionTallyTag(tally: tally)
            }
            Spacer(minLength: 0)
            comboBadge
            Spacer(minLength: 0)
            rankTag
                .fixedSize()
                .layoutPriority(1)
        }
        .frame(height: headerHeight)
    }

    private var rankTag: some View {
        HStack(spacing: Spacing.small) {
            Image(decorative: viewModel.beltRank.belt.assetName)
                .resizable()
                .scaledToFit()
                .frame(height: beltHeight)
                .scaleEffect(beltPulse ? 1.3 : 1.0)
                .overlay {
                    Image(decorative: "combo-burst")
                        .resizable()
                        .scaledToFit()
                        .frame(height: burstHeight)
                        .opacity(beltBurst ? 1 : 0)
                        .scaleEffect(beltBurst ? 1.2 : 0.6)
                        .allowsHitTesting(false)
                }
            Text("\(viewModel.beltRank.belt.displayName) belt")
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
            Capsule()
                .fill(Palette.inkFaint)
                .frame(width: Spacing.hairline, height: Spacing.large)
            Text("Today")
                .eyebrowStyle()
            Text("\(viewModel.todayCount)")
                .font(Typeface.stat)
                .foregroundStyle(Palette.accent)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(Motion.bouncy, value: viewModel.todayCount)
        }
        .padding(.leading, Spacing.small)
        .padding(.trailing, Spacing.large)
        .frame(height: Sizing.tapTarget)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .accessibilityElement(children: .combine)
    }

    private var comboBadge: some View {
        let showing = viewModel.comboCount >= 2
        let visual = ComboEscalation.visual(for: viewModel.comboCount)
        let scale = min(1.0 + Double(viewModel.comboCount) * 0.05, Self.comboMaxScale)
        return HStack(spacing: Spacing.xSmall) {
            Image(decorative: activeStyle.flame.assetName(for: visual.flameSize))
                .resizable()
                .scaledToFit()
                .frame(height: flameHeight)
                .hueRotation(.degrees(visual.rainbow ? rainbowPhase : 0))
                .offset(x: wigglePhase ? visual.wiggleAmplitude : -visual.wiggleAmplitude)
                .padding(.horizontal, visual.wiggleAmplitude)
                .animation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true), value: wigglePhase)
            Text("\(viewModel.comboCount) combo")
                .font(Typeface.stat)
                .foregroundStyle(visual.rainbow ? AnyShapeStyle(rainbowGradient) : AnyShapeStyle(Palette.accent))
                .hueRotation(.degrees(visual.rainbow ? rainbowPhase : 0))
                .contentTransition(.numericText())
        }
        .padding(.horizontal, Spacing.medium)
        .frame(height: flameHeight)
        .paperPanel(cornerRadius: flameHeight / 2)
        .scaleEffect(scale)
        .opacity(showing ? 1 : 0)
        .frame(height: flameHeight)
        .animation(.spring(response: 0.25, dampingFraction: 0.5), value: viewModel.comboCount)
        .onAppear {
            guard ambientMotionEnabled else { return }
            wigglePhase = true
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rainbowPhase = 360
            }
        }
    }

    private var rainbowGradient: AngularGradient {
        AngularGradient(colors: [.red, .orange, .yellow, .green, .blue, .purple, .red], center: .center)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            if let focus {
                focusRow(focus)
            } else {
                setupRow
            }
            fretboard(FretboardView(heatmap: focus?.heatmap ?? [:], minHeight: fretboardMinHeight, instrument: instrument))
                .overlay {
                    if viewModel.isMicrophoneAccessDenied {
                        MicrophoneAccessNotice()
                            .padding(Spacing.large)
                    }
                }
            Button(action: viewModel.start) {
                Label(sessionIsUnderWay ? "Continue" : "Start", systemImage: "play.fill")
            }
            .buttonStyle(.sticker)
            .keyboardShortcut(.space, modifiers: [])
            .disabled(focus == nil && allowedStrings.isEmpty)
        case .countdown(let remaining, let prompt):
            promptView(prompt, reveal: false)
            controlRow {
                Text("\(remaining)")
                    .font(Typeface.display(countdownSize))
                    .foregroundStyle(Palette.accent)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(Motion.bouncy, value: remaining)
            }
        case .playing(_, let prompt):
            promptView(prompt, reveal: false)
            controlRow { listeningStatus }
        case .success(let time, let prompt):
            promptView(prompt, reveal: true)
            controlRow { successStatus(reactionTime: time) }
        }
    }

    private var sessionIsUnderWay: Bool {
        (viewModel.sessionTally?.correctCount ?? 0) > 0
    }

    private func fretboard(_ board: FretboardView) -> some View {
        board.frame(maxHeight: fretboardMaxHeight)
    }

    private var setupRow: some View {
        HStack(spacing: Spacing.medium) {
            DailyQuestButton(board: viewModel.questBoard)
            Spacer(minLength: 0)
            stringPicker
            notePicker
        }
    }

    private func focusRow(_ focus: DrillFocus) -> some View {
        HStack(spacing: Spacing.medium) {
            Text(focus.detail)
                .font(Typeface.caption)
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button("Free practice", action: focus.onFreePractice)
                .buttonStyle(.sticker(.quiet))
            Button(focus.returnTitle, action: focus.onReturn)
                .buttonStyle(.sticker(.quiet))
        }
    }

    private var stringPicker: some View {
        Menu {
            Picker("One string", selection: stringChoiceSelection) {
                ForEach(singleStringChoices) { Text($0.label).tag($0.id) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            Menu("Several strings") {
                Picker("Several strings", selection: stringChoiceSelection) {
                    ForEach(cumulativeStringChoices) { Text($0.label).tag($0.id) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
        } label: {
            SetupChip(title: "Strings", value: selectedStringChoice.label)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: allowedStrings)
    }

    private var notePicker: some View {
        Button {
            isChoosingNote = true
        } label: {
            SetupChip(title: "Note", value: focusedNoteName?.displayName(style: notation.style) ?? "All notes")
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isChoosingNote, arrowEdge: .top) {
            noteChoices
                .presentationCompactAdaptation(.popover)
        }
        .sensoryFeedback(.selection, trigger: allowedNoteNames)
    }

    private var noteChoices: some View {
        let rows = stride(from: 0, to: NoteName.allCases.count, by: Self.noteChoicesPerRow).map { start in
            Array(NoteName.allCases[start..<min(start + Self.noteChoicesPerRow, NoteName.allCases.count)])
        }
        return VStack(spacing: Spacing.medium) {
            noteChoice("All notes", tag: Self.allNotesTag)
            Grid(horizontalSpacing: Spacing.small, verticalSpacing: Spacing.medium) {
                ForEach(rows, id: \.self) { row in
                    GridRow {
                        ForEach(row, id: \.self) { note in
                            noteChoice(note.displayName(style: notation.style), tag: note.rawValue)
                        }
                    }
                }
            }
        }
        .padding(Spacing.large)
    }

    private func noteChoice(_ title: String, tag: Int) -> some View {
        Button(title) {
            noteChoiceSelection.wrappedValue = tag
            isChoosingNote = false
        }
        .buttonStyle(.sticker(noteChoiceSelection.wrappedValue == tag ? .primary : .quiet))
        .accessibilityAddTraits(noteChoiceSelection.wrappedValue == tag ? .isSelected : [])
    }

    private func promptView(_ prompt: DrillPrompt, reveal: Bool) -> some View {
        VStack(spacing: compact ? Spacing.small : Spacing.medium) {
            switch prompt.direction {
            case .findPosition:
                promptRow(HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
                    Text(prompt.targetNote.name.displayName(style: notation.style))
                        .font(Typeface.display(promptNoteSize))
                        .foregroundStyle(Palette.accent)
                    Text("on string \(prompt.string)")
                        .font(Typeface.screenTitle)
                        .foregroundStyle(Palette.ink)
                }
                .accessibilityElement(children: .combine))
                fretboard(FretboardView(
                    highlightedString: prompt.string,
                    highlightedPosition: reveal ? position(for: prompt) : nil,
                    revealLabel: reveal ? prompt.targetNote.name.displayName(style: notation.style) : nil,
                    onTap: (touchMode && !reveal) ? { viewModel.submitTouch($0) } : nil,
                    wrongPosition: reveal ? nil : viewModel.lastWrongPosition,
                    minHeight: fretboardMinHeight,
                    instrument: instrument
                ))
            case .nameNote:
                promptRow(Text(reveal ? prompt.targetNote.name.displayName(style: notation.style) : "Name this note")
                    .font(reveal ? Typeface.display(promptNoteSize) : Typeface.screenTitle)
                    .foregroundStyle(reveal ? Palette.accent : Palette.ink))
                fretboard(FretboardView(
                    highlightedPosition: position(for: prompt),
                    revealLabel: reveal ? prompt.targetNote.name.displayName(style: notation.style) : nil,
                    minHeight: fretboardMinHeight,
                    instrument: instrument
                ))
            }
        }
    }

    private func promptRow(_ prompt: some View) -> some View {
        prompt
            .frame(maxWidth: .infinity)
            .frame(height: promptHeight)
            .overlay(alignment: .trailing) { upcomingPromptPreview }
    }

    @ViewBuilder
    private var upcomingPromptPreview: some View {
        if let upcoming = viewModel.upcomingPrompt {
            VStack(alignment: .trailing, spacing: Spacing.hairline) {
                Text("Next")
                    .eyebrowStyle()
                Text(summary(ofUpcoming: upcoming))
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.inkSoft)
            }
            .padding(.trailing, Spacing.small)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("upcoming-prompt")
        }
    }

    private func summary(ofUpcoming prompt: DrillPrompt) -> String {
        switch prompt.direction {
        case .findPosition: "\(prompt.targetNote.name.displayName(style: notation.style)) · string \(prompt.string)"
        case .nameNote: "Name a note"
        }
    }

    private func position(for prompt: DrillPrompt) -> FretPosition? {
        instrument.positions(for: prompt.targetNote, maxFretInclusive: instrument.fretCount)
            .first { $0.string == prompt.string }
    }

    private var listeningStatus: some View {
        HStack(spacing: Spacing.small) {
            if touchMode {
                Label("Tap the note on the fretboard", systemImage: "hand.tap.fill")
                    .font(Typeface.body)
                    .foregroundStyle(Palette.inkSoft)
            } else {
                Image(systemName: "waveform")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.accent)
                    .symbolEffect(.variableColor.iterative, isActive: ambientMotionEnabled)
                Text("Detected")
                    .eyebrowStyle()
                Text(viewModel.detectedNote?.displayName(style: notation.style) ?? "—")
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
            }
        }
    }

    private func successStatus(reactionTime: TimeInterval) -> some View {
        HStack(spacing: Spacing.small) {
            Image(decorative: "correct-sticker")
                .resizable()
                .scaledToFit()
                .frame(height: correctHeight)
                .scaleEffect(checkPop ? 1.0 : 0.5)
                .opacity(checkPop ? 1 : 0)
                .onAppear {
                    checkPop = false
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { checkPop = true }
                }
            Text("Correct!")
                .font(Typeface.stat)
                .foregroundStyle(Palette.jade)
                .fixedSize()
            if let announcement = viewModel.announcement {
                Label(announcement.text, systemImage: announcement.systemImage)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.onAccent)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                    .padding(.horizontal, Spacing.medium)
                    .padding(.vertical, Spacing.xSmall)
                    .background(Palette.jade, in: .rect(cornerRadius: Radius.panel))
                    .transition(.scale.combined(with: .opacity))
            } else {
                Text(String(format: "%.2f s", reactionTime))
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.inkSoft)
                    .monospacedDigit()
            }
        }
    }

    private var companionExpression: CompanionExpression {
        if case .success = viewModel.state { return .cheer }
        return viewModel.lastWrongPosition == nil ? .idle : .oops
    }

    private func controlRow(@ViewBuilder status: () -> some View) -> some View {
        HStack(spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: companionExpression)
                .frame(height: companionHeight)
            status()
            Spacer(minLength: 0)
            Button("Skip", action: viewModel.skip)
                .buttonStyle(.sticker(.quiet))
                .keyboardShortcut("s", modifiers: [])
            Button("End", action: viewModel.stop)
                .buttonStyle(.sticker(.destructive))
                .keyboardShortcut(.cancelAction)
            Button("Next", action: viewModel.start)
                .buttonStyle(.sticker)
                .keyboardShortcut(.space, modifiers: [])
        }
        .frame(minHeight: Sizing.controlHeight + Sizing.cutDepth)
    }
}

private struct SetupChip: View {
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: Spacing.small) {
            Text(title)
                .eyebrowStyle()
            Text(value)
                .font(Typeface.control)
                .foregroundStyle(Palette.ink)
            Image(systemName: "chevron.up.chevron.down")
                .font(Typeface.caption)
                .foregroundStyle(Palette.accent)
        }
        .lineLimit(1)
        .padding(.horizontal, Spacing.large)
        .frame(height: Sizing.tapTarget)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .contentShape(.capsule)
        .accessibilityElement(children: .combine)
    }
}

struct DrillFocus {
    let title: String
    let detail: String
    let heatmap: [DrillItemKey: MasteryLevel]
    let returnTitle: String
    let onFreePractice: () -> Void
    let onReturn: () -> Void
}

private struct SessionTallyTag: View {
    let tally: SessionTally

    var body: some View {
        HStack(spacing: Spacing.xSmall) {
            if tally.hasReachedGoal {
                Image(systemName: "checkmark.circle.fill")
            }
            Text("\(tally.correctCount) / \(tally.goal)")
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .font(Typeface.sectionTitle)
        .foregroundStyle(tally.hasReachedGoal ? Palette.jade : Palette.inkSoft)
        .fixedSize()
        .padding(.horizontal, Spacing.medium)
        .padding(.vertical, Spacing.xSmall)
        .paperPanel(cornerRadius: Spacing.large)
        .animation(Motion.bouncy, value: tally.correctCount)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Session")
        .accessibilityValue("\(tally.correctCount) of \(tally.goal) notes\(tally.hasReachedGoal ? ", goal reached" : "")")
    }
}
