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
                learn: "open G, C and D7"
            ),
            .region(2, barreString, neck.on(3, 2, 4, 5), now: "String 3 names the barre chord; a barre at 5 is C."),
            .region(3, barreString, neck.on(3, 7, 9, 10, 12), now: "A barre at 7 is D; this completes string 3's naturals."),
            .boss(
                4, barreString, neck.naturals(onStrings: [3]), label: "String 3 naturals, mixed",
                now: "Name the barre chord from any fret of string 3.",
                learn: "barre chords (A at 2, C at 5, D at 7), then the barre-based minor shape"
            ),
            .region(5, fShapeStrings, neck.on(1, 2, 3, 5), now: "String 1 names the F shape."),
            .region(6, fShapeStrings, neck.on(1, 7, 9, 10, 12), now: "Four more notes complete string 1."),
            .region(7, fShapeStrings, neck.on(4, 2, 3, 5, 7, 9, 10, 12), now: "The same frets as string 1, an octave down."),
            .boss(
                8, fShapeStrings, neck.naturals(onStrings: [4, 3, 1]), label: "Strings 4, 3 and 1 naturals, mixed",
                now: "Barre and F-shape roots together.",
                learn: "the F shape (F at frets 1–3, G at 3–5, A at 5–7, C at 8–10), then vamping"
            ),
            .region(9, dShapeString, neck.on(2, 1, 3, 5, 6), now: "String 2 names the D shape."),
            .region(10, dShapeString, neck.on(2, 8, 10, 12), now: "Three notes complete string 2's naturals."),
            .boss(
                11, dShapeString, neck.naturals(onStrings: longStrings), label: "Strings 4 to 1 naturals, mixed",
                now: "All three shape-naming strings together.",
                learn: "the D shape (D at 2–4, G at 7–9), four frets above the F shape, and I–IV–V vamping in G"
            ),
            .region(
                12, fifthString, neck.on(shortString, 7, 9, 10, 12),
                now: "The fifth string matches string 1, fret for fret.",
                learn: "up-the-neck rolls that use the fifth string against string 1"
            ),
            .region(13, sharpsAndFlats, neck.on(3, 1, 3, 6, 8, 11), now: "Sharps and flats on string 3; {F#} belongs to the key of G."),
            .region(
                14, sharpsAndFlats, neck.on(1, 1, 4, 6, 8, 11) + neck.on(4, 1, 4, 6, 8, 11),
                now: "Sharps and flats on strings 1 and 4, at the same frets."
            ),
            .region(
                15, sharpsAndFlats, neck.on(2, 2, 4, 7, 9, 11),
                now: "Sharps and flats on string 2.",
                learn: "minor shapes named from the same three strings"
            ),
            .region(16, sharpsAndFlats, neck.on(shortString, 6, 8, 11), now: "Three notes complete the fifth string."),
            .boss(
                17, sharpsAndFlats, neck.everyNote(onStrings: longStrings + [shortString]), label: "Every note on every string, mixed",
                now: "Everything so far, shuffled together."
            ),
            .boss(
                18, chordRoots,
                neck.on(3, 0, 12, 5, 7) + neck.on(1, 5, 10, 0, 12) + neck.on(2, 8, 1, 3),
                label: "{G}, {C} and {D} on each naming string",
                now: "{G}, {C} and {D} on each naming string: the roots for backup in G."
            ),
            .boss(
                19, chordRoots, neck.oneNoteAtATime([.a, .e, .f, .b], onStrings: namingStrings),
                label: "{A}, {E}, {F} and {B} on each naming string",
                now: "The roots for other common keys, on each naming string.",
                learn: "backup in C, D and A without a capo"
            ),
            .boss(
                20, chordRoots, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: longStrings + [shortString]),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on every string: the final test."
            )
        ]
    }
}
