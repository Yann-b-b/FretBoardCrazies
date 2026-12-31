import SwiftUI

struct FindThemAllView: View {
    @StateObject private var viewModel: FindThemAllViewModel
    private let bonus: PathBonusFocus

    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    static let promptIdentifier = "find-them-all-prompt"
    static let demoTitle = "How it works"

    private var metrics: DrillLayoutMetrics { DrillLayoutMetrics(verticalSizeClass: verticalSizeClass) }
    private var compact: Bool { metrics.compact }
    private var fretboardMinHeight: CGFloat { metrics.fretboardMinHeight }
    private var fretboardMaxHeight: CGFloat { metrics.fretboardMaxHeight }
    private var promptHeight: CGFloat { metrics.promptHeight }
    private var promptNoteSize: CGFloat { metrics.promptNoteSize }
    private var companionHeight: CGFloat { compact ? 40 : 64 }
    private var instrument: Instrument { viewModel.instrument }

    init(viewModel: FindThemAllViewModel, bonus: PathBonusFocus) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.bonus = bonus
    }

    var body: some View {
        VStack(spacing: compact ? Spacing.small : Spacing.large) {
            DrillHeader(
                title: title,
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
            content
        }
        .padding(.horizontal, compact ? Spacing.medium : Spacing.xLarge)
        .padding(.vertical, compact ? Spacing.small : Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: compact ? .top : .center)
        .background { PaperBackdrop(assetName: "bg-drill") }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.stop() }
        }
        .onDisappear { viewModel.stop() }
        .sensoryFeedback(trigger: viewModel.state.round?.found.count ?? 0) { old, new in new > old ? .success : nil }
        .sensoryFeedback(trigger: viewModel.lastWrongPosition) { _, wrongPosition in wrongPosition == nil ? nil : .error }
    }

    private var title: String {
        guard viewModel.state.round != nil else { return bonus.title }
        return "\(bonus.title) · note \(viewModel.noteNumber) of \(viewModel.hunt.noteNames.count)"
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            setup
        case .demo(let demo):
            demoView(demo)
        case .finding(let round, _):
            roundView(round)
        case .finished(let result):
            BonusResultCard(
                heading: "\(bonus.title) · all found",
                stars: result.stars,
                score: "\(result.wrongTaps)",
                scoreCaption: "\(result.wrongTaps == 1 ? "wrong tap" : "wrong taps") in \(Self.seconds(result.seconds))",
                isNewBest: result.isNewBest,
                bestStars: result.bestStars,
                nextStarNote: Self.nextStarNote(after: result),
                feathersJustUnlocked: result.feathersJustUnlocked,
                onAgain: viewModel.start,
                onReturn: bonus.onReturn
            )
        }
    }

    static func seconds(_ seconds: TimeInterval) -> String {
        "\(Int(seconds.rounded())) s"
    }

    static func nextStarNote(after result: FindThemAllResult) -> String {
        switch result.stars {
        case BonusStars.perStop:
            "All \(BonusStars.perStop) stars"
        case 2:
            "Third star: no wrong tap inside \(seconds(BonusStars.secondsAllowedForThreeStars(noteCount: result.noteCount)))"
        default:
            "Second star: \(BonusStars.mostWrongTapsForTwoStars) wrong taps or fewer"
        }
    }

    @ViewBuilder
    private var setup: some View {
        PathBonusFocusRow(focus: bonus)
        FretboardView(minHeight: fretboardMinHeight, instrument: instrument)
            .frame(maxHeight: fretboardMaxHeight)
        Button(action: viewModel.start) {
            Label("Start", systemImage: "play.fill")
        }
        .buttonStyle(.sticker)
        .keyboardShortcut(.space, modifiers: [])
        .frame(maxWidth: .infinity)
        .overlay(alignment: .trailing) {
            if viewModel.demo != nil {
                Button(action: viewModel.showDemo) {
                    Label(Self.demoTitle, systemImage: "lightbulb.fill")
                }
                .buttonStyle(.sticker(.quiet))
            }
        }
    }

    @ViewBuilder
    private func demoView(_ demo: FindThemAllDemo) -> some View {
        let baseName = demo.baseNote.displayName(style: notation.style)
        let movedName = demo.movedNote.displayName(style: notation.style)
        HStack(spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: .wink)
                .frame(height: companionHeight)
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Text("One shape finds every note")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Text("The green dots are every \(baseName). Every \(movedName) is the same shape, \(Self.fretCount(demo.fretsMoved)) higher. The gaps from string to string never change.")
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
        }
        .frame(minHeight: promptHeight)
        FretboardView(
            foundPositions: demo.movedPlaces,
            foundLabel: movedName,
            heatmap: Dictionary(uniqueKeysWithValues: (1...instrument.stringCount).map { (DrillItemKey(noteName: demo.baseNote, string: $0), MasteryLevel.mastered) }),
            namesHeatmapNotes: true,
            minHeight: fretboardMinHeight,
            instrument: instrument
        )
        .frame(maxHeight: fretboardMaxHeight)
        Button(action: viewModel.beginFinding) {
            Label("Start", systemImage: "play.fill")
        }
        .buttonStyle(.sticker)
        .keyboardShortcut(.space, modifiers: [])
        .frame(maxWidth: .infinity)
    }

    private static func fretCount(_ count: Int) -> String {
        count == 1 ? "one fret" : count == 2 ? "two frets" : "\(count) frets"
    }

    @ViewBuilder
    private func roundView(_ round: FindThemAllRound) -> some View {
        let noteName = round.noteName.displayName(style: notation.style)
        HStack(spacing: Spacing.xLarge) {
            CompanionView(look: activeStyle.companion, expression: viewModel.lastWrongPosition == nil ? .idle : .oops)
                .frame(height: companionHeight)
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
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, Spacing.small)
                .accessibilityLabel("\(round.found.count) of \(round.targets.count) found")
        }
        .frame(height: promptHeight)
        FretboardView(
            foundPositions: round.found.sorted { ($0.string, $0.fret) < ($1.string, $1.fret) },
            foundLabel: noteName,
            onTap: { viewModel.tap($0) },
            wrongPosition: viewModel.lastWrongPosition,
            minHeight: fretboardMinHeight,
            instrument: instrument
        )
        .frame(maxHeight: fretboardMaxHeight)
        DrillControlRow(
            onSkip: viewModel.skip,
            onEnd: viewModel.stop,
            onNext: {},
            showsNext: false
        ) {
            Label(wrongTapLine, systemImage: "hand.tap.fill")
                .font(Typeface.body)
                .foregroundStyle(Palette.inkSoft)
        }
    }

    private var wrongTapLine: String {
        switch viewModel.wrongTaps {
        case 0: "No wrong taps"
        case 1: "1 wrong tap"
        default: "\(viewModel.wrongTaps) wrong taps"
        }
    }
}
