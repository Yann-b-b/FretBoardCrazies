extension PathOrders {
    static func mandolin(_ neck: PathNeck) -> [PathStagePlan] {
        let firstPosition = PathChapter(title: "The two low strings, frets 0 to 7", shortTitle: "First position")
        let rootStrings = PathChapter(title: "The chop-chord root strings", shortTitle: "Root strings")
        let octaves = PathChapter(title: "Strings 2 and 1 as octaves", shortTitle: "Octave strings")
        let sharpsAndFlats = PathChapter(title: "Sharps and flats", shortTitle: "Sharps and flats")
        let everywhere = PathChapter(title: "One note on every string", shortTitle: "Everywhere")
        let lastFirstPositionFret = 7
        return [
            .region(
                1, firstPosition, neck.openStrings, label: "Open strings",
                now: "The four open strings come first.",
                matters: "The mandolin is tuned in fifths, like a violin, so a fingering learnt on one string works on the next. Open {G}, {D} and {A} are the home notes of the keys of G, D and A."
            ),
            .region(
                2, firstPosition, neck.on(4, 2, 4, 5, 7),
                now: "First position on the lowest string; fret 7 equals open {D}.",
                matters: "Fret 7 is the same pitch as the next open string, on every pair of strings. That is how a mandolin is tuned by ear. With open {G}, these four notes start the G major scale."
            ),
            .region(
                3, firstPosition, neck.on(3, 2, 3, 5, 7),
                now: "The same first-position notes on string 3.",
                matters: "{G} at fret 5 is one octave above open string 4. From any note, the octave is one string higher and five frets up. Fret 7 is {A}, the same pitch as open string 2."
            ),
            .boss(
                4, firstPosition, neck.naturals(onStrings: [4, 3], upToFret: lastFirstPositionFret),
                label: "Strings 4 and 3 on frets 0 to 7, mixed",
                now: "Side by side, the two strings show how they differ.",
                matters: "Frets 0 to 7 are first position, where the hand stays for most tunes. On these two strings that covers more than an octave, from low {G} up to {A}.",
                learn: "open two-finger G, C and D"
            ),
            .region(
                5, rootStrings, neck.on(4, 9, 10, 12),
                now: "Three notes complete string 4's naturals.",
                matters: "{E} at fret 9 is the same pitch as fret 2 on string 3, so it is a second place to play that note. Fret 12 is {G} again, one octave above the open string."
            ),
            .region(
                6, rootStrings, neck.on(3, 9, 10, 12),
                now: "Three notes complete string 3's naturals.",
                matters: "Any note above fret 7 can also be played seven frets lower on the next string up, so {B} at fret 9 matches fret 2 of string 2. Fret 12 is {D} again."
            ),
            .boss(
                7, rootStrings, neck.on(4, 9, 10, 12) + neck.on(3, 9, 10, 12), label: "Strings 4 and 3 above fret 7, mixed",
                now: "The upper frets blur together until they are mixed.",
                matters: "The same fret is always a fifth apart on these two strings. Fret 10 is {F} on string 4 and {C} on string 3; fret 9 is {E} and {B}."
            ),
            .boss(
                8, rootStrings, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "These two strings hold the chop-chord roots.",
                matters: "A chop chord uses no open strings, so it can move to any fret. The G chop shape has its root on string 3 and the C chop shape on string 4, so these two strings name both."
            ),
            .region(
                9, rootStrings, neck.on(4, 1, 3, 6) + neck.on(3, 1, 4, 6),
                now: "A sharp is one fret up from a natural, a flat one down.",
                matters: "{F#} at fret 4 of string 3 is the note that makes a D chord major, and it is in the G and D major scales. {Bb} at fret 3 of string 4 is the root of Bb chords."
            ),
            .region(
                10, rootStrings, neck.on(4, 8, 11) + neck.on(3, 8, 11),
                now: "The same one-fret rule fills the upper half of both strings.",
                matters: "Fret 11 is one fret below the octave: {F#} on string 4 and {C#} on string 3. {F#} is in the G and D major scales, and {C#} is in D and A."
            ),
            .boss(
                11, rootStrings, neck.everyNote(onStrings: [4, 3]), label: "Every note on strings 4 and 3, mixed",
                now: "Any chop chord can now be named.",
                matters: "Move the G chop shape until its note on string 3 is the chord you want: fret 7 is A, fret 9 is B. The C chop shape does the same from string 4.",
                learn: "the G chop shape and C chop shape, moved and named from strings 3 and 4"
            ),
            .region(
                12, octaves, neck.on(2, 2, 3, 5, 7),
                now: "String 2 is string 4 moved two frets down.",
                matters: "Two strings up and two frets down is the same note an octave higher. So {B}, {C} and {D} sit at frets 2, 3 and 5 here, where string 4 has them at frets 4, 5 and 7."
            ),
            .region(
                13, octaves, neck.on(1, 1, 3, 5, 7),
                now: "String 1 is string 3 moved two frets down.",
                matters: "{G} at fret 3 is the top note of the open G chord, two octaves above open string 4. String 1 is where the highest part of a melody sits."
            ),
            .boss(
                14, octaves, neck.naturals(onStrings: [2, 1], upToFret: lastFirstPositionFret),
                label: "Strings 2 and 1 on frets 0 to 7, mixed",
                now: "Two octave shapes at once: keep the strings apart.",
                matters: "Fret 5 is {D} on string 2 and {A} on string 1: open strings 3 and 2, one octave up. Fret 7 on string 2 is {E}, the same pitch as open string 1."
            ),
            .region(
                15, octaves, neck.on(2, 8, 10, 12),
                now: "Three notes complete string 2's naturals.",
                matters: "These high notes can also be played on string 1 in first position: {F} at fret 1 and {G} at fret 3. Fret 12 is {A} again, one octave above the open string."
            ),
            .region(
                16, octaves, neck.on(1, 8, 10, 12),
                now: "Three notes complete string 1's naturals.",
                matters: "These are the highest notes on the path. Each is one octave above the same note on string 2, five frets lower: {C} is at fret 8 here and at fret 3 there."
            ),
            .boss(
                17, octaves, neck.on(2, 8, 10, 12) + neck.on(1, 8, 10, 12), label: "Strings 2 and 1 above fret 7, mixed",
                now: "The top of both strings, in any order.",
                matters: "{G} at fret 10 of string 2 is the same pitch as fret 3 of string 1. Above fret 7, each note on string 2 has a second home seven frets lower on string 1."
            ),
            .boss(
                18, octaves, neck.naturals(onStrings: [2, 1]), label: "Strings 2 and 1 naturals, mixed",
                now: "Melodies cross between these two strings all the time.",
                matters: "In a chop chord these strings repeat the roots from the low pair: the G shape has its root on strings 3 and 1, the C shape on strings 4 and 2.",
                learn: "the same roots on strings 2 and 1, and double stops"
            ),
            .boss(
                19, octaves, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "This ties the octave pairs together.",
                matters: "Each note now has a place on every string, linked by two rules: fret 7 matches the next open string, and the octave is one string up and five frets up.",
                learn: "the C major scale across all four strings"
            ),
            .region(
                20, sharpsAndFlats, neck.on(2, 1, 4, 6) + neck.on(1, 2, 4, 6),
                now: "Same rule as on the low strings: one fret up or down.",
                matters: "{F#} at fret 2 of string 1 is the top note of the open D chord. {C#} at fret 4 of string 2 makes an A chord major. Both notes are in the D and A major scales.",
                learn: "the major scale in G, D and A"
            ),
            .region(
                21, sharpsAndFlats, neck.on(2, 9, 11) + neck.on(1, 9, 11),
                now: "The last gaps, at the top of strings 2 and 1.",
                matters: "{F#} at fret 9 of string 2 is the same pitch as fret 2 of string 1. With these notes, every fret up to 12 on the mandolin has a name."
            ),
            .boss(
                22, sharpsAndFlats, neck.everyNote(onStrings: [2, 1]), label: "Every note on strings 2 and 1, mixed",
                now: "All twelve notes on two strings, in any order.",
                matters: "The A major scale needs {C#}, {F#} and {G#}. All three are in first position here: {C#} at fret 4 of string 2, {F#} and {G#} at frets 2 and 4 of string 1."
            ),
            .boss(
                23, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test.",
                matters: "With every note named on every string, a tune or a chop chord can move to any key. Going round in fourths, such as D to G to C, follows the way chords often move."
            )
        ]
    }
}
