extension PathOrders {
    static func mandolin(_ neck: PathNeck) -> [PathStagePlan] {
        let firstPosition = PathChapter(title: "The two low strings, frets 0 to 7", shortTitle: "First position")
        let rootStrings = PathChapter(title: "The chop-chord root strings", shortTitle: "Root strings")
        let octaves = PathChapter(title: "Strings 2 and 1 as octaves", shortTitle: "Octave strings")
        let sharpsAndFlats = PathChapter(title: "Sharps and flats", shortTitle: "Sharps and flats")
        let everywhere = PathChapter(title: "One note on every string", shortTitle: "Everywhere")
        let lastFirstPositionFret = 7
        return [
            .region(1, firstPosition, neck.openStrings, label: "Open strings", now: "The four open strings come first."),
            .region(2, firstPosition, neck.on(4, 2, 4, 5, 7), now: "First position on the lowest string; fret 7 equals open {D}."),
            .region(3, firstPosition, neck.on(3, 2, 3, 5, 7), now: "The same first-position notes on string 3."),
            .boss(
                4, firstPosition, neck.naturals(onStrings: [4, 3], upToFret: lastFirstPositionFret),
                label: "Strings 4 and 3 on frets 0 to 7, mixed",
                now: "Half the fretboard on the two low strings.",
                learn: "open two-finger G, C and D"
            ),
            .region(5, rootStrings, neck.on(4, 9, 10, 12), now: "Three notes complete string 4's naturals."),
            .region(6, rootStrings, neck.on(3, 9, 10, 12), now: "Three notes complete string 3's naturals."),
            .boss(
                7, rootStrings, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "These two strings hold the chop-chord roots."
            ),
            .region(8, rootStrings, neck.on(4, 1, 3, 6, 8, 11), now: "Sharps and flats on string 4."),
            .region(9, rootStrings, neck.on(3, 1, 4, 6, 8, 11), now: "Sharps and flats on string 3."),
            .boss(
                10, rootStrings, neck.everyNote(onStrings: [4, 3]), label: "Every note on strings 4 and 3, mixed",
                now: "Any chop chord can now be named.",
                learn: "the G chop shape and C chop shape, moved and named from strings 3 and 4"
            ),
            .region(11, octaves, neck.on(2, 2, 3, 5, 7), now: "String 2 is string 4 moved two frets down."),
            .region(12, octaves, neck.on(2, 8, 10, 12), now: "Three notes complete string 2's naturals."),
            .region(13, octaves, neck.on(1, 1, 3, 5, 7), now: "String 1 is string 3 moved two frets down."),
            .region(14, octaves, neck.on(1, 8, 10, 12), now: "Three notes complete string 1's naturals."),
            .boss(
                15, octaves, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "This ties the octave pairs together.",
                learn: "the same roots on strings 2 and 1, and double stops"
            ),
            .region(16, sharpsAndFlats, neck.on(2, 1, 4, 6, 9, 11), now: "Sharps and flats on string 2."),
            .region(17, sharpsAndFlats, neck.on(1, 2, 4, 6, 9, 11), now: "Sharps and flats fill the last gaps, on string 1."),
            .boss(
                18, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder.filter(\.isNatural), onStrings: neck.stringsFromTheTop),
                label: "One natural note on every string", inOrder: true,
                now: "One natural note, found on every string in turn."
            ),
            .boss(
                19, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test."
            )
        ]
    }
}
