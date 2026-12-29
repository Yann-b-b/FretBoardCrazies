#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let stagesBeforeTheFirstBoss = [1, 2, 3, 4]
    private static let firstBoss = 5
    private static let sprintBestsOfThreeTwoAndOneStars = [15, 12, 7]
    private static let streakDays = 4
    private static let onTheNeck = FrameFixtureConfiguration.PathOptions(opensOnNeck: true)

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
            try walker.capture("lesson", expect: "4 of 24 stages done, Riff standing at stage 5, a stop named 'Boss' with a crown, its 'current' signpost on a large amber sunburst badge, three filled stars under each of the first four stops, and Riff's reason card across the row: 'Why stage 5 comes now · Boss', 'Notes learnt in a row need shuffling to be found cold.', two sentences on why it matters, 'Good time to learn: a three-chord song in power chords on one string…' and 'Got it'")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.capture("boss", expect: "The boss's card: 'Stage 5 · Root strings', 'Boss' with three star outlines at the right, a small 'Why it matters' link, the line 'Notes learnt in a row need shuffling to be found cold.', no note chips, the line 'String 6 naturals, mixed.', then a 'Free play' button with lines beside it saying to learn 6 or sprint 15 to finish and the bonus of 5 for one star, all above the bottom of the screen; the boss stop on its sunburst badge clearly larger than its neighbours, Riff in front of it, and nothing clipped by the map's edge")
            try walker.tapButton("Sprint", effect: .shows("Start"))
            try walker.capture("sprint-setup", expect: "Title 'Sprint', a sentence naming stage 5 and its 7 notes, a round dot carrying its note name on each of the seven natural notes of the lowest string only")
        },
        FrameScenario(
            name: "path-tested-out",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingTab: .path,
                path: FrameFixtureConfiguration.PathOptions(testedOutStageNumbers: [firstBoss])
            )
        ) { walker in
            try walker.capture("map", expect: "3 of 24 stages done: stages 1 and 2 learned and the stage 5 boss carrying a 'done' medal on its sunburst badge and three filled stars ahead of the others, Riff standing at stage 6 and not behind it, stage 3 carrying the 'current' signpost")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("tested-out", expect: "Stage 5's card: 'Boss' with 'Best 15' in jade and three filled amber stars, its one-line reason, 'String 6 naturals, mixed.', 'Free play' and 'All unlocked' buttons side by side, both labels in full, the card ending above the bottom of the screen")
            try walker.tapButton("Stage 7", effect: .changesThePicture)
            try walker.capture("offer", expect: "A locked stage's card, 'A string' with chips D and E and the line about fret 5 equalling the next open string, saying 'Opens when stage 6 is finished.' (the stage just before it) and that 15 in its sprint tests out of it; the card beside it titled 'Test out' with one wide accent 'Test out' button")
            try walker.tapButton("Test out", effect: .shows("Start"))
            try walker.capture("setup", expect: "Title 'Sprint', pill '1:00' and '0 / 15', a sentence naming stage 7 and saying 15 right passes this stage early, in full beside 'Free practice' and 'Back to the Path'")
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
            try walker.capture("map", expect: "Stars under each stop of the trail: three filled amber under stage 1, two filled and one outline under stage 2, one filled and two outlines under stage 3, three faint outlines under every later stop; each stop's name and learned count on one line under its stars ('Open strings 6/6' in full); the fifth stop a 'Boss' with a crown on an amber sunburst badge clearly larger than the round stops; no streak tag anywhere on the map although this player has a four-day run; stage 3's card tagged 'Best 7' with one filled star, chips A and B, a 'Free play' button and lines beside it saying to learn 2 or sprint 15 to finish, bonus 10 for two stars, all above the bottom of the card")
            try walker.tapButton("Stage 2", effect: .changesThePicture)
            try walker.capture("two-stars", expect: "Stage 2's card: 'Low E string', 'Best 12' with two filled stars and one outline (10 earns the second star), chips E F G all learned, 'Free play' and 'All unlocked' side by side, and the Sprint card's wide accent 'Sprint' button")
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.capture("three-stars", expect: "Stage 1's card: 'Open strings', 'Best 15' in jade with three filled stars, six chips, 'Free play' and 'All unlocked' side by side")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("boss-selected", expect: "The boss selected: an accent ring round its sunburst badge, not clipped by the map and not touching its stars or the stops beside it; its card titled 'Boss' with three star outlines")
        },
        FrameScenario(name: "path-boss-learned", fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path)) { walker in
            try walker.capture("map", expect: "The trail part-way: 5 of 24 stages done, the open strings and the three Low E stages learned and the boss after them finished with them, its 'done' medal on the sunburst badge with three star outlines and '7/7'; Riff standing at stage 6, clear of the boss badge; stage 6's card 'A string' with chips A B C and the line 'The second root string, under chords you already play.'")
            try walker.tapButton("Stage \(firstBoss)", effect: .changesThePicture)
            try walker.capture("replay", expect: "The finished boss's card: 'Boss' with three star outlines at the right, its one-line reason, 'String 6 naturals, mixed.', 'Free play' and 'All unlocked' side by side under it, and the Sprint card's wide accent 'Sprint' button: the boss is there to be sprinted for stars")
        },
        FrameScenario(name: "path-practise", fixture: FrameFixtureConfiguration(progress: .pathStarted, startingTab: .path)) { walker in
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.tapButton("Free play", effect: .shows("Start"))
            try walker.capture("stage-setup", expect: "Drill selected in the rail, title 'Stage 1 free play', no sprint pill, a sentence saying the 6 notes of stage 1 are asked, untimed, for as long as you like, in full beside 'Free practice' and 'Back to the Path', round dots carrying their note names (E A D G B E) only on the six open strings")
            try walker.tapButton("Back to the Path", effect: .shows("Free play"))
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.tapButton("All unlocked", effect: .shows("Start"))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'Unlocked notes', no sprint pill, a sentence naming the 8 notes of the finished Path stages, in full beside 'Free practice' and 'Back to the Path', round dots carrying their note names only on the six open strings and on F and G of the lowest string")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A prompt for an open string or for F or G on the low E string, free-practice controls")
        },
        FrameScenario(name: "path-flip", fixture: FrameFixtureConfiguration(progress: .pathStarted, startingTab: .path)) { walker in
            try walker.capture("trail", expect: "The trail with a narrow paper panel at its right end holding two stacked round buttons, 'Trail' with a curved-path icon filled in the accent colour and 'Neck' with a grid icon in grey; the trail panel and the flip panel the same height, neither clipped, the stage 3 card and the Sprint card under both")
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The same page with the neck in place of the trail, 'Neck' now the filled button: a fretboard of frets 0 to 12 with the nut at the left, named pills coloured by answer speed on the six open strings and on F and G of the lowest string, the speed legend in a strip under the board, dark dots with pale rings naming A and B at frets 5 and 7 of the lowest string inside an accent outline, grey fog over every other fret, and at the right a 'Bosses' heading over five small pills numbered 5, 9, 17, 21 and 24 with locks; the stage 3 card unchanged under it")
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.capture("neck-stage-1", expect: "Stage 1 selected on the neck: one accent outline round the whole open-string column, a dashed gold outline round A and B of the lowest string where the current stage is, and the card under it reading 'Open strings' with six learned chips")
            try walker.tapButton("Trail view", effect: .selectsTheButton)
            try walker.capture("trail-keeps-stage", expect: "Back on the trail with stage 1 still selected: the accent ring round the first stop and the same 'Open strings' card")
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.tapButton("Path", effect: .selectsTheButton)
            try walker.capture("remembered", expect: "After leaving for Settings and coming back the Path opens on the neck, 'Neck' still the filled button, stage 1 still selected with its 'Open strings' card under it")
        },
        FrameScenario(name: "path-neck-start", fixture: FrameFixtureConfiguration(startingTab: .path, path: onTheNeck)) { walker in
            try walker.capture("start", expect: "A new player's neck: the six open strings as dark dots with pale rings naming E B G D A E from the top inside one accent outline, grey fog over frets 1 to 12, no jade or speed colour anywhere, the speed legend strip under the board, five boss pills with locks under 'Bosses', every pill inside the panel; under it the stage 1 card 'Open strings' and the Sprint card, both ending above the bottom of the screen")
        },
        FrameScenario(
            name: "path-neck-mid",
            fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path, path: onTheNeck)
        ) { walker in
            try walker.capture("mid", expect: "The neck part-way: the open strings and every natural note of the lowest string up to E at fret 12 as named pills coloured by answer speed with dark names on them (orange here, the fixture's answers being fast; a finished note never answered would be jade); under the board a strip reading 'Finished notes by answer speed' with the 'Slower' to 'Faster' legend bar, in full and not touching the board; an accent outline round A B C at frets 0, 2 and 3 of the A string with B and C as dark dots, fog elsewhere; the '5' boss pill jade with a filled crown, the other four with locks; card 'Stage 6 · Root strings', 'A string', the line 'The second root string, under chords you already play.', chips A B C")
            try walker.tapButton("Stage 5", effect: .changesThePicture)
            try walker.capture("boss", expect: "The stage 5 boss selected from its pill, which carries an accent border: accent outlines round the natural notes of the lowest string (E F, G, A, B C, D, E), a dashed gold outline on the A string where today's stage is; its card 'Boss' with the line 'Notes learnt in a row need shuffling to be found cold.', 'Free play' and 'All unlocked'")
            try walker.tapButton("Stage 11", effect: .changesThePicture)
            try walker.capture("accidentals", expect: "Stage 11 selected: five separate accent outlines on the lowest string at frets 2, 4, 6, 9 and 11, still fogged; its card 'Stage 11 · Roots complete', 'Low E string', the line 'A sharp is one fret up from a natural, a flat one down.', five chips F# G# A# C# D# on one row, a 'Why it matters' link, and lines saying it 'Opens when stage 10 is finished.' (the stage just before it)")
            try walker.tapButton("Stage 13", effect: .changesThePicture)
            try walker.capture("octave", expect: "Stage 13 selected: accent outlines on the D string at frets 2 and 3, 5 and 7; its card 'Stage 13 · Octaves', 'D string', the line 'String 4 is string 6 moved two frets up: you know it.', chips E F G A")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("octave-reason", expect: "The fuller reason for stage 13 across the row under the neck: 'Why stage 13 comes now · D string', the same line in bold, 'Two strings over and two frets up is the same note an octave higher. String 4 is the third string that chord roots sit on.', and 'Good time to learn: the octave shape as a playing technique', with 'Got it' under Riff, ending above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.tapButton("Stage 24", effect: .changesThePicture)
            try walker.capture("final-boss", expect: "The final boss selected from its pill: one accent outline round frets 0 to 11 of all six strings; its card 'Stage 24 · Whole neck', 'Final boss', the line 'The last step is speed: one note, six strings, in time.', the words 'One note on every string, in fourths order.' and 'Opens when stage 23 is finished.' (the stage just before it, not the player's own place on the Path), then that 15 in its sprint tests out of it, 'Test out' on the card beside it")
            try walker.tapButton("Test out", effect: .shows("Start"))
            try walker.capture("final-boss-setup", expect: "Title 'Sprint', a sentence in full naming stage 24 and 'one note on each string in turn', a round dot carrying its note name on every fret from 0 to 11 of every string, no two dots overlapping")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("final-boss-first-prompt", expect: "The first prompt of the final boss asks for C on the lowest string: the run starts on C, string 6")
        },
        FrameScenario(
            name: "path-neck-finished",
            fixture: FrameFixtureConfiguration(progress: .complete, startingTab: .path, path: onTheNeck)
        ) { walker in
            try walker.capture("finished", expect: "The finished neck: every fret from 0 to 12 of every string a pill with its note name coloured by answer speed, no fog, the speed legend under the board, all five boss pills jade with filled crowns and the '24' pill carrying the accent border, one accent outline round frets 0 to 11; '24 of 24 stages', the 'Final boss' card with 'Free play' and 'All unlocked'")
        },
        FrameScenario(
            name: "path-neck-left-handed",
            fixture: FrameFixtureConfiguration(progress: .pathPastFirstBoss, startingTab: .path, leftHanded: true, path: onTheNeck)
        ) { walker in
            try walker.capture("mid", expect: "The left-handed neck, a mirror image: the nut and the open strings at the right, fret 12 at the left, the 'Bosses' pills at the left end, speed-coloured names on the lowest string's natural notes reading from right to left, the legend strip under the board, the accent outline on the A string at the right; the flip panel still at the far right")
        },
        FrameScenario(
            name: "path-ukulele",
            fixture: FrameFixtureConfiguration(startingTab: .path),
            launchArguments: ["-audio_listen_selected_instrument", "ukulele"],
            instrument: .ukulele
        ) { walker in
            try walker.capture("map", expect: "The ukulele's trail of 20 stages under 'First position', stage 1 named 'C, E' with '0/3', a 'Boss' fourth, header naming Ukulele; the stage 1 card 'C, E strings' with chips C D E and the line 'The C major scale begins on the lowest-pitched string.', a small 'Why it matters' link with a book at the card's top right")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("reason", expect: "Riff's reason card across the whole row under the ukulele's trail: 'Why stage 1 comes now · C, E strings', the line 'The C major scale begins on the lowest-pitched string.' in bold, then 'Open C is the lowest note on a ukulele with a high string 4, and the home note of the key of C. C and E are also two of the three notes in a C chord.', no 'Good time to learn' line, 'Got it' under Riff, the card ending above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The ukulele's four-string neck: C and D on the C string and open E as dark named dots inside accent outlines, fog elsewhere, six boss pills (4, 8, 11, 14, 19, 20) in two columns inside the panel")
        },
        FrameScenario(
            name: "path-banjo",
            fixture: FrameFixtureConfiguration(startingTab: .path),
            launchArguments: ["-audio_listen_selected_instrument", "banjo"],
            instrument: .banjo
        ) { walker in
            try walker.capture("map", expect: "The banjo's trail of 20 stages under 'Barre string', stage 1 named 'Open strings' with '0/5', a 'Boss' fourth, header naming Banjo; the stage 1 card 'Open strings' with five chips and the line 'Only three names, and together the open G chord.', a small 'Why it matters' link with a book at the card's top right, and Riff's reason card not shown because its reason was read")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("reason", expect: "Riff's reason card across the whole row under the banjo's trail: 'Why stage 1 comes now · Open strings', the line 'Only three names, and together the open G chord.' in bold, then 'Strummed open, the banjo plays a G chord, so a song in G starts with no fingers down. Strings 1 and 4 are both D, an octave apart, and strings 3 and 5 are both G.', a quiet last line 'Good time to learn: open G, C and D7', 'Got it' under Riff, the card ending above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The banjo's five-string neck: the short fifth string starting at fret 5 with its open G there, the four long strings' open notes at fret 0, all as dark named dots inside accent outlines, fog elsewhere and none left of fret 5 on the short string, seven boss pills in two columns inside the panel")
        },
        FrameScenario(
            name: "path-mandolin",
            fixture: FrameFixtureConfiguration(startingTab: .path),
            launchArguments: ["-audio_listen_selected_instrument", "mandolin"],
            instrument: .mandolin
        ) { walker in
            try walker.capture("map", expect: "The mandolin's trail of 19 stages under 'First position', stage 1 named 'Open strings' with '0/4', a 'Boss' fourth, header naming Mandolin; the stage 1 card 'Open strings' with four chips G D A E and the line 'The four open strings come first.', a small 'Why it matters' link with a book at the card's top right, the card ending above the bottom of the screen")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("reason", expect: "Riff's reason card across the whole row under the mandolin's trail: 'Why stage 1 comes now · Open strings', the line 'The four open strings come first.' in bold, then 'The mandolin is tuned in fifths, like a violin, so a fingering learnt on one string works on the next. Open G, D and A are the home notes of the keys of G, D and A.', no 'Good time to learn' line, 'Got it' under Riff, the card ending above the bottom of the screen")
        }
    ]
}
#endif
