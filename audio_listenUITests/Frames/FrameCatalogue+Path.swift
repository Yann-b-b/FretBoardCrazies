#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let firstThreeStages = [1, 2, 3]
    private static let stageTestedOutAhead = 5
    private static let sprintBestsOfThreeTwoAndOneStars = [60, 31, 12]
    private static let streakDays = 4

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
                habit: FrameFixtureConfiguration.Habit(streakDays: streakDays),
                path: FrameFixtureConfiguration.PathOptions(unseenLessons: true, testedOutStageNumbers: firstThreeStages)
            )
        ) { walker in
            try walker.capture("lesson", expect: "3 of 25 stages done, Riff standing at stage 4, a stop named 'Boss' with a crown, its 'current' signpost on a large amber sunburst badge, three filled stars under each of the first three stops, Riff standing just left of the badge with no tag above him although this player has a four-day run, and Riff's lesson card 'The boss' with two short sentences and 'Got it'")
            try walker.tapButton("Got it", effect: .shows("Lesson"))
            try walker.capture("boss", expect: "The boss's card: 'Stage 4 · Low frets', 'Boss' with three star outlines at the right, a small 'Lesson' link, no note chips, a line saying it holds every note of this chapter on the Low E, A, D strings, then a 'Free play' button with lines beside it saying to learn 9 or sprint 60 to finish, the bonus of 10 for one star, and that today's session teaches it, all above the bottom of the screen; the boss stop on its sunburst badge clearly larger than its neighbours, Riff in front of it, and nothing clipped by the map's edge")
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
            try walker.capture("map", expect: "3 of 25 stages done: stages 1 and 2 learned and stage 5 carrying a 'done' signpost and three filled stars ahead of the others, Riff standing at stage 6 and not behind it, stage 3 carrying the 'current' signpost")
            try walker.tapButton("Stage \(stageTestedOutAhead)", effect: .changesThePicture)
            try walker.capture("tested-out", expect: "Stage 5's card in jade: 'Best 60' in jade with three filled amber stars, its four notes not yet learned, 'Free play' and 'All unlocked' buttons side by side under them, both labels in full")
            try walker.tapButton("Stage 7", effect: .changesThePicture)
            try walker.capture("offer", expect: "A locked stage's card saying it opens when stage 6 is finished and that 60 in its sprint tests out of it; the session card's quiet button reads 'Test out' beside 'Start session', both labels in full")
            try walker.tapButton("Test out", effect: .shows("Start"))
            try walker.capture("setup", expect: "Title 'Sprint', pill '1:00' and '0 / 60', a sentence naming stage 7 and saying 60 right passes this stage early, in full beside 'Free practice' and 'Back to the Path'")
        },
        FrameScenario(
            name: "path-stars",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingTab: .path,
                habit: FrameFixtureConfiguration.Habit(streakDays: streakDays),
                path: FrameFixtureConfiguration.PathOptions(sprintBestsFromStageOne: sprintBestsOfThreeTwoAndOneStars)
            )
        ) { walker in
            try walker.capture("map", expect: "Stars under each stop of the trail: three filled amber under stage 1, two filled and one outline under stage 2, one filled and two outlines under stage 3, three faint outlines under every later stop; each stop's name and learned count on one line under its stars; the fourth stop a 'Boss' with a crown on an amber sunburst badge clearly larger than the round stops; no streak tag anywhere on the map although this player has a four-day run; stage 3's card tagged 'Best 12' with one filled star, a 'Free play' button and lines beside it saying to learn 3 or sprint 60 to finish, bonus 30 for two stars, today's session teaches it, all above the bottom of the card")
            try walker.tapButton("Stage 2", effect: .changesThePicture)
            try walker.capture("two-stars", expect: "Stage 2's card: 'Best 31' with two filled stars and one outline (30 now earns the second star), 'Free play' and 'All unlocked' side by side, the session card's quiet button reading 'Sprint', and 'Start session' in full")
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.capture("three-stars", expect: "Stage 1's card: 'Best 60' in jade with three filled stars, 'Free play' and 'All unlocked' side by side")
            try walker.tapButton("Stage 4", effect: .changesThePicture)
            try walker.capture("boss-selected", expect: "The boss selected: an accent ring round its sunburst badge, not clipped by the map and not touching its stars or the stops beside it; its card titled 'Boss' with three star outlines")
        },
        FrameScenario(name: "path-boss-learned", fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path)) { walker in
            try walker.capture("map", expect: "4 of 25 stages done: the first three strings learned and the boss after them finished with them, its 'done' medal on the sunburst badge with three star outlines and '12/12'; Riff standing at stage 5, clear of the boss badge")
            try walker.tapButton("Stage 4", effect: .changesThePicture)
            try walker.capture("replay", expect: "The finished boss's card: 'Boss' with three star outlines at the right, a line saying it holds every note of this chapter on the Low E, A, D strings, 'Free play' and 'All unlocked' side by side under it, and the session card's 'Sprint' button: the boss is there to be sprinted for stars")
        },
        FrameScenario(name: "path-practise", fixture: FrameFixtureConfiguration(progress: .pathStarted, startingTab: .path)) { walker in
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.tapButton("Free play", effect: .shows("Start"))
            try walker.capture("stage-setup", expect: "Drill selected in the rail, title 'Stage 1 free play', no session tag and no sprint pill, a sentence saying the 4 notes of stage 1 are asked, untimed, for as long as you like, in full beside 'Free practice' and 'Back to the Path', dots only on the natural notes of frets 0 to 5 of the low E string")
            try walker.tapButton("Back to the Path", effect: .shows("Start session"))
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.tapButton("All unlocked", effect: .shows("Start"))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'Unlocked notes', no session tag and no sprint pill, a sentence naming the 8 notes of the finished Path stages, in full beside 'Free practice' and 'Back to the Path', dots only on the natural notes of frets 0 to 5 of the two lowest strings")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A prompt for a natural note on the low E or A string, free-practice controls, no session tag")
        }
    ]
}
#endif
