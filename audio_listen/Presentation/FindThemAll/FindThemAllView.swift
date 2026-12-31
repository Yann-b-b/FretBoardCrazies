import SwiftUI

struct FindThemAllView: View {
    @StateObject private var viewModel: FindThemAllViewModel
    private let allowedNoteNamesStore: GameAllowedNoteNamesStore

    @State private var allowedNoteNames: Set<NoteName> = []
    @State private var isChoosingNote = false
    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    static let promptIdentifier = "find-them-all-prompt"

    private var metrics: DrillLayoutMetrics { DrillLayoutMetrics(verticalSizeClass: verticalSizeClass) }
    private var compact: Bool { metrics.compact }
    private var fretboardMinHeight: CGFloat { metrics.fretboardMinHeight }
    private var fretboardMaxHeight: CGFloat { metrics.fretboardMaxHeight }
    private var promptHeight: CGFloat { metrics.promptHeight }
    private var promptNoteSize: CGFloat { metrics.promptNoteSize }
    private var companionHeight: CGFloat { compact ? 40 : 64 }
    private var instrument: Instrument { viewModel.instrument }

    init(viewModel: FindThemAllViewModel, allowedNoteNamesStore: GameAllowedNoteNamesStore) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.allowedNoteNamesStore = allowedNoteNamesStore
        _allowedNoteNames = State(initialValue: allowedNoteNamesStore.load())
    }

    var body: some View {
        VStack(spacing: compact ? Spacing.small : Spacing.large) {
            DrillHeader(
                title: DrillMode.findThemAll.screenTitle,
                tuningName: instrument.tuningName,
                sprint: nil,
                sprintPassScore: nil,
                speedMeter: nil,
                comboCount: 0,
                beltRank: viewModel.standing.beltRank,
                todayCount: viewModel.standing.todayCount,
                beltPulse: false,
                beltBurst: false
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
        .onAppear { allowedNoteNames = allowedNoteNamesStore.load() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.stop() }
        }
        .onDisappear { viewModel.stop() }
        .sensoryFeedback(trigger: viewModel.state.round?.found.count ?? 0) { old, new in new > old ? .success : nil }
        .sensoryFeedback(trigger: viewModel.lastWrongPosition) { _, wrongPosition in wrongPosition == nil ? nil : .error }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            setup
        case .finding(let round, _):
            roundView(round, result: nil)
        case .complete(let round, let result):
            roundView(round, result: result)
        }
    }

    @ViewBuilder
    private var setup: some View {
        HStack(spacing: Spacing.medium) {
            Text("One note is asked. Tap every place it lives, on all \(instrument.stringCount) strings.")
                .font(Typeface.caption)
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            NoteChoiceChip(allowedNoteNames: allowedNoteNames, onChoose: chooseNoteNames, isChoosing: $isChoosingNote)
        }
        .frame(minHeight: Sizing.tapTarget)
        FretboardView(minHeight: fretboardMinHeight, instrument: instrument)
            .frame(maxHeight: fretboardMaxHeight)
        Button(action: viewModel.start) {
            Label("Start", systemImage: "play.fill")
        }
        .buttonStyle(.sticker)
        .keyboardShortcut(.space, modifiers: [])
        .frame(maxWidth: .infinity)
        .overlay(alignment: .trailing) { DrillModeSwitch() }
    }

    @ViewBuilder
    private func roundView(_ round: FindThemAllRound, result: FindThemAllResult?) -> some View {
        let noteName = round.noteName.displayName(style: notation.style)
        HStack(spacing: Spacing.xLarge) {
            feedback(result)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
                Text("Find every")
                    .font(Typeface.screenTitle)
                    .foregroundStyle(Palette.ink)
                Text(noteName)
                    .font(Typeface.display(promptNoteSize))
                    .foregroundStyle(Palette.accent)
            }
            .fixedSize()
            .layoutPriority(1)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(Self.promptIdentifier)
            Text("\(round.found.count) of \(round.targets.count)")
                .font(Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(result == nil ? Palette.ink : Palette.jade)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, Spacing.small)
                .accessibilityLabel("\(round.found.count) of \(round.targets.count) found")
        }
        .frame(height: promptHeight)
        FretboardView(
            foundPositions: round.found.sorted { ($0.string, $0.fret) < ($1.string, $1.fret) },
            foundLabel: noteName,
            onTap: result == nil ? { viewModel.tap($0) } : nil,
            wrongPosition: viewModel.lastWrongPosition,
            minHeight: fretboardMinHeight,
            instrument: instrument
        )
        .frame(maxHeight: fretboardMaxHeight)
        DrillControlRow(
            onSkip: viewModel.start,
            onEnd: viewModel.stop,
            onNext: viewModel.start,
            showsNext: result != nil
        ) {
            Label("Tap every \(noteName) on the fretboard", systemImage: "hand.tap.fill")
                .font(Typeface.body)
                .foregroundStyle(Palette.inkSoft)
        }
    }

    private func feedback(_ result: FindThemAllResult?) -> some View {
        HStack(spacing: Spacing.small) {
            CompanionView(look: activeStyle.companion, expression: companionExpression(result))
                .frame(height: companionHeight)
            if let result {
                VStack(alignment: .leading, spacing: Spacing.hairline) {
                    Text(result.isNewBest ? "New best!" : "All found!")
                        .font(Typeface.sectionTitle)
                        .foregroundStyle(Palette.jade)
                    Text(timeLine(result))
                        .font(Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.inkSoft)
                }
                .lineLimit(1)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func timeLine(_ result: FindThemAllResult) -> String {
        let time = String(format: "%.1f s", result.seconds)
        guard let best = result.previousBest, !result.isNewBest else { return time }
        return "\(time) · best \(String(format: "%.1f s", best))"
    }

    private func companionExpression(_ result: FindThemAllResult?) -> CompanionExpression {
        if result != nil { return .cheer }
        return viewModel.lastWrongPosition == nil ? .idle : .oops
    }

    private func chooseNoteNames(_ names: Set<NoteName>) {
        allowedNoteNames = names
        allowedNoteNamesStore.save(names)
    }
}
