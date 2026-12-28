extension PathOrders {
    static func ukulele(_ neck: PathNeck) -> [PathStagePlan] {
        let firstPosition = PathChapter(title: "First position", shortTitle: "First position")
        let landmarkRows = PathChapter(title: "The fret 5 and fret 7 rows", shortTitle: "Landmark rows")
        let firstString = PathChapter(title: "String 1, the barre-root string", shortTitle: "String 1")
        let secondString = PathChapter(title: "String 2", shortTitle: "String 2")
        let lowerStrings = PathChapter(title: "Strings 3 and 4", shortTitle: "Strings 3 and 4")
        let everywhere = PathChapter(title: "One note on every string", shortTitle: "Everywhere")
        let scaleStart = neck.on(3, 0, 2) + neck.on(2, 0)
        let scaleMiddle = neck.on(2, 1, 3)
        let scaleEnd = neck.on(1, 0, 2, 3)
        let lastLandmarkFret = 7
        return [
            .region(
                1, firstPosition, scaleStart,
                now: "The C major scale begins on the lowest-pitched string.",
                matters: "Open {C} is the lowest note on a ukulele with a high string 4, and the home note of the key of C. {C} and {E} are also two of the three notes in a C chord."
            ),
            .region(
                2, firstPosition, scaleMiddle,
                now: "The scale continues; {F} and {G} are chord roots in C.",
                matters: "{F} at fret 1 is a note you hold in the open F chord, and it is that chord's root. {G} at fret 3 is the same pitch as open string 4."
            ),
            .region(
                3, firstPosition, scaleEnd,
                now: "This completes the scale; fret 3 is {C} an octave up.",
                matters: "{C} at fret 3 is the one fretted note in the open C chord, and it is the chord's root. Open {A} is the root of A minor and the top note of the F chord."
            ),
            .boss(
                4, firstPosition, scaleStart + scaleMiddle + scaleEnd, label: "First-position C major, mixed",
                now: "First-position C major is where ukulele teachers start.",
                matters: "These eight notes are one octave of the C major scale, from open {C} up to {C} at fret 3 of string 1. Simple melodies in C can be picked out with nothing else.",
                learn: "open C, Am, F and G7, seeing the root inside each ({C} on string 1 fret 3, {F} on string 2 fret 1, open {A} on string 1)"
            ),
            .region(
                5, firstPosition, neck.on(4, 0, 2, 4),
                now: "String 4 comes last; it copies string 1 two frets up.",
                matters: "String 4 is tuned high, so open {G} sounds above open string 2, not below it. {A} at fret 2 is the same pitch as open string 1, and it is the note you fret for A minor.",
                learn: "open G and A, with roots on string 4"
            ),
            .region(
                6, landmarkRows, neck.row(5) + neck.on(3, 4), label: "Fret 5 row",
                now: "The fret-5 landmark row, plus the two tuning unisons.",
                matters: "Fret 5 has no sharps or flats on any string. Fret 4 of string 3 and fret 5 of string 2 each match the next open string, which is how a ukulele is tuned by ear."
            ),
            .region(
                7, landmarkRows, neck.row(7), label: "Fret 7 row",
                now: "The fret-7 landmark row.",
                matters: "Fret 7 is the second row with no sharps or flats. {G} on string 3 here is the same pitch as open string 4, and {E} on string 1 is one octave above open string 2."
            ),
            .boss(
                8, landmarkRows, neck.naturals(onStrings: neck.stringsFromTheTop, upToFret: lastLandmarkFret),
                label: "Every natural note on frets 0 to 7, mixed",
                now: "Frets 0 to 7 cover the range most playing uses.",
                matters: "Open chord shapes can be moved up the neck, and the note under one finger gives the new chord its name. That only works once you can name notes past the first three frets.",
                learn: "the idea of a movable shape: D is the C shape moved up two frets (2225, root on string 1 fret 5)"
            ),
            .region(
                9, firstString, neck.on(1, 8, 10, 12),
                now: "This completes string 1, the main barre-root string.",
                matters: "The C chord shape, moved up with a barre behind it, takes its name from the note on string 1. Fret 8 makes it F, fret 10 makes it G, and fret 12 is {A} again."
            ),
            .region(
                10, firstString, neck.on(1, 1, 4, 6, 9, 11),
                now: "{Bb}, the first barre chord, is named here.",
                matters: "Bb is fingered 3211, with its root {Bb} at fret 1 of string 1. It is the first barre chord most players meet, because songs in F need it."
            ),
            .boss(
                11, firstString, neck.everyNote(onStrings: [1]), label: "Every note on string 1, mixed",
                now: "Name the barre chord from any fret of string 1.",
                matters: "Two chord shapes have their root on string 1: the C shape and the Bb shape. Knowing every fret of this string names both of them anywhere on the neck.",
                learn: "Bb (3211), B, and every C-shape barre chord named from string 1, with their minor and seventh versions"
            ),
            .region(
                12, secondString, neck.on(2, 8, 10, 12),
                now: "This completes string 2, root of the F and G shapes.",
                matters: "The open F and G chords both have a root on string 2: {F} at fret 1 and {G} at fret 3. Moved up, those shapes are named by this string, so {C} at fret 8 gives two C chords."
            ),
            .region(
                13, secondString, neck.on(2, 2, 4, 6, 9, 11),
                now: "Sharps and flats fill the gaps on string 2.",
                matters: "{F#} at fret 2 is one of the three notes you hold in the open D chord. Move the F shape up one fret and this same note is its root, giving F#."
            ),
            .boss(
                14, secondString, neck.everyNote(onStrings: [1, 2]), label: "Every note on strings 1 and 2, mixed",
                now: "Both main root strings together.",
                matters: "Four of the five movable chord shapes have a root on string 1 or string 2. With both strings known, most chords can be played in two places.",
                learn: "the F shape and G shape moved up the neck, named from string 2"
            ),
            .region(
                15, lowerStrings, neck.on(3, 9, 11, 12),
                now: "Upper string 3; fret 9 equals open {A}.",
                matters: "String 3 holds the root of the D chord shape, which is 2220 in open position. Moved up the neck, {A} at fret 9 makes it A and {B} at fret 11 makes it B."
            ),
            .region(
                16, lowerStrings, neck.on(3, 1, 3, 6, 8, 10),
                now: "Sharps and flats on string 3, the D-shape roots.",
                matters: "{Eb} at fret 3 is the root of the Eb chord, which is the D shape moved up one fret. {C#} at fret 1 is the third of the open A chord.",
                learn: "the D shape moved up, named from string 3"
            ),
            .region(
                17, lowerStrings, neck.on(4, 9, 10, 12),
                now: "Upper string 4, read as string 1 plus two frets.",
                matters: "The open G and A chords have a root on string 4. Any note on this string is also on string 1, two frets lower at the same pitch, so {E} at fret 9 matches fret 7 there."
            ),
            .region(
                18, lowerStrings, neck.on(4, 1, 3, 6, 8, 11),
                now: "Sharps and flats fill the last gaps, on string 4.",
                matters: "{Bb} at fret 3 is part of the Bb chord, 3211, and the same pitch as fret 1 of string 1. Every fret on the ukulele now has a name."
            ),
            .boss(
                19, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder.filter(\.isNatural), onStrings: neck.stringsFromTheTop),
                label: "One natural note on every string", inOrder: true,
                now: "Find one note in all its locations.",
                matters: "The same chord can be played in several places, each with its root on a different string. Finding one note on all four strings is how you find those places."
            ),
            .boss(
                20, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test.",
                matters: "With every note named on every string, any chord shape can start from any fret. Going round in fourths follows the way chords move in many songs, such as G to C to F.",
                learn: "the same chord in all five shapes up the neck (C, A, G, F, D)"
            )
        ]
    }
}
