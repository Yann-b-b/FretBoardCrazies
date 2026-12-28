#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let bestsWorthFourStars = [60, 12]
    private static let bestsWorthFourteenStars = [60, 60, 60, 60, 31]
    private static let streakDays = 11
    private static let notesPlayedShelfPoints: CGFloat = 200

    static let starScenarios: [FrameScenario] = [
        FrameScenario(
            name: "collection-stars",
            fixture: FrameFixtureConfiguration(
                progress: .pathPastFirstBoss,
                unseenUnlocks: true,
                path: FrameFixtureConfiguration.PathOptions(sprintBestsFromStageOne: bestsWorthFourteenStars)
            )
        ) { walker in
            try walker.capture("drill", expect: "A small accent dot on the Collection icon in the nav rail: the 14 Path stars opened two boards the player has not looked at yet")
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "Beside the title a small tag with an amber star and 14, then two lines saying Path stars from every instrument open boards, trophies open markers and flames and Pro adds a board and a flame, nothing cut short; Maple and Walnut read 'Yours' with a 'New' tag; Cherry, Ebony, Ocean and Forest are locked and read '20 stars on the Path' over '14 / 20', then 32, 45 and 60 the same way, each on two lines in full; Midnight shows Pro; markers and flames still name their trophy")
            try walker.tapButton("Walnut board", effect: .changesThePicture)
            try walker.capture("chosen", expect: "The Walnut tile outlined and reading 'In use', Rosewood back to 'Yours'")
        },
        FrameScenario(
            name: "collection-kept-board",
            fixture: FrameFixtureConfiguration(progress: .midway, collection: .partEarned, ownsBoardsThroughTrophies: true)
        ) { walker in
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "A player who earned the 500 notes trophy before boards moved to stars: the star tag reads 0, yet Walnut reads 'Yours' and is not locked; Maple reads '5 stars on the Path' over '0 / 5' and the other four star boards the same way with their own totals")
            try walker.tapButton("Shelf", effect: .selectsTheButton)
            try walker.scrollDown(points: notesPlayedShelfPoints)
            try walker.capture("shelf", expect: "The trophy shelf: the '500 notes' and '100 in a day' trophies name no look under them any more, while the streak trophies still name their marker or flame; no gap or stray icon where the board used to be named")
        },
        FrameScenario(
            name: "sprint-board-unlocked",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingTab: .path,
                sprint: FrameFixtureConfiguration.Sprint(secondsLeft: 42, correctCount: 17, best: 0),
                path: FrameFixtureConfiguration.PathOptions(sprintBestsFromStageOne: bestsWorthFourStars)
            )
        ) { walker in
            try walker.tapButton("Sprint", effect: .shows("Continue"))
            try walker.tapButton("Continue", effect: .shows("End"))
            try walker.tapButton("End", effect: .shows("Again"))
            try walker.capture("result", expect: "Result card headed 'Sprint ended' with 17 'right answers', one filled star and two outlines, 'New best for this stage' in jade, '30 for two stars, 60 for all 3', and a last line in the accent colour with a palette icon, 'New in Collection: Maple board', in full; the card's text clear of the 'Again' and 'Back to the Path' buttons and nothing below the bottom of the screen; an accent dot on the Collection icon in the rail")
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "The star tag reads 5; Maple reads 'Yours' with a 'New' tag; Walnut is locked and reads '12 stars on the Path' over '5 / 12'")
        },
        FrameScenario(
            name: "progress-paces",
            fixture: FrameFixtureConfiguration(progress: .complete, slowsDownUpTheNeck: true)
        ) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "Heat map of a player who is quick near the nut and slow higher up, in tap mode: on every string the dots run from large and orange at the open string and first frets, through pale yellow around fret 4, to small and blue from about fret 8 on; dots up to fret 7 carry a jade ring (mastered), the blue ones from fret 8 have none (still learning); every dot is outlined and readable against the board; under the board one capsule with Unseen 0, Learning and Mastered counts that add up to 72, each beside a small sample dot (hollow ring, plain dot, dot with a jade ring), then a divider and 'SLOWER', a blue to yellow to orange bar, 'FASTER', all on one line and nothing cut off")
        },
        FrameScenario(
            name: "progress-paces-mic",
            mode: .instrument,
            fixture: FrameFixtureConfiguration(progress: .complete, slowsDownUpTheNeck: true)
        ) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "The same player in microphone mode, where two seconds counts as fast: the orange reaches further up the neck than in tap mode, to about fret 4, pale yellow sits around fret 7 and only the last frets are blue; rings and legend as in tap mode")
        },
        FrameScenario(
            name: "drill-day-run",
            fixture: FrameFixtureConfiguration(habit: FrameFixtureConfiguration.Habit(streakDays: streakDays))
        ) { walker in
            try walker.capture("setup", expect: "Free-practice setup of a player with an eleven-day run who has not played today: a small quiet line '11 days in a row. Today makes 12.' at the left of the Start button's row, in full, level with the button and touching neither it nor the rail; no flame and no number in the belt tag after Today 0")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Belt tag reading Today 1 with nothing after it: no flame, no streak number")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.capture("ended", expect: "Back on setup, the line now reads 'Day 12 in a row'")
        }
    ]
}
#endif
