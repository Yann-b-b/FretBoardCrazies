extension PathOrders {
    static func bass(_ neck: PathNeck) -> [PathStagePlan] {
        let openPosition = PathChapter(title: "Open position", shortTitle: "Open position")
        let rootStrings = PathChapter(title: "Up the two root strings", shortTitle: "Up the root strings")
        let rootSharps = PathChapter(title: "Sharps and flats on the root strings", shortTitle: "Root sharps and flats")
        let octaves = PathChapter(title: "Strings 2 and 1 as octaves", shortTitle: "Octave strings")
        let everywhere = PathChapter(title: "One note on every string", shortTitle: "Everywhere")
        let lowE = neck.on(4, 0, 1, 3)
        let lowA = neck.on(3, 0, 2, 3)
        let lowD = neck.on(2, 0, 2, 3)
        let lowG = neck.on(1, 0, 2, 4)
        let naturalsInFourths = PathNeck.fourthsOrder.filter(\.isNatural)
        let accidentalsInFourths = PathNeck.fourthsOrder.filter { !$0.isNatural }
        return [
            .region(
                1, openPosition, lowE,
                now: "The lowest roots first: most bass lines sit down here.",
                matters: "A bass line usually plays the root of the chord on beat one. {E}, {F} and {G} are the lowest natural notes on the bass, so E, F and G chords get their deepest root here."
            ),
            .region(
                2, openPosition, lowA,
                now: "The second root string, in the same low zone.",
                matters: "{C} at fret 3 is the root most players reach for under a C chord, and open {A} is the root of A and A minor. With string 4 you now have six roots inside three frets."
            ),
            .boss(
                3, openPosition, lowE + lowA, label: "Strings 4 and 3 in open position, mixed",
                now: "Six roots cover songs in C, F, G and A minor.",
                matters: "C, F and G are the three chords of a song in C, and all three roots sit between frets 1 and 3. Mixed up, they come in the order songs use them, not in a row.",
                learn: "root notes on beat one for C–F–G and A-minor songs"
            ),
            .region(
                4, openPosition, lowD,
                now: "Open position continues; {E} and {F} are octaves of stage 1.",
                matters: "{E} at fret 2 is one octave above open string 4: two strings up and two frets up. That shape works anywhere on the neck, because every string is tuned the same distance apart."
            ),
            .region(
                5, openPosition, lowG,
                now: "This completes the twelve open-position naturals.",
                matters: "Open {G} is one octave above {G} on string 4, and {A} at fret 2 is one octave above open string 3. These are the high notes that octave jumps and fills land on."
            ),
            .boss(
                6, openPosition, lowE + lowA + lowD + lowG, label: "Open-position naturals, mixed",
                now: "Open position is where most bass lines sit.",
                matters: "These twelve notes hold the root of every chord in the key of C. Many whole songs can be played without moving your hand from here.",
                learn: "root plus octave, and root plus fifth (one string up, two frets up)"
            ),
            .region(
                7, rootStrings, neck.on(4, 5, 7, 8),
                now: "Up string 4 by its markers; fret 5 equals open {A}.",
                matters: "Fret 5 is the same pitch as the next open string, which is how a bass is tuned by ear. A line built on fretted {A} can slide up to {B} or {C} with the same fingering."
            ),
            .region(
                8, rootStrings, neck.on(4, 10, 12),
                now: "Two notes complete the naturals on string 4.",
                matters: "Fret 12 is {E} again, one octave above the open string, and the pattern repeats from there. {D} at fret 10 is the same pitch as open string 2."
            ),
            .region(
                9, rootStrings, neck.on(3, 5, 7, 8),
                now: "The same marker logic on string 3.",
                matters: "Fret 5 is {D}, the same pitch as open string 2. {E} at fret 7 is one octave above open string 4, so a riff on low {E} can be answered up here."
            ),
            .region(
                10, rootStrings, neck.on(3, 10, 12),
                now: "Two notes complete the naturals on string 3.",
                matters: "{G} at fret 10 is the same pitch as open string 1, and fret 12 is {A} again. With both low strings known, every natural root has at least two places."
            ),
            .boss(
                11, rootStrings, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "Every natural root on both root strings.",
                matters: "A chord chart names chords in any order. Knowing each root in two places lets you pick the one nearest your hand and keep the line smooth.",
                learn: "12-bar blues roots in any natural key; root–fifth–octave patterns"
            ),
            .region(
                12, rootSharps, neck.on(4, 2, 4, 6),
                now: "Sharps and flats are neighbours of naturals you know.",
                matters: "{F#} at fret 2 is the root of F# minor, which turns up in songs in A, D and E. {Bb} at fret 6 is a root that horn players call for often."
            ),
            .region(
                13, rootSharps, neck.on(4, 9, 11),
                now: "Two more complete string 4.",
                matters: "{C#} at fret 9 is the root of C# minor, a common chord in the keys of E and A. With {Eb} at fret 11, all twelve notes have a name on this string."
            ),
            .region(
                14, rootSharps, neck.on(3, 1, 4, 6),
                now: "The same neighbours on the low half of string 3.",
                matters: "{Bb} at fret 1 and {Eb} at fret 6 are roots that songs in Bb and Eb use all the time. {C#} at fret 4 is the same pitch as fret 9 on string 4."
            ),
            .region(
                15, rootSharps, neck.on(3, 9, 11),
                now: "Two more complete string 3.",
                matters: "{F#} and {G#} here are one octave above frets 2 and 4 on string 4. That finishes string 3: any root, sharp or flat, now has a place on both low strings."
            ),
            .boss(
                16, rootSharps, neck.everyNote(onStrings: [4, 3]), label: "Every note on strings 4 and 3, mixed",
                now: "Any chord root can now be found on these two strings.",
                matters: "Most bass lines are built outward from a root on one of these two strings. The fifth is one string up and two frets up; the octave is two strings up and two frets up.",
                learn: "roots for any chord chart; major and minor triad arpeggios from roots on strings 4 and 3; walking lines with root, fifth and chromatic approach notes"
            ),
            .region(
                17, octaves, neck.on(2, 5, 7, 9, 10, 12),
                now: "String 2 is the octave of string 4, two frets up.",
                matters: "Each note here has its lower octave on string 4, two frets toward the nut. Root and octave played together is one of the most used patterns on the bass."
            ),
            .region(
                18, octaves, neck.on(1, 5, 7, 9, 10, 12),
                now: "String 1 is the octave of string 3, two frets up.",
                matters: "Each note here has its lower octave on string 3, two frets toward the nut. This is the top of the bass, where fills and melodies are played."
            ),
            .boss(
                19, octaves, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "This ties the octave pairs together.",
                matters: "Lines that walk from one chord to the next cross all four strings. Naming the notes on the upper strings lets you choose a third or a seventh on purpose, not by feel.",
                learn: "lines that cross to the upper strings, tenths, and chord tones (third and seventh) for walking"
            ),
            .region(
                20, octaves, neck.on(2, 1, 4, 6, 8, 11),
                now: "Sharps and flats fill the gaps on string 2.",
                matters: "{F#} at fret 4 is the third of a D chord, and {Eb} at fret 1 is a second place for the Eb root, close to the nut. Chords outside the key of C need these notes."
            ),
            .region(
                21, octaves, neck.on(1, 1, 3, 6, 8, 11),
                now: "Sharps and flats fill the last gaps, on string 1.",
                matters: "{Bb} at fret 3 is one octave above {Bb} at fret 1 of string 3, and {G#} at fret 1 is the third of an E chord. Every fret on the bass now has a name."
            ),
            .boss(
                22, everywhere, neck.oneNoteAtATime(naturalsInFourths, onStrings: neck.stringsFromTheTop),
                label: "One natural note on every string", inOrder: true,
                now: "One natural note, found on every string in turn.",
                matters: "Finding one note on all four strings shows every place a root can go. It breaks the habit of counting up from the open string."
            ),
            .boss(
                23, everywhere, neck.oneNoteAtATime(accidentalsInFourths, onStrings: neck.stringsFromTheTop),
                label: "One sharp or flat on every string, in fourths order", inOrder: true,
                now: "One sharp or flat on every string, in fourths order.",
                matters: "Flat keys are common when you play with horns or keyboards. Going round in fourths, {Bb} then {Eb} then {Ab}, is the way chord roots often move in real songs."
            ),
            .boss(
                24, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test.",
                matters: "Chord roots often move in fourths, as in a blues, so this order is close to real playing. With every note known on every string, you can play a line wherever your hand is."
            )
        ]
    }
}
