#if os(iOS)
import XCTest

enum FrameCatalogue {
    private static let successVisibleSeconds: TimeInterval = 0.35
    private static let semitoneOfA = 9
    private static let inTuneA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 0, amplitude: 0.2)

    static let scenarios: [FrameScenario] = [
        FrameScenario(name: "welcome", staysOnWelcome: true) { walker in
            try walker.capture("first-launch", expect: "App title, both mode buttons fully visible, floating belt and flame sprites, nothing clipped")
        },
        FrameScenario(name: "drill-touch") { walker in
            try walker.capture("setup", expect: "Title, belt tag with Today 0, string and note pickers, whole fretboard, Start button fully visible")
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "Note letter and 'on string N' prompt, asked string glowing, tap hint, Skip End Next all visible")
            try walker.tapWrongFret()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker on the tapped fret of the asked string, prompt unchanged")
            try walker.tapCorrectFret()
            try walker.capture("correct", after: successVisibleSeconds, expect: "Accent marker with the note letter on the right fret, 'Correct!' with a reaction time, Today count 1")
            try walker.capture("next-prompt", expect: "A fresh prompt after auto-advance, no leftover markers")
            try walker.tapButton("End")
            try walker.capture("ended", expect: "Back to setup with Today count kept")
        },
        FrameScenario(name: "drill-pickers") { walker in
            try walker.tapButton("Strings")
            try walker.capture("string-menu", expect: "String menu open with single strings and cumulative presets, readable and on screen")
        },
        FrameScenario(name: "drill-countdown", launchArguments: ["-countdownEnabled", "YES"]) { walker in
            try walker.tapButton("Start")
            try walker.capture("counting", after: 0.2, expect: "Large countdown number with the upcoming prompt, fretboard still fully visible")
        },
        comboScenario(name: "combo-small-flame", startingCombo: 1, expect: "Small flame and '2 combo' badge in the header, fretboard not shifted"),
        comboScenario(name: "combo-tier-one-peak", startingCombo: 13, expect: "Small flame at its strongest wiggle with '14 combo'"),
        comboScenario(name: "combo-large-flame", startingCombo: 14, expect: "Large calm flame with '15 combo'"),
        comboScenario(name: "combo-re-energised", startingCombo: 24, expect: "Large flame wiggling again with '25 combo'"),
        comboScenario(name: "combo-rainbow", startingCombo: 49, expect: "Rainbow flame with '50 combo', header not overflowing"),
        FrameScenario(name: "belt-promotion", fixture: FrameFixtureConfiguration(progress: .nearYellowBelt)) { walker in
            try walker.capture("before", expect: "White belt in the header tag")
            try walker.tapButton("Start")
            try walker.tapCorrectFret()
            try walker.capture("celebration", after: successVisibleSeconds, expect: "Belt promotion celebration visible over the drill, readable")
            try walker.capture("after", after: 2.5, expect: "Yellow belt in the header tag, celebration gone, drill usable")
        },
        FrameScenario(name: "progress-empty") { walker in
            try walker.tapButton("Progress")
            try walker.capture("top", expect: "White belt, empty heatmap fretboard, no stray data")
            walker.app.swipeUp()
            try walker.capture("scrolled", expect: "Legend and an empty-state trend, nothing clipped at the bottom")
        },
        FrameScenario(name: "progress-midway", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Progress")
            try walker.capture("top", expect: "A mid-ladder belt with progress to next, heatmap dots in several mastery colours across all strings")
            walker.app.swipeUp()
            try walker.capture("scrolled", expect: "Legend and a trend chart with two weeks of bars or points, axis labels readable")
        },
        FrameScenario(name: "tuner", fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.tapButton("Tuner")
            try walker.capture("idle", expect: "Dial with tuning fork and hint, Start button, no debug readouts")
            try walker.tapButton("Start")
            try walker.capture("listening", expect: "Dial shows A2 and a frequency near 110 Hz, input-level ring partly filled, Stop button")
        },
        FrameScenario(name: "tuner-mic-denied", fixture: FrameFixtureConfiguration(microphone: .denied)) { walker in
            try walker.tapButton("Tuner")
            try walker.tapButton("Start")
            try walker.capture("notice", expect: "Microphone access notice with a way to Settings, fully on screen")
        },
        FrameScenario(name: "drill-mic", mode: .instrument, fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.capture("setup", expect: "Mic-mode setup, same layout as touch mode")
            try walker.tapButton("Start")
            try walker.skipUntilPromptIsNot(semitone: semitoneOfA)
            try walker.capture("heard-wrong-note", expect: "Prompt for a note other than A, 'Detected A2', miss marker where A sits on the asked string")
        },
        FrameScenario(name: "drill-mic-name-note", mode: .instrument, fixture: FrameFixtureConfiguration(nameNoteOnly: true)) { walker in
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "'Name this note' with one marker on the fretboard and no note letter revealed")
        },
        FrameScenario(name: "drill-mic-denied", mode: .instrument, fixture: FrameFixtureConfiguration(microphone: .denied)) { walker in
            try walker.tapButton("Start")
            try walker.capture("notice", expect: "Microphone access notice on the drill screen, fully on screen")
        },
        FrameScenario(name: "settings") { walker in
            try walker.tapButton("Settings")
            try walker.capture("top", expect: "Instrument choice and the first options, labels not truncated")
            walker.app.swipeUp()
            try walker.capture("scrolled", expect: "Remaining options down to the end of the list, nothing hidden under the nav rail")
        },
        FrameScenario(
            name: "bass",
            fixture: FrameFixtureConfiguration(progress: .midway),
            launchArguments: ["-audio_listen_selected_instrument", "bass"],
            instrument: .bass
        ) { walker in
            try walker.capture("setup", expect: "Four-string fretboard filling the same panel, bass string names in the picker")
            try walker.tapButton("Start")
            try walker.tapCorrectFret()
            try walker.capture("correct", after: successVisibleSeconds, expect: "Marker on the right fret of a four-string board, 'Correct!'")
            try walker.tapButton("End")
            try walker.tapButton("Progress")
            try walker.capture("progress", expect: "Four-string heatmap with seeded mastery dots")
        }
    ]

    private static func comboScenario(name: String, startingCombo: Int, expect: String) -> FrameScenario {
        FrameScenario(name: name, fixture: FrameFixtureConfiguration(startingCombo: startingCombo)) { walker in
            try walker.tapButton("Start")
            try walker.tapCorrectFret()
            try walker.capture("flame", after: successVisibleSeconds, expect: expect)
        }
    }
}
#endif
