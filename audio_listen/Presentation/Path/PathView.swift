import SwiftUI

struct PathView: View {
    let onStartDrill: (FocusedDrill) -> Void
    let onStartBonus: (PathBonusRun) -> Void
    let onFreePractice: () -> Void

    @StateObject var viewModel: PathViewModel
    let paceScale: PaceScale

    @EnvironmentObject var notation: NotationSettings
    @AppStorage(GameSettingsKeys.pathMapStyle) var mapStyle = PathMapStyle.trail
    @AppStorage(GameSettingsKeys.touchMode) var touchMode = false
    @AppStorage(GameSettingsKeys.sprintMedium) var chosenMediumName = ""
    @AppStorage(GameSettingsKeys.earBonusMode) var chosenEarModeName = PathBonusMode.earByTapping.rawValue

    enum NoteChipFit {
        case roomy
        case squeezedOntoOneRow

        var font: Font { self == .roomy ? Typeface.control : Typeface.caption }
        var dotSize: CGFloat { self == .roomy ? 12 : 10 }
        var dotMargin: CGFloat { self == .roomy ? Spacing.small : Spacing.xSmall }
        var gapBetweenChips: CGFloat { self == .roomy ? Spacing.small : Spacing.xSmall }
        var trailingPadding: CGFloat { self == .roomy ? Spacing.medium : Spacing.small }
        var smallestTextScale: CGFloat { self == .roomy ? 1 : Typeface.tightFitScale }
    }

    static let sprintColumnWidth: CGFloat = 346
    static let summaryBarWidth: CGFloat = 60
    static let summaryBarHeight: CGFloat = 8
    static let cardStarSize: CGFloat = 18
    static let mostNotesShownAsChips = 7

    init(
        makeViewModel: @escaping () -> PathViewModel,
        paceScale: PaceScale,
        onStartDrill: @escaping (FocusedDrill) -> Void,
        onStartBonus: @escaping (PathBonusRun) -> Void,
        onFreePractice: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: makeViewModel())
        self.paceScale = paceScale
        self.onStartDrill = onStartDrill
        self.onStartBonus = onStartBonus
        self.onFreePractice = onFreePractice
    }

    var instrument: Instrument { viewModel.instrument }
    var stages: [PathStage] { viewModel.stages }
    var progress: PathProgress { viewModel.progress }
    var offeredMediums: [SprintMedium] { SprintMedium.offered(toPlayerUsing: touchMode ? .tapping : .instrument) }
    var medium: SprintMedium { offeredMediums.first { $0.rawValue == chosenMediumName } ?? offeredMediums[0] }
    var bonus: PathBonusProgress { viewModel.bonus }
    var earMode: PathBonusMode { PathBonusMode(rawValue: chosenEarModeName) ?? .earByTapping }

    func mode(of bonusStop: PathBonusStop) -> PathBonusMode {
        bonusStop.modes.contains(earMode) ? earMode : bonusStop.modes[0]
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
                        if let bonusStop = viewModel.selectedBonusStop {
                            bonusCard(bonusStop)
                            bonusStartCard(for: bonusStop)
                                .frame(width: Self.sprintColumnWidth)
                        } else if let stage = viewModel.selectedStage {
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

    var naming: PathStageNaming {
        PathStageNaming(instrument: instrument, style: notation.style, lastStageIndex: stages.count - 1)
    }

    @ViewBuilder
    var map: some View {
        switch mapStyle {
        case .trail:
            PathMapView(
                progress: progress,
                bonus: bonus,
                medium: medium,
                offeredMediums: offeredMediums,
                earMode: earMode,
                instrument: instrument,
                selectedStageIndex: viewModel.selectedStageIndex,
                selectedBonusStop: viewModel.selectedBonusStop,
                onSelect: viewModel.select,
                onSelectBonusStop: viewModel.select,
                onChooseMedium: { chosenMediumName = $0.rawValue },
                onChooseEarMode: { chosenEarModeName = $0.rawValue }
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

    var header: some View {
        HStack(spacing: Spacing.medium) {
            Text("Path")
                .screenTitleStyle()
            Text(instrument.nameWithTuning)
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(Typeface.tightFitScale)
            Spacer(minLength: 0)
            Button(action: onFreePractice) {
                Label("Free practice", systemImage: "guitars.fill")
            }
            .buttonStyle(.sticker(.quiet))
            .fixedSize()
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
}
