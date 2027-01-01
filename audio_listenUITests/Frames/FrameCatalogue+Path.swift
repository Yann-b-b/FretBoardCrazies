#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let stagesBeforeTheFirstBoss = [1, 2, 3]
    private static let firstBoss = 4
    private static let bonusFeathersPoints: CGFloat = 380
    private static let sprintBestsOfThreeTwoAndOneStars = [30, 22, 15]
    private static let streakDays = 4
    private static let onTheNeck = FrameFixtureConfiguration.PathOptions(opensOnNeck: true)
    private static let instrumentBadge = "Instrument"
    private static let handsFreeBadge = "Hands-free"
    private static let touchBadge = "Touch"
    private static let earStopAfterTheFirstBoss = "By ear after stage 4"
    private static let findStopAfterTheLastBoss = "Find them all after stage 24"
    private static let intervalStopAfterTheLastBoss = "Interval finder after stage 24"
    private static let showTheWheel = "Show the circle of fifths"
    private static let intervalsFoundAfterTheFirst = 9
    private static let sayIt = "Say it"
    private static let tapIt = "Tap it"
    private static let backToThePath = "Back to the Path"
    private static let quizQuestionCount = 10
    private static let placesFoundBeforeTheWrongTap = 2
    private static let notesLeftAfterTheFirst = 4
    private static let pastTheFirstBoss = FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path)

    static let pathScenarios: [FrameScenario] = [
        FrameScenario(
            name: "path-lesson",
            fixture: FrameFixtureConfiguration(startingTab: .path, path: FrameFixtureConfiguration.PathOptions(unseenLessons: true))
        ) { walker in
            try walker.capture("due", expect: "Riff's reason card across the whole row under the map, in place of the stage card and the Sprint card: Riff winking at the left with a quiet 'Got it' button under him, an eyebrow 'Why stage 1 comes now · Open strings' on one line, the line 'Every other note is counted from these six.' in bold, two sentences on why it matters, and a quiet last line 'Good time to learn: open chords E, A, D, Em, Am'; the card ends above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.capture("dismissed", expect: "The stage 1 card back in place beside the Sprint card: eyebrow 'Stage 1 · Root strings', a small 'Why it matters' link with a book at its top right, title 'Open strings' with three star outlines, the line 'Every other note is counted from these six.' on one line, six note chips E A D G B E on one row, and its status lines, all above the bottom of the screen")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("read-again", expect: "The same reason card for stage 1 again after tapping 'Why it matters'")
        },
        FrameScenario(
            name: "path-boss",
            fixture: FrameFixtureConfiguration(
                startingTab: .path,
                habit: FrameFixtureConfiguration.Habit(streakDays: streakDays),
                path: FrameFixtureConfiguration.PathOptions(unseenLessons: true, testedOutStageNumbers: stagesBeforeTheFirstBoss)
            )
        ) { walker in
            try walker.capture("lesson", expect: "3 of 24 stages done, Riff standing at stage 4, a stop named 'Boss' with a crown, its 'current' signpost on a large amber sunburst badge, one filled star and two outlines under stages 2 and 3 (15 in a sprint passes a stage and earns its first star), the trail scrolled to the boss so that stage 1's stop is partly off the map's left edge, and Riff's reason card across the row: 'Why stage 4 comes now · Boss', 'Side by side, the two strings show how they differ.', two sentences on why it matters, 'Good time to learn: a three-chord song in power chords: G5, C5 and D5' and 'Got it'")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.capture("boss", expect: "The boss's card: 'Stage 4 · Root strings', 'Boss' with three star outlines at the right, a small 'Why it matters' link, the line 'Side by side, the two strings show how they differ.', no note chips, the line 'Strings 6 and 5 to fret 5, mixed.', then a 'Free play' button with lines beside it saying to learn 6 or sprint 15 to finish, all above the bottom of the screen; the boss stop on its sunburst badge clearly larger than its neighbours, Riff in front of it, and the boss badge not clipped by the map's edge; the trail is scrolled to the boss, so stage 1's stop is partly off the left edge")
            try walker.tapButton("Sprint", effect: .shows("Start"))
            try walker.capture("sprint-setup", expect: "Title 'Touch sprint', pill '1:00' and '0 / 15', the sentence 'Stage 4 sprint: 60 seconds on its 8 notes. 15 right first time passes.', a round dot carrying its note name on each of the boss's eight notes only: E F G A at frets 0, 1, 3 and 5 of the lowest string and A B C D at frets 0, 2, 3 and 5 of the A string")
        },
        FrameScenario(
            name: "path-tested-out",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingTab: .path,
                path: FrameFixtureConfiguration.PathOptions(testedOutStageNumbers: [firstBoss])
            )
        ) { walker in
            try walker.capture("map", expect: "3 of 24 stages done: stages 1 and 2 learned and the stage 4 boss carrying a 'done' medal on its sunburst badge with one filled star and two outlines, ahead of the others, Riff standing at stage 5 and not behind it, stage 3 carrying the 'current' signpost")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("tested-out", expect: "Stage 4's card: 'Boss' with 'Best 15' in jade, one filled amber star and two outlines, its one-line reason, 'Strings 6 and 5 to fret 5, mixed.', 'Free play' and 'All unlocked' buttons side by side, both labels in full, the card ending above the bottom of the screen")
            try walker.tapButton("Stage 6", effect: .changesThePicture)
            try walker.capture("offer", expect: "A locked stage's card, 'A string' with chips E F G A and the line 'This finishes string 5: both root strings, end to end.', saying 'Opens when stage 5 is finished.' (the stage just before it) and that 15 in its sprint tests out of it; the card beside it titled 'Test out' with one wide accent 'Test out' button")
            try walker.tapButton("Test out", effect: .shows("Start"))
            try walker.capture("setup", expect: "Title 'Touch sprint', pill '1:00' and '0 / 15', the sentence 'Stage 6 sprint: 60 seconds on its 4 notes plus 3 earlier. 15 right first time passes it early.', in full beside 'Free practice' and 'Back to the Path'; round dots carrying their note names on the stage's notes (E, F and G at frets 7, 8 and 10 of the A string and its open A) and on the three review notes B C D at frets 7, 8 and 10 of the lowest string")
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
            try walker.capture("map", expect: "3 of 24 stages done. The trail is scrolled to the boss, so stage 1's stop is partly off the map's left edge. Stars under the stops: two filled and one outline under stage 2, one filled and two outlines under stage 3 (its sprint best of 15 passed it), three outlines under the stage 4 boss and three faint outlines under every later stop; each visible stop's name and learned count on one line under its stars ('Low E 3/3' in full); the fourth stop a 'Boss' with a crown on an amber sunburst badge clearly larger than the round stops, carrying the 'current' signpost, Riff in front of it and the accent selection ring round it; no streak tag anywhere on the map although this player has a four-day run; under the map the boss's card, 'Stage 4 · Root strings', 'Boss' with three star outlines and no 'Best', 'Strings 6 and 5 to fret 5, mixed.', a 'Free play' button and lines beside it saying to learn 6 or sprint 15 to finish, all above the bottom of the card")
            try walker.tapButton("Stage 2", effect: .changesThePicture)
            try walker.capture("two-stars", expect: "Stage 2's card: 'Low E string', 'Best 22' in jade with two filled stars and one outline (22 earns the second star), chips F G A all learned, 'Free play' and 'All unlocked' side by side, and the Sprint card's wide accent 'Sprint' button")
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.capture("three-stars", expect: "Stage 1's card: 'Open strings', 'Best 30' in jade with three filled stars, six chips, 'Free play' and 'All unlocked' side by side")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("boss-selected", expect: "The stage 4 boss selected again: an accent ring round its sunburst badge, not clipped by the map and not touching its stars or the stops beside it; its card titled 'Boss' with three star outlines")
        },
        FrameScenario(name: "path-boss-learned", fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path)) { walker in
            try walker.capture("map", expect: "The trail part-way: 4 of 24 stages done, the open strings, the Low E stage and the A stage learned and the boss after them finished with them, its 'done' medal on the sunburst badge with three star outlines and '8/8'; Riff standing at stage 5, clear of the boss badge; stage 5's card 'Low E string' with chips B C D E, E learned, and the line 'B to C is the second one-fret step; fret 12 is E again.'")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("replay", expect: "The finished boss's card: 'Boss' with three star outlines at the right, its one-line reason, 'Strings 6 and 5 to fret 5, mixed.', 'Free play' and 'All unlocked' side by side under it, and the Sprint card's wide accent 'Sprint' button: the boss is there to be sprinted for stars")
        },
        FrameScenario(name: "path-practise", fixture: FrameFixtureConfiguration(progress: .pathStarted, startingTab: .path)) { walker in
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.tapButton("Free play", effect: .shows("Start"))
            try walker.capture("stage-setup", expect: "Drill selected in the rail, title 'Stage 1 free play', no sprint pill, a sentence saying the 6 notes of stage 1 are asked, untimed, for as long as you like, in full beside 'Free practice' and 'Back to the Path', round dots carrying their note names (E A D G B E) only on the six open strings")
            try walker.tapButton("Back to the Path", effect: .shows("Free play"))
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.tapButton("All unlocked", effect: .shows("Start"))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'Unlocked notes', no sprint pill, a sentence naming the 9 notes of the finished Path stages, in full beside 'Free practice' and 'Back to the Path', round dots carrying their note names only on the six open strings and on F, G and A of the lowest string")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A prompt for an open string or for F, G or A on the low E string, free-practice controls")
        },
        FrameScenario(name: "path-flip", fixture: FrameFixtureConfiguration(progress: .pathStarted, startingTab: .path)) { walker in
            try walker.capture("trail", expect: "The trail with a narrow paper panel at its right end holding two stacked round buttons, 'Trail' with a curved-path icon filled in the accent colour and 'Neck' with a grid icon in grey; the trail panel and the flip panel the same height, neither clipped, the stage 3 card and the Sprint card under both")
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The same page with the neck in place of the trail, 'Neck' now the filled button: a fretboard of frets 0 to 12 with the nut at the left, named pills coloured by answer speed on the six open strings and on F, G and A at frets 1, 3 and 5 of the lowest string, the speed legend in a strip under the board, dark dots with pale rings naming B, C and D at frets 2, 3 and 5 of the A string inside accent outlines (one round frets 2 and 3, one round fret 5), grey fog over every other fret, and at the right a 'Bosses' heading over eight small pills numbered 4, 7, 8, 12, 15, 18, 21 and 24 with locks, in three columns, every pill inside the panel; the stage 3 card unchanged under it")
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.capture("neck-stage-1", expect: "Stage 1 selected on the neck: one accent outline round the whole open-string column, dashed gold outlines round B, C and D of the A string where the current stage is, and the card under it reading 'Open strings' with six learned chips")
            try walker.tapButton("Trail view", effect: .selectsTheButton)
            try walker.capture("trail-keeps-stage", expect: "Back on the trail with stage 1 still selected: the accent ring round the first stop and the same 'Open strings' card")
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.tapButton("Settings", effect: .shows("Bass"))
            try walker.tapButton("Path", effect: .shows("Trail view"))
            try walker.capture("remembered", expect: "After leaving for Settings, waiting for it to show, and coming back, the Path opens on the neck, 'Neck' still the filled button; the stage looked at before is kept: stage 1 still carries the accent outline round the open-string column and the card under it still reads 'Open strings' with six learned chips")
        },
        FrameScenario(name: "path-neck-start", fixture: FrameFixtureConfiguration(startingTab: .path, path: onTheNeck)) { walker in
            try walker.capture("start", expect: "A new player's neck: the six open strings as dark dots with pale rings naming E B G D A E from the top inside one accent outline, grey fog over frets 1 to 12, no jade or speed colour anywhere, the speed legend strip under the board, eight boss pills with locks in three columns under 'Bosses', every pill inside the panel; under it the stage 1 card 'Open strings' and the Sprint card, both ending above the bottom of the screen")
        },
        FrameScenario(
            name: "path-neck-mid",
            fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path, path: onTheNeck)
        ) { walker in
            try walker.capture("mid", expect: "The neck part-way: the open strings, F G A at frets 1, 3 and 5 of the lowest string and B C D at frets 2, 3 and 5 of the A string as named pills coloured by answer speed with dark names on them (orange here, the fixture's answers being fast; a finished note never answered would be jade); under the board a strip reading 'Finished notes by answer speed' with the 'Slower' to 'Faster' legend bar, in full and not touching the board; accent outlines round B C at frets 7 and 8, D at fret 10 and E at fret 12 of the lowest string, all four as dark dots with pale rings, fog elsewhere; eight boss pills in three columns, the '4' pill jade with a filled crown, the other seven with locks; card 'Stage 5 · Root strings', 'Low E string', the line 'B to C is the second one-fret step; fret 12 is E again.', chips B C D E")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("boss", expect: "The stage 4 boss selected from its pill, which carries an accent border: accent outlines round its eight notes on the two lowest strings up to fret 5 (E F and G on the lowest string, A and B C on the A string, and one outline round fret 5 of both strings), dashed gold outlines on frets 7 to 12 of the lowest string where today's stage is; its card 'Boss' with the line 'Side by side, the two strings show how they differ.', 'Strings 6 and 5 to fret 5, mixed.', 'Free play' and 'All unlocked'")
            try walker.tapButton("Stage 10", effect: .changesThePicture)
            try walker.capture("accidentals", expect: "Stage 10 selected: four separate accent outlines on the two lowest strings, at fret 1 of the A string, fret 2 of the lowest string, and frets 4 and 6 of both, still fogged; its card 'Stage 10 · Roots complete', 'Low E, A strings', the line 'A sharp is one fret up from a natural, a flat one down.', the line '6 notes on strings 6 and 5' in place of note chips, which would not fit on one row, a 'Why it matters' link, and lines saying it 'Opens when stage 9 is finished.' (the stage just before it)")
            try walker.tapButton("Stage 13", effect: .changesThePicture)
            try walker.capture("octave", expect: "Stage 13 selected: accent outlines on the D string round frets 2 and 3 and round fret 5; its card 'Stage 13 · Octaves', 'D string', the line 'String 4 is string 6 moved two frets up: you know it.', chips E F G")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("octave-reason", expect: "The fuller reason for stage 13 across the row under the neck: 'Why stage 13 comes now · D string', the same line in bold, 'Two strings over and two frets up is the same note an octave higher. String 4 is the third string that chord roots sit on.', and 'Good time to learn: the octave shape as a playing technique', with 'Got it' under Riff, ending above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.tapButton("Stage 24", effect: .changesThePicture)
            try walker.capture("final-boss", expect: "The final boss selected from its pill: one accent outline round frets 0 to 11 of all six strings; its card 'Stage 24 · Whole neck', 'Final boss', the line 'The last step is speed: one note, six strings, in time.', the words 'One note on every string, in fourths order.' and 'Opens when stage 23 is finished.' (the stage just before it, not the player's own place on the Path), then that 15 in its sprint tests out of it, 'Test out' on the card beside it")
            try walker.tapButton("Test out", effect: .shows("Start"))
            try walker.capture("final-boss-setup", expect: "Title 'Touch sprint', a sentence in full naming stage 24 and 'one note per string in turn', a round dot carrying its note name on every fret from 0 to 11 of every string, no two dots overlapping")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("final-boss-first-prompt", expect: "The first prompt of the final boss asks for C on the lowest string: the run starts on C, string 6")
        },
        FrameScenario(
            name: "path-neck-finished",
            fixture: FrameFixtureConfiguration(progress: .complete, startingTab: .path, path: onTheNeck)
        ) { walker in
            try walker.capture("finished", expect: "The finished neck: every fret from 0 to 12 of every string a pill with its note name coloured by answer speed, no fog, the speed legend under the board, all eight boss pills jade with filled crowns in three columns and the '24' pill carrying the accent border, one accent outline round frets 0 to 11; '24 of 24 stages', the 'Final boss' card with a row of three dark-orange links 'By ear', 'Find all' and 'Intervals' above 'Free play' and 'All unlocked'")
        },
        FrameScenario(
            name: "path-neck-left-handed",
            fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path, leftHanded: true, path: onTheNeck)
        ) { walker in
            try walker.capture("mid", expect: "The left-handed neck, a mirror image: the nut and the open strings at the right, fret 12 at the left, the 'Bosses' pills at the left end, speed-coloured names on F, G and A of the lowest string and B, C and D of the A string reading from right to left, the legend strip under the board, the accent outlines on frets 7 to 12 of the lowest string in the left half; the flip panel still at the far right")
        },
        FrameScenario(name: "path-mediums", mode: .instrument, fixture: FrameFixtureConfiguration(startingTab: .path)) { walker in
            try walker.capture("instrument", expect: "The Path of a player who chose the instrument: under each of the two hazy signposts three tiny faded star outlines, level with the stop's big stars and touching neither them nor the stop's name, each signpost's round badge on its outer side; on the trail the selected stage 1 stop carries a small round accent badge with a music note (the instrument) on its upper right corner, and under the stop two small hazy copies of the stop's own signpost, one at the left of the stop's three star outlines carrying a small ear badge and one at their right carrying a small pointing-hand badge, none of them covering Riff, the stars, the stop's name or the next stop; the Sprint card titled 'Instrument sprint' with no chip and no menu, the caption 'See the note, play it on your instrument, for one minute. 8, 11, and 15 right earn the stars.' in full, and a wide accent 'Sprint' button with a bolt; the stage 1 card 'Open strings' with three star outlines, six chips E A D G B E, a 'Free play' button and lines beside it saying to learn 5 or sprint 8 to finish; both cards ending above the bottom of the screen")
            try walker.tapButton(handsFreeBadge, effect: .shows(instrumentBadge))
            try walker.capture("hands-free", expect: "The ear badge has moved up to the stop's upper right corner, and the two hazy signposts under the stop now carry a music-note badge at the left of the stars and a pointing-hand badge at their right; the Sprint card titled 'Hands-free sprint' with the caption 'Hear the note, play it without looking, for one minute. 6, 9, and 12 right earn the stars.'; the stage 1 card now saying to learn 5 or sprint 6 to finish, still with three star outlines; the other stops unchanged with three star outlines each and no badges")
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("hands-free-neck", expect: "The neck map in place of the trail; the Sprint card titled 'Hands-free sprint' with two small hazy signposts at the right end of the title's row, one carrying a music-note badge and one a pointing-hand badge, not touching the title and not clipped by the card")
            try walker.tapButton("Trail view", effect: .selectsTheButton)
            try walker.tapButton("Sprint", effect: .shows("Start"))
            try walker.capture("hands-free-setup", expect: "Drill selected in the rail, title 'Hands-free sprint' in full, pill '1:00' and '0 / 6', no speed bar before the sprint starts, the sentence 'Stage 1 sprint: 60 seconds on its 6 notes. 6 right passes.' in full beside 'Free practice' and 'Back to the Path', the six open strings shown as round dots carrying their names E A D G B E, Start button")
            try walker.tapButton("Back to the Path", effect: .shows("Sprint"))
            try walker.tapButton(touchBadge, effect: .shows(handsFreeBadge))
            try walker.tapButton("Sprint", effect: .shows("Start"))
            try walker.capture("touch-setup", expect: "Title 'Touch sprint', pill '1:00' and '0 / 15', the sentence 'Stage 1 sprint: 60 seconds on its 6 notes. 15 right first time passes.' in full beside 'Free practice' and 'Back to the Path', the six open strings shown as round dots carrying their names, Start button")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("touch-run", expect: "The first prompt of a touch sprint for a player who chose the instrument: title 'Touch sprint', pill '1:00' and '0 / 15', a small empty speed bar in the header, the prompt a bare open-string note name ('A', or 'low E' and 'high E' for the two E strings) with no 'on string' and no string glowing; the bottom row reads 'Tap the note on the fretboard' with a hand icon as in touch mode, no waveform, no 'Detected —' and no 'Listening'; End alone, no Skip")
        },
        FrameScenario(
            name: "path-mediums-starred",
            mode: .instrument,
            fixture: FrameFixtureConfiguration(startingTab: .path, path: .init(sprintBestsFromStageOne: [22]))
        ) { walker in
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.capture("touch-has-two-stars", expect: "The Path of a player who chose the instrument and has scored two stars on stage 1 by touch only, with stage 1 selected again: the stop's own three stars are outlines, since nothing is scored on the instrument yet; the hazy sign with the pointing-hand badge is the gold star medal, since touch is done, and the hazy sign with the ear badge is still the orange signpost, since hands-free is not; under the pointing-hand one sit three tiny faded stars, the first two filled amber and the third an outline; under the hazy signpost with the ear badge three tiny faded outlines; none of the tiny stars touches the stop's name or the big stars; Riff stands on the far side of stage 2's stop, clear of stage 1's signs")
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "In the Sprint card's title row a hazy orange signpost with the ear badge and a hazy gold star medal with the pointing-hand badge, each with three tiny faded stars under them, two filled amber under the pointing-hand one, inside the card and clear of the caption below")
        },
        FrameScenario(
            name: "path-ukulele",
            fixture: FrameFixtureConfiguration(startingTab: .path),
            launchArguments: ["-audio_listen_selected_instrument", "ukulele"],
            instrument: .ukulele
        ) { walker in
            try walker.capture("map", expect: "The ukulele's trail of 25 stages under 'First position', stage 1 named 'Open strings' with '0/4', then 'C 0/3' and 'E 0/3', a 'Boss' fourth, header naming Ukulele; the stage 1 card 'Open strings' with chips G C E A and the line 'Every other note is counted from these four.', a small 'Why it matters' link with a book at the card's top right")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("reason", expect: "Riff's reason card across the whole row under the ukulele's trail: 'Why stage 1 comes now · Open strings', the line 'Every other note is counted from these four.' in bold, then 'Open C is the lowest note on a ukulele with a high string 4. Together the four open strings, G, C, E and A, sound a C6 chord.', a quiet last line 'Good time to learn: open C, Am and F, which all ring on open strings', 'Got it' under Riff, the card ending above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The ukulele's four-string neck: the four open strings as dark named dots, A E C G from the top, inside one accent outline, fog elsewhere, twelve boss pills (4, 6, 8, 9, 12, 13, 16, 19, 20, 21, 24, 25) in three columns inside the panel")
        },
        FrameScenario(
            name: "path-banjo",
            fixture: FrameFixtureConfiguration(startingTab: .path),
            launchArguments: ["-audio_listen_selected_instrument", "banjo"],
            instrument: .banjo
        ) { walker in
            try walker.capture("map", expect: "The banjo's trail of 24 stages under 'Strings 3 and 4', stage 1 named 'Open strings' with '0/5', a 'Boss' fourth, header naming Banjo; the stage 1 card 'Open strings' with five chips and the line 'Only three names, and together the open G chord.', a small 'Why it matters' link with a book at the card's top right, and Riff's reason card not shown because its reason was read")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("reason", expect: "Riff's reason card across the whole row under the banjo's trail: 'Why stage 1 comes now · Open strings', the line 'Only three names, and together the open G chord.' in bold, then 'Strummed open, the banjo plays a G chord, so a song in G starts with no fingers down. Strings 1 and 4 are both D, an octave apart, and strings 3 and 5 are both G.', a quiet last line 'Good time to learn: open G, C and D7', 'Got it' under Riff, the card ending above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The banjo's five-string neck: the short fifth string starting at fret 5 with its open G there, the four long strings' open notes at fret 0, all as dark named dots inside accent outlines, fog elsewhere and none left of fret 5 on the short string, eleven boss pills in three columns inside the panel")
        },
        FrameScenario(
            name: "path-mandolin",
            fixture: FrameFixtureConfiguration(startingTab: .path),
            launchArguments: ["-audio_listen_selected_instrument", "mandolin"],
            instrument: .mandolin
        ) { walker in
            try walker.capture("map", expect: "The mandolin's trail of 23 stages under 'First position', stage 1 named 'Open strings' with '0/4', a 'Boss' fourth, header naming Mandolin; the stage 1 card 'Open strings' with four chips G D A E and the line 'The four open strings come first.', a small 'Why it matters' link with a book at the card's top right, the card ending above the bottom of the screen")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("reason", expect: "Riff's reason card across the whole row under the mandolin's trail: 'Why stage 1 comes now · Open strings', the line 'The four open strings come first.' in bold, then 'The mandolin is tuned in fifths, like a violin, so a fingering learnt on one string works on the next. Open G, D and A are the home notes of the keys of G, D and A.', no 'Good time to learn' line, 'Got it' under Riff, the card ending above the bottom of the screen")
        },
        FrameScenario(name: "path-bonus-ear", fixture: pastTheFirstBoss) { walker in
            try walker.capture("map", expect: "Between the stage 4 boss and stage 5 a small extra stop sits on the trail, clearly smaller than the round stops: the orange signpost with a small dark-orange round badge carrying an ear on its upper right corner, three tiny grey star outlines under it and the label 'BY EAR' under those; it touches neither the boss's sunburst badge, its stars or its name, nor Riff, who stands just left of stage 5; the trail runs through it; '4 of 24 stages' unchanged")
            try walker.tapButton(earStopAfterTheFirstBoss, effect: .selectsTheButton)
            try walker.capture("selected", expect: "The small By ear stop carries the accent selection ring and no other stop does; at its left, level with it, a hazy copy of the signpost with a dark-orange microphone badge on its outer side and three tiny faded star outlines under it, touching neither the boss's stars and name nor the stop's own stars; under the map two cards in place of the stage and Sprint cards: at the left eyebrow 'BONUS · AFTER STAGE 4', title 'By ear' with three star outlines at the right, the line 'Name notes by sound, starting from the open strings and adding a few at each stop.' in full, and a quiet note that it is a bonus stop the Path never waits for, that its dark-orange stars open feather colours for Riff in Collection, and 'You have 0.'; at the right a card titled 'By ear · tap it' with the caption 'Hear E or A, then pick its name. 6, 8, and 10 of 10 right first time earn the stars.' in full and a wide accent 'Start' button with an ear; both cards ending above the bottom of the screen")
            try walker.tapButton(sayIt, effect: .shows(tapIt))
            try walker.capture("say-it", expect: "The stop's corner badge is now a microphone and the hazy sign at its left carries an ear badge; the right card is titled 'By ear · say it', its caption reads 'then say its name', and its Start button carries a microphone")
            try walker.tapButton(tapIt, effect: .shows(sayIt))
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The neck map with the bonus stop still selected: the same two bonus cards under it, the right card's title row now ending in a small hazy signpost with a microphone badge and three tiny faded star outlines, inside the card and clear of the caption; the '4' boss pill carries the accent border")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("neck-boss", expect: "The finished stage 4 boss's own card back under the neck: on the line 'Strings 6 and 5 to fret 5, mixed.' a small dark-orange link at the right end reading 'BY EAR' with an ear, on that line, not touching the sentence and not clipped by the card; 'Free play' and 'All unlocked' under it as before")
            try walker.tapButton(earStopAfterTheFirstBoss, effect: .changesThePicture)
            try walker.tapButton("Trail view", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows(backToThePath))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'By ear', no sprint pill; the sentence 'Hear E or A, then pick its name. 6, 8, and 10 of 10 right first time earn the stars.' in full beside one quiet 'Back to the Path' button, no 'Free practice' button, no Strings or Note chips; round dots carrying their note names on the four places of E and A the Path has taught only (the open low E, the A at fret 5 of the lowest string, the open A and the open high E)); Start in the middle of the bottom row with no mode switch and no hint line")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("asked", expect: "Title 'By ear · 1 of 10' in full; 'Name the note on string' 6 or 5 with that string glowing and no note letter; two wide note buttons, E and A, in one row with no 'Say it' pill after them; at the right of the prompt row a quiet 'Open E' button with a tuning fork beside 'Hear again', both in full; 'Pick the note you hear' with End alone, no Skip")
            try walker.pickAWrongNoteForTheNoteHeard()
            try walker.answerByEarAndMoveOn(times: quizQuestionCount)
            try walker.capture("result", expect: "A result card filling the screen under the title 'By ear': no combo badge in the header; Riff cheering, eyebrow 'BY EAR · ROUND OVER', three large stars of which the first two are filled dark orange (clearly darker and redder than the amber sprint stars) and the third an outline, a large '9' with 'of 10 right first time', a jade trophy line 'New best for this stop', a line '10 right first time for the next star', a last dark-orange line with a palette icon 'New in Collection: Ember feathers' in full, and at the right an accent 'Again' button over a quiet 'Back to the Path'; nothing clipped")
            try walker.tapButton(backToThePath, effect: .shows("Free practice"))
            try walker.capture("starred", expect: "Back on the Path with the By ear stop still selected, as it was before the round: it carries the selection ring and now shows the gold star medal in place of the signpost, still with its ear badge, and under it two tiny filled dark-orange stars and one outline; the cards under the map are the stop's own, 'By ear' with two filled stars and 'You have 2', beside 'By ear · tap it' with Start; an accent dot on the Collection icon in the rail, for the Ember feathers the round opened")
        },
        FrameScenario(name: "path-bonus-ear-say", fixture: pastTheFirstBoss) { walker in
            try walker.tapButton(earStopAfterTheFirstBoss, effect: .selectsTheButton)
            try walker.tapButton(sayIt, effect: .shows(tapIt))
            try walker.tapButton("Start", effect: .shows(backToThePath))
            try walker.capture("setup", expect: "The By ear setup with the sentence ending 'then say its name. 6, 8, and 10 of 10 right first time earn the stars.' beside 'Back to the Path'")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("listening", expect: "Title 'By ear · 1 of 10'; under the fretboard, where the note buttons would be, one centred pill filled in the accent colour reading 'Listening' with a waveform and no note buttons at all; in the bottom row a microphone with 'Say the note you hear', then End alone, no Skip")
        },
        FrameScenario(
            name: "path-bonus-ear-say-refused",
            fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path, spokenAnswersRefused: true)
        ) { walker in
            try walker.tapButton(earStopAfterTheFirstBoss, effect: .selectsTheButton)
            try walker.tapButton(sayIt, effect: .shows(tapIt))
            try walker.tapButton("Start", effect: .shows(backToThePath))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("refused", expect: "Under the fretboard an unfilled pill 'Not listening' with a crossed-out microphone and a quiet 'Listen again' button beside it, centred, no note buttons; at the left of the bottom row, in the accent colour and in full on at most two lines, 'To answer by voice, turn on Microphone and Speech Recognition for FretBoardMastery in Settings.', not touching End")
        },
        FrameScenario(name: "path-intervals-open", fixture: FrameFixtureConfiguration(startingTab: .path)) { walker in
            try walker.tapButton("Interval finder after stage 7", effect: .selectsTheButton)
            try walker.capture("new-player", expect: "A new player's trail slid along to the stage 7 boss, which is still a locked stone: the Intervals stop after it is an open signpost with a ruler badge in full colour and the selection ring, unlike the grey locked By ear stop beside it; left card 'BONUS · AFTER STAGE 7', 'Interval finder' with three star outlines and the bonus note ending 'You have 0.'; right card 'Interval finder' with 'A note is shown; tap the fifth or octave above it. 6, 8, and 10 of 10 right first time earn the stars.' and a wide accent 'Start' button, not greyed")
        },
        FrameScenario(name: "path-bonus-locked", fixture: FrameFixtureConfiguration(startingTab: .path)) { walker in
            try walker.capture("map", expect: "A new player's trail: after the locked stage 4 boss a small grey locked stone with a dark-orange ear badge, three faint tiny star outlines and a grey 'BY EAR' label, smaller than the stops around it and touching none of them")
            try walker.tapButton(earStopAfterTheFirstBoss, effect: .selectsTheButton)
            try walker.capture("locked", expect: "The locked By ear stop selected with the accent ring: left card 'BONUS · AFTER STAGE 4', 'By ear' with three star outlines, its purpose line, and 'Opens when the stage 4 boss is finished.'; right card 'By ear · tap it' with its caption and a wide greyed 'Locked' button with a lock")
        },
        FrameScenario(
            name: "path-bonus-ear-starred",
            fixture: FrameFixtureConfiguration(
                progress: .pathPastFirstBoss,
                startingTab: .path,
                path: .init(earStarsAfterFirstBossByTappingThenSaying: [3, 1])
            )
        ) { walker in
            try walker.tapButton(earStopAfterTheFirstBoss, effect: .selectsTheButton)
            try walker.capture("both-modes", expect: "The selected By ear stop is the gold star medal with an ear badge and three tiny filled dark-orange stars under it; the hazy sign at its left is also the star medal, with a microphone badge and one tiny filled dark-orange star and two outlines; the left card shows three filled dark-orange stars and says 'You have 4.'")
        },
        FrameScenario(
            name: "collection-bonus-feathers",
            fixture: FrameFixtureConfiguration(
                progress: .pathPastFirstBoss,
                path: .init(earStarsAfterFirstBossByTappingThenSaying: [3, 1])
            )
        ) { walker in
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.scrollDown(points: bonusFeathersPoints)
            try walker.capture("section", expect: "A heading row 'BONUS FEATHERS', a dark-orange star with 4, and 'Dark-orange stars from By ear and Find them all on the Path' in full on one line; under it two full rows of four Riff tiles in dark, earthy colours: Ember (dark orange) reading 'Yours' in jade, then Sand, Moss, Cocoa, Lagoon, Wine, Plum and Ink faded with a lock, reading '4 / 6', '4 / 12', '4 / 18', '4 / 24', '4 / 32', '4 / 40' and '4 / 48' over 'bonus stars' in full; the Hats heading below, nothing overlapping")
            try walker.tapButton("Ember feathers", effect: .changesThePicture)
            try walker.capture("worn", expect: "Riff at the left is now dark orange; the Ember tile has the accent border and reads 'In use'; the Orange tile above no longer does")
        },
        FrameScenario(
            name: "path-dadgad-finished",
            fixture: FrameFixtureConfiguration(progress: .complete, startingTab: .path, tuning: "dadgad")
        ) { walker in
            try walker.capture("map", expect: "Path header reading 'Guitar · DADGAD' with the 'Free practice' button and '24 of 24 stages' both in full beside it; the end of a finished trail where both hunts follow the final boss: after its sunburst badge three small extra stops in view, one with an ear badge labelled 'By ear' and two with target badges labelled 'Find all', each with three tiny star outlines, none touching another or the boss; the trail runs on past the map's right edge to the Intervals stop, which is reached by sliding the map")
        },
        FrameScenario(
            name: "path-find-them-all",
            fixture: FrameFixtureConfiguration(progress: .complete, startingTab: .path, path: .init(unseenLessons: true))
        ) { walker in
            try walker.capture("map", expect: "The end of a finished trail, '24 of 24 stages': after the final boss's sunburst badge three small extra stops in a row, first the signpost with a dark-orange ear badge labelled 'By ear', then one with a target badge labelled 'Find all', then one with a ruler badge labelled 'Intervals', each with three tiny star outlines, none touching the boss, another stop or the map's right edge; Riff cheering left of the final boss")
            try walker.tapButton(findStopAfterTheLastBoss, effect: .selectsTheButton)
            try walker.capture("selected", expect: "The Find all stop carries the selection ring and has no hazy second sign; left card 'BONUS · AFTER STAGE 24', 'Find them all' with three star outlines, 'Every place of one note, on every string: the neck as one map.' and the bonus note; right card 'Find them all' with the caption 'Tap every place of 5 notes, one note at a time. Stars for finishing, for 2 wrong taps or fewer, and for none inside 45 seconds.' in full and a wide accent 'Start' button with a target; both cards ending above the bottom of the screen")
            try walker.tapButton("Start", effect: .shows(backToThePath))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'Find them all'; the same rules sentence in full beside a quiet 'Back to the Path' button; an empty fretboard; Start in the middle of the bottom row and a quiet 'How it works' button with a light bulb at its right end, not touching Start")
            try walker.tapButton("Start", effect: .changesThePicture)
            try walker.capture("demo", expect: "The first hunt opens on a demo: Riff winking beside the heading 'One shape finds every note' and the lines 'The green dots are every C. Every D is the same shape, two frets higher. The gaps from string to string never change.' in full on at most two lines; on the fretboard six jade dots named C (frets 8, 3, 10, 5, 1 and 8 from the lowest string up) and six accent markers named D exactly two frets to the right of each (10, 5, 12, 7, 3 and 10), none overlapping; one Start button under it")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("asked", expect: "Title 'Find them all · note 1 of 5' in full; 'Find every' with a large A# in the accent colour, small Riff at the left of that row and '0 of 6' at its right; an empty fretboard; in the bottom row a hand icon with 'No wrong taps', then End alone, no Skip and no Next")
            try walker.tapPlacesOfTheNoteToFind(first: placesFoundBeforeTheWrongTap)
            try walker.capture("two-found", expect: "Two accent markers carrying 'A#', one on each of the two lowest strings, the counter '2 of 6'")
            try walker.tapAPlaceThatIsNotTheNoteToFind()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker one fret above the found marker on the lowest string, both found markers still showing, the counter still '2 of 6', Riff with raised brows and a sweat drop, and '1 wrong tap' in the bottom row")
            try walker.tapTheRemainingPlacesOfTheNoteToFind(after: placesFoundBeforeTheWrongTap)
            try walker.capture("next-note", expect: "Finding the sixth A# moves straight to the next note: title 'Find them all · note 2 of 5', 'Find every D#', the fretboard empty again, '0 of 6', '1 wrong tap' kept")
            try walker.findEveryPlace(ofTheNext: notesLeftAfterTheFirst)
            try walker.capture("result", expect: "A result card under the title 'Find them all': Riff cheering at the same size as on the By ear result, eyebrow 'FIND THEM ALL · ALL FOUND', three large stars with two filled dark orange and one outline, a large '1' with 'wrong tap in 0 s' (the fixture's clock is stopped), a jade 'New best for this stop', the line 'Third star: no wrong tap inside 45 s', a last dark-orange line with a palette icon 'New in Collection: Ember feathers' in full, and 'Again' over 'Back to the Path' at the right; nothing clipped")
            try walker.tapButton(backToThePath, effect: .shows("Free practice"))
            try walker.capture("starred", expect: "Back at the end of the trail with the Find all stop still selected and its 'Find them all' cards under the map, two stars filled and 'You have 2': the Find all stop is now the gold star medal with its target badge and two tiny filled dark-orange stars and one outline; the By ear stop before it and the Intervals stop after it unchanged; an accent dot on the Collection icon in the rail, for the Ember feathers the round opened")
        },
        FrameScenario(
            name: "path-intervals",
            fixture: FrameFixtureConfiguration(progress: .complete, startingTab: .path, path: .init(unseenLessons: true))
        ) { walker in
            try walker.tapButton(intervalStopAfterTheLastBoss, effect: .selectsTheButton)
            try walker.capture("selected", expect: "The end of a finished trail: after the final boss three small signpost stops labelled 'By ear', 'Find all' and 'Intervals', the last with a ruler badge and the selection ring, none touching another or the map's right edge; left card 'BONUS · AFTER STAGE 24', 'Interval finder' with three star outlines, 'The distance between two notes is a shape that works anywhere on the neck.' and the bonus note; right card 'Interval finder' with 'A note is shown; tap one of 5 intervals above it. 6, 8, and 10 of 10 right first time earn the stars.' in full and a wide accent 'Start' button with a ruler; both cards ending above the bottom of the screen")
            try walker.tapButton("Start", effect: .shows(backToThePath))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'Interval finder'; the same rules sentence in full beside a quiet 'Back to the Path' button; an empty fretboard; Start in the middle of the bottom row and a quiet 'How it works' button with a light bulb at its right end, not touching Start")
            try walker.tapButton("Start", effect: .changesThePicture)
            try walker.capture("demo", expect: "The first round opens on a demo: Riff winking beside the heading 'A distance is a shape' and the line 'The C dots are the fifth above this F. Start from any other note and its fifth sits the same shape away.' in full; on the fretboard one accent marker named F on the lowest string at fret 1 and two markers named C, on the next string at fret 3 and on the lowest string at fret 8; one Start button under it")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("asked", expect: "Title 'Interval finder · 1 of 10'; small Riff at the left, 'Find the fifth above C#' centred with 'fifth' in the accent colour, and a quiet 'Wheel' button with a dashed circle at the right; one accent marker named C# on the fretboard, which fills the width; in the bottom row a hand icon with 'Tap the fifth', then End alone, no Next")
            try walker.tapButton(showTheWheel, effect: .shows("Hide the circle of fifths"))
            try walker.capture("wheel", expect: "The Wheel button now shows a crossed eye; the fretboard is narrower and a square paper panel at its right holds the circle of fifths: twelve note names round a thin ring with C at the top and G next clockwise, the left side spelt in flats (F, B♭, E♭, A♭, D♭ going down) and F# at the bottom, D♭ lit in the accent colour for the C# asked about, and in the middle 'fifth' over '1 step clockwise'; no name clipped or touching the panel edge, the C# marker still on the fretboard")
            try walker.tapAPlaceThatIsNotTheIntervalAsked()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker on the highest string one fret below where G# lies, the C# marker still showing, Riff with raised brows and a sweat drop, 'Not there. Try another place' with a crossed circle in the bottom row, the wheel unchanged, End alone")
            try walker.tapTheIntervalAsked()
            try walker.captureWhileCorrect("found", expect: "An accent marker named G# on the highest string at fret 4, the C# marker still showing; on the wheel A♭ lit in jade next to the accent D♭; Riff cheering; 'Correct! G# is the fifth above C#' in jade in the bottom row; End and an accent Next side by side")
            try walker.tapButton("Next", effect: .changesThePicture)
            try walker.findIntervalsAndMoveOn(times: intervalsFoundAfterTheFirst)
            try walker.capture("result", expect: "A result card under the title 'Interval finder': Riff cheering, eyebrow 'INTERVAL FINDER · ROUND OVER', three large stars with two filled dark orange and one outline, a large '9' with 'of 10 right first time', a jade 'New best for this stop', the line '10 right first time for the next star', a last dark-orange line with a palette icon 'New in Collection: Ember feathers' in full, and 'Again' over 'Back to the Path' at the right; nothing clipped")
            try walker.tapButton(backToThePath, effect: .shows("Free practice"))
            try walker.capture("starred", expect: "Back at the end of the trail with the Intervals stop still selected and its 'Interval finder' cards under the map, two stars filled and 'You have 2': the Intervals stop is now the gold star medal with its ruler badge and two tiny filled dark-orange stars and one outline; the By ear and Find all stops before it unchanged; an accent dot on the Collection icon in the rail")
        }
    ]
}
#endif
