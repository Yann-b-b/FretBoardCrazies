import SwiftUI

struct IntervalFinderView: View {
    @StateObject private var viewModel: IntervalFinderViewModel
    private let bonus: PathBonusFocus

    @AppStorage(GameSettingsKeys.intervalWheelShown) private var showsWheel = false
    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    static let promptIdentifierPrefix = "interval-prompt-answer-"
    static let demoTitle = "How it works"

    private var metrics: DrillLayoutMetrics { DrillLayoutMetrics(verticalSizeClass: verticalSizeClass) }
    private var compact: Bool { metrics.compact }
    private var companionHeight: CGFloat { compact ? 40 : 64 }
    private var instrument: Instrument { viewModel.instrument }

    init(viewModel: IntervalFinderViewModel, bonus: PathBonusFocus) {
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
                rank: nil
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
        .sensoryFeedback(trigger: viewModel.rightFirstTime) { old, new in new > old ? .success : nil }
        .sensoryFeedback(trigger: viewModel.lastWrongPosition) { _, wrongPosition in wrongPosition == nil ? nil : .error }
    }

    private var title: String {
        guard viewModel.state.question != nil else { return bonus.title }
        return "\(bonus.title) · \(viewModel.questionNumber) of \(viewModel.questionCount)"
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            setup
        case .demo(let demo):
            demoView(demo)
        case .asked(let question):
            round(question, foundAt: nil)
        case .found(let question, let position):
            round(question, foundAt: position)
        case .finished(let result):
            BonusResultCard(
                heading: "\(bonus.title) · round over",
                award: result.award,
                score: "\(result.rightFirstTime)",
                scoreCaption: "of \(result.questionCount) right first time",
                nextStarNote: BonusResultCard.nextStarNote(afterRightFirstTime: result.rightFirstTime),
                onAgain: viewModel.start,
                onReturn: bonus.onReturn
            )
        }
    }

    @ViewBuilder
    private var setup: some View {
        PathBonusFocusRow(focus: bonus)
        FretboardView(minHeight: metrics.fretboardMinHeight, instrument: instrument)
            .frame(maxHeight: metrics.fretboardMaxHeight)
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
    private func demoView(_ demo: IntervalDemo) -> some View {
        let rootName = demo.question.rootNote.name.displayName(style: notation.style)
        let targetName = demo.question.targetNote.name.displayName(style: notation.style)
        HStack(spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: .wink)
                .frame(height: companionHeight)
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Text("A distance is a shape")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Text(Self.demoLine(demo.question, rootName: rootName, targetName: targetName))
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
        }
        .frame(minHeight: metrics.promptHeight)
        FretboardView(
            highlightedPosition: demo.question.root,
            revealLabel: rootName,
            foundPositions: sorted(demo.question.answers),
            foundLabel: targetName,
            minHeight: metrics.fretboardMinHeight,
            instrument: instrument
        )
        .frame(maxHeight: metrics.fretboardMaxHeight)
        Button(action: viewModel.beginAsking) {
            Label("Start", systemImage: "play.fill")
        }
        .buttonStyle(.sticker)
        .keyboardShortcut(.space, modifiers: [])
        .frame(maxWidth: .infinity)
    }

    static func demoLine(_ question: IntervalQuestion, rootName: String, targetName: String) -> String {
        let nearest = question.nearestAnswer.map { "; the nearest is \(question.shape(to: $0).inWords)" } ?? ""
        return "The \(targetName) dots are the \(question.interval.name) above this \(rootName)\(nearest). \(question.interval.whatItIsFor)"
    }

    private func sorted(_ positions: Set<FretPosition>) -> [FretPosition] {
        positions.sorted { ($0.string, $0.fret) < ($1.string, $1.fret) }
    }

    @ViewBuilder
    private func round(_ question: IntervalQuestion, foundAt foundPosition: FretPosition?) -> some View {
        let rootName = question.rootNote.name.displayName(style: notation.style)
        let targetName = question.targetNote.name.displayName(style: notation.style)
        HStack(spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: expression(foundPosition: foundPosition))
                .frame(height: companionHeight)
            Spacer(minLength: 0)
            prompt(question, rootName: rootName)
            Spacer(minLength: 0)
            Button {
                showsWheel.toggle()
            } label: {
                Label("Wheel", systemImage: showsWheel ? "eye.slash.fill" : "circle.dashed")
            }
            .buttonStyle(.sticker(.quiet))
            .accessibilityLabel(showsWheel ? "Hide the circle of fifths" : "Show the circle of fifths")
        }
        .frame(height: metrics.promptHeight)
        HStack(spacing: Spacing.medium) {
            FretboardView(
                highlightedPosition: question.root,
                revealLabel: rootName,
                foundPositions: foundPosition.map { [$0] } ?? [],
                foundLabel: targetName,
                onTap: { viewModel.tap($0) },
                wrongPosition: viewModel.lastWrongPosition,
                minHeight: metrics.fretboardMinHeight,
                instrument: instrument
            )
            if showsWheel {
                CircleOfFifthsWheel(
                    root: question.rootNote.name,
                    found: foundPosition == nil ? nil : question.targetNote.name,
                    interval: question.interval
                )
                .padding(Spacing.small)
                .paperPanel()
            }
        }
        .frame(maxHeight: metrics.fretboardMaxHeight)
        DrillControlRow(
            onEnd: viewModel.stop,
            onNext: viewModel.next,
            showsNext: foundPosition != nil
        ) {
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Label(statusLine(question, rootName: rootName, targetName: targetName, isFound: foundPosition != nil), systemImage: statusImage(isFound: foundPosition != nil))
                    .font(Typeface.body)
                    .foregroundStyle(foundPosition == nil ? Palette.inkSoft : Palette.jade)
                if let foundPosition {
                    Text("From \(rootName): \(question.shape(to: foundPosition).inWords). \(question.interval.whatItIsFor)")
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(Typeface.tightFitScale)
        }
    }

    private func prompt(_ question: IntervalQuestion, rootName: String) -> some View {
        let answer = question.answers.min { ($0.string, $0.fret) < ($1.string, $1.fret) }
        return HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
            Text("Find the")
                .foregroundStyle(Palette.ink)
            Text(question.interval.name)
                .foregroundStyle(Palette.accent)
            Text("above \(rootName)")
                .foregroundStyle(Palette.ink)
        }
        .font(Typeface.screenTitle)
        .lineLimit(1)
        .minimumScaleFactor(Typeface.tightFitScale)
        .layoutPriority(1)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(answer.map { "\(Self.promptIdentifierPrefix)\($0.string)-\($0.fret)" } ?? Self.promptIdentifierPrefix)
    }

    private func expression(foundPosition: FretPosition?) -> CompanionExpression {
        if foundPosition != nil { return .cheer }
        return viewModel.lastWrongPosition == nil ? .idle : .oops
    }

    private func statusLine(_ question: IntervalQuestion, rootName: String, targetName: String, isFound: Bool) -> String {
        if isFound { return "Correct! \(targetName) is the \(question.interval.name) above \(rootName)" }
        return viewModel.lastWrongPosition == nil ? "Tap the \(question.interval.name)" : "Not there. Try another place"
    }

    private func statusImage(isFound: Bool) -> String {
        if isFound { return "checkmark.circle.fill" }
        return viewModel.lastWrongPosition == nil ? "hand.tap.fill" : "xmark.circle"
    }
}
