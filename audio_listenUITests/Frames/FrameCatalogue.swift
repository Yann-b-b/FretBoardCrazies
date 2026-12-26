#if os(iOS)
import XCTest

enum FrameCatalogue {
    private static let semitoneOfA = 9
    private static let solfegeArguments = ["-notationStyle", "solfege"]
    private static let upperHalfFretsArguments = ["-fretRange", "upperHalf"]
    private static let previewStreak = 5
    private static let partWayDownProgressPoints: CGFloat = 120
    private static let inTuneA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 0, amplitude: 0.2)
    private static let flatA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: -18, amplitude: 0.12)
    private static let sharpA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 22, amplitude: 0.24)

    static let scenarios: [FrameScenario] = [
        FrameScenario(name: "welcome", staysOnWelcome: true) { walker in
            try walker.capture("first-launch", expect: "App title, both mode buttons fully visible, belt sprites held still in two rows, nothing clipped")
        },
        FrameScenario(name: "drill-touch") { walker in
            try walker.capture("setup", expect: "Title, belt tag with Today 0, string and note pickers, whole fretboard, Start button fully visible")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Note letter and 'on string N' prompt, asked string glowing, tap hint, Skip End Next all visible")
            try walker.tapWrongFret()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker on the tapped fret of the asked string, prompt unchanged")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Accent marker with the note letter on the right fret, 'Correct!' with a reaction time, Today count 1")
            try walker.tapButton("Next", effect: .changesThePicture)
            try walker.capture("next-prompt", expect: "A different prompt after Next, no leftover markers")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.capture("ended", expect: "Back to setup with Today count kept")
        },
        FrameScenario(name: "drill-pickers") { walker in
            try walker.tapButton("Strings", effect: .shows("Several strings"))
            try walker.capture("string-menu", after: FrameWalkTiming.systemChromeFadedSeconds, expect: "String menu open with the six single strings and a 'Several strings' row, all on screen")
            try walker.tapButton("Several strings", effect: .shows("E · A"))
            try walker.capture("string-groups", after: FrameWalkTiming.systemChromeFadedSeconds, expect: "Submenu of cumulative string presets, all on screen")
        },
        FrameScenario(name: "drill-note-picker") { walker in
            try walker.tapButton("Note", effect: .shows("All notes"))
            try walker.capture("note-menu", expect: "Note chooser open with All notes selected and all twelve note names in two rows, everything on screen")
        },
        FrameScenario(name: "drill-countdown", launchArguments: ["-countdownEnabled", "YES"]) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("counting", after: 0.2, expect: "Countdown number in the control row, about the size of the prompt letter, with the upcoming prompt above a fully visible fretboard")
        },
        comboScenario(name: "combo-small-flame", startingCombo: 1, expect: "Small flame and '2 combo' badge in the header, fretboard not shifted"),
        comboScenario(name: "combo-tier-one-peak", startingCombo: 13, expect: "Small flame held at the left end of its widest wiggle with '14 combo', gap between flame and number"),
        comboScenario(name: "combo-large-flame", startingCombo: 14, expect: "Large calm flame with '15 combo'"),
        comboScenario(name: "combo-re-energised", startingCombo: 24, expect: "Large flame with '25 combo', held still where its wiggle starts again"),
        comboScenario(name: "combo-rainbow", startingCombo: 49, expect: "Rainbow number and a flame held at the left end of its wiggle with '50 combo', header not overflowing"),
        FrameScenario(name: "belt-promotion", fixture: FrameFixtureConfiguration(progress: .nearYellowBelt)) { walker in
            try walker.capture("before", expect: "White belt in the header tag")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("celebration", expect: "Star burst held behind the yellow belt in the header tag, 'Correct!' below the board")
            try walker.tapButton("Next", effect: .changesThePicture)
            try walker.capture("after", expect: "Yellow belt in the header tag, celebration gone, drill usable")
        },
        FrameScenario(name: "progress-empty") { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "White belt, empty heatmap fretboard, no stray data")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "Legend and an empty-state trend, nothing clipped at the bottom")
        },
        FrameScenario(name: "progress-midway", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "A mid-ladder belt with progress to next, heatmap dots in several mastery colours across all strings")
            try walker.scrollDown(points: partWayDownProgressPoints)
            try walker.capture("part-scrolled", expect: "Lower strings of the heatmap at the top edge, legend fully visible, the Trend panel's title and metric chips on screen")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "Legend and a trend chart with two weeks of bars or points, axis labels readable")
        },
        FrameScenario(name: "tuner", fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.capture("idle", expect: "Dial with tuning fork and hint, Start button, no debug readouts")
            try walker.tapButton("Start", effect: .shows("Stop"))
            try walker.capture("listening", expect: "Dial shows A2 near 110 Hz, needle centred in jade with 'In tune', input-level ring partly filled, Stop button")
        },
        tunerScenario(name: "tuner-flat", pitch: flatA2, expect: "A2 with the needle left of centre and '18 cents flat', all inside the dial"),
        tunerScenario(name: "tuner-sharp", pitch: sharpA2, expect: "A2 with the needle right of centre and '22 cents sharp', all inside the dial"),
        FrameScenario(name: "tuner-mic-denied", fixture: FrameFixtureConfiguration(microphone: .denied)) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("Open Settings"))
            try walker.capture("notice", expect: "Microphone access notice with a way to Settings, fully on screen")
        },
        FrameScenario(name: "drill-mic", mode: .instrument, fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.capture("setup", expect: "Mic-mode setup, same layout as touch mode")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.skipUntilPromptIsNot(semitone: semitoneOfA)
            try walker.capture("heard-wrong-note", expect: "Prompt for a note other than A, 'Detected A2', miss marker where A sits on the asked string")
        },
        FrameScenario(name: "drill-mic-name-note", mode: .instrument, fixture: FrameFixtureConfiguration(nameNoteOnly: true)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "'Name this note' with one marker on the fretboard and no note letter revealed")
        },
        FrameScenario(name: "drill-mic-denied", mode: .instrument, fixture: FrameFixtureConfiguration(microphone: .denied)) { walker in
            try walker.tapButton("Start", effect: .shows("Open Settings"))
            try walker.capture("notice", expect: "Microphone access notice on the drill screen, fully on screen")
        },
        FrameScenario(name: "settings") { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("top", expect: "Instrument choice and the first options, labels not truncated")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "Remaining options down to the end of the list, nothing hidden under the nav rail")
        },
        instrumentScenario(.bass, setupExpect: "Four-string fretboard filling the same panel, bass string names in the picker"),
        instrumentScenario(.ukulele, setupExpect: "Four-string fretboard, string picker showing C as the lowest string"),
        instrumentScenario(.banjo, setupExpect: "Five strings, the fifth drawn only from the fifth fret onward, picker showing Low D"),
        instrumentScenario(.mandolin, setupExpect: "Four-string fretboard, string picker showing G"),
        FrameScenario(
            name: "banjo-short-string",
            fixture: FrameFixtureConfiguration(progress: .midway),
            launchArguments: ["-audio_listen_selected_instrument", "banjo"],
            instrument: .banjo
        ) { walker in
            try walker.tapButton("Strings", effect: .shows("Several strings"))
            try walker.tapButton("High G", effect: .hides("Several strings"))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Prompt on string 5 with only the short string glowing from the fifth fret")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Marker at or beyond the fifth fret on the short string, 'Correct!'")
        },
        FrameScenario(name: "solfege-drill", launchArguments: solfegeArguments) { walker in
            try walker.capture("setup", expect: "String chip reads 'Low mi', note chip 'All notes'")
            try walker.tapButton("Note", effect: .shows("All notes"))
            try walker.capture("note-chooser", expect: "Twelve solfège names in two rows, 'sol#' not truncated")
            try walker.tapButton("All notes", effect: .hides("All notes"))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Prompt note in solfège followed by 'on string 6'")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Marker label in solfège fits inside the marker")
        },
        FrameScenario(name: "solfege-tuner", fixture: FrameFixtureConfiguration(pitches: [inTuneA2]), launchArguments: solfegeArguments) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("Stop"))
            try walker.capture("listening", expect: "Dial shows 'la2' at 110 Hz, in tune")
        },
        FrameScenario(name: "solfege-settings", launchArguments: solfegeArguments) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("top", expect: "Note names section with 'do ré mi' selected, above the Game options")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "Game options reachable after scrolling, nothing cut off at the bottom")
        },
        FrameScenario(name: "settings-fret-range", launchArguments: upperHalfFretsArguments) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("top", expect: "Frets to drill section with three choices, '6–11' selected, no 'Limit targets' switch left")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "Countdown and Touch mode switches at the end, nothing cut off")
        },
        FrameScenario(name: "drill-fret-range", launchArguments: upperHalfFretsArguments) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Correct marker sits between frets 6 and 11")
        },
        FrameScenario(name: "drill-next-preview", fixture: FrameFixtureConfiguration(startingCombo: previewStreak)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Small 'Next' label with a note and string at the right of the prompt row, not touching the prompt or the header")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "'Next' preview still showing beside the answered prompt")
        },
        FrameScenario(name: "achievements-empty") { walker in
            try walker.tapButton("Achievements", effect: .selectsTheButton)
            try walker.capture("top", expect: "Five icons in the nav rail, Playing and Tapping columns, four cards at 0 with grey medallions")
        },
        FrameScenario(name: "achievements-midway", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Achievements", effect: .selectsTheButton)
            try walker.capture("top", expect: "Playing shows 37 / 100 and 12 / 50 with part-filled bars, Tapping shows both earned with coloured medallions")
        },
        FrameScenario(name: "settings-instruments", launchArguments: ["-audio_listen_selected_instrument", "banjo"]) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("banjo-selected", expect: "All five instrument names readable in the picker with Banjo selected, nothing truncated")
        }
    ]

    static func scenarios(named commaSeparatedNames: String) throws -> [FrameScenario] {
        let names = Set(commaSeparatedNames.split(separator: ",").map(String.init))
        guard !names.isEmpty else { return scenarios }
        let unknown = names.subtracting(scenarios.map(\.name))
        guard unknown.isEmpty else { throw FrameWalkError.unknownScenarios(unknown.sorted()) }
        return scenarios.filter { names.contains($0.name) }
    }

    private static func instrumentScenario(_ instrument: FrameInstrument, setupExpect: String) -> FrameScenario {
        FrameScenario(
            name: instrument.identifier,
            fixture: FrameFixtureConfiguration(progress: .midway),
            launchArguments: ["-audio_listen_selected_instrument", instrument.identifier],
            instrument: instrument
        ) { walker in
            try walker.capture("setup", expect: setupExpect)
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Marker on the right fret for this instrument's tuning, 'Correct!'")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("progress", expect: "Heatmap with this instrument's string count and seeded mastery dots")
        }
    }

    private static func tunerScenario(name: String, pitch: FrameFixtureConfiguration.ScriptedPitch, expect: String) -> FrameScenario {
        FrameScenario(name: name, fixture: FrameFixtureConfiguration(pitches: [pitch])) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("Stop"))
            try walker.capture("listening", expect: expect)
        }
    }

    private static func comboScenario(name: String, startingCombo: Int, expect: String) -> FrameScenario {
        FrameScenario(name: name, fixture: FrameFixtureConfiguration(startingCombo: startingCombo)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("flame", expect: expect)
        }
    }
}
#endif
