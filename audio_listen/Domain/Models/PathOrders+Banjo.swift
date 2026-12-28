extension PathOrders {
    static func banjo(_ neck: PathNeck) -> [PathStagePlan] {
        let barreString = PathChapter(title: "Open strings and string 3, the barre string", shortTitle: "Barre string")
        let fShapeStrings = PathChapter(title: "Strings 1 and 4, the F-shape strings", shortTitle: "F-shape strings")
        let dShapeString = PathChapter(title: "String 2, the D-shape string", shortTitle: "D-shape string")
        let fifthString = PathChapter(title: "The fifth string", shortTitle: "Fifth string")
        let sharpsAndFlats = PathChapter(title: "Sharps and flats", shortTitle: "Sharps and flats")
        let chordRoots = PathChapter(title: "Chord roots on every naming string", shortTitle: "Chord roots")
        let longStrings = [4, 3, 2, 1]
        let namingStrings = [3, 1, 2]
        let shortString = 5
        return [
            .region(
                1, barreString, neck.openStrings, label: "Open strings",
                now: "Only three names, and together the open G chord.",
                matters: "Strummed open, the banjo plays a G chord, so a song in G starts with no fingers down. Strings 1 and 4 are both {D}, an octave apart, and strings 3 and 5 are both {G}.",
                learn: "open G, C and D7"
            ),
            .region(
                2, barreString, neck.on(3, 2, 4, 5),
                now: "String 3 names the barre chord; a barre at 5 is C.",
                matters: "One finger laid across the four long strings is a major chord, and the note on string 3 is its name. Fret 2 is A, fret 4 is B and fret 5 is C."
            ),
            .region(
                3, barreString, neck.on(3, 7, 9, 10, 12),
                now: "A barre at 7 is D; this completes string 3's naturals.",
                matters: "G, C and D are the three chords of a song in G. The barre at fret 7 is D, and at fret 12 it is G again, one octave above the open strings."
            ),
            .boss(
                4, barreString, neck.naturals(onStrings: [3]), label: "String 3 naturals, mixed",
                now: "Name the barre chord from any fret of string 3.",
                matters: "The barre is the simplest chord to move on the banjo. With string 3 known in any order, you can follow a chord change straight to the right fret.",
                learn: "barre chords (A at 2, C at 5, D at 7), then the barre-based minor shape"
            ),
            .region(
                5, fShapeStrings, neck.on(1, 2, 3, 5),
                now: "String 1 names the F shape.",
                matters: "The F chord shape has its root on string 1, and again on string 4 at the same fret. With {F} at fret 3 it is F; slide it up until string 1 is at fret 5 and it is G."
            ),
            .region(
                6, fShapeStrings, neck.on(1, 7, 9, 10, 12),
                now: "Four more notes complete string 1.",
                matters: "Higher on string 1 the F shape gives A at fret 7 and C at fret 10. Fret 12 is {D} again, one octave above the open string."
            ),
            .region(
                7, fShapeStrings, neck.on(4, 2, 3, 5, 7, 9, 10, 12),
                now: "The same frets as string 1, an octave down.",
                matters: "String 4 is the lowest string and holds the bottom note of the F shape. It is tuned to {D} like string 1, so every fret has the name you learnt there."
            ),
            .boss(
                8, fShapeStrings, neck.naturals(onStrings: [4, 3, 1]), label: "Strings 4, 3 and 1 naturals, mixed",
                now: "Barre and F-shape roots together.",
                matters: "A chord can now be found in two places: as a barre named on string 3, and as an F shape named on strings 1 and 4. For G that is the open strings or frets 3 to 5.",
                learn: "the F shape (F at frets 1–3, G at 3–5, A at 5–7, C at 8–10), then vamping"
            ),
            .region(
                9, dShapeString, neck.on(2, 1, 3, 5, 6),
                now: "String 2 names the D shape.",
                matters: "The D chord shape has its root on string 2. In the D chord at frets 2 to 4 that is {D} at fret 3, and the open C chord is the same shape with {C} at fret 1."
            ),
            .region(
                10, dShapeString, neck.on(2, 8, 10, 12),
                now: "Three notes complete string 2's naturals.",
                matters: "{G} at fret 8 is the root of the G chord in the D shape, at frets 7 to 9. That is a third place to play G, after the open strings and the F shape."
            ),
            .boss(
                11, dShapeString, neck.naturals(onStrings: longStrings), label: "Strings 4 to 1 naturals, mixed",
                now: "All three shape-naming strings together.",
                matters: "Three shapes, each named by its own string, give a chord three places on the neck. For C they are the open C chord, the barre at fret 5 and the F shape at frets 8 to 10.",
                learn: "the D shape (D at 2–4, G at 7–9), four frets above the F shape, and I–IV–V vamping in G"
            ),
            .region(
                12, fifthString, neck.on(shortString, 7, 9, 10, 12),
                now: "The fifth string matches string 1, fret for fret.",
                matters: "The short string starts at fret 5, and its open {G} is the same pitch as string 1 at fret 5. Fretted, it follows string 1: {A} at fret 7, {B} at fret 9 and {C} at fret 10.",
                learn: "up-the-neck rolls that use the fifth string against string 1"
            ),
            .region(
                13, sharpsAndFlats, neck.on(3, 1, 3, 6, 8, 11),
                now: "Sharps and flats on string 3; {F#} belongs to the key of G.",
                matters: "{F#} at fret 11 is the one sharp in the G major scale. The others name the barre chords between the ones you know, such as Bb at fret 3 and Eb at fret 8."
            ),
            .region(
                14, sharpsAndFlats, neck.on(1, 1, 4, 6, 8, 11) + neck.on(4, 1, 4, 6, 8, 11),
                now: "Sharps and flats on strings 1 and 4, at the same frets.",
                matters: "{F#} at fret 4 is the note you fret on strings 1 and 4 in a D chord. With {Bb} at fret 8 on string 1, the F shape becomes a Bb chord."
            ),
            .region(
                15, sharpsAndFlats, neck.on(2, 2, 4, 7, 9, 11),
                now: "Sharps and flats on string 2.",
                matters: "{C#} at fret 2 is the note on this string inside the A barre chord. {F#} at fret 7 is the note on this string inside the D barre chord, and it is in the G major scale.",
                learn: "minor shapes named from the same three strings"
            ),
            .region(
                16, sharpsAndFlats, neck.on(shortString, 6, 8, 11),
                now: "Three notes complete the fifth string.",
                matters: "These three notes fill the gaps on the short string. They match string 1 at the same frets, so there is nothing new to work out."
            ),
            .boss(
                17, sharpsAndFlats, neck.everyNote(onStrings: longStrings + [shortString]), label: "Every note on every string, mixed",
                now: "Everything so far, shuffled together.",
                matters: "Every fret now has a name. Tablature tells you where to put your fingers; knowing the notes tells you which chord you are in and where its other shapes are."
            ),
            .boss(
                18, chordRoots,
                neck.on(3, 0, 12, 5, 7) + neck.on(1, 5, 10, 0, 12) + neck.on(2, 8, 1, 3),
                label: "{G}, {C} and {D} on each naming string",
                now: "{G}, {C} and {D} on each naming string: the roots for backup in G.",
                matters: "G, C and D are the three chords of a song in G. A root on string 3 marks a barre, on string 1 an F shape and on string 2 a D shape, so these are all the places to play them."
            ),
            .boss(
                19, chordRoots, neck.oneNoteAtATime([.a, .e, .f, .b], onStrings: namingStrings),
                label: "{A}, {E}, {F} and {B} on each naming string",
                now: "The roots for other common keys, on each naming string.",
                matters: "The key of G has three minor chords: A minor, E minor and B minor. A and E chords are also needed for songs in D and in A, and an F chord for songs in C.",
                learn: "backup in C, D and A without a capo"
            ),
            .boss(
                20, chordRoots, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: longStrings + [shortString]),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on every string: the final test.",
                matters: "With all twelve notes on every string you can name any chord shape at any fret, in any key. Going round in fourths, such as G to C to F, follows the way chords often move."
            )
        ]
    }
}
