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
                now: "Half the fretboard on the two low strings.",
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
                7, rootStrings, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "These two strings hold the chop-chord roots.",
                matters: "A chop chord uses no open strings, so it can move to any fret. The G chop shape has its root on string 3 and the C chop shape on string 4, so these two strings name both."
            ),
            .region(
                8, rootStrings, neck.on(4, 1, 3, 6, 8, 11),
                now: "Sharps and flats on string 4.",
                matters: "{F#} is in both the G and D major scales, so tunes in those keys use it all the time; fret 11 is its place on this string. {Bb} at fret 3 is the root of Bb chords."
            ),
            .region(
                9, rootStrings, neck.on(3, 1, 4, 6, 8, 11),
                now: "Sharps and flats on string 3.",
                matters: "{F#} at fret 4 is the note that makes a D chord major, and it is in the G and D major scales. {C#} at fret 11 belongs to the D and A major scales."
            ),
            .boss(
                10, rootStrings, neck.everyNote(onStrings: [4, 3]), label: "Every note on strings 4 and 3, mixed",
                now: "Any chop chord can now be named.",
                matters: "Move the G chop shape until its note on string 3 is the chord you want: fret 7 is A, fret 9 is B. The C chop shape does the same from string 4.",
                learn: "the G chop shape and C chop shape, moved and named from strings 3 and 4"
            ),
            .region(
                11, octaves, neck.on(2, 2, 3, 5, 7),
                now: "String 2 is string 4 moved two frets down.",
                matters: "Two strings up and two frets down is the same note an octave higher. So {B}, {C} and {D} sit at frets 2, 3 and 5 here, where string 4 has them at frets 4, 5 and 7."
            ),
            .region(
                12, octaves, neck.on(2, 8, 10, 12),
                now: "Three notes complete string 2's naturals.",
                matters: "These high notes can also be played on string 1 in first position: {F} at fret 1 and {G} at fret 3. Fret 12 is {A} again, one octave above the open string."
            ),
            .region(
                13, octaves, neck.on(1, 1, 3, 5, 7),
                now: "String 1 is string 3 moved two frets down.",
                matters: "{G} at fret 3 is the top note of the open G chord, two octaves above open string 4. String 1 is where the highest part of a melody sits."
            ),
            .region(
                14, octaves, neck.on(1, 8, 10, 12),
                now: "Three notes complete string 1's naturals.",
                matters: "These are the highest notes on the path. Each is one octave above the same note on string 2, five frets lower: {C} is at fret 8 here and at fret 3 there."
            ),
            .boss(
                15, octaves, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "This ties the octave pairs together.",
                matters: "Each note now has a place on every string, linked by two rules: fret 7 matches the next open string, and the octave is one string up and five frets up.",
                learn: "the same roots on strings 2 and 1, and double stops"
            ),
            .region(
                16, sharpsAndFlats, neck.on(2, 1, 4, 6, 9, 11),
                now: "Sharps and flats on string 2.",
                matters: "{C#} at fret 4 is the note that makes an A chord major, and it is in the D and A major scales. {F#} at fret 9 is the same pitch as fret 2 on string 1."
            ),
            .region(
                17, sharpsAndFlats, neck.on(1, 2, 4, 6, 9, 11),
                now: "Sharps and flats fill the last gaps, on string 1.",
                matters: "{F#} at fret 2 is the top note of the open D chord, and it is in the G and D major scales. With these notes, every fret on the mandolin has a name."
            ),
            .boss(
                18, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder.filter(\.isNatural), onStrings: neck.stringsFromTheTop),
                label: "One natural note on every string", inOrder: true,
                now: "One natural note, found on every string in turn.",
                matters: "Finding one note on all four strings shows every place a chord root or a melody note can go. It breaks the habit of counting up from the open string."
            ),
            .boss(
                19, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test.",
                matters: "With every note named on every string, a tune or a chop chord can move to any key. Going round in fourths, such as D to G to C, follows the way chords often move."
            )
        ]
    }
}
