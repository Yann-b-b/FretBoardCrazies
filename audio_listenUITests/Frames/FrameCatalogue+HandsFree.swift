#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let semitoneOfHeardA = 9
    private static let belowTheGameSwitchesPoints: CGFloat = 160
    private static let heardA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 0, amplitude: 0.2)

    static let handsFreeScenarios: [FrameScenario] = [
        FrameScenario(name: "drill-hands-free", mode: .instrument, fixture: FrameFixtureConfiguration(nameNoteOnly: true)) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.turnOnSwitch("Hands-free")
            try walker.capture("settings", expect: "A 'Hands-free' section between Game and More: a 'Hands-free' switch that is on with the caption 'The app says each note, then listens for it', and a 'Speech rate' row with Slow, Normal and Fast, Normal selected, nothing cut off")
            try walker.tapButton("Drill", effect: .selectsTheButton)
            try walker.capture("setup-on", expect: "Mic-mode setup row: quest strip, then a round ear button filled in the accent colour, then the Strings and Note pickers reading 'STRINGS Low E' and 'NOTE All notes' in full, all on one line with nothing clipped, truncated or overlapping, fretboard and Start below")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("listening", expect: "A find-the-note prompt with a note letter alone, no 'on string' because one string is chosen (never 'Name this note', although this fixture asks only name-the-note prompts), an ear icon and 'Hands-free · heard —' at the bottom left, Riff at the left end of the prompt row, End and Next visible, no Skip")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.turnOnSwitch("Touch mode")
            try walker.scrollDown(points: belowTheGameSwitchesPoints)
            try walker.capture("tap-mode-notice", expect: "Touch mode switch on; the 'Hands-free' switch off and greyed, its caption now 'Hands-free needs the microphone. Turn off Touch mode to use it.' in the accent colour on one line; the Speech rate row unchanged")
        },
        FrameScenario(name: "drill-hands-free-heard", mode: .instrument, fixture: FrameFixtureConfiguration(pitches: [heardA2])) { walker in
            try walker.tapButton("Hands-free", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.moveOnUntilPromptIsNot(semitone: semitoneOfHeardA)
            try walker.capture("wrong-note", expect: "Prompt for a note other than A, an ear icon and 'Hands-free · heard A2', a miss marker where A sits on the asked string, End and Next visible, no Skip")
        }
    ]
}
#endif
