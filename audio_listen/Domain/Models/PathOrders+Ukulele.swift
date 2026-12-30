extension PathOrders {
    static func ukulele(_ neck: PathNeck) -> [PathStagePlan] {
        let firstPosition = PathChapter(title: "First position", shortTitle: "First position")
        let rootStrings = PathChapter(title: "Strings 1 and 2, the barre-root strings", shortTitle: "Strings 1 and 2")
        let lowerStrings = PathChapter(title: "Strings 3 and 4", shortTitle: "Strings 3 and 4")
        let everywhere = PathChapter(title: "One note on every string", shortTitle: "Everywhere")
        let lastFirstPositionFret = 5
        return [
            .region(
                1, firstPosition, neck.openStrings, label: "Open strings",
                now: "Every other note is counted from these four.",
                matters: "Open {C} is the lowest note on a ukulele with a high string 4. Together the four open strings, {G}, {C}, {E} and {A}, sound a C6 chord.",
                learn: "open C, Am and F, which all ring on open strings"
            ),
            .region(
                2, firstPosition, neck.on(3, 2, 4, 5),
                now: "The C major scale starts on the lowest-pitched string.",
                matters: "{D} at fret 2 is the root of the open D chord, 2220. {E} at fret 4 is the same pitch as open string 2, which is how that string is tuned by ear."
            ),
            .region(
                3, firstPosition, neck.on(2, 1, 3, 5),
                now: "The same scale carries on one string over.",
                matters: "{F} at fret 1 is the root you hold in the open F chord. {G} at fret 3 is the same pitch as open string 4, and {A} at fret 5 matches open string 1.",
                learn: "open F and G, with roots on string 2"
            ),
            .boss(
                4, firstPosition, neck.on(3, 0, 2, 4, 5) + neck.on(2, 0, 1, 3, 5), label: "Strings 3 and 2 to fret 5, mixed",
                now: "Side by side, the two strings show how they differ.",
                matters: "Fret 5 is {F} on string 3 and {A} on string 2. Any note on string 2 is found again on string 3, four frets higher at the same pitch."
            ),
            .region(
                5, firstPosition, neck.on(1, 2, 3, 5),
                now: "String 1 finishes the scale: {B}, then {C} an octave up.",
                matters: "{C} at fret 3 is the one fretted note in the open C chord, and it is the chord's root. {D} at fret 5 is the root of the D chord fingered 2225."
            ),
            .boss(
                6, firstPosition, neck.on(3, 0, 2, 4, 5) + neck.on(2, 0, 1, 3, 5) + neck.on(1, 0, 2, 3, 5),
                label: "Strings 3, 2 and 1 to fret 5, mixed",
                now: "First-position C major is where ukulele teachers start.",
                matters: "From open {C} to {C} at fret 3 of string 1 is one octave of the C major scale. Simple melodies in C can be picked out with these notes alone.",
                learn: "open C, Am, F and G7, seeing the root inside each ({C} on string 1 fret 3, {F} on string 2 fret 1, open {A} on string 1)"
            ),
            .region(
                7, firstPosition, neck.on(4, 2, 4, 5),
                now: "String 4 comes last; it copies string 1 two frets up.",
                matters: "String 4 is tuned high, so open {G} sounds above open string 2, not below it. {A} at fret 2 is the same pitch as open string 1, and the note you fret for A minor.",
                learn: "open G and A, with roots on string 4"
            ),
            .boss(
                8, firstPosition, neck.on(4, 0, 2, 4, 5) + neck.on(1, 0, 2, 3, 5), label: "Strings 4 and 1 to fret 5, mixed",
                now: "These two sound alike, so only mixing tells them apart.",
                matters: "Any note on string 1 is on string 4 two frets higher, at the same pitch. {C} is at fret 3 of string 1 and at fret 5 of string 4."
            ),
            .boss(
                9, firstPosition, neck.naturals(onStrings: neck.stringsFromTheTop, upToFret: lastFirstPositionFret),
                label: "Every string to fret 5, mixed",
                now: "All four strings together, where open chords are played.",
                matters: "Fret 5 has no sharps or flats on any string: {C}, {F}, {A} and {D}. Fret 5 of string 2 matches open string 1, which is how that string is tuned by ear.",
                learn: "the idea of a movable shape: D is the C shape moved up two frets (2225, root on string 1 fret 5)"
            ),
            .region(
                10, rootStrings, neck.on(1, 7, 8, 10, 12),
                now: "This completes string 1, the main barre-root string.",
                matters: "The C chord shape, moved up with a barre behind it, takes its name from the note on string 1. Fret 7 makes it E, fret 8 makes it F and fret 10 makes it G.",
                learn: "C-shape barre chords named from string 1"
            ),
            .region(
                11, rootStrings, neck.on(2, 7, 8, 10, 12),
                now: "The same frets one string over; fret 12 is {E} again.",
                matters: "The open F and G chords both have a root on string 2. Moved up the neck, those shapes are named by this string, so {C} at fret 8 gives two C chords."
            ),
            .boss(
                12, rootStrings, neck.on(1, 7, 8, 10, 12) + neck.on(2, 7, 8, 10, 12), label: "Strings 1 and 2 above fret 5, mixed",
                now: "The upper frets blur together until they are mixed.",
                matters: "Frets 7, 8, 10 and 12 are natural notes on both strings. At any fret, string 1 is a fourth above string 2, such as {E} above {B} at fret 7."
            ),
            .boss(
                13, rootStrings, neck.naturals(onStrings: [1, 2]), label: "Strings 1 and 2 naturals, mixed",
                now: "Both main root strings, end to end.",
                matters: "Four of the five movable chord shapes have a root on string 1 or string 2. With both strings known, most chords can be played in two places.",
                learn: "the F shape and G shape moved up the neck, named from string 2"
            ),
            .region(
                14, rootStrings, neck.on(1, 1, 4, 6, 9, 11),
                now: "{Bb}, the first barre chord, is named here.",
                matters: "Bb is fingered 3211, with its root {Bb} at fret 1 of string 1. It is the first barre chord most players meet, because songs in F need it.",
                learn: "Bb (3211) and B (4322)"
            ),
            .region(
                15, rootStrings, neck.on(2, 2, 4, 6, 9, 11),
                now: "Sharps and flats fill the gaps on string 2.",
                matters: "{F#} at fret 2 is one of the three notes you hold in the open D chord. Move the F shape up one fret and this same note is its root, giving F#."
            ),
            .boss(
                16, rootStrings, neck.everyNote(onStrings: [1, 2]), label: "Strings 1 and 2, every note, mixed",
                now: "All twelve notes on two strings, in any order.",
                matters: "The C shape and the Bb shape have their root on string 1, the F shape and the G shape on string 2. Every fret of both strings now names a chord.",
                learn: "every C-shape barre chord named from string 1, with its minor and seventh versions"
            ),
            .region(
                17, lowerStrings, neck.on(3, 7, 9, 11, 12),
                now: "Upper string 3; fret 9 is the pitch of open string 1.",
                matters: "String 3 holds the root of the D chord shape, which is 2220 in open position. Moved up the neck, {A} at fret 9 makes it A and {B} at fret 11 makes it B."
            ),
            .region(
                18, lowerStrings, neck.on(4, 7, 9, 10, 12),
                now: "Upper string 4, read as string 1 plus two frets.",
                matters: "The open G and A chords have a root on string 4. Any note here is also on string 1, two frets lower at the same pitch, so {E} at fret 9 matches fret 7 there."
            ),
            .boss(
                19, lowerStrings, neck.on(4, 7, 9, 10, 12) + neck.on(3, 7, 9, 11, 12), label: "Strings 4 and 3 above fret 5, mixed",
                now: "The last upper frets; mixing keeps the two strings apart.",
                matters: "Fret 7 is {D} on string 4 and {G} on string 3. At any fret, string 4 is a fifth above string 3, because string 4 is tuned high."
            ),
            .boss(
                20, lowerStrings, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "Both strings end to end, before joining the other two.",
                matters: "The D shape is named from string 3 and the open A shape has its root on string 4. Fret 12 on each is the open note one octave up: {G} and {C}.",
                learn: "the D shape moved up, named from string 3"
            ),
            .boss(
                21, lowerStrings, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "Each string is known; now the neck becomes one map.",
                matters: "The natural notes are the C major scale, so you can now name every note of it anywhere. Frets 5 and 7 are the two rows with no sharps or flats on any string."
            ),
            .region(
                22, lowerStrings, neck.on(3, 1, 3, 6, 8, 10),
                now: "Sharps and flats on string 3, the D-shape roots.",
                matters: "{Eb} at fret 3 is the root of the Eb chord, which is the D shape moved up one fret. {C#} at fret 1 is the third of the open A chord.",
                learn: "Eb (3331) and E (4442), the D shape moved up"
            ),
            .region(
                23, lowerStrings, neck.on(4, 1, 3, 6, 8, 11),
                now: "Sharps and flats fill the last gaps, on string 4.",
                matters: "{Bb} at fret 3 is part of the Bb chord, 3211, and the same pitch as fret 1 of string 1. Every fret on the ukulele now has a name."
            ),
            .boss(
                24, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder.filter(\.isNatural), onStrings: neck.stringsFromTheTop),
                label: "One natural note on every string", inOrder: true,
                now: "Find one note in all its locations.",
                matters: "The same chord can be played in several places, each with its root on a different string. Finding one note on all four strings is how you find those places."
            ),
            .boss(
                25, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test.",
                matters: "With every note named on every string, any chord shape can start from any fret. Going round in fourths follows the way chords move in many songs, such as G to C to F.",
                learn: "the same chord in all five shapes up the neck (C, A, G, F, D)"
            )
        ]
    }
}
