#if os(iOS)
import XCTest

enum FrameCatalogue {
    private static let semitoneOfA = 9
    private static let celebrationPeakSeconds: TimeInterval = 0.35
    private static let celebrationBurstAllowance = 3000
    private static let afterSuccessHoldSeconds: TimeInterval = 5
    private static let driftingSpritesAllowance = 6000
    private static let wigglingFlameAllowance = 1000
    private static let inTuneA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 0, amplitude: 0.2)
    private static let flatA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: -18, amplitude: 0.12)
    private static let sharpA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 22, amplitude: 0.24)

    static let scenarios: [FrameScenario] = [
        FrameScenario(name: "welcome", staysOnWelcome: true) { walker in
            try walker.capture("first-launch", motionAllowance: driftingSpritesAllowance, expect: "App title, both mode buttons fully visible, floating belt and flame sprites, nothing clipped")
        },
        FrameScenario(name: "drill-touch") { walker in
            try walker.capture("setup", expect: "Title, belt tag with Today 0, string and note pickers, whole fretboard, Start button fully visible")
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "Note letter and 'on string N' prompt, asked string glowing, tap hint, Skip End Next all visible")
            try walker.tapWrongFret()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker on the tapped fret of the asked string, prompt unchanged")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Accent marker with the note letter on the right fret, 'Correct!' with a reaction time, Today count 1")
            try walker.capture("next-prompt", after: afterSuccessHoldSeconds, expect: "A fresh prompt after auto-advance, no leftover markers")
            try walker.tapButton("End")
            try walker.capture("ended", expect: "Back to setup with Today count kept")
        },
        FrameScenario(name: "drill-pickers") { walker in
            try walker.tapButton("Strings")
            try walker.capture("string-menu", expect: "String menu open with the six single strings and a 'Several strings' row, all on screen")
            try walker.tapButton("Several strings")
            try walker.capture("string-groups", expect: "Submenu of cumulative string presets, all on screen")
        },
        FrameScenario(name: "drill-note-picker") { walker in
            try walker.tapButton("Note")
            try walker.capture("note-menu", expect: "Note chooser open with All notes selected and all twelve note names in two rows, everything on screen")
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
            try walker.capture("celebration", after: celebrationPeakSeconds, motionAllowance: celebrationBurstAllowance, expect: "Star burst on a yellow belt tag in the header, 'Correct!' below the board")
            try walker.capture("after", after: afterSuccessHoldSeconds, expect: "Yellow belt in the header tag, celebration gone, drill usable")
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
            try walker.capture("listening", expect: "Dial shows A2 near 110 Hz, needle centred in jade with 'In tune', input-level ring partly filled, Stop button")
        },
        tunerScenario(name: "tuner-flat", pitch: flatA2, expect: "A2 with the needle left of centre and '18 cents flat', all inside the dial"),
        tunerScenario(name: "tuner-sharp", pitch: sharpA2, expect: "A2 with the needle right of centre and '22 cents sharp', all inside the dial"),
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
            try walker.captureWhileCorrect("correct", expect: "Marker on the right fret of a four-string board, 'Correct!'")
            try walker.tapButton("End")
            try walker.tapButton("Progress")
            try walker.capture("progress", expect: "Four-string heatmap with seeded mastery dots")
        }
    ]

    private static func tunerScenario(name: String, pitch: FrameFixtureConfiguration.ScriptedPitch, expect: String) -> FrameScenario {
        FrameScenario(name: name, fixture: FrameFixtureConfiguration(pitches: [pitch])) { walker in
            try walker.tapButton("Tuner")
            try walker.tapButton("Start")
            try walker.capture("listening", expect: expect)
        }
    }

    private static func comboScenario(name: String, startingCombo: Int, expect: String) -> FrameScenario {
        FrameScenario(name: name, fixture: FrameFixtureConfiguration(startingCombo: startingCombo)) { walker in
            try walker.tapButton("Start")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("flame", motionAllowance: wigglingFlameAllowance, expect: expect)
        }
    }
}
#endif
