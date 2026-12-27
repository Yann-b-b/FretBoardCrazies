#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static func selected(_ instrument: FrameInstrument) -> [String] {
        ["-audio_listen_selected_instrument", instrument.identifier]
    }

    static let toolboxScenarios: [FrameScenario] = [
        FrameScenario(name: "toolbox", fixture: FrameFixtureConfiguration(startingTab: .toolbox)) { walker in
            try walker.capture("list", expect: "Toolbox selected third in a seven-icon rail; title 'Toolbox' with one line saying the four tools are free to open; four cards in two rows of two, 'Chord chart', 'Scale explorer', 'Chord progression' and 'Backing track', each with a round accent icon, a one- or two-line description in full and a chevron, all four fully on screen, no lock anywhere")
            try walker.tapButton("Scale explorer", effect: .shows("Back to the Toolbox"))
            try walker.capture("tool-open", expect: "The scale explorer opened from the list: a round back button with a chevron at the left of the title 'Scale explorer', Root and Scale chips in full at the right, Toolbox still selected in the rail")
            try walker.tapButton("Back to the Toolbox", effect: .shows("Backing track"))
            try walker.tapButton("Backing track", effect: .shows("Back to the Toolbox"))
            try walker.capture("other-tool", expect: "The backing track opened after going back to the list: back button, title 'Backing track', Loop and Key chips in full, nothing in the header clipped or overlapping")
            try walker.tapButton("Drill", effect: .selectsTheButton)
            try walker.tapButton("Toolbox", effect: .selectsTheButton)
            try walker.capture("kept-open", expect: "Back on the Toolbox tab after a visit to the Drill: the backing track is still the open tool, with its back button")
        },
        FrameScenario(name: "toolbox-chord-chart", fixture: FrameFixtureConfiguration(startingTool: .chordChart)) { walker in
            try walker.capture("c-major", expect: "Toolbox selected in the rail, a round back button with a chevron left of the title 'Chord chart', Root C and Type Major chips, a 15-fret guitar neck with the C major barre shape at fret 8 (strings 6 to 1: C G C E G C), roots in the accent colour, 'Low E root / A root' chips, a caption spelling C E G and the root fret, a 'Hear it' button, fret numbers under the neck, nothing clipped")
            try walker.tapButton("A root", effect: .selectsTheButton)
            try walker.capture("a-string-shape", expect: "The C major shape rooted on the A string at fret 3 (strings 5 to 1: C G C E G), a cross on the unplayed low E string, caption 'root at fret 3'")
            try walker.tapButton("Type", effect: .shows("Minor 7"))
            try walker.capture("type-menu", after: FrameWalkTiming.systemChromeFadedSeconds, expect: "Chord type menu open, Major ticked, Minor, Major 7, Minor 7 and more listed")
            try walker.tapButton("Minor 7", effect: .hides("Minor 7"))
            try walker.capture("minor-seventh", expect: "Cm7 on the low E string at fret 8 with crosses on the two unplayed strings, Type chip reading Minor 7, shape chips back on 'Low E root'")
        },
        FrameScenario(
            name: "toolbox-chord-chart-ukulele",
            fixture: FrameFixtureConfiguration(startingTool: .chordChart),
            launchArguments: selected(.ukulele),
            instrument: .ukulele
        ) { walker in
            try walker.capture("chord-notes", expect: "A four-string neck with every C, E and G marked up to fret 15, C in the accent colour, no shape chips, and one line saying fingered shapes need a guitar in standard tuning")
        },
        FrameScenario(name: "toolbox-scales", fixture: FrameFixtureConfiguration(startingTool: .scaleExplorer)) { walker in
            try walker.capture("c-major", expect: "A round back button left of the title 'Scale explorer', Root C and Scale Major chips, every natural note marked and named on a 15-fret guitar neck, each C in the accent colour, no sharps marked, 'Whole neck' selected, caption 'C major: C D E F G A B'")
            try walker.tapButton("Root", effect: .shows("A#"))
            try walker.capture("root-choices", expect: "Root chooser open with the twelve note names in two rows, C selected, all on screen")
            try walker.tapButton("A", effect: .hides("A#"))
            try walker.tapButton("Scale", effect: .shows("Minor pentatonic"))
            try walker.tapButton("Minor pentatonic", effect: .hides("Blues"))
            try walker.capture("a-minor-pentatonic", expect: "Only A C D E G marked: low E string at frets 0 3 5 8 10 12 15, A string 0 3 5 7 10 12 15, D string 0 2 5 7 10 12 14, G string 0 2 5 7 9 12 14, B string 1 3 5 8 10 13 15, high E as low E; every A in the accent colour")
            try walker.tapButton("One position", effect: .selectsTheButton)
            try walker.capture("position-one", expect: "Only frets 5 to 9 marked, 'Position 1 of 5 · frets 5–9' between two arrow buttons, the rest of the neck empty")
            try walker.tapButton("Next position", effect: .changesThePicture)
            try walker.capture("position-two", expect: "Only frets 8 to 12 marked, 'Position 2 of 5 · frets 8–12'")
        },
        FrameScenario(
            name: "toolbox-scales-solfege",
            fixture: FrameFixtureConfiguration(startingTool: .scaleExplorer),
            launchArguments: ["-notationStyle", "solfege"]
        ) { walker in
            try walker.capture("do-major", expect: "The C major scale named do ré mi fa sol la si, every name readable inside its dot, Root chip reading do")
        },
        FrameScenario(
            name: "toolbox-scales-banjo",
            fixture: FrameFixtureConfiguration(startingTool: .scaleExplorer),
            launchArguments: selected(.banjo),
            instrument: .banjo
        ) { walker in
            try walker.capture("c-major", expect: "A five-string banjo neck with the short fifth string starting at fret 5 and no dots before it, C major marked on every string")
        },
        FrameScenario(name: "toolbox-progression", fixture: FrameFixtureConfiguration(startingTool: .progression)) { walker in
            try walker.capture("default", expect: "A round back button left of the title 'Progression', then Key C major chip, Saved 0 chip, a save button and Play, all in full on one line; a timeline C G Am F with C selected, move and remove buttons and 'Suggest one'; an Add row with C Dm Em F G Am and a Triads/Sevenths switch; the C major shape on the neck")
            try walker.tapButton("Key", effect: .shows("Minor"))
            try walker.capture("key-choices", expect: "Key chooser open with a Major/Minor switch above the twelve key notes in two rows, Major and C selected, all on screen")
            try walker.tapButton("G", effect: .hides("Minor"))
            try walker.capture("g-major", expect: "Key G major, timeline G D Em C, Add row G Am Bm C D Em, the G major shape at fret 3 on the neck")
            try walker.tapButton("Chord 3", effect: .selectsTheButton)
            try walker.tapButton("Move earlier", effect: .changesThePicture)
            try walker.capture("reordered", expect: "Timeline G Em D C with Em selected in second place and the Em shape at fret 12 on the neck")
            try walker.tapButton("Sevenths", effect: .selectsTheButton)
            try walker.tapButton("Add D7", effect: .shows("Chord 5"))
            try walker.capture("seventh-added", expect: "Add row showing the seventh chords of G major from Gmaj7; the row scrolls, so the last chip in view fades out before the Triads/Sevenths switch and no chip is cut by a hard edge; timeline ending in a selected D7, D7 on the neck")
            try walker.tapButton("Remove chord", effect: .hides("Chord 5"))
            try walker.tapButton("Suggest one", effect: .changesThePicture)
            try walker.capture("suggested", expect: "Timeline replaced by a suggested progression in G major: G D Em C")
            try walker.tapButton("Play", effect: .shows("Stop"))
            try walker.capture("playing", expect: "Stop in place of Play, the first chord in the jade 'sounding' colour, its shape on the neck")
            try walker.tapButton("Stop", effect: .shows("Play"))
            try walker.tapButton("Save", effect: .changesThePicture)
            try walker.capture("saved-one", expect: "Saved chip reading 1, nothing else changed, no lock shown")
            try walker.tapButton("Saved", effect: .shows("New progression"))
            try walker.capture("saved-menu", after: FrameWalkTiming.systemChromeFadedSeconds, expect: "Saved menu listing 'G – D – Em – C', 'New progression' and 'Delete this one'")
            try walker.tapButton("New progression", effect: .hides("New progression"))
            try walker.capture("empty", expect: "Empty timeline with a line inviting to add a chord, Play dimmed, move and remove buttons dimmed, empty neck")
            try walker.tapButton("Add Gmaj7", effect: .shows("Chord 1"))
            try walker.tapButton("Save", effect: .shows("Save more progressions"))
            try walker.capture("pro-card", expect: "A quiet card 'Save more progressions' with a Pro lock badge and one line saying one progression is saved free, in the Coach card style, fully on screen")
            try walker.tapButton("Save more progressions", effect: .shows("Restore purchases"))
            try walker.capture("paywall", expect: "The Pro paywall opened from the locked save card")
        },
        FrameScenario(
            name: "toolbox-progression-pro",
            fixture: FrameFixtureConfiguration(subscribed: true, startingTool: .progression)
        ) { walker in
            try walker.tapButton("Save", effect: .changesThePicture)
            try walker.tapButton("Saved", effect: .shows("New progression"))
            try walker.tapButton("New progression", effect: .hides("New progression"))
            try walker.tapButton("Add Am", effect: .shows("Chord 1"))
            try walker.tapButton("Add F", effect: .shows("Chord 2"))
            try walker.tapButton("Save", effect: .changesThePicture)
            try walker.capture("second-saved", expect: "Saved chip reading 2 with timeline Am F, no lock card: Pro saves more than one progression")
        },
        FrameScenario(name: "toolbox-backing-track", fixture: FrameFixtureConfiguration(startingTool: .backingTrack)) { walker in
            try walker.capture("stopped", expect: "A round back button left of the title 'Backing track', Loop I–V–vi–IV and Key C major chips; a row of bars C G Am F, four grey beat dots and Play; a tempo slider at 90 BPM, a Click switch on, Pentatonic selected; C major pentatonic (C D E G A) across the neck with C in the accent colour and a line naming the scale")
            try walker.tapButton("Play", effect: .shows("Stop"))
            try walker.capture("playing", expect: "Stop in place of Play, the first bar C in the jade 'sounding' colour, the first beat dot lit")
            try walker.tapButton("Full scale", effect: .selectsTheButton)
            try walker.capture("full-scale", expect: "All seven notes of C major on the neck, the line under it naming C major")
            try walker.tapButton("Stop", effect: .shows("Play"))
            try walker.tapButton("Key", effect: .shows("Minor"))
            try walker.tapButton("Minor", effect: .selectsTheButton)
            try walker.tapButton("C", effect: .hides("Major"))
            try walker.capture("minor-key", expect: "Key C minor, Loop i–VI–III–VII with bars Cm G# D# A#, C natural minor on the neck")
            try walker.tapButton("Loop", effect: .shows("i–iv–v–i"))
            try walker.capture("loop-menu", after: FrameWalkTiming.systemChromeFadedSeconds, expect: "Loop menu listing the minor-key progressions")
        },
        FrameScenario(
            name: "toolbox-backing-track-bass",
            fixture: FrameFixtureConfiguration(startingTool: .backingTrack),
            launchArguments: selected(.bass),
            instrument: .bass
        ) { walker in
            try walker.capture("stopped", expect: "The backing track on a four-string bass neck: C major pentatonic marked on strings E A D G, controls as on guitar")
        }
    ]
}
#endif
