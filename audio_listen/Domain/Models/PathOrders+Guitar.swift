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
                2, rootStrings, neck.on(6, 1, 3, 5),
                now: "Three notes up the thickest string; {E} to {F} is one fret.",
                matters: "{E}–{F} and {B}–{C} are the only natural notes one fret apart; all others are two. {F}, {G} and {A} here are the roots of F, G and A power chords and barre chords.",
                learn: "power chords on string 6 (F5, G5, A5)"
            ),
            .region(
                3, rootStrings, neck.on(5, 2, 3, 5),
                now: "The same frets one string over give different notes.",
                matters: "{C} at fret 3 is the root of the open C chord. Fret 5 matches the next open string, which is how guitars are tuned by ear on every string pair except {G} to {B}.",
                learn: "power chords on string 5 (B5, C5, D5)"
            ),
            .boss(
                4, rootStrings, neck.on(6, 0, 1, 3, 5) + neck.on(5, 0, 2, 3, 5), label: "Strings 6 and 5 to fret 5, mixed",
                now: "Side by side, the two strings show how they differ.",
                matters: "Fret 3 is {G} on string 6 and {C} on string 5. The same fret is always a fourth apart on these two strings, so knowing one string gives you the other.",
                learn: "a three-chord song in power chords: G5, C5 and D5"
            ),
            .region(
                5, rootStrings, neck.on(6, 7, 8, 10, 12),
                now: "{B} to {C} is the second one-fret step; fret 12 is {E} again.",
                matters: "Fret 12 is the open string an octave higher, and the pattern repeats from there. With the whole string known, every E-shape barre chord and string-6 power chord has a name.",
                learn: "E-shape barre chords, once open chords are comfortable"
            ),
            .region(
                6, rootStrings, neck.on(5, 7, 8, 10, 12),
                now: "This finishes string 5: both root strings, end to end.",
                matters: "A-shape barre chords take their name from the note on this string. {E} at fret 7 is open string 6 one octave up, and fret 12 is {A} again.",
                learn: "A-shape barre chords, major and minor, after the E-shape"
            ),
            .boss(
                7, rootStrings, neck.on(6, 7, 8, 10, 12) + neck.on(5, 7, 8, 10, 12), label: "Strings 6 and 5 above fret 5, mixed",
                now: "The upper frets blur together until they are mixed.",
                matters: "{C} sits at fret 8 on string 6 and at fret 3 on string 5. Every root has two homes, one on each string, five frets apart.",
                learn: "one barre chord played in both places, such as C at fret 8 and at fret 3"
            ),
            .boss(
                8, rootStrings, neck.naturals(onStrings: [6, 5]), label: "Strings 6 and 5 naturals, mixed",
                now: "Real chord changes hop between these two strings.",
                matters: "Barre-chord lessons assume you know both strings. With them, any major, minor or power chord can be found in two places.",
                learn: "a I–IV–V in barre chords across both strings, such as G, C and D; minor pentatonic position 1"
            ),
            .region(
                9, rootsComplete, neck.naturals(onStrings: [1]),
                now: "String 1 is also {E}: every fret has a name you know.",
                matters: "You get a whole string for free, two octaves higher. The E-shape chord has its root on strings 6, 4 and 1."
            ),
            .region(
                10, rootsComplete, neck.on(6, 2, 4, 6) + neck.on(5, 1, 4, 6),
                now: "A sharp is one fret up from a natural, a flat one down.",
                matters: "The in-between frets are barre roots too. F# minor at fret 2 of string 6 is the most common; {Bb} at fret 1 and {C#} at fret 4 of string 5 are the roots of Bb and C#m.",
                learn: "F#m, Bb and C#m barre chords; songs in A, E and F"
            ),
            .region(
                11, rootsComplete, neck.on(6, 9, 11) + neck.on(5, 9, 11),
                now: "The same one-fret rule fills the upper half of both strings.",
                matters: "Every fret on both root strings now has a name, so a barre chord can be rooted in any key. Flat keys like F, Bb and Eb are common with horn players.",
                learn: "barre chords in every key"
            ),
            .boss(
                12, rootsComplete, neck.everyNote(onStrings: [6, 5]), label: "Strings 6 and 5, every note, mixed",
                now: "All twelve notes on two strings, in any order.",
                matters: "A sharp or flat learnt in a row is found by counting from a natural. Mixed in with the naturals, each one gets a place of its own.",
                learn: "a chord chart in a flat key, played with barre chords"
            ),
            .region(
                13, octaves, neck.on(4, 2, 3, 5),
                now: "String 4 is string 6 moved two frets up: you know it.",
                matters: "Two strings over and two frets up is the same note an octave higher. String 4 is the third string that chord roots sit on.",
                learn: "the octave shape as a playing technique"
            ),
            .region(
                14, octaves, neck.on(3, 2, 4, 5),
                now: "String 3 is string 5 moved two frets up, the same shape.",
                matters: "The A-shape chord has roots on strings 5 and 3. A three-note chord on the top three strings has its root on string 3.",
                learn: "root-position major triads on strings 3, 2 and 1"
            ),
            .boss(
                15, octaves, neck.on(4, 0, 2, 3, 5) + neck.on(3, 0, 2, 4, 5), label: "Strings 4 and 3 to fret 5, mixed",
                now: "Two octave shapes at once: keep the strings apart.",
                matters: "Fret 2 is {E} on string 4 and {A} on string 3: open strings 6 and 5, one octave up. Open {D} is the root of the open D chord."
            ),
            .region(
                16, octaves, neck.on(4, 7, 9, 10, 12),
                now: "The same octave shape carries the rest of string 6 across.",
                matters: "Movable D-shape chords and four-string jazz chords are named from this string. Fret 12 is {D} again, one octave up."
            ),
            .region(
                17, octaves, neck.on(3, 7, 9, 10, 12),
                now: "The upper half of string 5, carried across by the octave.",
                matters: "Small chords high up the neck are found by their root on this string. Premier Guitar: use \"the root as a visual target\" to learn string 3.",
                learn: "the same triad shape moved up the neck (C at fret 5, D at 7, E at 9)"
            ),
            .boss(
                18, octaves, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "Working a note out from an octave is slow; make it instant.",
                matters: "Chord shapes and scale patterns have root notes on the middle strings too. Knowing them directly lets you start a shape anywhere.",
                learn: "A minor pentatonic through its octave shapes; major scale pattern 1"
            ),
            .region(
                19, secondString, neck.on(2, 0, 1, 3, 5),
                now: "String 2 is tuned one fret lower than the pattern.",
                matters: "{C} at fret 1 and {D} at fret 3 are the high root notes inside the open C and D chords. Shapes shift by one fret whenever they cross this string."
            ),
            .region(
                20, secondString, neck.on(2, 6, 8, 10, 12),
                now: "String 4's {F}, {G} and {A}, moved three frets up, not two.",
                matters: "From strings 4 and 3 the octave is two strings over and three frets up. Melodies and the top note of a chord usually sit on strings 1 and 2.",
                learn: "second-inversion triads on strings 3, 2 and 1; simple melodies on the top two strings"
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
