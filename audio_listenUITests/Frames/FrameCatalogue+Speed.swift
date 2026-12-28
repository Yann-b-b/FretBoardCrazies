#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let fastAnswersForARainbowBar = 8
    private static let fastAnswersForAPartFilledBar = 4
    private static let comboAtTheSecondStep = 25
    private static let comboAtTheSixthStep = 300
    private static let comboAtTheLastStep = 2000
    private static let comboPastTheThirdStep = 60
    private static let spaceModeRowPoints: CGFloat = 330
    private static let spaceModeKey = "-spaceMode"

    private static func spaceArguments(isOn: Bool) -> [String] {
        [spaceModeKey, isOn ? "on" : "off"]
    }

    static let speedScenarios: [FrameScenario] = [
        FrameScenario(name: "speed-bar-empty") { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("empty", expect: "Free practice by touch with no answer yet: a short empty speed bar (a paper capsule with a faint outline, about a tenth of the header's width) alone between the title and the belt tag, no flame, nothing overlapping, the header on one row and no bar under it")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("first-fast-answer", expect: "The same small bar with a short warm-orange fill at its left end, about a seventh of its length, still no flame at a combo of 1")
        },
        FrameScenario(
            name: "speed-bar-part",
            fixture: FrameFixtureConfiguration(startingCombo: fastAnswersForAPartFilledBar, startingFastAnswers: fastAnswersForAPartFilledBar)
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("part-filled", expect: "The small speed bar filled to three fifths in a yellow-green, directly left of the flame badge reading '4 combo', the two side by side with a clear gap between the title and the belt tag, nothing clipped or touching")
        },
        FrameScenario(
            name: "speed-bar-rainbow",
            fixture: FrameFixtureConfiguration(startingCombo: fastAnswersForARainbowBar, startingFastAnswers: fastAnswersForARainbowBar)
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("rainbow", expect: "The small speed bar full, filled with a rainbow from red to purple, a few small four-point stars held still on its edges, directly left of the flame badge reading '8 combo'; the bar is not shifted (no shake while motion is off), nothing in the header touching")
        },
        FrameScenario(
            name: "speed-bar-mic",
            mode: .instrument,
            fixture: FrameFixtureConfiguration(startingCombo: fastAnswersForAPartFilledBar, startingFastAnswers: fastAnswersForAPartFilledBar)
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("part-filled", expect: "Microphone mode: the same small speed bar filled to three fifths left of the '4 combo' flame badge, waveform with 'Detected —' below the board, nothing in the header touching")
        },
        spaceScenario(step: "early", combo: comboAtTheSecondStep, expect: "Space at a 25 combo: a dusk-blue wash over the room with a scattering of small stars spread outward from the middle of the screen as if flying forward, smaller and fainter near the fretboard, larger towards the screen edges, no meteor, no planet yet"),
        spaceScenario(step: "middle", combo: comboAtTheSixthStep, expect: "Space at a 300 combo: a dark sky turning violet at the top and teal at the bottom, soft nebula glows, many stars streaming outward from behind the fretboard, the ones near the screen edges larger and drawn with short trails pointing back at the middle, meteor streaks flying outward, and a small ringed planet up and to the left between the title and the prompt"),
        FrameScenario(
            name: "space-last",
            fixture: FrameFixtureConfiguration(startingCombo: comboAtTheLastStep, startingFastAnswers: fastAnswersForARainbowBar),
            launchArguments: spaceArguments(isOn: true)
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Space at a 2000 combo, the finale, held at one fixed instant: violet-to-teal sky, strong nebula glows, green and cyan aurora ribbons along the top and bottom edges, a dense field of stars and white streaks all radiating from a point behind the middle of the fretboard, longer and brighter towards the screen edges, three planets on their way out (a small ringed one up and to the left, a blue-green one low and to the right in the bottom row, the pink banded limb of a giant filling the bottom-right corner), meteors. The fretboard keeps its usual wood colour; the title, the prompt, the 'Next' preview and the tap hint each sit on their own paper capsule and read as clearly as on the room; Riff alone at the left end of the prompt row; nothing is shifted out of place (no jiggle while motion is off); rainbow speed bar and '2000 combo' in full with an upright flame in the header")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "The same finale behind a correct answer: at the left end of the prompt row Riff cheering, then the check sticker and a jade 'Trophy earned: 100 streak' pill in full on two lines at most (the fixture's player earns that trophy with this answer, so the pill stands where the paper capsule with 'Correct!' and the time would), clear of the prompt's capsule; '2,001 combo' in full, the answered fret marked on an unchanged fretboard; the bottom row still the tap hint and the buttons")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.capture("ended", expect: "The run ended: the ordinary room again with no sky, star or planet left, no speed bar and no paper capsules behind the title, the setup row and Start button as usual")
        },
        FrameScenario(
            name: "space-off",
            fixture: FrameFixtureConfiguration(startingCombo: comboAtTheLastStep, startingFastAnswers: fastAnswersForARainbowBar),
            launchArguments: spaceArguments(isOn: false)
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Space mode off at a 2000 combo: the ordinary room, no sky, no stars, no paper capsules behind the title or the prompt; rainbow speed bar and '2000 combo' in the header")
        },
        FrameScenario(
            name: "space-not-in-session",
            fixture: FrameFixtureConfiguration(progress: .pathStarted, startingCombo: comboPastTheThirdStep, startingTab: .path),
            launchArguments: spaceArguments(isOn: true)
        ) { walker in
            try walker.tapButton("Start session", effect: .shows("Start"))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A Path session at a 60 combo with space mode on: the ordinary room, no sky and no space stars, because space is for free practice only (the small four-point sparkles round the fretboard's edge are the ordinary combo sparks); the header fits the title 'Session', the '0 / 30' tag, an empty speed bar, the '60 combo' flame and the belt tag without anything touching or clipped")
        },
        FrameScenario(
            name: "space-not-in-sprint",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingCombo: comboPastTheThirdStep,
                startingTab: .path,
                sprint: FrameFixtureConfiguration.Sprint(secondsLeft: 42, correctCount: 17, best: 23)
            ),
            launchArguments: spaceArguments(isOn: true)
        ) { walker in
            try walker.tapButton("Sprint", effect: .shows("Continue"))
            try walker.tapButton("Continue", effect: .shows("End"))
            try walker.capture("prompt", expect: "A sprint at a 60 combo with space mode on: the ordinary room, no sky or stars; header with 'Sprint', the stopwatch pill, an empty speed bar and the belt tag, no flame badge")
        },
        FrameScenario(name: "settings-space-mode") { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.scrollDown(points: spaceModeRowPoints)
            try walker.capture("default", expect: "Settings scrolled to the Game panel: its last row is a 'Space mode' switch with the line 'Free practice flies through space as the combo grows' under the title, switched on, after Countdown, Touch mode, Play notes on tap and Left-handed; no row of Off, Quiet, Medium and Full choices anywhere; every label in full")
            try walker.tapSwitch("Space mode", effect: .changesThePicture)
            try walker.capture("switched-off", expect: "The same panel with the 'Space mode' switch off and every other switch as before")
        }
    ]

    private static func spaceScenario(step: String, combo: Int, expect: String) -> FrameScenario {
        FrameScenario(
            name: "space-\(step)",
            fixture: FrameFixtureConfiguration(startingCombo: combo, startingFastAnswers: fastAnswersForARainbowBar),
            launchArguments: spaceArguments(isOn: true)
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: expect + ". Only the background changes: the fretboard keeps its wood colour, and the title, prompt and tap hint sit on paper capsules and are fully readable; Riff alone at the left end of the prompt row")
        }
    }
}
#endif
