#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let fastAnswersForARainbowBar = 8
    private static let fastAnswersForAPartFilledBar = 4
    private static let comboAtTheSecondStep = 25
    private static let comboAtTheSixthStep = 300
    private static let comboAtTheLastStep = 2000
    private static let comboPastTheThirdStep = 60
    private static let spaceModeRowPoints: CGFloat = 260
    private static let spaceModeKey = "-spaceMode"

    private static func spaceArguments(_ strength: String) -> [String] {
        [spaceModeKey, strength]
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
        spaceScenario(strength: "quiet", step: "early", combo: comboAtTheSecondStep, expect: "Quiet space at a 25 combo: the room's shapes still showing through a dusk-blue wash, a handful of small white stars scattered over the background only, no meteor, no planet"),
        spaceScenario(strength: "quiet", step: "middle", combo: comboAtTheSixthStep, expect: "Quiet space at a 300 combo: a darker night-blue sky with many more stars than the early step, still stars only, no meteor, no planet"),
        spaceScenario(strength: "quiet", step: "last", combo: comboAtTheLastStep, expect: "Quiet space at a 2000 combo: a deep night sky dense with stars, some with a small cross glint, nothing but stars; '2000 combo' in full in the header"),
        spaceScenario(strength: "medium", step: "early", combo: comboAtTheSecondStep, expect: "Medium space at a 25 combo: a dusk-blue wash over the room with a scattering of stars, no meteor, no planet"),
        spaceScenario(strength: "medium", step: "middle", combo: comboAtTheSixthStep, expect: "Medium space at a 300 combo: a dark sky with many stars and one or two white meteor streaks held mid-flight, falling down to the left, no planet"),
        spaceScenario(strength: "medium", step: "last", combo: comboAtTheLastStep, expect: "Medium space at a 2000 combo: a near-black sky dense with stars, several meteor streaks, and one small ringed sand-coloured planet in the gap between the title and the prompt; '2000 combo' in full"),
        spaceScenario(strength: "full", step: "early", combo: comboAtTheSecondStep, expect: "Full space at a 25 combo: a dusk-blue wash over the room with a scattering of stars, no meteor, no planet yet"),
        spaceScenario(strength: "full", step: "middle", combo: comboAtTheSixthStep, expect: "Full space at a 300 combo: a dark sky turning violet at the top and teal at the bottom, soft pink, teal and violet nebula glows, many stars, meteor streaks, and a small ringed planet between the title and the prompt"),
        FrameScenario(
            name: "space-full-last",
            fixture: FrameFixtureConfiguration(startingCombo: comboAtTheLastStep, startingFastAnswers: fastAnswersForARainbowBar),
            launchArguments: spaceArguments("full")
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Full space at a 2000 combo, the finale: violet-to-teal sky, strong nebula glows, green and cyan aurora ribbons along the top and bottom edges, white streaks radiating from the centre, three planets (a small ringed one between the title and the prompt, a blue-green one in the bottom row between the hint and the buttons, the pink limb of a giant in the bottom-right corner), meteors. The fretboard keeps its usual wood colour; the title, the prompt, the 'Next' preview and the tap hint each sit on their own paper capsule and read as clearly as on the room; rainbow speed bar and '2000 combo' in full in the header")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "The same finale behind a correct answer: 'Correct!' and a jade 'Trophy earned: 100 streak' pill on a paper capsule beside Riff (the fixture's player earns that trophy with this answer, so the pill stands where the time would), '2,001 combo' in full, the answered fret marked on an unchanged fretboard")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.capture("ended", expect: "The run ended: the ordinary room again with no sky, star or planet left, no speed bar and no paper capsules behind the title, the setup row and Start button as usual")
        },
        FrameScenario(
            name: "space-off",
            fixture: FrameFixtureConfiguration(startingCombo: comboAtTheLastStep, startingFastAnswers: fastAnswersForARainbowBar),
            launchArguments: spaceArguments("off")
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Space mode off at a 2000 combo: the ordinary room, no sky, no stars, no paper capsules behind the title or the prompt; rainbow speed bar and '2000 combo' in the header")
        },
        FrameScenario(
            name: "space-not-in-session",
            fixture: FrameFixtureConfiguration(progress: .pathStarted, startingCombo: comboPastTheThirdStep, startingTab: .path),
            launchArguments: spaceArguments("full")
        ) { walker in
            try walker.tapButton("Start session", effect: .shows("Start"))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A Path session at a 60 combo with space mode on Full: the ordinary room, no sky and no space stars, because space is for free practice only (the small four-point sparkles round the fretboard's edge are the ordinary combo sparks); the header fits the title 'Session', the '0 / 30' tag, an empty speed bar, the '60 combo' flame and the belt tag without anything touching or clipped")
        },
        FrameScenario(
            name: "space-not-in-sprint",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingCombo: comboPastTheThirdStep,
                startingTab: .path,
                sprint: FrameFixtureConfiguration.Sprint(secondsLeft: 42, correctCount: 17, best: 23)
            ),
            launchArguments: spaceArguments("full")
        ) { walker in
            try walker.tapButton("Sprint", effect: .shows("Continue"))
            try walker.tapButton("Continue", effect: .shows("End"))
            try walker.capture("prompt", expect: "A sprint at a 60 combo with space mode on Full: the ordinary room, no sky or stars; header with 'Sprint', the stopwatch pill, an empty speed bar and the belt tag, no flame badge")
        },
        FrameScenario(name: "settings-space-mode") { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.scrollDown(points: spaceModeRowPoints)
            try walker.capture("default", expect: "Settings scrolled to a 'Space mode' section between 'Path session goal' and 'Game' with four choices Off, Quiet, Medium and Full on one row, Medium selected, every label in full")
            try walker.tapButton("Full", effect: .selectsTheButton)
            try walker.capture("full-chosen", expect: "The same section with Full selected in the accent colour and Medium no longer selected")
        }
    ]

    private static func spaceScenario(strength: String, step: String, combo: Int, expect: String) -> FrameScenario {
        FrameScenario(
            name: "space-\(strength)-\(step)",
            fixture: FrameFixtureConfiguration(startingCombo: combo, startingFastAnswers: fastAnswersForARainbowBar),
            launchArguments: spaceArguments(strength)
        ) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: expect + ". Only the background changes: the fretboard keeps its wood colour, and the title, prompt and tap hint sit on paper capsules and are fully readable")
        }
    }
}
#endif
