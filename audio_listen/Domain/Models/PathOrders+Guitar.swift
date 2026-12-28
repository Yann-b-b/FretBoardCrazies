extension PathOrders {
    static func guitar(_ neck: PathNeck) -> [PathStagePlan] {
        let rootStrings = PathChapter(title: "The two root strings", shortTitle: "Root strings")
        let rootsComplete = PathChapter(title: "Finishing the root strings", shortTitle: "Roots complete")
        let octaves = PathChapter(title: "Octaves on strings 4 and 3", shortTitle: "Octaves")
        let secondString = PathChapter(title: "String 2", shortTitle: "String 2")
        let sharpsAndFlats = PathChapter(title: "Sharps and flats", shortTitle: "Sharps and flats")
        let wholeNeck = PathChapter(title: "The whole neck", shortTitle: "Whole neck")
        return [
            .region(
                1, rootStrings, neck.openStrings, label: "Open strings",
                now: "Every other note is counted from these six.",
                matters: "They are the landmarks for tuning and for finding everything else. Open {E}, {A} and {D} are also the bass notes of the first chords you learn.",
                learn: "open chords E, A, D, Em, Am"
            ),
            .region(
                2, rootStrings, neck.on(6, 0, 1, 3),
                now: "The thickest string names most chords; {E} to {F} is one fret.",
                matters: "{E}–{F} and {B}–{C} are the only natural notes one fret apart; all others are two. {F} and {G} here are the roots of F and G power chords and barre chords.",
                learn: "power chords on string 6 (F5, G5)"
            ),
            .region(
                3, rootStrings, neck.on(6, 5, 7),
                now: "Fret 5 matches the next open string: check it by ear.",
                matters: "That fret-5 match is how guitars are tuned by ear, and it works on every string pair except {G} to {B}, which uses fret 4.",
                learn: "the power chord moved to A (fret 5) and B (fret 7)"
            ),
            .region(
                4, rootStrings, neck.on(6, 8, 10, 12),
                now: "{B} to {C} is the second one-fret step; fret 12 is {E} again.",
                matters: "Fret 12 is the open string an octave higher, and the pattern repeats from there. With the whole string known, every E-shape barre chord and string-6 power chord has a name.",
                learn: "E-shape barre chords, once open chords are comfortable"
            ),
            .boss(
                5, rootStrings, neck.naturals(onStrings: [6]), label: "String 6 naturals, mixed",
                now: "Notes learnt in a row need shuffling to be found cold.",
                matters: "Songs ask for roots in any order, such as {G}, then {C}, then {D}. Knowing a note directly is faster than counting up from the open string.",
                learn: "a three-chord song in power chords on one string: G5, C5, D5 at frets 3, 8, 10"
            ),
            .region(
                6, rootStrings, neck.on(5, 0, 2, 3),
                now: "The second root string, under chords you already play.",
                matters: "{C} at fret 3 is the root of the open C chord. Most chord shapes are built on a root on string 6, 5 or 4.",
                learn: "power chords on string 5 (B5, C5)"
            ),
            .region(
                7, rootStrings, neck.on(5, 5, 7),
                now: "Same landmark: fret 5 equals the next open string, {D}.",
                matters: "Fret 7 is the string below, one octave up, so {E} here matches open string 6. That gives you two places to play the same riff."
            ),
            .region(
                8, rootStrings, neck.on(5, 8, 10, 12),
                now: "This finishes string 5: both root strings, end to end.",
                matters: "A-shape barre chords take their name from the note on this string. Fret 12 is {A} again, one octave up.",
                learn: "A-shape barre chords, major and minor, after the E-shape"
            ),
            .boss(
                9, rootStrings, neck.naturals(onStrings: [6, 5]), label: "Strings 6 and 5 naturals, mixed",
                now: "Real chord changes hop between these two strings.",
                matters: "Barre-chord lessons assume you know both strings. With them, any major, minor or power chord can be found in two places.",
                learn: "a I–IV–V in barre chords across both strings, such as G, C and D; minor pentatonic position 1"
            ),
            .region(
                10, rootsComplete, neck.naturals(onStrings: [1]),
                now: "String 1 is also {E}: every fret has a name you know.",
                matters: "You get a whole string for free, two octaves higher. The E-shape chord has its root on strings 6, 4 and 1."
            ),
            .region(
                11, rootsComplete, neck.on(6, 2, 4, 6, 9, 11),
                now: "A sharp is one fret up from a natural, a flat one down.",
                matters: "The in-between frets are barre roots too. F# minor at fret 2 is the most common, and it turns up in songs in A, D and E.",
                learn: "F#m, and G#m or Ab, as E-shape barres; songs in A and E"
            ),
            .region(
                12, rootsComplete, neck.on(5, 1, 4, 6, 9, 11),
                now: "The same one-fret rule completes your second root string.",
                matters: "{Bb} at fret 1 and {C#} at fret 4 are roots of the Bb and C#m barre chords. Flat keys like F, Bb and Eb are common with horn players.",
                learn: "Bb and C#m barre chords; songs in F"
            ),
            .region(
                13, octaves, neck.on(4, 2, 3, 5, 7),
                now: "String 4 is string 6 moved two frets up: you know it.",
                matters: "Two strings over and two frets up is the same note an octave higher. String 4 is the third string that chord roots sit on.",
                learn: "the octave shape as a playing technique"
            ),
            .region(
                14, octaves, neck.on(4, 0, 9, 10, 12),
                now: "The same octave shape carries the rest of string 6 across.",
                matters: "Open {D} is the root of the open D chord. Movable D-shape chords and four-string jazz chords are named from this string."
            ),
            .region(
                15, octaves, neck.on(3, 2, 4, 5, 7),
                now: "String 3 is string 5 moved two frets up, the same shape.",
                matters: "The A-shape chord has roots on strings 5 and 3. A three-note chord on the top three strings has its root on string 3.",
                learn: "root-position major triads on strings 3, 2 and 1"
            ),
            .region(
                16, octaves, neck.on(3, 0, 9, 10, 12),
                now: "The upper half of string 5, carried across by the octave.",
                matters: "Small chords high up the neck are found by their root on this string. Premier Guitar: use \"the root as a visual target\" to learn string 3.",
                learn: "the same triad shape moved up the neck (C at fret 5, D at 7, E at 9)"
            ),
            .boss(
                17, octaves, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "Working a note out from an octave is slow; make it instant.",
                matters: "Chord shapes and scale patterns have root notes on the middle strings too. Knowing them directly lets you start a shape anywhere.",
                learn: "A minor pentatonic through its octave shapes; major scale pattern 1"
            ),
            .region(
                18, secondString, neck.on(2, 0, 1, 3),
                now: "String 2 is tuned one fret lower than the pattern.",
                matters: "{C} at fret 1 and {D} at fret 3 are the high root notes inside the open C and D chords. Shapes shift by one fret whenever they cross this string."
            ),
            .region(
                19, secondString, neck.on(2, 5, 6, 8),
                now: "String 4's {E}, {F} and {G}, moved three frets up, not two.",
                matters: "From strings 4 and 3 the octave is two strings over and three frets up. Some triad shapes on the top strings have their root on string 2.",
                learn: "second-inversion triads on strings 3, 2 and 1 (root on string 2)"
            ),
            .region(
                20, secondString, neck.on(2, 10, 12),
                now: "Two notes finish the string; fret 12 is {B} again.",
                matters: "Melodies and the top note of a chord usually sit on strings 1 and 2. Naming them lets you put a tune on top of chords.",
                learn: "simple melodies on the top two strings; first-inversion triads (root on string 1)"
            ),
            .boss(
                21, secondString, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "Each string is known; now the neck becomes one map.",
                matters: "The natural notes are the C major scale, so you can now name every note of it anywhere. The five open chord shapes link up the neck through shared root notes.",
                learn: "an introduction to CAGED (five shapes of one C chord); the five pentatonic positions"
            ),
            .region(
                22, sharpsAndFlats, neck.on(4, 1, 4, 6, 8, 11) + neck.on(3, 1, 3, 6, 8, 11),
                now: "Same rule as on the root strings: one fret up or down.",
                matters: "Chords outside C major need these notes. A major contains {C#}, D major contains {F#}, E major contains {G#}.",
                learn: "major and minor triads in A, D and E"
            ),
            .region(
                23, sharpsAndFlats, neck.on(2, 2, 4, 7, 9, 11) + neck.on(1, 2, 4, 6, 9, 11),
                now: "The last gaps; string 1 matches what you learnt on string 6.",
                matters: "All twelve notes are now named on every string. You can play a scale or melody in any key, not only C.",
                learn: "the major scale in G, D, A and F"
            ),
            .boss(
                24, wholeNeck, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "One note on every string, in fourths order", inOrder: true,
                now: "The last step is speed: one note, six strings, in time.",
                matters: "Playing \"any note, on any string, with no hesitation\" is the test Guitar World reports Cory Wong setting. It lets you find any chord or scale wherever your hand is.",
                learn: "all five CAGED shapes of one chord; triads through a chord progression; soloing that follows the chords"
            )
        ]
    }
}
