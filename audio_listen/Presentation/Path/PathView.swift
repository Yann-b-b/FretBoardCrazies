import SwiftUI

struct PathView: View {
    private let onStartSession: (FocusedDrill) -> Void
    private let onContinueSession: () -> Void
    private let onFreePractice: () -> Void

    @StateObject private var viewModel: PathViewModel
    @ObservedObject private var sessionUnderWay: SessionProgress
    private let hasSessionUnderWay: Bool
    private let dayStreak: Int

    @EnvironmentObject private var notation: NotationSettings
    @AppStorage(GameSettingsKeys.pathMapStyle) private var mapStyle = PathMapStyle.trail

    private enum NoteChipFit {
        case roomy
        case squeezedOntoOneRow

        var font: Font { self == .roomy ? Typeface.control : Typeface.caption }
        var dotSize: CGFloat { self == .roomy ? 12 : 10 }
        var dotMargin: CGFloat { self == .roomy ? Spacing.small : Spacing.xSmall }
        var gapBetweenChips: CGFloat { self == .roomy ? Spacing.small : Spacing.xSmall }
        var trailingPadding: CGFloat { self == .roomy ? Spacing.medium : Spacing.small }
        var smallestTextScale: CGFloat { self == .roomy ? 1 : Typeface.tightFitScale }
    }

    private static let sessionColumnWidth: CGFloat = 346
    private static let summaryBarWidth: CGFloat = 60
    private static let summaryBarHeight: CGFloat = 8
    private static let cardStarSize: CGFloat = 18
    private static let mostNotesShownAsChips = 7

    init(
        makeViewModel: @escaping () -> PathViewModel,
        sessionUnderWay: SessionProgress?,
        dayStreak: Int,
        onStartSession: @escaping (FocusedDrill) -> Void,
        onContinueSession: @escaping () -> Void,
        onFreePractice: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: makeViewModel())
        self.onStartSession = onStartSession
        self.onContinueSession = onContinueSession
        self.onFreePractice = onFreePractice
        hasSessionUnderWay = sessionUnderWay != nil
        self.dayStreak = dayStreak
        _sessionUnderWay = ObservedObject(wrappedValue: sessionUnderWay ?? SessionProgress(tally: SessionTally(goal: SessionGoal.standard.correctAnswers)))
    }

    private var instrument: Instrument { viewModel.instrument }
    private var stages: [PathStage] { viewModel.stages }
    private var progress: PathProgress { viewModel.progress }
    private var session: PathSession { viewModel.session }
    private var tallyUnderWay: SessionTally? {
        hasSessionUnderWay && sessionUnderWay.tally.correctCount > 0 ? sessionUnderWay.tally : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.small) {
                header
                HStack(spacing: Spacing.small) {
                    map
                    PathMapFlipControl(style: $mapStyle)
                }
                if let stage = viewModel.stageWhoseReasonIsOnShow, let reason = stage.reason {
                    PathLessonCard(stage: stage, reason: reason, naming: naming, onDismiss: viewModel.dismissReason)
                } else {
                    HStack(alignment: .top, spacing: Spacing.medium) {
                        if let stage = viewModel.selectedStage {
                            stageCard(stage)
                        }
                        sessionCard
                            .frame(width: Self.sessionColumnWidth)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
        }
        .scrollRestingOnLaunchGrid()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-progress") }
        .onAppear(perform: viewModel.reload)
    }

    private var naming: PathStageNaming {
        PathStageNaming(instrument: instrument, style: notation.style, lastStageIndex: stages.count - 1)
    }

    @ViewBuilder
    private var map: some View {
        switch mapStyle {
        case .trail:
            PathMapView(progress: progress, instrument: instrument, selectedStageIndex: viewModel.selectedStageIndex, dayStreak: dayStreak, onSelect: viewModel.select)
                .id(progress.furthestStage?.index)
        case .neck:
            NeckMapView(progress: progress, instrument: instrument, selectedStageIndex: viewModel.selectedStageIndex, onSelect: viewModel.select)
        }
    }

    private var header: some View {
        HStack(spacing: Spacing.medium) {
            Text("Path")
                .screenTitleStyle()
            Text(instrument.nameWithTuning)
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
            Spacer(minLength: 0)
            Button(action: onFreePractice) {
                Label("Free practice", systemImage: "guitars.fill")
            }
            .buttonStyle(.sticker(.quiet))
            HStack(spacing: Spacing.small) {
                Text("\(progress.completedCount) of \(stages.count) stages")
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
                    .monospacedDigit()
                    .fixedSize()
                Capsule()
                    .fill(Palette.inkFaint)
                    .frame(width: Self.summaryBarWidth, height: Self.summaryBarHeight)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Palette.jade)
                            .frame(width: Self.summaryBarWidth * CGFloat(progress.completedCount) / CGFloat(max(stages.count, 1)))
                    }
            }
            .padding(.horizontal, Spacing.large)
            .frame(height: Sizing.tapTarget)
            .paperPanel(cornerRadius: Sizing.tapTarget / 2)
            .accessibilityElement(children: .combine)
        }
    }

    private func stageCard(_ stage: PathStage) -> some View {
        let status = progress.status(of: stage)
        return VStack(alignment: .leading, spacing: Spacing.small) {
            stageCardHeading(stage)
            if stage.kind == .region, stage.items.count <= Self.mostNotesShownAsChips {
                ViewThatFits(in: .horizontal) {
                    noteChipRow(stage.items, fit: .roomy)
                    noteChipRow(stage.items, fit: .squeezedOntoOneRow)
                }
            }
            if status == .complete {
                HStack(spacing: Spacing.medium) {
                    Button("Practise these notes") { onStartSession(viewModel.unlockedNotesDrill()) }
                        .buttonStyle(.sticker(.quiet))
                        .fixedSize()
                    Text(nextStarNote(for: stage))
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.jade)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel("\(howItWasFinished(stage)). \(nextStarNote(for: stage))")
                }
            } else {
                Text(stageNote(for: stage, status: status))
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
    }

    private func stageCardHeading(_ stage: PathStage) -> some View {
        VStack(alignment: .leading, spacing: Spacing.hairline) {
            HStack(alignment: .center, spacing: Spacing.small) {
                Text("Stage \(stage.number) · \(stage.chapter.shortTitle)")
                    .eyebrowStyle()
                    .lineLimit(1)
                    .minimumScaleFactor(Typeface.tightFitScale)
                Spacer(minLength: 0)
                if stage.reason?.hasMoreToRead == true {
                    Button {
                        viewModel.showReason(for: stage)
                    } label: {
                        Label("Why it matters", systemImage: "book.fill")
                            .font(Typeface.eyebrow)
                            .foregroundStyle(Palette.accent)
                            .frame(minWidth: Sizing.tapTarget, minHeight: Sizing.tapTarget, alignment: .trailing)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .fixedSize()
                    .padding(.vertical, -Spacing.large)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                Text(naming.title(of: stage))
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Typeface.tightFitScale)
                Spacer(minLength: 0)
                sprintBestTag(for: stage)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("path-stage-card")
            PathStageWhyNowLine(stage: stage, instrument: instrument, naming: naming)
        }
    }

    private func sprintBestTag(for stage: PathStage) -> some View {
        let best = progress.sprintBest(of: stage)
        return HStack(spacing: Spacing.small) {
            if best > 0 {
                Text("Best \(best)")
                    .font(Typeface.caption)
                    .foregroundStyle(best >= SprintRun.target ? Palette.jade : Palette.inkSoft)
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityLabel("Sprint best \(best)")
            }
            PathStarRow(earned: progress.stars(of: stage), size: Self.cardStarSize)
        }
    }

    private func nextStarNote(for stage: PathStage) -> String {
        guard let nextScore = PathStars.scoreForNextStar(afterBest: progress.sprintBest(of: stage)) else {
            return "All \(PathStars.scores.count) stars"
        }
        return "Next star at \(nextScore)"
    }

    private func noteChipRow(_ items: [DrillItemKey], fit: NoteChipFit) -> some View {
        HStack(spacing: fit.gapBetweenChips) {
            ForEach(items, id: \.self) { item in
                noteChip(item, fit: fit)
            }
        }
    }

    private func noteChip(_ item: DrillItemKey, fit: NoteChipFit) -> some View {
        let itemStats = viewModel.stats[item]
        let level = MasteryLevel.from(box: itemStats?.box ?? 0, attempts: itemStats?.attempts ?? 0, masteredBox: PathProgress.learnedBox)
        return HStack(spacing: Spacing.xSmall) {
            Circle()
                .fill(Palette.rosewoodLight)
                .frame(width: fit.dotSize + fit.dotMargin, height: fit.dotSize + fit.dotMargin)
                .overlay { MasteryDot(level: level, size: fit.dotSize) }
            Text(item.noteName.displayName(style: notation.style))
                .font(fit.font)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(fit.smallestTextScale)
                .fixedSize(horizontal: fit == .roomy, vertical: true)
        }
        .padding(.leading, Spacing.xSmall)
        .padding(.trailing, fit.trailingPadding)
        .padding(.vertical, Spacing.xSmall)
        .background(Palette.inkFaint, in: .capsule)
    }

    private func howItWasFinished(_ stage: PathStage) -> String {
        progress.hasLearned(stage) && progress.rule != .sprintOnly
            ? "\(progress.learnedCounts[stage.index]) of \(stage.items.count) learned"
            : "Passed by its sprint"
    }

    private func stageNote(for stage: PathStage, status: PathStageStatus) -> String {
        let holds = stage.kind == .boss ? "\(naming.bossScope(of: stage)) " : ""
        let count = "\(progress.learnedCounts[stage.index]) of \(stage.items.count) learned."
        switch status {
        case .complete:
            return howItWasFinished(stage)
        case .current:
            return "\(holds)\(count) \(whatFinishes(stage)) Today's session teaches it."
        case .open:
            return "\(holds)\(count) \(whatFinishes(stage)) \(CompanionLook.name) comes back to it after stage \((progress.currentStage?.number ?? stage.number))."
        case .locked:
            let waitingOn = progress.furthestStage.map { "stage \($0.number)" } ?? "the stage before"
            return "\(holds)Opens when \(waitingOn) is finished. Score \(SprintRun.target) in its sprint to test out of it now."
        }
    }

    private func whatFinishes(_ stage: PathStage) -> String {
        let needed = PathProgress.learnedNeeded(in: stage)
        switch progress.rule {
        case .learnThenStars: return "Learn \(needed) to finish it. Sprint for stars: \(nextStarNote(for: stage).lowercased())."
        case .sprintOnly: return "Score \(SprintRun.target) in its sprint to finish this stage."
        case .either: return "Learn \(needed) or score \(SprintRun.target) in its sprint to finish."
        }
    }

    private var sessionCard: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(sessionTitle)
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
            Text(sessionNote)
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            sessionButtons
        }
        .padding(Spacing.large)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
    }

    private var sessionTitle: String {
        guard let tally = tallyUnderWay else { return "Today's session" }
        return tally.hasReachedGoal ? "Session goal reached" : "Session under way"
    }

    @ViewBuilder
    private var sessionButtons: some View {
        if tallyUnderWay != nil {
            HStack(spacing: Spacing.small) {
                Button("Continue", action: onContinueSession)
                    .buttonStyle(.sticker(.primary, fillsWidth: true))
                Button("Restart") { onStartSession(viewModel.sessionDrill()) }
                    .buttonStyle(.sticker(.quiet, fillsWidth: true))
                    .disabled(session.isEmpty)
            }
        } else {
            HStack(spacing: Spacing.small) {
                Button {
                    onStartSession(viewModel.sessionDrill())
                } label: {
                    Label("Start session", systemImage: "play.fill")
                }
                .buttonStyle(.sticker(.primary, fillsWidth: true))
                .disabled(session.isEmpty)
                if let stage = viewModel.selectedStage {
                    Button(progress.status(of: stage) == .locked ? "Test out" : "Sprint") {
                        onStartSession(viewModel.sprintDrill(for: stage))
                    }
                    .accessibilityHint("One minute on this stage's notes for up to \(PathStars.scores.count) stars")
                    .buttonStyle(.sticker(.quiet))
                }
            }
        }
    }

    private var sessionNote: String {
        if let tally = tallyUnderWay {
            return tally.hasReachedGoal
                ? "\(tally.correctCount) notes right, goal of \(tally.goal) reached. Keep going as long as you like."
                : "\(tally.correctCount) of \(tally.goal) notes right so far."
        }
        guard !session.isEmpty else {
            return "Nothing is due today. Every stage is learned and your reviews are up to date. Free practice is always open."
        }
        let parts = [
            countText(session.newItems.count, singular: "new note", plural: "new notes"),
            countText(session.stageItems.count, singular: "from this stage", plural: "from this stage"),
            countText(session.reviewItems.count, singular: "review", plural: "reviews"),
            countText(session.weakItems.count, singular: "weak spot", plural: "weak spots")
        ].compactMap(\.self)
        return parts.joined(separator: " · ") + ". The goal is \(viewModel.sessionGoal) right answers, and you can keep going after it."
    }

    private func countText(_ count: Int, singular: String, plural: String) -> String? {
        count == 0 ? nil : "\(count) \(count == 1 ? singular : plural)"
    }
}
