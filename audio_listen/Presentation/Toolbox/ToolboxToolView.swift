import SwiftUI

struct ToolboxToolView: View {
    private let tool: ToolboxTool
    private let container = AppDependencyContainer.shared
    @ObservedObject private var subscription = AppDependencyContainer.shared.subscriptionState
    @ObservedObject private var styleSettings = AppDependencyContainer.shared.styleSettings
    @AppStorage(SelectedInstrumentStore.userDefaultsKey) private var selectedInstrumentId = "guitar"
    @State private var player = AppDependencyContainer.shared.makeChordPlayer()

    init(tool: ToolboxTool) {
        self.tool = tool
    }

    var body: some View {
        screen(on: container.currentInstrument)
            .id("\(tool.rawValue)-\(selectedInstrumentId)")
            .environmentObject(container.notationSettings)
            .environmentObject(subscription)
            .environment(\.activeStyle, container.activeStyle)
            .background { PaperBackdrop(assetName: "bg-drill") }
            .onDisappear { player.stop() }
    }

    @ViewBuilder
    private func screen(on instrument: Instrument) -> some View {
        switch tool {
        case .chordChart:
            ChordChartExplorerView(instrument: instrument, player: player)
        case .scaleExplorer:
            ScaleExplorerView(instrument: instrument)
        case .progression:
            ProgressionEditorView(
                instrument: instrument,
                store: container.savedProgressionStore,
                session: container.makeBackingTrackSession(player: player)
            )
        case .backingTrack:
            BackingTrackView(
                instrument: instrument,
                store: container.savedProgressionStore,
                session: container.makeBackingTrackSession(player: player)
            )
        }
    }
}
