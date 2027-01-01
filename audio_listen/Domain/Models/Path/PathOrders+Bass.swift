extension PathOrders {
    static func bass(_ neck: PathNeck) -> [PathStagePlan] {
        let firstFiveFrets = PathChapter(title: "The first five frets", shortTitle: "First five frets")
        let rootStrings = PathChapter(title: "Up the two root strings", shortTitle: "Up the root strings")
        let rootSharps = PathChapter(title: "Sharps and flats on the root strings", shortTitle: "Root sharps and flats")
        let octaves = PathChapter(title: "Strings 2 and 1 as octaves", shortTitle: "Octave strings")
        let everywhere = PathChapter(title: "One note on every string", shortTitle: "Everywhere")
        return [
            .region(
                1, firstFiveFrets, neck.openStrings, label: "Open strings",
                now: "Every other note is counted from these four.",
                matters: "Open {E} and {A} are the lowest roots of E and A chords. Each string is tuned a fourth above the one below, so one pattern holds across the whole neck."
            ),
            .region(
                2, firstFiveFrets, neck.on(4, 1, 3, 5),
                now: "Three notes up the lowest string; {E} to {F} is one fret.",
                matters: "A bass line usually plays the root of the chord on beat one. {F} and {G} here are the deepest roots for F and G chords, and fret 5 is the same pitch as open string 3."
            ),
            .region(
                3, firstFiveFrets, neck.on(3, 2, 3, 5),
                now: "The second root string, in the same low zone.",
                matters: "{C} at fret 3 is the root most players reach for under a C chord. Fret 5 is {D}, the same pitch as open string 2, which is how a bass is tuned by ear."
            ),
            .boss(
                4, firstFiveFrets, neck.on(4, 0, 1, 3, 5) + neck.on(3, 0, 2, 3, 5), label: "Strings 4 and 3 to fret 5, mixed",
                now: "Eight roots cover songs in C, F, G and A minor.",
                matters: "C, F and G are the three chords of a song in C, and all three roots sit between frets 1 and 3. Fret 3 is {G} on string 4 and {C} on string 3, a fourth apart.",
                learn: "root notes on beat one for C–F–G and A-minor songs"
            ),
            .region(
                5, firstFiveFrets, neck.on(2, 2, 3, 5),
                now: "{E} and {F} here are octaves of string 4's {E} and {F}.",
                matters: "{E} at fret 2 is one octave above open string 4: two strings up and two frets up. That shape works anywhere on the neck, because every string is tuned a fourth apart."
            ),
            .region(
                6, firstFiveFrets, neck.on(1, 2, 4, 5),
                now: "The top string completes the first five frets.",
                matters: "{A} at fret 2 is one octave above open string 3, and open {G} is one octave above {G} on string 4. These are the high notes that octave jumps and fills land on."
            ),
            .boss(
                7, firstFiveFrets, neck.on(2, 0, 2, 3, 5) + neck.on(1, 0, 2, 4, 5), label: "Strings 2 and 1 to fret 5, mixed",
                now: "Side by side, the two upper strings show how they differ.",
                matters: "Fret 2 is {E} on string 2 and {A} on string 1: open strings 4 and 3, one octave up. Fret 5 on string 2 is {G}, the same pitch as open string 1."
            ),
            .boss(
                8, firstFiveFrets, neck.naturals(onStrings: neck.stringsFromTheTop, upToFret: 5), label: "Naturals to fret 5 on every string, mixed",
                now: "Most bass lines sit in these first five frets.",
                matters: "These notes hold the root of every chord in the key of C. Many whole songs can be played without moving your hand far from here.",
                learn: "root plus octave, and root plus fifth (one string up, two frets up)"
            ),
            .region(
                9, rootStrings, neck.on(4, 7, 8, 10, 12),
                now: "{B} to {C} is the second one-fret step; fret 12 is {E} again.",
                matters: "Fret 12 is {E} again, one octave above the open string, and the pattern repeats from there. {D} at fret 10 is the same pitch as open string 2."
            ),
            .region(
                10, rootStrings, neck.on(3, 7, 8, 10, 12),
                now: "This finishes string 3: both root strings, end to end.",
                matters: "{E} at fret 7 is one octave above open string 4, so a riff on low {E} can be answered up here. {G} at fret 10 is the same pitch as open string 1, and fret 12 is {A} again."
            ),
            .boss(
                11, rootStrings, neck.on(4, 7, 8, 10, 12) + neck.on(3, 7, 8, 10, 12), label: "Strings 4 and 3 above fret 5, mixed",
                now: "The upper frets blur together until they are mixed.",
                matters: "{C} sits at fret 8 on string 4 and at fret 3 on string 3, the same pitch. Every root on string 3 has a second home on string 4, five frets higher."
            ),
            .boss(
                12, rootStrings, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "Every natural root on both root strings.",
                matters: "A chord chart names chords in any order. Knowing each root in two places lets you pick the one nearest your hand and keep the line smooth.",
                learn: "12-bar blues roots in any natural key; root–fifth–octave patterns"
            ),
            .region(
                13, rootSharps, neck.on(4, 2, 4, 6) + neck.on(3, 1, 4, 6),
                now: "Sharps and flats are neighbours of naturals you know.",
                matters: "{F#} at fret 2 of string 4 is the root of F# minor, which turns up in songs in A, D and E. {Bb} at fret 1 and {Eb} at fret 6 of string 3 are the roots of Bb and Eb chords."
            ),
            .region(
                14, rootSharps, neck.on(4, 9, 11) + neck.on(3, 9, 11),
                now: "The same one-fret rule fills the upper half of both strings.",
                matters: "{C#} at fret 9 of string 4 is the root of C# minor, a common chord in the keys of E and A. {F#} and {G#} on string 3 are one octave above frets 2 and 4 of string 4."
            ),
            .boss(
                15, rootSharps, neck.everyNote(onStrings: [4, 3]), label: "Every note on strings 4 and 3, mixed",
                now: "Any chord root can now be found on these two strings.",
                matters: "Most bass lines are built outward from a root on one of these two strings. The fifth is one string up and two frets up; the octave is two strings up and two frets up.",
                learn: "roots for any chord chart; major and minor triad arpeggios from roots on strings 4 and 3; walking lines with root, fifth and chromatic approach notes"
            ),
            .region(
                16, octaves, neck.on(2, 7, 9, 10, 12),
                now: "String 2 is the octave of string 4, two frets up.",
                matters: "Each note here has its lower octave on string 4, two frets toward the nut. Root and octave played together is one of the most used patterns on the bass."
            ),
            .region(
                17, octaves, neck.on(1, 7, 9, 10, 12),
                now: "String 1 is the octave of string 3, two frets up.",
                matters: "Each note here has its lower octave on string 3, two frets toward the nut. This is the top of the bass, where fills and melodies are played."
            ),
            .boss(
                18, octaves, neck.on(2, 7, 9, 10, 12) + neck.on(1, 7, 9, 10, 12), label: "Strings 2 and 1 above fret 5, mixed",
                now: "Two octave shapes at once: keep the strings apart.",
                matters: "{A} at fret 7 of string 2 is the same pitch as {A} at fret 2 of string 1. Every note on string 1 has a second home on string 2, five frets higher."
            ),
            .boss(
                19, octaves, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "This ties the octave pairs together.",
                matters: "Lines that walk from one chord to the next cross all four strings. Naming the notes on the upper strings lets you choose a third or a seventh on purpose, not by feel.",
                learn: "lines that cross to the upper strings, tenths, and chord tones (third and seventh) for walking"
            ),
            .region(
                20, octaves, neck.on(2, 1, 4, 6) + neck.on(1, 1, 3, 6),
                now: "Sharps and flats fill the lower gaps on strings 2 and 1.",
                matters: "{F#} at fret 4 of string 2 is the third of a D chord, and {G#} at fret 1 of string 1 is the third of an E chord. Chords outside the key of C need these notes."
            ),
            .region(
                21, octaves, neck.on(2, 8, 11) + neck.on(1, 8, 11),
                now: "The last gaps: every fret on the bass now has a name.",
                matters: "{Bb} at fret 8 of string 2 is one octave above {Bb} at fret 1 of string 3. {F#} at fret 11 of string 1 is one octave above {F#} at fret 4 of string 2."
            ),
            .boss(
                22, octaves, neck.everyNote(onStrings: [2, 1]), label: "Every note on strings 2 and 1, mixed",
                now: "All twelve notes on the two upper strings, in any order.",
                matters: "A sharp or flat learnt in a row is found by counting from a natural. Mixed in with the naturals, each one gets a place of its own."
            ),
            .boss(
                23, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test.",
                matters: "Chord roots often move in fourths, as in a blues, so this order is close to real playing. With every note known on every string, you can play a line wherever your hand is."
            )
        ]
    }
}
