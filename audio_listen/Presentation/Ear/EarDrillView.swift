import SwiftUI

struct EarDrillView: View {
    @StateObject private var viewModel: EarDrillViewModel
    private let allowedStringsStore: GameAllowedStringsStore
    private let allowedNoteNamesStore: GameAllowedNoteNamesStore
    private let bonus: PathBonusFocus?

    @State private var allowedStrings: Set<Int> = []
    @State private var allowedNoteNames: Set<NoteName> = []
    @State private var isChoosingNote = false
    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    static let promptIdentifierPrefix = "ear-prompt-string-"

    private var metrics: DrillLayoutMetrics { DrillLayoutMetrics(verticalSizeClass: verticalSizeClass) }
    private var compact: Bool { metrics.compact }
    private var fretboardMinHeight: CGFloat { metrics.fretboardMinHeight }
    private var fretboardMaxHeight: CGFloat { metrics.fretboardMaxHeight }
    private var promptHeight: CGFloat { metrics.promptHeight }
    private var promptNoteSize: CGFloat { metrics.promptNoteSize }
    private var instrument: Instrument { viewModel.instrument }

    init(viewModel: EarDrillViewModel, allowedStringsStore: GameAllowedStringsStore, allowedNoteNamesStore: GameAllowedNoteNamesStore, bonus: PathBonusFocus?) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.bonus = bonus
        self.allowedStringsStore = allowedStringsStore
        self.allowedNoteNamesStore = allowedNoteNamesStore
        _allowedStrings = State(initialValue: allowedStringsStore.load(for: viewModel.instrument))
        _allowedNoteNames = State(initialValue: allowedNoteNamesStore.load())
    }

    var body: some View {
        VStack(spacing: compact ? Spacing.small : Spacing.large) {
            DrillHeader(
                title: title,
                tuningName: instrument.tuningName,
                sprint: nil,
                sprintPassScore: nil,
                speedMeter: nil,
                comboCount: viewModel.state.prompt == nil ? 0 : viewModel.streak,
                rank: nil
            )
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(Typeface.body)
                    .foregroundStyle(Palette.accent)
            }
            content
        }
        .padding(.horizontal, compact ? Spacing.medium : Spacing.xLarge)
        .padding(.vertical, compact ? Spacing.small : Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: compact ? .top : .center)
        .background { PaperBackdrop(assetName: "bg-drill") }
        .onAppear {
            allowedStrings = allowedStringsStore.load(for: instrument)
            allowedNoteNames = allowedNoteNamesStore.load()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.stop() }
        }
        .onDisappear { viewModel.stop() }
        .sensoryFeedback(trigger: viewModel.state) { _, new in
            if case .success = new { return .success }
            return nil
        }
        .sensoryFeedback(trigger: viewModel.wrongAnswers) { _, wrongAnswers in wrongAnswers.isEmpty ? nil : .error }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            setup
        case .asked(let prompt, _):
            round(prompt, reactionTime: nil)
        case .success(let prompt, let reactionTime):
            round(prompt, reactionTime: reactionTime)
        case .finished(let result):
            if let bonus {
                BonusResultCard(
                    heading: "\(bonus.title) · round over",
                    stars: result.stars,
                    score: "\(result.rightFirstTime)",
                    scoreCaption: "of \(result.questionCount) right first time",
                    isNewBest: result.isNewBest,
                    bestStars: result.bestStars,
                    nextStarNote: Self.nextStarNote(after: result.rightFirstTime),
                    feathersJustUnlocked: result.feathersJustUnlocked,
                    onAgain: { Task { await viewModel.start() } },
                    onReturn: bonus.onReturn
                )
            }
        }
    }

    private var title: String {
        guard let bonus else { return DrillMode.byEar.screenTitle }
        guard let round = viewModel.round, viewModel.state.prompt != nil else { return bonus.title }
        return "\(bonus.title) · \(viewModel.questionNumber) of \(round.questionCount)"
    }

    static func nextStarNote(after rightFirstTime: Int) -> String {
        guard let next = BonusStars.earRightFirstTimeForEachStar.first(where: { rightFirstTime < $0 }) else {
            return "All \(BonusStars.perStop) stars"
        }
        return "\(next) right first time for the next star"
    }

    @ViewBuilder
    private var setup: some View {
        if let bonus {
            PathBonusFocusRow(focus: bonus)
        } else {
            DrillSetupRow(
                questBoard: nil,
                instrument: instrument,
                allowedStrings: allowedStrings,
                allowedNoteNames: allowedNoteNames,
                offersHandsFree: false,
                onChooseStrings: chooseStrings,
                onChooseNoteNames: chooseNoteNames,
                isChoosingNote: $isChoosingNote
            )
        }
        FretboardView(heatmap: bonus?.heatmap ?? [:], namesHeatmapNotes: bonus != nil, minHeight: fretboardMinHeight, instrument: instrument)
            .frame(maxHeight: fretboardMaxHeight)
        Button {
            Task { await viewModel.start() }
        } label: {
            Label("Start", systemImage: "play.fill")
        }
        .buttonStyle(.sticker)
        .keyboardShortcut(.space, modifiers: [])
        .disabled(bonus == nil && allowedStrings.isEmpty)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .leading) {
            if bonus == nil {
                Text("The app plays a note on the glowing string. Name it.")
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                    .lineLimit(2)
                    .frame(maxWidth: Self.setupHintWidth, alignment: .leading)
            }
        }
        .overlay(alignment: .trailing) {
            if bonus == nil {
                DrillModeSwitch()
            }
        }
    }

    private static let setupHintWidth: CGFloat = 200

    @ViewBuilder
    private func round(_ prompt: DrillPrompt, reactionTime: TimeInterval?) -> some View {
        let isAnswered = reactionTime != nil
        let noteName = prompt.targetNote.name.displayName(style: notation.style)
        HStack(spacing: Spacing.xLarge) {
            DrillAnswerFeedback(
                companionExpression: companionExpression(isAnswered: isAnswered),
                success: reactionTime.map { DrillAnswerFeedback.Success(reactionTime: $0, announcement: nil) }
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
                if isAnswered {
                    Text(noteName)
                        .font(Typeface.display(promptNoteSize))
                        .foregroundStyle(Palette.accent)
                } else {
                    Text("Name the note")
                        .font(Typeface.screenTitle)
                        .foregroundStyle(Palette.ink)
                }
                Text("on string \(prompt.string)")
                    .font(Typeface.screenTitle)
                    .foregroundStyle(Palette.ink)
            }
            .fixedSize()
            .layoutPriority(1)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(Self.promptIdentifierPrefix)\(prompt.string)-note-\(prompt.targetNote.name.rawValue)")
            HStack(spacing: Spacing.small) {
                if let reference = viewModel.referenceNote {
                    Button(action: viewModel.hearTheReference) {
                        Label("Open \(reference.name.displayName(style: notation.style))", systemImage: "tuningfork")
                    }
                    .accessibilityHint("Plays the lowest open string to compare with")
                }
                Button(action: viewModel.hearAgain) {
                    Label("Hear again", systemImage: "speaker.wave.2.fill")
                }
            }
            .buttonStyle(.sticker(.quiet))
            .disabled(isAnswered)
            .fixedSize()
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(height: promptHeight)
        FretboardView(
            highlightedString: prompt.string,
            highlightedPosition: isAnswered ? position(of: prompt) : nil,
            revealLabel: isAnswered ? noteName : nil,
            minHeight: fretboardMinHeight,
            instrument: instrument
        )
        .frame(maxHeight: fretboardMaxHeight)
        if viewModel.round?.isAnsweredOnlyBySpeaking == true {
            SpokenAnswerRow(
                isHearing: viewModel.isHearingSpokenAnswers,
                isAnswered: isAnswered,
                onListenAgain: { Task { await viewModel.listenAgain() } }
            )
        } else {
            NoteAnswerPad(
                choices: viewModel.answerChoices,
                wrongAnswers: viewModel.wrongAnswers,
                rightAnswer: isAnswered ? prompt.targetNote.name : nil,
                isHearingSpokenAnswers: viewModel.isHearingSpokenAnswers,
                onChoose: viewModel.answer,
                onToggleSpokenAnswers: viewModel.round == nil ? { Task { await viewModel.toggleSpokenAnswers() } } : nil
            )
        }
        DrillControlRow(
            onEnd: viewModel.stop,
            onNext: viewModel.next,
            showsNext: isAnswered
        ) {
            if !isAnswered {
                answerHint
            }
        }
    }

    @ViewBuilder
    private var answerHint: some View {
        if let problem = viewModel.spokenAnswerProblem {
            Text(problem)
                .font(Typeface.caption)
                .foregroundStyle(Palette.accent)
                .lineLimit(2)
        } else if viewModel.round?.isAnsweredOnlyBySpeaking == true {
            Label("Say the note you hear", systemImage: "mic.fill")
                .font(Typeface.body)
                .foregroundStyle(Palette.inkSoft)
        } else if viewModel.isHearingSpokenAnswers {
            Label("Say the note, or pick it", systemImage: "mic.fill")
                .font(Typeface.body)
                .foregroundStyle(Palette.inkSoft)
        } else {
            Label("Pick the note you hear", systemImage: "hand.tap.fill")
                .font(Typeface.body)
                .foregroundStyle(Palette.inkSoft)
        }
    }

    private func position(of prompt: DrillPrompt) -> FretPosition? {
        instrument.positions(for: prompt.targetNote, maxFretInclusive: instrument.fretCount).first { $0.string == prompt.string }
    }

    private func companionExpression(isAnswered: Bool) -> CompanionExpression {
        if isAnswered { return .cheer }
        return viewModel.wrongAnswers.isEmpty ? .idle : .oops
    }

    private func chooseStrings(_ strings: Set<Int>) {
        allowedStrings = strings
        allowedStringsStore.save(strings, for: instrument)
    }

    private func chooseNoteNames(_ names: Set<NoteName>) {
        allowedNoteNames = names
        allowedNoteNamesStore.save(names)
    }
}

struct SpokenAnswerRow: View {
    let isHearing: Bool
    let isAnswered: Bool
    let onListenAgain: () -> Void

    static let listenAgainTitle = "Listen again"

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Label(isHearing ? "Listening" : "Not listening", systemImage: isHearing ? "waveform" : "mic.slash")
                .font(Typeface.control)
                .foregroundStyle(isHearing ? Palette.onAccent : Palette.ink)
                .padding(.horizontal, Spacing.large)
                .frame(height: NoteAnswerPad.keyHeight)
                .background(isHearing ? Palette.accent : .clear, in: .capsule)
                .paperPanel(cornerRadius: NoteAnswerPad.keyHeight / 2)
            if !isHearing, !isAnswered {
                Button(Self.listenAgainTitle, action: onListenAgain)
                    .buttonStyle(.sticker(.quiet))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: NoteAnswerPad.keyHeight)
    }
}
