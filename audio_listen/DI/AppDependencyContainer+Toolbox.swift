import Foundation

extension AppDependencyContainer {
    var startingToolboxTool: ToolboxTool? {
        #if DEBUG
        FrameFixture.current?.startingToolboxTool
        #else
        nil
        #endif
    }

    var savedProgressionStore: SavedProgressionStore { SavedProgressionStore() }

    func makeChordPlayer() -> ChordAudioPlaying {
        LaunchOverrides.current.soundEffectsEnabled ? SynthChordPlayer() : SilentChordPlayer()
    }

    @MainActor
    func makeBackingTrackSession(player: ChordAudioPlaying) -> BackingTrackSession {
        BackingTrackSession(clock: clock, scheduler: LaunchOverrides.current.scheduler, player: player)
    }
}
