import SwiftUI

struct PathView: View {
    private let onStartDrill: (FocusedDrill) -> Void
    private let onFreePractice: () -> Void

    @StateObject private var viewModel: PathViewModel
    private let paceScale: PaceScale

    @EnvironmentObject private var notation: NotationSettings
    @AppStorage(GameSettingsKeys.pathMapStyle) private var mapStyle = PathMapStyle.trail
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false
    @AppStorage(GameSettingsKeys.sprintMedium) private var chosenMediumName = ""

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

    private static let sprintColumnWidth: CGFloat = 346
    private static let summaryBarWidth: CGFloat = 60
    private static let summaryBarHeight: CGFloat = 8
    private static let cardStarSize: CGFloat = 18
    private static let mostNotesShownAsChips = 7

    init(
        makeViewModel: @escaping () -> PathViewModel,
        paceScale: PaceScale,
        onStartDrill: @escaping (FocusedDrill) -> Void,
        onFreePractice: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: makeViewModel())
        self.paceScale = paceScale
        self.onStartDrill = onStartDrill
        self.onFreePractice = onFreePractice
    }

    private var instrument: Instrument { viewModel.instrument }
    private var stages: [PathStage] { viewModel.stages }
    private var progress: PathProgress { viewModel.progress }
    private var offeredMediums: [SprintMedium] { SprintMedium.offered(toPlayerUsing: touchMode ? .tapping : .instrument) }
    private var medium: SprintMedium { offeredMediums.first { $0.rawValue == chosenMediumName } ?? offeredMediums[0] }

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
                            sprintCard(for: stage)
                                .frame(width: Self.sprintColumnWidth)
                        }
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
            PathMapView(
                progress: progress,
                medium: medium,
                offeredMediums: offeredMediums,
                instrument: instrument,
                selectedStageIndex: viewModel.selectedStageIndex,
                onSelect: viewModel.select,
                onChooseMedium: { chosenMediumName = $0.rawValue }
            )
                .id(progress.furthestStage?.index)
        case .neck:
            NeckMapView(
                progress: progress,
                instrument: instrument,
                selectedStageIndex: viewModel.selectedStageIndex,
                colourOfLearnedNote: { paceScale.pace(of: viewModel.stats[$0]).map(Palette.pace) },
                onSelect: viewModel.select
            )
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
                    stageNoteText("\(stage.items.count) notes on strings \(stage.strings.map(String.init).formatted(.list(type: .and)))")
                }
            }
            if stage.kind == .boss, status != .locked {
                stageNoteText(naming.bossScope(of: stage))
            }
            switch status {
            case .complete:
                HStack(spacing: Spacing.small) {
                    stageFreePlayButton(for: stage)
                    Button("All unlocked") { onStartDrill(viewModel.unlockedNotesDrill()) }
                        .buttonStyle(.sticker(.quiet))
                        .fixedSize()
                        .accessibilityHint("Free play, untimed, on every note of your finished stages")
                }
            case .current:
                HStack(spacing: Spacing.medium) {
                    stageFreePlayButton(for: stage)
                    stageNoteText(whatFinishes(stage))
                }
            case .open:
                HStack(spacing: Spacing.medium) {
                    stageFreePlayButton(for: stage)
                    stageNoteText("\(CompanionLook.name) comes back after stage \((progress.currentStage?.number ?? stage.number)). \(whatFinishes(stage))")
                }
            case .locked:
                stageNoteText(whatOpens(stage))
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
        let best = progress.sprintBest(of: stage, in: medium)
        return HStack(spacing: Spacing.small) {
            if best > 0 {
                Text("Best \(best)")
                    .font(Typeface.caption)
                    .foregroundStyle(best >= medium.passScore ? Palette.jade : Palette.inkSoft)
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityLabel("Sprint best \(best)")
            }
            PathStarRow(earned: progress.stars(of: stage, in: medium), size: Self.cardStarSize)
        }
    }

    private func stageFreePlayButton(for stage: PathStage) -> some View {
        Button("Free play") { onStartDrill(viewModel.stageFreePlayDrill(for: stage)) }
            .buttonStyle(.sticker(.quiet))
            .fixedSize()
            .accessibilityHint("Untimed, on this stage's \(stage.items.count) notes only")
    }

    private func stageNoteText(_ note: String) -> some View {
        Text(note)
            .font(Typeface.caption)
            .foregroundStyle(Palette.inkSoft)
            .fixedSize(horizontal: false, vertical: true)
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

    private func whatOpens(_ stage: PathStage) -> String {
        let holds = stage.kind == .boss ? "\(naming.bossScope(of: stage)) " : ""
        return "\(holds)\(naming.whatOpens(stage)) Score \(medium.passScore) in its sprint to test out of it now."
    }

    private func whatFinishes(_ stage: PathStage) -> String {
        "Learn \(PathProgress.learnedNeeded(in: stage)) or sprint \(medium.passScore) to finish."
    }

    private func sprintCard(for stage: PathStage) -> some View {
        let isLocked = progress.status(of: stage) == .locked
        return VStack(alignment: .leading, spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                Text(sprintCardTitle(isLocked: isLocked))
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                if offeredMediums.count > 1, mapStyle == .neck {
                    mediumSwitch(for: stage)
                }
            }
            Text(sprintNote(for: stage, isLocked: isLocked))
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button {
                onStartDrill(viewModel.sprintDrill(for: stage, in: medium))
            } label: {
                Label(isLocked ? "Test out" : "Sprint", systemImage: "bolt.fill")
            }
            .buttonStyle(.sticker(.primary, fillsWidth: true))
            .accessibilityHint("One minute on this stage's notes for up to \(PathStars.perSprint) stars")
        }
        .padding(Spacing.large)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
    }

    private func sprintCardTitle(isLocked: Bool) -> String {
        let name = isLocked ? "Test out" : "Sprint"
        return offeredMediums.count > 1 ? "\(medium.title) \(name.lowercased())" : name
    }

    private func mediumSwitch(for stage: PathStage) -> some View {
        HStack(spacing: Spacing.small) {
            ForEach(offeredMediums.filter { $0 != medium }) { alternative in
                Button {
                    chosenMediumName = alternative.rawValue
                } label: {
                    SprintMediumGhostSign(medium: alternative, signAsset: progress.stars(of: stage, in: alternative) > 0 ? "path-stage-done" : "path-stage-current", stars: progress.stars(of: stage, in: alternative))
                        .frame(width: Sizing.tapTarget, height: SprintMediumGhostSign.height)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(alternative.title)
                .accessibilityValue("\(progress.stars(of: stage, in: alternative)) of \(PathStars.perSprint) stars")
                .accessibilityHint("Sprint this stage with \(alternative.title)")
            }
        }
        .sensoryFeedback(.selection, trigger: chosenMediumName)
    }

    private func sprintNote(for stage: PathStage, isLocked: Bool) -> String {
        let scores = medium.starScores.map(String.init).formatted(.list(type: .and))
        let minute = offeredMediums.count > 1 ? "\(medium.summary), for one minute." : "One minute on this stage's \(stage.items.count) notes."
        return isLocked
            ? "\(minute) \(medium.passScore) right passes the stage early."
            : "\(minute) \(scores) right earn the stars."
    }
}
