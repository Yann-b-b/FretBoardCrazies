//
//  ContentView.swift
//  audio_listen
//
//  Root view over the destinations in ReleaseScope.shippingTabs.
//

import SwiftUI

struct ContentView: View {
    private let container = AppDependencyContainer.shared
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false
    @AppStorage(SelectedInstrumentStore.userDefaultsKey) private var selectedInstrumentId = "guitar"
    @State private var selection = ReleaseScope.shippingTabs[0]

    var body: some View {
        #if os(iOS)
        screen(for: selection)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .leading, spacing: 0) {
                NavRail(selection: $selection)
                    .padding(.leading, Spacing.hairline)
            }
        #else
        TabView(selection: $selection) {
            ForEach(ReleaseScope.shippingTabs) { tab in
                screen(for: tab)
                    .tabItem { Label(tab.title, systemImage: tab.systemImage) }
                    .tag(tab)
            }
        }
        #endif
    }

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        destination(for: tab)
            .environmentObject(container.notationSettings)
            .environmentObject(container.subscriptionState)
    }

    @ViewBuilder
    private func destination(for tab: AppTab) -> some View {
        switch tab {
        case .drill:
            DrillView(
                viewModel: container.makeDrillViewModel(),
                allowedStringsStore: container.allowedStringsStore,
                allowedNoteNamesStore: container.allowedNoteNamesStore,
                instrument: container.currentInstrument
            )
            .id("\(touchMode)-\(selectedInstrumentId)")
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
                instrument: container.currentInstrument
            )
            .id(selectedInstrumentId)
        case .achievements:
            AchievementsView(store: container.achievementStore, instrument: container.currentInstrument)
                .id(selectedInstrumentId)
        case .tuner:
            TunerView(viewModel: container.makeTunerViewModel())
        case .settings:
            SettingsView()
        }
    }
}

#if os(iOS)
private struct NavRail: View {
    @Binding var selection: AppTab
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
