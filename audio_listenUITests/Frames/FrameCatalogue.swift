#if os(iOS)
import XCTest

enum FrameCatalogue {
    private static let semitoneOfA = 9
    private static let solfegeArguments = ["-notationStyle", "solfege"]
    private static let upperHalfFretsArguments = ["-fretRange", "upperHalf"]
    private static let previewStreak = 5
    private static let allGuitarStringsLabel = "E · A · D · G · B · E"
    private static let celebrationPeakSeconds: TimeInterval = 0.35
    private static let celebrationBurstAllowance = 3000
    private static let afterSuccessHoldSeconds: TimeInterval = 5
    private static let beltSettledSeconds: TimeInterval = 1.5
    private static let menuScrollIndicatorFadedSeconds: TimeInterval = 2.5
    private static let wigglingFlameAllowance = 1000
    private static let inTuneA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 0, amplitude: 0.2)
    private static let flatA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: -18, amplitude: 0.12)
    private static let firstNameNotePromptE2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 40, centsOffset: 0, amplitude: 0.2)
    private static let sharpA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 22, amplitude: 0.24)

    static let scenarios: [FrameScenario] = [
        FrameScenario(name: "welcome", staysOnWelcome: true) { walker in
            try walker.capture("first-launch", expect: "App title, both mode buttons fully visible, belt sprites held still in two rows, nothing clipped")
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
            try walker.capture("string-menu", after: menuScrollIndicatorFadedSeconds, expect: "String menu open with the six single strings and a 'Several strings' row, all on screen")
            try walker.tapButton("Several strings")
            try walker.capture("string-groups", after: menuScrollIndicatorFadedSeconds, expect: "Submenu of cumulative string presets, all on screen")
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
            try walker.tapButton("Strings")
            try walker.tapButton("High G")
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "Prompt on string 5 with only the short string glowing from the fifth fret")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", after: beltSettledSeconds, expect: "Marker at or beyond the fifth fret on the short string, 'Correct!'")
        },
        FrameScenario(name: "solfege-drill", launchArguments: solfegeArguments) { walker in
            try walker.capture("setup", expect: "String chip reads 'Low mi', note chip 'All notes'")
            try walker.tapButton("Note")
            try walker.capture("note-chooser", expect: "Twelve solfège names in two rows, 'sol#' not truncated")
            try walker.tapButton("All notes")
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "Prompt note in solfège followed by 'on string 6'")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Marker label in solfège fits inside the marker")
        },
        FrameScenario(name: "solfege-tuner", fixture: FrameFixtureConfiguration(pitches: [inTuneA2]), launchArguments: solfegeArguments) { walker in
            try walker.tapButton("Tuner")
            try walker.tapButton("Start")
            try walker.capture("listening", expect: "Dial shows 'la2' at 110 Hz, in tune")
        },
        FrameScenario(name: "solfege-settings", launchArguments: solfegeArguments) { walker in
            try walker.tapButton("Settings")
            try walker.capture("top", expect: "Note names section with 'do ré mi' selected, above the Game options")
            walker.app.swipeUp()
            try walker.capture("scrolled", expect: "Game options reachable after scrolling, nothing cut off at the bottom")
        },
        FrameScenario(name: "settings-fret-range", launchArguments: upperHalfFretsArguments) { walker in
            try walker.tapButton("Settings")
            try walker.capture("top", expect: "Frets to drill section with three choices, '6–11' selected, no 'Limit targets' switch left")
            walker.app.swipeUp()
            try walker.capture("scrolled", expect: "Countdown and Touch mode switches at the end, nothing cut off")
        },
        FrameScenario(name: "drill-fret-range", launchArguments: upperHalfFretsArguments) { walker in
            try walker.tapButton("Start")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Correct marker sits between frets 6 and 11")
        },
        FrameScenario(name: "drill-next-preview", fixture: FrameFixtureConfiguration(startingCombo: previewStreak)) { walker in
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "Small 'Next' label with a note and string at the right of the prompt row, not touching the prompt or the header")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "'Next' preview still showing beside the answered prompt")
        },
        FrameScenario(name: "achievements-empty") { walker in
            try walker.tapButton("Achievements")
            try walker.capture("top", expect: "Five icons in the nav rail, Playing and Tapping columns, four cards at 0 with grey medallions")
        },
        FrameScenario(name: "achievements-midway", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Achievements")
            try walker.capture("top", expect: "Playing shows 37 / 100 and 12 / 50 with part-filled bars, Tapping shows both earned with coloured medallions")
        },
        FrameScenario(name: "settings-instruments", launchArguments: ["-audio_listen_selected_instrument", "banjo"]) { walker in
            try walker.tapButton("Settings")
            try walker.capture("banjo-selected", expect: "All five instrument names readable in the picker with Banjo selected, nothing truncated")
        },
        FrameScenario(name: "drill-single-note") { walker in
            try walker.tapButton("Note")
            try walker.tapButton("A")
            try walker.capture("setup", expect: "Note chooser closed, note chip reads 'A', string chip still 'Low E'")
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "Prompt asks for A on string 6")
        },
        FrameScenario(name: "drill-several-strings") { walker in
            try walker.tapButton("Strings")
            try walker.tapButton("Several strings")
            try walker.tapButton(allGuitarStringsLabel)
            try walker.capture("setup", expect: "String chip lists all six strings, not truncated and pushing nothing off screen")
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "Prompt with the asked string glowing, header and controls unchanged by the longer chip")
        },
        FrameScenario(name: "drill-skip") { walker in
            try walker.tapButton("Start")
            try walker.tapWrongFret()
            try walker.tapButton("Skip")
            try walker.capture("after-skip", expect: "A prompt with no miss marker left on the board, Today still 0")
        },
        FrameScenario(name: "drill-mic-correct", mode: .instrument, fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.tapButton("Note")
            try walker.tapButton("A")
            try walker.tapButton("Start")
            try walker.captureWhileCorrect("correct", expect: "A on string 6 answered by ear: marker with the letter A at fret 5, 'Correct!' with a reaction time, Today count 1")
        },
        FrameScenario(
            name: "drill-mic-name-note-correct",
            mode: .instrument,
            fixture: FrameFixtureConfiguration(nameNoteOnly: true, pitches: [firstNameNotePromptE2])
        ) { walker in
            try walker.tapButton("Start")
            try walker.captureWhileCorrect("revealed", expect: "Large letter E in place of 'Name this note', the same letter on the open low-string marker, 'Correct!'")
        },
        FrameScenario(name: "tuner-stopped", fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.tapButton("Tuner")
            try walker.tapButton("Start")
            try walker.tapButton("Stop")
            try walker.capture("idle-again", expect: "Dial back to the tuning fork and hint with no note, frequency or input level left over, Start button")
        },
        FrameScenario(name: "settings-playing-mode", mode: .instrument, launchArguments: ["-countdownEnabled", "YES"]) { walker in
            try walker.tapButton("Settings")
            walker.app.swipeUp()
            try walker.capture("scrolled", expect: "Countdown switch on, Touch mode switch off")
        },
        FrameScenario(name: "progress-trend-metrics", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Progress")
            walker.app.swipeUp()
            try walker.tapButton("Mastered")
            try walker.capture("mastered", expect: "Trend chart of mastered notes with 'Mastered' selected, axis labels readable")
            try walker.tapButton("Avg s")
            try walker.capture("reaction", expect: "Trend chart of average reaction seconds with 'Avg s' selected, axis labels readable")
        },
        FrameScenario(name: "tuner-silent") { walker in
            try walker.tapButton("Tuner")
            try walker.tapButton("Start")
            try walker.capture("listening", expect: "A dash in place of the note, empty input-level ring, Stop button, and no tuning verdict claimed while nothing has been heard")
        },
        FrameScenario(name: "tuner-engine-error", fixture: FrameFixtureConfiguration(microphone: .unavailable)) { walker in
            try walker.tapButton("Tuner")
            try walker.tapButton("Start")
            try walker.capture("message", expect: "'Could not start microphone' message fully readable above the idle dial, title and Start button still on screen")
        },
        FrameScenario(name: "drill-mic-engine-error", mode: .instrument, fixture: FrameFixtureConfiguration(microphone: .unavailable)) { walker in
            try walker.tapButton("Start")
            try walker.capture("message", expect: "'Could not start input' message fully readable under the header, fretboard and the End button still on screen")
        },
        FrameScenario(
            name: "drill-mic-next-preview",
            mode: .instrument,
            fixture: FrameFixtureConfiguration(startingCombo: previewStreak, nameNoteOnly: true)
        ) { walker in
            try walker.tapButton("Start")
            try walker.capture("prompt", expect: "'Name this note' with a small 'Next' label reading 'Name a note' at the right of the prompt row, not touching the prompt or the header")
        },
        FrameScenario(name: "black-belt", fixture: FrameFixtureConfiguration(progress: .mastered)) { walker in
            try walker.capture("drill-setup", expect: "Black belt in the header tag, setup otherwise unchanged")
            try walker.tapButton("Progress")
            try walker.capture("progress-top", expect: "'Black belt' with every belt of the ladder earned, heatmap dots all in the mastered colour on every string")
            walker.app.swipeUp()
            try walker.capture("progress-scrolled", expect: "Legend counting every note as mastered and none unseen or learning, nothing clipped at the bottom")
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
            try walker.tapButton("Start")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", after: beltSettledSeconds, expect: "Marker on the right fret for this instrument's tuning, 'Correct!'")
            try walker.tapButton("End")
            try walker.tapButton("Progress")
            try walker.capture("progress", expect: "Heatmap with this instrument's string count and seeded mastery dots")
        }
    }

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
