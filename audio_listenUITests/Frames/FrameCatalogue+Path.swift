#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let firstThreeStages = [1, 2, 3]
    private static let stageTestedOutAhead = 5

    static let pathScenarios: [FrameScenario] = [
        FrameScenario(
            name: "path-lesson",
            fixture: FrameFixtureConfiguration(startingTab: .path, path: FrameFixtureConfiguration.PathOptions(unseenLessons: true))
        ) { walker in
            try walker.capture("due", expect: "Riff's lesson card in place of the stage card: Riff winking at the left, an eyebrow naming Riff's lesson, the title 'Reading a prompt', a quiet 'Got it' button under Riff, and two short sentences in full under the title; the card ends above the bottom of the screen and the session card beside it is unchanged")
            try walker.tapButton("Got it", effect: .shows("Lesson"))
            try walker.capture("dismissed", expect: "The stage 1 card back in place with its four notes and a small 'Lesson' link at its top right, no lesson card")
            try walker.tapButton("Lesson", effect: .shows("Got it"))
            try walker.capture("read-again", expect: "The same 'Reading a prompt' lesson card again after tapping 'Lesson'")
        },
        FrameScenario(
            name: "path-boss",
            fixture: FrameFixtureConfiguration(
                startingTab: .path,
                path: FrameFixtureConfiguration.PathOptions(unseenLessons: true, testedOutStageNumbers: firstThreeStages)
            )
        ) { walker in
            try walker.capture("lesson", expect: "3 of 25 stages done, Riff standing at stage 4, a larger stop named 'Boss' with the 'current' signpost, and Riff's lesson card 'The boss' with two short sentences and 'Got it'")
            try walker.tapButton("Got it", effect: .shows("Lesson"))
            try walker.capture("boss", expect: "The boss's card: 'Stage 4 · Low frets', 'Boss', 'No sprint yet', a small 'Lesson' link, no note chips, lines saying it holds every note of this chapter on the Low E, A, D strings, 0 of 12 learned, learn 9 or score 60 in its sprint, all above the bottom of the screen; the boss stop larger than its neighbours and not clipped by the map's edge")
            try walker.tapButton("Sprint", effect: .shows("Start"))
            try walker.capture("sprint-setup", expect: "Title 'Sprint', a sentence naming stage 4 and its 12 notes, dots on the natural notes of frets 0 to 5 of the three lowest strings only")
        },
        FrameScenario(
            name: "path-tested-out",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingTab: .path,
                path: FrameFixtureConfiguration.PathOptions(testedOutStageNumbers: [stageTestedOutAhead])
            )
        ) { walker in
            try walker.capture("map", expect: "3 of 25 stages done: stages 1 and 2 learned and stage 5 carrying a 'done' signpost ahead of the others, Riff standing at stage 6 and not behind it, stage 3 carrying the 'current' signpost")
            try walker.tapButton("Stage \(stageTestedOutAhead)", effect: .changesThePicture)
            try walker.capture("tested-out", expect: "Stage 5's card in jade: 'Sprint best 60 / 60' in jade, its four notes not yet learned, a 'Practise these notes' button with 'Passed by its sprint' in jade beside it")
            try walker.tapButton("Stage 7", effect: .changesThePicture)
            try walker.capture("offer", expect: "A locked stage's card saying it opens when stage 6 is finished and that 60 in its sprint tests out of it; the session card's quiet button reads 'Test out' beside 'Start session', both labels in full")
            try walker.tapButton("Test out", effect: .shows("Start"))
            try walker.capture("setup", expect: "Title 'Sprint', pill '1:00' and '0 / 60', a sentence naming stage 7 and saying 60 right passes this stage early, in full beside 'Free practice' and 'Back to the Path'")
        },
        FrameScenario(name: "path-practise", fixture: FrameFixtureConfiguration(progress: .pathStarted, startingTab: .path)) { walker in
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.tapButton("Practise these notes", effect: .shows("Start"))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'Unlocked notes', no session tag and no sprint pill, a sentence naming the 8 notes of the finished Path stages, in full beside 'Free practice' and 'Back to the Path', dots only on the natural notes of frets 0 to 5 of the two lowest strings")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A prompt for a natural note on the low E or A string, free-practice controls, no session tag")
        }
    ]
}
#endif
