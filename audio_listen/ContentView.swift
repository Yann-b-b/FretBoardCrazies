//
//  ContentView.swift
//  audio_listen
//
//  Root view over the destinations in ReleaseScope.shippingTabs.
//

import SwiftUI

struct ContentView: View {
    private let container = AppDependencyContainer.shared
    @ObservedObject private var styleSettings = AppDependencyContainer.shared.styleSettings
    @ObservedObject private var subscription = AppDependencyContainer.shared.subscriptionState
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false
    @AppStorage(GameSettingsKeys.drillMode) private var drillMode = DrillMode.notes
    @AppStorage(SelectedInstrumentStore.userDefaultsKey) private var selectedInstrumentId = "guitar"
    @AppStorage(TuningStore.selectionKey) private var selectedTunings = Data()
    @State private var selection = AppDependencyContainer.shared.startingToolboxTool == nil ? AppDependencyContainer.shared.startingTab : .toolbox
    @State private var focusedDrill: FocusedDrill?
    @State private var bonusRun: PathBonusRun?
    @State private var openTool = AppDependencyContainer.shared.startingToolboxTool

    var body: some View {
        #if os(iOS)
        screen(for: selection)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .leading, spacing: 0) {
                NavRail(selection: $selection)
                    .environmentObject(container.unlockNotices)
                    .padding(.leading, Spacing.hairline)
            }
            .onChange(of: selection) { leftTab, openTab in open(openTab, leaving: leftTab) }
            .onChange(of: selectedInstrumentId) { _, _ in leaveFocusedPractice() }
            .onChange(of: selectedTunings) { _, _ in leaveFocusedPractice() }
        #else
        TabView(selection: $selection) {
            ForEach(ReleaseScope.shippingTabs) { tab in
                screen(for: tab)
                    .tabItem { Label(tab.title, systemImage: tab.systemImage) }
                    .tag(tab)
            }
        }
        .onChange(of: selection) { leftTab, openTab in open(openTab, leaving: leftTab) }
        .onChange(of: selectedInstrumentId) { _, _ in leaveFocusedPractice() }
        .onChange(of: selectedTunings) { _, _ in leaveFocusedPractice() }
        #endif
    }

    private func open(_ tab: AppTab, leaving leftTab: AppTab) {
        container.lastOpenTabStore.save(tab.rawValue)
        if leftTab == .drill {
            leaveFocusedPractice()
        }
    }

    private func leaveFocusedPractice() {
        focusedDrill = nil
        bonusRun = nil
    }

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        destination(for: tab)
            .environmentObject(container.notationSettings)
            .environmentObject(subscription)
            .environmentObject(styleSettings)
            .environmentObject(container.unlockNotices)
            .environment(\.activeStyle, container.activeStyle)
    }

    @ViewBuilder
    private func destination(for tab: AppTab) -> some View {
        switch tab {
        case .path:
            PathView(
                makeViewModel: container.makePathViewModel,
                paceScale: PaceScale.scale(for: container.selectedInputMode),
                onStartDrill: startFocusedDrill,
                onStartBonus: startBonus,
                onFreePractice: practiseFreely
            )
            .id(container.currentInstrument.id)
        case .drill:
            drill
        case .toolbox:
            ToolboxView(openTool: $openTool)
        case .chords:
            ChordProgressionView(
                session: container.makeProgressionSession(),
                instrument: Instruments.guitar,
                store: container.progressionSelectionStore
            )
        case .suggest:
            ChordSuggesterView(session: ChordSuggesterSession(), instrument: Instruments.guitar)
        case .progress:
            MasteryView(
                progressRepository: container.drillProgressRepository,
                dailyHistoryStore: container.dailyHistoryStore,
                instrument: container.currentInstrument,
                clock: container.clock,
                paceScale: PaceScale.scale(for: container.selectedInputMode),
                practiceTotals: container.practiceTotals,
                onStartFocusedDrill: startFocusedDrill
            )
            .id(container.currentInstrument.id)
        case .achievements:
            CollectionView(
                playerRecordStore: container.playerRecordStore,
                celebratedTrophyStore: container.celebratedTrophyStore,
                pathStars: container.sprintBestStore.totalStars,
                bonusStars: container.bonusStarStore.totalStars,
                questBoard: container.dailyQuestBoard
            )
        case .tuner:
            TunerView(viewModel: container.makeTunerViewModel())
                .id(container.currentInstrument.id)
        case .settings:
            SettingsView()
        }
    }

    @ViewBuilder
    private var drill: some View {
        if let bonusRun {
            bonusDrill(bonusRun)
        } else {
            switch focusedDrill == nil ? drillMode : .notes {
            case .notes:
                noteDrill
            case .byEar:
                EarDrillView(
                    viewModel: container.makeEarDrillViewModel(bonusRun: nil),
                    allowedStringsStore: container.allowedStringsStore,
                    allowedNoteNamesStore: container.allowedNoteNamesStore,
                    bonus: nil
                )
                .id("ear-\(container.currentInstrument.id)")
            }
        }
    }

    @ViewBuilder
    private func bonusDrill(_ run: PathBonusRun) -> some View {
        switch run.stop.kind {
        case .byEar(let pool):
            EarDrillView(
                viewModel: container.makeEarDrillViewModel(bonusRun: run),
                allowedStringsStore: container.allowedStringsStore,
                allowedNoteNamesStore: container.allowedNoteNamesStore,
                bonus: bonusFocus(for: run, heatmap: heatmap(of: pool.items))
            )
            .id(run.id)
        case .findThemAll(let noteNames):
            FindThemAllView(
                viewModel: container.makeFindThemAllViewModel(stopID: run.stop.id, noteNames: noteNames),
                bonus: bonusFocus(for: run, heatmap: [:])
            )
            .id(run.id)
        case .intervals(let pool):
            IntervalFinderView(
                viewModel: container.makeIntervalFinderViewModel(stopID: run.stop.id, pool: pool),
                bonus: bonusFocus(for: run, heatmap: [:])
            )
            .id(run.id)
        }
    }

    private func bonusFocus(for run: PathBonusRun, heatmap: [DrillItemKey: MasteryLevel]) -> PathBonusFocus {
        PathBonusFocus(title: run.title, detail: run.detail, heatmap: heatmap, onReturn: { selection = .path })
    }

    private func heatmap(of items: [DrillItemKey]) -> [DrillItemKey: MasteryLevel] {
        let stats = container.drillProgressRepository.loadAll(for: container.currentInstrument)
        return Dictionary(uniqueKeysWithValues: items.map { item in
            (item, MasteryLevel.from(box: stats[item]?.box ?? 0, attempts: stats[item]?.attempts ?? 0, masteredBox: DrillTuning.maxBox))
        })
    }

    private var noteDrill: some View {
        DrillView(
            viewModel: container.makeDrillViewModel(focusedDrill: focusedDrill),
            allowedStringsStore: container.allowedStringsStore,
            allowedNoteNamesStore: container.allowedNoteNamesStore,
            instrument: container.currentInstrument,
            focus: focusedDrill.map(focus)
        )
        .id("\(touchMode)-\(container.currentInstrument.id)-\(focusedDrill?.id.uuidString ?? "free")")
    }

    private func focus(for drill: FocusedDrill) -> DrillFocus {
        let origin = drill.origin
        return DrillFocus(
            title: drill.title,
            detail: drill.detail,
            heatmap: heatmap(of: drill.items),
            returnTitle: origin == .path ? "Back to the Path" : "Back to Progress",
            onFreePractice: { focusedDrill = nil },
            onReturn: { selection = origin == .path ? .path : .progress },
            onSprintAgain: drill.sprint.map { finished in { sprintAgain(drill, finished: finished) } }
        )
    }

    private func sprintAgain(_ drill: FocusedDrill, finished: SprintProgress) {
        startFocusedDrill(FocusedDrill(
            origin: drill.origin,
            title: drill.title,
            detail: drill.detail,
            items: drill.items,
            sprint: container.makeSprintProgress(stageID: finished.stageID, medium: finished.medium),
            asksInOrder: drill.asksInOrder
        ))
    }

    private func startFocusedDrill(_ drill: FocusedDrill) {
        bonusRun = nil
        focusedDrill = drill
        selection = .drill
    }

    private func startBonus(_ run: PathBonusRun) {
        focusedDrill = nil
        bonusRun = run
        selection = .drill
    }

    private func practiseFreely() {
        leaveFocusedPractice()
        selection = .drill
    }
}

#if os(iOS)
private struct NavRail: View {
    @Binding var selection: AppTab
    @EnvironmentObject private var notices: UnlockNotices

    private static let noticeDotSize: CGFloat = 10
    @Namespace private var selectionIndicator

    var body: some View {
        VStack(spacing: Spacing.xSmall) {
            ForEach(ReleaseScope.shippingTabs) { tab in
                let isSelected = selection == tab
                Button {
                    selection = tab
                } label: {
                    Image(systemName: tab.systemImage)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(isSelected ? Palette.onAccent : Palette.inkSoft)
                        .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                        .background {
                            if isSelected {
                                Circle()
                                    .fill(Palette.accent)
                                    .matchedGeometryEffect(id: "selection", in: selectionIndicator)
                            }
                        }
                        .overlay(alignment: .topTrailing) {
                            if tab == .achievements && !notices.newIDs.isEmpty {
                                Circle()
                                    .fill(Palette.accent)
                                    .strokeBorder(Palette.onAccent, lineWidth: Spacing.hairline)
                                    .frame(width: Self.noticeDotSize, height: Self.noticeDotSize)
                                    .padding(Spacing.xSmall)
                                    .accessibilityLabel("New unlocks")
                            }
                        }
                        .contentShape(.circle)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Spacing.xSmall)
        .navigationGlass(in: .capsule)
        .animation(Motion.bouncy, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
#endif

#Preview { ContentView() }
