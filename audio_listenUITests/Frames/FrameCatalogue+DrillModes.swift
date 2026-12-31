#if os(iOS)
import XCTest

extension FrameCatalogue {
    static let drillModeScenarios: [FrameScenario] = [
        FrameScenario(name: "ear") { walker in
            try walker.capture("switch", expect: "Free practice setup with a two-way switch at the right end of the Start row reading 'Notes' and 'By ear' and nothing else, 'Notes' filled in the accent colour, the whole switch on screen, not touching Start and not clipped at the right edge")
            try walker.tapButton("By ear", effect: .selectsTheButton)
            try walker.capture("setup", expect: "Title 'By ear' with no belt or today count at the right of the header; a setup row holding only the 'STRINGS Low E' and 'NOTE All notes' chips at its right, no quest strip; an empty fretboard; in the bottom row the line 'The app plays a note on the glowing string. Name it.' at the left in small type on at most two lines, Start in the middle and the two-way switch at the right with 'By ear' filled, none of the three touching")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("asked", expect: "'Name the note' followed by 'on string 6' in the middle of the row under the header, with no note letter there, small Riff at the left end of that row and at its right end a quiet 'Open E' button with a tuning fork beside a 'Hear again' button with a speaker icon, both in full and clear of the words in the middle; the lowest string glowing on a fretboard with no marker; under the fretboard one row of twelve equal note buttons from C to B, every label readable in full, then a 'Say it' pill with a crossed-out microphone, unfilled; in the bottom row a hand icon with 'Pick the note you hear', then End alone, no Skip and no Next; nothing clipped at the bottom of the screen")
            try walker.pickAWrongNoteForTheNoteHeard()
            try walker.capture("wrong-answer", expect: "One of the twelve note buttons filled in the miss colour with a light label, the other eleven unchanged, still no note letter in the prompt and no marker on the fretboard, Riff with raised brows and a sweat drop")
            try walker.pickTheNoteHeard()
            try walker.captureWhileCorrect("correct", expect: "The note's letter large in the accent colour before 'on string 6', an accent marker with the same letter on the right fret of the lowest string, the matching note button filled in the accent colour and the earlier wrong one still in the miss colour, Riff cheering with 'Correct!' over a reaction time at the left of the prompt row, 'Open E' and 'Hear again' greyed, no hint at the left of the bottom row, and End and Next, no Skip")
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
            try walker.capture("refused", expect: "The 'Say it' pill unfilled with a crossed-out microphone; at the left of the bottom row, in the accent colour and in full on at most two lines, 'To answer by voice, turn on Microphone and Speech Recognition for FretBoardMastery in Settings.', not touching End; the twelve note buttons still usable")
        }
    ]
}
#endif
