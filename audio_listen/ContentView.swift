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
    @AppStorage(SelectedInstrumentStore.userDefaultsKey) private var selectedInstrumentId = "guitar"
    @State private var selection = ReleaseScope.shippingTabs[0]

    var body: some View {
        #if os(iOS)
        screen(for: selection)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .leading, spacing: 0) {
                NavRail(selection: $selection)
                    .environmentObject(container.unlockNotices)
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
            .environmentObject(subscription)
            .environmentObject(styleSettings)
            .environmentObject(container.unlockNotices)
            .environment(\.activeStyle, container.activeStyle)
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
                instrument: container.currentInstrument,
                clock: container.clock,
                makeFocusDrill: focusDrill
            )
            .id(selectedInstrumentId)
        case .achievements:
            CollectionView(playerRecordStore: container.playerRecordStore, questBoard: container.dailyQuestBoard)
        case .tuner:
            TunerView(viewModel: container.makeTunerViewModel())
        case .settings:
            SettingsView()
        }
    }
}

extension ContentView {
    private func focusDrill(for session: FocusDrillSession, onDone: @escaping () -> Void) -> DrillView {
        DrillView(
            viewModel: container.makeDrillViewModel(focusItems: Set(session.items)),
            allowedStringsStore: container.allowedStringsStore,
            allowedNoteNamesStore: container.allowedNoteNamesStore,
            instrument: container.currentInstrument,
            focus: DrillFocus(
                title: session.title,
                detail: "\(CompanionLook.name) picked \(session.items.count) notes you already know. Only these will be asked.",
                heatmap: session.heatmap,
                onDone: onDone
            )
        )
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
