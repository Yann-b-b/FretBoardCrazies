extension PathOrders {
    static func banjo(_ neck: PathNeck) -> [PathStagePlan] {
        let barreAndFShape = PathChapter(title: "Strings 3 and 4, the barre and F-shape strings", shortTitle: "Strings 3 and 4")
        let fShapeAndDShape = PathChapter(title: "Strings 1 and 2, the F-shape and D-shape strings", shortTitle: "Strings 1 and 2")
        let fifthString = PathChapter(title: "The fifth string", shortTitle: "Fifth string")
        let sharpsAndFlats = PathChapter(title: "Sharps and flats", shortTitle: "Sharps and flats")
        let chordRoots = PathChapter(title: "Chord roots on every naming string", shortTitle: "Chord roots")
        let longStrings = [4, 3, 2, 1]
        let namingStrings = [3, 1, 2]
        let shortString = 5
        return [
            .region(
                1, barreAndFShape, neck.openStrings, label: "Open strings",
                now: "Only three names, and together the open G chord.",
                matters: "Strummed open, the banjo plays a G chord, so a song in G starts with no fingers down. Strings 1 and 4 are both {D}, an octave apart, and strings 3 and 5 are both {G}.",
                learn: "open G, C and D7"
            ),
            .region(
                2, barreAndFShape, neck.on(3, 2, 4, 5),
                now: "String 3 names the barre chord; a barre at 5 is C.",
                matters: "One finger laid across the four long strings is a major chord, and the note on string 3 is its name. Fret 2 is A, fret 4 is B and fret 5 is C.",
                learn: "barre chords (A at 2, C at 5)"
            ),
            .region(
                3, barreAndFShape, neck.on(4, 2, 3, 5),
                now: "String 4 names the F shape; {E} to {F} is one fret.",
                matters: "The F chord shape has its lowest note, the root, on string 4. With {F} at fret 3 it is an F chord; two frets up, with {G} at fret 5, it is G.",
                learn: "the F shape (F at frets 1–3, G at 3–5)"
            ),
            .boss(
                4, barreAndFShape, neck.on(3, 0, 2, 4, 5) + neck.on(4, 0, 2, 3, 5), label: "Strings 3 and 4 to fret 5, mixed",
                now: "Side by side, the two strings show how they differ.",
                matters: "Fret 5 is {C} on string 3 and {G} on string 4. The same fret is always a fourth apart on these two strings, so knowing one string gives you the other.",
                learn: "one chord as a barre and as an F shape, such as A at fret 2 and at frets 5–7"
            ),
            .region(
                5, barreAndFShape, neck.on(3, 7, 9, 10, 12),
                now: "A barre at 7 is D; this completes string 3's naturals.",
                matters: "G, C and D are the three chords of a song in G. The barre at fret 7 is D, and at fret 12 it is G again, one octave above the open strings."
            ),
            .region(
                6, barreAndFShape, neck.on(4, 7, 9, 10, 12),
                now: "{B} to {C} is the other one-fret step; fret 12 is {D} again.",
                matters: "Higher on string 4 the F shape gives A at fret 7 and C at fret 10. Fret 12 is {D} again, one octave above the open string."
            ),
            .boss(
                7, barreAndFShape, neck.on(3, 7, 9, 10, 12) + neck.on(4, 7, 9, 10, 12), label: "Strings 3 and 4 above fret 5, mixed",
                now: "The upper frets blur together until they are mixed.",
                matters: "{D} sits at fret 7 on string 3 and at fret 12 on string 4. Every note on string 3 is found five frets higher on string 4."
            ),
            .boss(
                8, barreAndFShape, neck.naturals(onStrings: [4, 3]), label: "Strings 3 and 4 naturals, mixed",
                now: "Barre and F-shape roots together.",
                matters: "A chord can now be found in two places: as a barre named on string 3, and as an F shape named on string 4. For G that is the open strings or frets 3 to 5.",
                learn: "barre chords (A at 2, C at 5, D at 7) and the F shape (A at 5–7, C at 8–10), then vamping"
            ),
            .region(
                9, fShapeAndDShape, neck.on(1, 2, 3, 5),
                now: "String 1 is also {D}: the same frets as string 4.",
                matters: "Strings 1 and 4 are an octave apart, so every fret has the name you learnt on string 4. The F shape has its root on both strings, at the same fret."
            ),
            .region(
                10, fShapeAndDShape, neck.on(2, 1, 3, 5),
                now: "String 2 names the D shape; {B} to {C} is one fret.",
                matters: "The D chord shape has its root on string 2. In the D chord at frets 2 to 4 that is {D} at fret 3, and the open C chord is the same shape with {C} at fret 1."
            ),
            .boss(
                11, fShapeAndDShape, neck.on(1, 0, 2, 3, 5) + neck.on(2, 0, 1, 3, 5), label: "Strings 1 and 2 to fret 5, mixed",
                now: "The same notes sit at different frets on these two.",
                matters: "Fret 3 is {F} on string 1 and {D} on string 2. That {D} is the same pitch as open string 1, so string 2 runs three frets behind string 1."
            ),
            .region(
                12, fShapeAndDShape, neck.on(1, 7, 9, 10, 12),
                now: "The upper half of string 4, repeated on string 1.",
                matters: "String 1 holds the top note of the F shape, the same note as on string 4: A at fret 7 and C at fret 10. Fret 12 is {D} again, one octave above the open string."
            ),
            .region(
                13, fShapeAndDShape, neck.on(2, 6, 8, 10, 12),
                now: "Four notes complete string 2; {E} to {F} is frets 5 to 6.",
                matters: "{G} at fret 8 is the root of the G chord in the D shape, at frets 7 to 9. That is a third place to play G, after the open strings and the F shape."
            ),
            .boss(
                14, fShapeAndDShape, neck.on(1, 7, 9, 10, 12) + neck.on(2, 6, 8, 10, 12), label: "Strings 1 and 2 above fret 5, mixed",
                now: "Above fret 5 the two strings are easy to confuse.",
                matters: "{A} sits at fret 7 on string 1 and at fret 10 on string 2. Every note on string 1 is found three frets higher on string 2."
            ),
            .boss(
                15, fShapeAndDShape, neck.naturals(onStrings: [2, 1]), label: "Strings 1 and 2 naturals, mixed",
                now: "F-shape and D-shape roots together.",
                matters: "The D shape is always four frets above the F shape for the same chord. G is an F shape at frets 3 to 5 and a D shape at frets 7 to 9.",
                learn: "the D shape (D at 2–4, G at 7–9), four frets above the F shape"
            ),
            .region(
                16, fifthString, neck.on(shortString, 7, 9, 10, 12),
                now: "The fifth string matches string 1, fret for fret.",
                matters: "The short string starts at fret 5, and its open {G} is the same pitch as string 1 at fret 5. Fretted, it follows string 1: {A} at fret 7, {B} at fret 9 and {C} at fret 10.",
                learn: "up-the-neck rolls that use the fifth string against string 1"
            ),
            .boss(
                17, fifthString, neck.naturals(onStrings: longStrings + [shortString]), label: "Every natural note, mixed",
                now: "Each string is known; now the neck becomes one map.",
                matters: "Three shapes, each named by its own string, give a chord three places on the neck. For C they are the open C chord, the barre at fret 5 and the F shape at frets 8 to 10.",
                learn: "I–IV–V vamping in G with the barre, the F shape and the D shape"
            ),
            .region(
                18, sharpsAndFlats, neck.on(3, 1, 3, 6, 8, 11) + neck.on(4, 1, 4, 6, 8, 11),
                now: "A sharp is one fret up from a natural, a flat one down.",
                matters: "{F#} is the one sharp in the G major scale: fret 11 on string 3, fret 4 on string 4. The others name the barre chords in between, such as Bb at fret 3 and Eb at fret 8.",
                learn: "barre chords in every key"
            ),
            .region(
                19, sharpsAndFlats, neck.on(1, 1, 4, 6, 8, 11) + neck.on(2, 2, 4, 7, 9, 11),
                now: "The same rule on strings 1 and 2; string 1 copies string 4.",
                matters: "{F#} at fret 4 is the note you fret on strings 1 and 4 in a D chord. {C#} at fret 2 of string 2 is the note on that string inside the A barre chord.",
                learn: "minor shapes named from the same three strings"
            ),
            .region(
                20, sharpsAndFlats, neck.on(shortString, 6, 8, 11),
                now: "Three notes complete the fifth string.",
                matters: "These three notes fill the gaps on the short string. They match string 1 at the same frets, so there is nothing new to work out."
            ),
            .boss(
                21, sharpsAndFlats, neck.everyNote(onStrings: longStrings + [shortString]), label: "Every note on every string, mixed",
                now: "Everything so far, shuffled together.",
                matters: "Every fret now has a name. Tablature tells you where to put your fingers; knowing the notes tells you which chord you are in and where its other shapes are."
            ),
            .boss(
                22, chordRoots,
                neck.on(3, 0, 12, 5, 7) + neck.on(1, 5, 10, 0, 12) + neck.on(2, 8, 1, 3),
                label: "{G}, {C} and {D} on each naming string",
                now: "{G}, {C} and {D} on each naming string: the roots for backup in G.",
                matters: "G, C and D are the three chords of a song in G. A root on string 3 marks a barre, on string 1 an F shape and on string 2 a D shape, so these are all the places to play them."
            ),
            .boss(
                23, chordRoots, neck.oneNoteAtATime([.a, .e, .f, .b], onStrings: namingStrings),
                label: "{A}, {E}, {F} and {B} on each naming string",
                now: "The roots for other common keys, on each naming string.",
                matters: "The key of G has three minor chords: A minor, E minor and B minor. A and E chords are also needed for songs in D and in A, and an F chord for songs in C.",
                learn: "backup in C, D and A without a capo"
            ),
            .boss(
                24, chordRoots, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: longStrings + [shortString]),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on every string: the final test.",
                matters: "With all twelve notes on every string you can name any chord shape at any fret, in any key. Going round in fourths, such as G to C to F, follows the way chords often move."
            )
        ]
    }
}
