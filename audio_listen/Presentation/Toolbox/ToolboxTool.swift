enum ToolboxTool: String, CaseIterable, Identifiable {
    case chordChart
    case scaleExplorer
    case progression
    case backingTrack

    var id: Self { self }

    var title: String {
        switch self {
        case .chordChart: "Chord chart"
        case .scaleExplorer: "Scale explorer"
        case .progression: "Chord progression"
        case .backingTrack: "Backing track"
        }
    }

    var systemImage: String {
        switch self {
        case .chordChart: "square.grid.3x3.fill"
        case .scaleExplorer: "point.3.connected.trianglepath.dotted"
        case .progression: "music.note.list"
        case .backingTrack: "metronome.fill"
        }
    }
}
