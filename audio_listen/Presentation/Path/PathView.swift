import SwiftUI

struct PathView: View {
    private let progressRepository: DrillProgressRepositoryProtocol
    private let instrument: Instrument
    private let stages: [PathStage]
    private let makeSessionProgress: () -> SessionProgress
    private let sprintBests: SprintBestKeeping
    private let makeSprintProgress: (Int) -> SprintProgress
    private let onStartSession: (FocusedDrill) -> Void
    private let onContinueSession: () -> Void
    private let onFreePractice: () -> Void

    @ObservedObject private var sessionUnderWay: SessionProgress
    private let hasSessionUnderWay: Bool

    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.clock) private var clock
    @State private var stats: [DrillItemKey: ItemStats]
    @State private var selectedStageIndex: Int

    private static let sessionColumnWidth: CGFloat = 330
    private static let noteDotSize: CGFloat = 12
    private static let summaryBarWidth: CGFloat = 60
    private static let summaryBarHeight: CGFloat = 8

    init(
        progressRepository: DrillProgressRepositoryProtocol,
        instrument: Instrument,
        sessionUnderWay: SessionProgress?,
        sprintBests: SprintBestKeeping,
        makeSprintProgress: @escaping (Int) -> SprintProgress,
        makeSessionProgress: @escaping () -> SessionProgress,
        onStartSession: @escaping (FocusedDrill) -> Void,
        onContinueSession: @escaping () -> Void,
        onFreePractice: @escaping () -> Void
    ) {
        self.progressRepository = progressRepository
        self.instrument = instrument
        self.makeSessionProgress = makeSessionProgress
        self.sprintBests = sprintBests
        self.makeSprintProgress = makeSprintProgress
        self.onStartSession = onStartSession
        self.onContinueSession = onContinueSession
        self.onFreePractice = onFreePractice
        hasSessionUnderWay = sessionUnderWay != nil
        _sessionUnderWay = ObservedObject(wrappedValue: sessionUnderWay ?? SessionProgress(tally: SessionTally(goal: SessionGoal.standard.correctAnswers)))
        let stages = GuidedPath.stages(for: instrument)
        let stats = progressRepository.loadAll(for: instrument)
        self.stages = stages
        _stats = State(initialValue: stats)
        _selectedStageIndex = State(initialValue: Self.restingStageIndex(in: PathProgress(stages: stages, stats: stats)))
    }

    private static func restingStageIndex(in progress: PathProgress) -> Int {
        progress.currentStage?.index ?? max(progress.stages.count - 1, 0)
    }

    private var progress: PathProgress { PathProgress(stages: stages, stats: stats) }
    private var session: PathSession {
        PathSessionBuilder.build(progress: progress, stats: stats, universe: instrument.drillUniverse, now: clock.now())
    }
    private var tallyUnderWay: SessionTally? {
        hasSessionUnderWay && sessionUnderWay.tally.correctCount > 0 ? sessionUnderWay.tally : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.small) {
                header
                PathMapView(progress: progress, instrument: instrument, selectedStageIndex: $selectedStageIndex)
                    .id(progress.furthestStage?.index)
                HStack(alignment: .top, spacing: Spacing.medium) {
                    if stages.indices.contains(selectedStageIndex) {
                        stageCard(stages[selectedStageIndex])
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
        .onAppear(perform: reload)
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
        let learned = progress.learnedCounts[stage.index]
        return VStack(alignment: .leading, spacing: Spacing.small) {
            Text("Stage \(stage.number) · \(stage.chapter.title)")
                .eyebrowStyle()
            HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                Text("\(instrument.stringLabel(stage.string, style: notation.style)) string")
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                sprintBestTag(for: stage)
            }
            ViewThatFits(in: .horizontal) {
                noteChipRow(stage.items)
                VStack(alignment: .leading, spacing: Spacing.small) {
                    noteChipRow(Array(stage.items.prefix((stage.items.count + 1) / 2)))
                    noteChipRow(Array(stage.items.dropFirst((stage.items.count + 1) / 2)))
                }
            }
            Text(stageNote(for: stage, status: status, learned: learned))
                .font(Typeface.caption)
                .foregroundStyle(status == .complete ? Palette.jade : Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(Spacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("path-stage-card")
    }

    private func sprintBestTag(for stage: PathStage) -> some View {
        let best = sprintBests.best(forStage: stage.id, instrument: instrument)
        return Label(best > 0 ? "Sprint best \(best) / \(SprintRun.target)" : "No sprint yet", systemImage: "stopwatch.fill")
            .font(Typeface.caption)
            .foregroundStyle(best >= SprintRun.target ? Palette.jade : Palette.inkSoft)
            .lineLimit(1)
            .fixedSize()
    }

    private func noteChipRow(_ items: [DrillItemKey]) -> some View {
        HStack(spacing: Spacing.small) {
            ForEach(items, id: \.self) { item in
                noteChip(item)
            }
        }
    }

    private func noteChip(_ item: DrillItemKey) -> some View {
        let itemStats = stats[item]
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

    private func stageNote(for stage: PathStage, status: PathStageStatus, learned: Int) -> String {
        let needed = PathProgress.learnedNeeded(in: stage)
        let count = "\(learned) of \(stage.items.count) learned."
        switch status {
        case .complete:
            return "\(count) These notes now come back as reviews. Free practice counts here too."
        case .current:
            return "\(count) Learn \(needed) to finish this stage. Today's session teaches it."
        case .open:
            return "\(count) Learn \(needed) to finish this stage. \(CompanionLook.name) comes back to it after stage \((progress.currentStage?.number ?? stage.number))."
        case .locked:
            let waitingOn = progress.furthestStage.map { "stage \($0.number)" } ?? "the stage before"
            return "Opens when \(waitingOn) is mostly learned. You can already play these notes in free practice."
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
                Button("Restart", action: startSession)
                    .buttonStyle(.sticker(.quiet, fillsWidth: true))
                    .disabled(session.isEmpty)
            }
        } else {
            HStack(spacing: Spacing.small) {
                Button(action: startSession) {
                    Label("Start session", systemImage: "play.fill")
                }
                .buttonStyle(.sticker(.primary, fillsWidth: true))
                .disabled(session.isEmpty)
                if stages.indices.contains(selectedStageIndex) {
                    Button("Sprint") { startSprint(on: stages[selectedStageIndex]) }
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
        return parts.joined(separator: " · ") + ". The goal is \(makeSessionProgress().tally.goal) right answers, and you can keep going after it."
    }

    private func countText(_ count: Int, singular: String, plural: String) -> String? {
        count == 0 ? nil : "\(count) \(count == 1 ? singular : plural)"
    }

    private func startSession() {
        let planned = session
        let stageName = planned.stage.map { "stage \($0.number)" } ?? "review"
        onStartSession(FocusedDrill(
            origin: .path,
            title: "Session",
            detail: planned.newItems.isEmpty
                ? "\(CompanionLook.name)'s \(stageName) session: \(planned.items.count) notes you have met. Only these are asked."
                : "\(CompanionLook.name)'s \(stageName) session: \(planned.items.count) notes, \(planned.newItems.count) of them new. Only these are asked.",
            items: planned.items,
            session: .count(makeSessionProgress())
        ))
    }

    private func startSprint(on stage: PathStage) {
        let planned = PathSessionBuilder.sprint(for: stage)
        onStartSession(FocusedDrill(
            origin: .path,
            title: "Sprint",
            detail: "Stage \(stage.number) sprint: \(Int(SprintRun.seconds)) seconds on its \(planned.items.count) notes. The target is \(SprintRun.target) right, and a miss costs only time.",
            items: planned.items,
            session: .sprint(makeSprintProgress(stage.id))
        ))
    }

    private func reload() {
        stats = progressRepository.loadAll(for: instrument)
        selectedStageIndex = Self.restingStageIndex(in: progress)
    }
}
