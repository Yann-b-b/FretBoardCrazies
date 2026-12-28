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
            .region(1, firstPosition, scaleStart, now: "The C major scale begins on the lowest-pitched string."),
            .region(2, firstPosition, scaleMiddle, now: "The scale continues; {F} and {G} are chord roots in C."),
            .region(3, firstPosition, scaleEnd, now: "This completes the scale; fret 3 is {C} an octave up."),
            .boss(
                4, firstPosition, scaleStart + scaleMiddle + scaleEnd, label: "First-position C major, mixed",
                now: "First-position C major is where ukulele teachers start.",
                learn: "open C, Am, F and G7, seeing the root inside each ({C} on string 1 fret 3, {F} on string 2 fret 1, open {A} on string 1)"
            ),
            .region(
                5, firstPosition, neck.on(4, 0, 2, 4),
                now: "String 4 comes last; it copies string 1 two frets up.",
                learn: "open G and A, with roots on string 4"
            ),
            .region(
                6, landmarkRows, neck.row(5) + neck.on(3, 4), label: "Fret 5 row",
                now: "The fret-5 landmark row, plus the two tuning unisons."
            ),
            .region(7, landmarkRows, neck.row(7), label: "Fret 7 row", now: "The fret-7 landmark row."),
            .boss(
                8, landmarkRows, neck.naturals(onStrings: neck.stringsFromTheTop, upToFret: lastLandmarkFret),
                label: "Every natural note on frets 0 to 7, mixed",
                now: "Frets 0 to 7 cover the range most playing uses.",
                learn: "the idea of a movable shape: D is the C shape moved up two frets (2225, root on string 1 fret 5)"
            ),
            .region(9, firstString, neck.on(1, 8, 10, 12), now: "This completes string 1, the main barre-root string."),
            .region(10, firstString, neck.on(1, 1, 4, 6, 9, 11), now: "{Bb}, the first barre chord, is named here."),
            .boss(
                11, firstString, neck.everyNote(onStrings: [1]), label: "Every note on string 1, mixed",
                now: "Name the barre chord from any fret of string 1.",
                learn: "Bb (3211), B, and every C-shape barre chord named from string 1, with their minor and seventh versions"
            ),
            .region(12, secondString, neck.on(2, 8, 10, 12), now: "This completes string 2, root of the F and G shapes."),
            .region(13, secondString, neck.on(2, 2, 4, 6, 9, 11), now: "Sharps and flats fill the gaps on string 2."),
            .boss(
                14, secondString, neck.everyNote(onStrings: [1, 2]), label: "Every note on strings 1 and 2, mixed",
                now: "Both main root strings together.",
                learn: "the F shape and G shape moved up the neck, named from string 2"
            ),
            .region(15, lowerStrings, neck.on(3, 9, 11, 12), now: "Upper string 3; fret 9 equals open {A}."),
            .region(
                16, lowerStrings, neck.on(3, 1, 3, 6, 8, 10),
                now: "Sharps and flats on string 3, the D-shape roots.",
                learn: "the D shape moved up, named from string 3"
            ),
            .region(17, lowerStrings, neck.on(4, 9, 10, 12), now: "Upper string 4, read as string 1 plus two frets."),
            .region(18, lowerStrings, neck.on(4, 1, 3, 6, 8, 11), now: "Sharps and flats fill the last gaps, on string 4."),
            .boss(
                19, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder.filter(\.isNatural), onStrings: neck.stringsFromTheTop),
                label: "One natural note on every string", inOrder: true,
                now: "Find one note in all its locations."
            ),
            .boss(
                20, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test.",
                learn: "the same chord in all five shapes up the neck (C, A, G, F, D)"
            )
        ]
    }
}
