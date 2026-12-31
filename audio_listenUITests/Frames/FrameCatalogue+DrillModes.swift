#if os(iOS)
import XCTest

extension FrameCatalogue {
    private static let placesFoundBeforeTheWrongTap = 2

    static let drillModeScenarios: [FrameScenario] = [
        FrameScenario(name: "find-them-all") { walker in
            try walker.capture("switch", expect: "Free practice setup with a three-way switch at the right end of the Start row reading 'Notes', 'Find all' and 'By ear', 'Notes' filled in the accent colour, the whole switch on screen, not touching Start and not clipped at the right edge")
            try walker.tapButton("Find all", effect: .selectsTheButton)
            try walker.capture("setup", expect: "Title 'Find them all' with the belt tag at the right; under it the sentence 'One note is asked. Tap every place it lives, on all 6 strings.' at the left and a 'NOTE All notes' chip at the right, no Strings chip, no quest strip; an empty fretboard; Start in the middle with the switch at the right, 'Find all' filled in the accent colour")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("asked", expect: "'Find every' followed by one large note letter in the accent colour in the middle of the row under the header, small Riff at the left end of that row, '0 of 6' at its right end; an empty fretboard with no string glowing; in the bottom row a hand icon with 'Tap every' and the same note 'on the fretboard', then Skip and End, no Next")
            try walker.tapPlacesOfTheNoteToFind(first: placesFoundBeforeTheWrongTap)
            try walker.capture("two-found", expect: "Two accent markers carrying the asked note's letter, one on each of the two lowest strings, the counter '2 of 6', the prompt unchanged")
            try walker.tapAPlaceThatIsNotTheNoteToFind()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker one fret above the found marker on the lowest string, both found markers still showing, the counter still '2 of 6', Riff with raised brows and a sweat drop")
            try walker.tapTheRemainingPlacesOfTheNoteToFind(after: placesFoundBeforeTheWrongTap)
            try walker.capture("all-found", expect: "Six accent markers, one on every string, each carrying the note's letter, no miss marker; the counter '6 of 6' in jade; at the left of the prompt row Riff cheering beside 'New best!' over a time in seconds (0.0 s under the fixture's stopped clock), not touching the prompt; the bottom row now Skip, End and Next")
            try walker.tapButton("Next", effect: .changesThePicture)
            try walker.capture("next-note", expect: "A different note asked, the fretboard empty again, the counter '0 of 6', no 'New best!', Skip and End only")
        },
        FrameScenario(name: "ear-touch") { walker in
            try walker.tapButton("By ear", effect: .selectsTheButton)
            try walker.capture("setup", expect: "Title 'By ear'; the usual setup row with the quest strip and the 'STRINGS Low E' and 'NOTE All notes' chips; an empty fretboard; in the bottom row the line 'The app plays a note. Find it on the glowing string.' at the left in small type on at most two lines, Start in the middle and the switch at the right with 'By ear' filled, none of the three touching")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("asked", expect: "'Which note?' followed by 'on string 6' in the middle of the row under the header, with no note letter anywhere, small Riff at the left end of that row and a 'Hear again' button with a speaker icon at its right end, in full; the lowest string glowing; in the bottom row the hand icon and 'Tap the note on the fretboard', then Skip and End, no Next")
            try walker.tapAWrongFretForTheNoteHeard()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker on the tapped fret of the lowest string, still no note letter, 'Which note?' unchanged, Riff with raised brows and a sweat drop")
            try walker.tapTheNoteHeard()
            try walker.captureWhileCorrect("correct", expect: "The note's letter now showing large in the accent colour before 'on string 6', an accent marker with the same letter on the right fret, Riff cheering with 'Correct!' over a reaction time at the left of the prompt row, 'Hear again' greyed, and Skip, End and Next in the bottom row")
        },
        FrameScenario(name: "ear-mic", mode: .instrument) { walker in
            try walker.tapButton("By ear", effect: .selectsTheButton)
            try walker.capture("setup", expect: "Title 'By ear' for a player who chose the instrument: the setup row with the quest strip and the Strings and Note chips but no round ear button, an empty fretboard, the line about the app playing a note at the left of the bottom row, Start, and the switch with 'By ear' filled")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("listening", expect: "'Which note?' followed by 'on string 6' with no note letter, the lowest string glowing, 'Hear again' at the right of the prompt row; in the bottom row a waveform icon with 'Detected' and a dash, as in the instrument drill, then Skip and End")
        }
    ]
}
#endif
