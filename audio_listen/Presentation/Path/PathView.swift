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

    private static let sessionColumnWidth: CGFloat = 346
    private static let noteDotSize: CGFloat = 12
    private static let summaryBarWidth: CGFloat = 60
    private static let summaryBarHeight: CGFloat = 8
    private static let cardStarSize: CGFloat = 18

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
                PathMapView(progress: progress, instrument: instrument, selectedStageIndex: viewModel.selectedStageIndex, dayStreak: dayStreak, onSelect: viewModel.select)
                    .id(progress.furthestStage?.index)
                HStack(alignment: .top, spacing: Spacing.medium) {
                    if let lesson = viewModel.lessonOnShow {
                        PathLessonCard(lesson: lesson, onDismiss: viewModel.dismissLesson)
                    } else if let stage = viewModel.selectedStage {
                        stageCard(stage)
                    }
                    sessionCard
                        .frame(width: Self.sessionColumnWidth)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
        }
        .scrollRestingOnLaunchGrid()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-progress") }
        .onAppear(perform: viewModel.reload)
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
            HStack(alignment: .center, spacing: Spacing.small) {
                Text("Stage \(stage.number) · \(stage.chapter.shortTitle)")
                    .eyebrowStyle()
                Spacer(minLength: 0)
                if viewModel.lesson(for: stage) != nil {
                    Button {
                        viewModel.showLesson(for: stage)
                    } label: {
                        Label("Lesson", systemImage: "book.fill")
                            .font(Typeface.eyebrow)
                            .foregroundStyle(Palette.accent)
                            .frame(minWidth: Sizing.tapTarget, minHeight: Sizing.tapTarget, alignment: .trailing)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, -Spacing.large)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                Text(stageTitle(stage))
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                sprintBestTag(for: stage)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("path-stage-card")
            if stage.kind == .region {
                ViewThatFits(in: .horizontal) {
                    noteChipRow(stage.items)
                    VStack(alignment: .leading, spacing: Spacing.small) {
                        noteChipRow(Array(stage.items.prefix((stage.items.count + 1) / 2)))
                        noteChipRow(Array(stage.items.dropFirst((stage.items.count + 1) / 2)))
                    }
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
        .padding(Spacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
    }

    private func stageTitle(_ stage: PathStage) -> String {
        switch stage.kind {
        case .region: "\(stage.strings.map { instrument.stringLabel($0, style: notation.style) }.joined(separator: ", ")) string"
        case .boss: "Boss"
        }
    }

    private func sprintBestTag(for stage: PathStage) -> some View {
        let best = progress.sprintBest(of: stage)
        return HStack(spacing: Spacing.small) {
            Text(best > 0 ? "Sprint best \(best)" : "No sprint yet")
                .font(Typeface.caption)
                .foregroundStyle(best >= SprintRun.target ? Palette.jade : Palette.inkSoft)
                .lineLimit(1)
                .fixedSize()
            PathStarRow(earned: progress.stars(of: stage), size: Self.cardStarSize)
        }
    }

    private func nextStarNote(for stage: PathStage) -> String {
        guard let nextScore = PathStars.scoreForNextStar(afterBest: progress.sprintBest(of: stage)) else {
            return "All \(PathStars.scores.count) stars"
        }
        return "Next star at \(nextScore)"
    }

    private func noteChipRow(_ items: [DrillItemKey]) -> some View {
        HStack(spacing: Spacing.small) {
            ForEach(items, id: \.self) { item in
                noteChip(item)
            }
        }
    }

    private func noteChip(_ item: DrillItemKey) -> some View {
        let itemStats = viewModel.stats[item]
        let level = MasteryLevel.from(box: itemStats?.box ?? 0, attempts: itemStats?.attempts ?? 0, masteredBox: PathProgress.learnedBox)
        return HStack(spacing: Spacing.xSmall) {
            Circle()
                .fill(Palette.rosewoodLight)
                .frame(width: Self.noteDotSize + Spacing.small, height: Self.noteDotSize + Spacing.small)
                .overlay { MasteryDot(level: level, size: Self.noteDotSize) }
            Text(item.noteName.displayName(style: notation.style))
                .font(Typeface.control)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .fixedSize()
        }
        .padding(.leading, Spacing.xSmall)
        .padding(.trailing, Spacing.medium)
        .padding(.vertical, Spacing.xSmall)
        .background(Palette.inkFaint, in: .capsule)
    }

    private func howItWasFinished(_ stage: PathStage) -> String {
        progress.hasLearned(stage) && progress.rule != .sprintOnly
            ? "\(progress.learnedCounts[stage.index]) of \(stage.items.count) learned"
            : "Passed by its sprint"
    }

    private func stageNote(for stage: PathStage, status: PathStageStatus) -> String {
        let holds = stage.kind == .boss ? "\(bossHolds(stage)) " : ""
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

    private func bossHolds(_ stage: PathStage) -> String {
        guard stage.chapter != .wholeNeck else { return "Every note on the neck." }
        let strings = stage.strings.map { instrument.stringLabel($0, style: notation.style) }.joined(separator: ", ")
        return "Every note of this chapter on the \(strings) strings."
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
                    Button {
                        onStartSession(viewModel.sprintDrill(for: stage))
                    } label: {
                        Label(progress.status(of: stage) == .locked ? "Test out" : "Sprint", systemImage: "star.fill")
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
