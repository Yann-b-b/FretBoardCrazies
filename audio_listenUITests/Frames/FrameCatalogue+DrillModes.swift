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
        FrameScenario(name: "ear") { walker in
            try walker.tapButton("By ear", effect: .selectsTheButton)
            try walker.capture("setup", expect: "Title 'By ear'; the usual setup row with the quest strip and the 'STRINGS Low E' and 'NOTE All notes' chips; an empty fretboard; in the bottom row the line 'The app plays a note on the glowing string. Name it.' at the left in small type on at most two lines, Start in the middle and the switch at the right with 'By ear' filled, none of the three touching")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("asked", expect: "'Name the note' followed by 'on string 6' in the middle of the row under the header, with no note letter there, small Riff at the left end of that row and a 'Hear again' button with a speaker icon at its right end, in full; the lowest string glowing on a fretboard with no marker; under the fretboard one row of twelve equal note buttons from C to B, every label readable in full, then a 'Say it' pill with a crossed-out microphone, unfilled; in the bottom row a hand icon with 'Pick the note you hear', then Skip and End, no Next; nothing clipped at the bottom of the screen")
            try walker.pickAWrongNoteForTheNoteHeard()
            try walker.capture("wrong-answer", expect: "One of the twelve note buttons filled in the miss colour with a light label, the other eleven unchanged, still no note letter in the prompt and no marker on the fretboard, Riff with raised brows and a sweat drop")
            try walker.pickTheNoteHeard()
            try walker.captureWhileCorrect("correct", expect: "The note's letter large in the accent colour before 'on string 6', an accent marker with the same letter on the right fret of the lowest string, the matching note button filled in the accent colour and the earlier wrong one still in the miss colour, Riff cheering with 'Correct!' over a reaction time at the left of the prompt row, 'Hear again' greyed, no hint at the left of the bottom row, and Skip, End and Next")
        },
        FrameScenario(name: "ear-voice") { walker in
            try walker.tapButton("By ear", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapButton("Say it", effect: .selectsTheButton)
            try walker.capture("listening", expect: "The 'Say it' pill at the end of the note-button row filled in the accent colour with an open microphone, the twelve note buttons still there, and in the bottom row a microphone icon with 'Say the note, or pick it'")
        },
        FrameScenario(name: "ear-voice-refused", fixture: FrameFixtureConfiguration(spokenAnswersRefused: true)) { walker in
            try walker.tapButton("By ear", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapButton("Say it", effect: .changesThePicture)
            try walker.capture("refused", expect: "The 'Say it' pill unfilled with a crossed-out microphone; at the left of the bottom row, in the accent colour and in full on at most two lines, 'To answer by voice, turn on Microphone and Speech Recognition for FretBoardMastery in Settings.', not touching Skip; the twelve note buttons still usable")
        }
    ]
}
#endif
