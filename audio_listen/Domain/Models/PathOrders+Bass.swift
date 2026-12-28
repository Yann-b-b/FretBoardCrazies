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
            .region(1, openPosition, lowE, now: "The lowest roots first: most bass lines sit down here."),
            .region(2, openPosition, lowA, now: "The second root string, in the same low zone."),
            .boss(
                3, openPosition, lowE + lowA, label: "Strings 4 and 3 in open position, mixed",
                now: "Six roots cover songs in C, F, G and A minor.",
                learn: "root notes on beat one for C–F–G and A-minor songs"
            ),
            .region(4, openPosition, lowD, now: "Open position continues; {E} and {F} are octaves of stage 1."),
            .region(5, openPosition, lowG, now: "This completes the twelve open-position naturals."),
            .boss(
                6, openPosition, lowE + lowA + lowD + lowG, label: "Open-position naturals, mixed",
                now: "Open position is where most bass lines sit.",
                learn: "root plus octave, and root plus fifth (one string up, two frets up)"
            ),
            .region(7, rootStrings, neck.on(4, 5, 7, 8), now: "Up string 4 by its markers; fret 5 equals open {A}."),
            .region(8, rootStrings, neck.on(4, 10, 12), now: "Two notes complete the naturals on string 4."),
            .region(9, rootStrings, neck.on(3, 5, 7, 8), now: "The same marker logic on string 3."),
            .region(10, rootStrings, neck.on(3, 10, 12), now: "Two notes complete the naturals on string 3."),
            .boss(
                11, rootStrings, neck.naturals(onStrings: [4, 3]), label: "Strings 4 and 3 naturals, mixed",
                now: "Every natural root on both root strings.",
                learn: "12-bar blues roots in any natural key; root–fifth–octave patterns"
            ),
            .region(12, rootSharps, neck.on(4, 2, 4, 6), now: "Sharps and flats are neighbours of naturals you know."),
            .region(13, rootSharps, neck.on(4, 9, 11), now: "Two more complete string 4."),
            .region(14, rootSharps, neck.on(3, 1, 4, 6), now: "The same neighbours on the low half of string 3."),
            .region(15, rootSharps, neck.on(3, 9, 11), now: "Two more complete string 3."),
            .boss(
                16, rootSharps, neck.everyNote(onStrings: [4, 3]), label: "Every note on strings 4 and 3, mixed",
                now: "Any chord root can now be found on these two strings.",
                learn: "roots for any chord chart; major and minor triad arpeggios from roots on strings 4 and 3; walking lines with root, fifth and chromatic approach notes"
            ),
            .region(17, octaves, neck.on(2, 5, 7, 9, 10, 12), now: "String 2 is the octave of string 4, two frets up."),
            .region(18, octaves, neck.on(1, 5, 7, 9, 10, 12), now: "String 1 is the octave of string 3, two frets up."),
            .boss(
                19, octaves, neck.naturals(onStrings: neck.stringsFromTheTop), label: "Every natural note, mixed",
                now: "This ties the octave pairs together.",
                learn: "lines that cross to the upper strings, tenths, and chord tones (third and seventh) for walking"
            ),
            .region(20, octaves, neck.on(2, 1, 4, 6, 8, 11), now: "Sharps and flats fill the gaps on string 2."),
            .region(21, octaves, neck.on(1, 1, 3, 6, 8, 11), now: "Sharps and flats fill the last gaps, on string 1."),
            .boss(
                22, everywhere, neck.oneNoteAtATime(naturalsInFourths, onStrings: neck.stringsFromTheTop),
                label: "One natural note on every string", inOrder: true,
                now: "One natural note, found on every string in turn."
            ),
            .boss(
                23, everywhere, neck.oneNoteAtATime(accidentalsInFourths, onStrings: neck.stringsFromTheTop),
                label: "One sharp or flat on every string, in fourths order", inOrder: true,
                now: "One sharp or flat on every string, in fourths order."
            ),
            .boss(
                24, everywhere, neck.oneNoteAtATime(PathNeck.fourthsOrder, onStrings: neck.stringsFromTheTop),
                label: "All twelve notes on every string, in fourths order", inOrder: true,
                now: "All twelve notes on all four strings: the final test."
            )
        ]
    }
}
