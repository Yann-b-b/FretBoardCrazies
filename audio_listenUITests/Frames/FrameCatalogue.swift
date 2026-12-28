#if os(iOS)
import XCTest

enum FrameCatalogue {
    private static let semitoneOfA = 9
    private static let solfegeArguments = ["-notationStyle", "solfege"]
    private static let upperHalfFretsArguments = ["-fretRange", "upperHalf"]
    private static let previewStreak = 5
    private static let partWayDownProgressPoints: CGFloat = 120
    private static let coachDrillsPoints: CGFloat = 320
    private static let coachInsightsPoints: CGFloat = 240
    private static let shelfEndPoints: CGFloat = 720
    private static let wardrobeEndPoints: CGFloat = 1400
    private static let notesPlayedShelfPoints: CGFloat = 200
    private static let questCombo = 8
    private static let sessionGoal = 30
    private static let sparksCombo = 7
    private static let sprintRunningCombo = 5
    private static let blazingCombo = 12
    private static let dressedArguments = [
        "-audio_listen_style.feathers", "feathers-teal",
        "-audio_listen_style.hat", "hat-headphones",
        "-audio_listen_style.glasses", "glasses-round"
    ]
    private static let proLookArguments = [
        "-audio_listen_style.feathers", "feathers-gold",
        "-audio_listen_style.hat", "hat-crown",
        "-audio_listen_style.glasses", "glasses-stars",
        "-audio_listen_style.fretboard", "board-midnight",
        "-audio_listen_style.marker", "marker-slate",
        "-audio_listen_style.flame", "flame-gold"
    ]
    private static let earnedLookArguments = [
        "-audio_listen_style.fretboard", "board-walnut",
        "-audio_listen_style.marker", "marker-jade",
        "-audio_listen_style.flame", "flame-blue"
    ]
    private static let farGoalOutfitArguments = [
        "-audio_listen_style.feathers", "feathers-emerald",
        "-audio_listen_style.hat", "hat-wizard",
        "-audio_listen_style.neck", "neck-medal"
    ]
    private static let inTuneA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 0, amplitude: 0.2)
    private static let flatA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: -18, amplitude: 0.12)
    private static let sharpA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 22, amplitude: 0.24)
    private static let flatD2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 38, centsOffset: -15, amplitude: 0.2)
    private static let dropD = "drop-d"
    private static let openLowDSemitone = 2
    private static let openCTuning = [64, 60, 55, 48, 43, 36]

    static let scenarios: [FrameScenario] = [
        FrameScenario(name: "welcome", staysOnWelcome: true) { walker in
            try walker.capture("first-launch", expect: "App title, both mode buttons fully visible, Riff the orange songbird at the left of the buttons, one flame at the right, belt sprites held still along the top and bottom edges, nothing clipped")
        },
        FrameScenario(name: "drill-touch") { walker in
            try walker.capture("setup", expect: "Seven icons in the nav rail (Path, Drill, a Toolbox wrench-and-screwdriver third, Progress, Collection, Tuner, Settings) with Drill selected, the whole rail on screen, title, belt tag with Today 0, a daily-quest strip (Quests, three empty rings, a gift with 0/3) at the left of the setup row, string and note pickers, whole fretboard, Start button fully visible")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Note letter and 'on string N' prompt in the middle of the row under the header, small Riff alone at the left end of that row, the 'Next' preview at its right end, asked string glowing; in the bottom row only the tap hint at the left and Skip End Next at the right, no Riff there")
            try walker.tapWrongFret()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker on the tapped fret of the asked string, prompt unchanged, Riff at the left end of the prompt row with raised brows and a sweat drop, readable at this size; the bottom row exactly as before the tap")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Accent marker with the note letter on the right fret; at the left end of the prompt row Riff cheering, a small check sticker, and 'Correct!' over a reaction time, clear of the prompt in the middle and the 'Next' preview at the right; the bottom row unchanged, still the tap hint and the buttons, nothing popped up there; Today count 1 with nothing after it: no flame and no streak number")
            try walker.tapButton("Next", effect: .changesThePicture)
            try walker.capture("next-prompt", expect: "A different prompt after Next, no leftover markers")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.capture("ended", expect: "Back to setup with Today count kept and a small quiet line 'Day 1 of a new run' at the left of the Start button's row, clear of the button")
        },
        FrameScenario(name: "drill-pickers") { walker in
            try walker.tapButton("Strings", effect: .shows("Several strings"))
            try walker.capture("string-menu", after: FrameWalkTiming.systemChromeFadedSeconds, expect: "String menu open with the six single strings and a 'Several strings' row, all on screen")
            try walker.tapButton("Several strings", effect: .shows("E · A"))
            try walker.capture("string-groups", after: FrameWalkTiming.systemChromeFadedSeconds, expect: "Submenu of cumulative string presets, all on screen")
        },
        FrameScenario(name: "drill-note-picker") { walker in
            try walker.tapButton("Note", effect: .shows("All notes"))
            try walker.capture("note-menu", expect: "Note chooser open with All notes selected and all twelve note names in two rows, everything on screen")
        },
        FrameScenario(name: "drill-countdown", launchArguments: ["-countdownEnabled", "YES"]) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("counting", after: 0.2, expect: "Countdown number in the control row, about the size of the prompt letter, with the upcoming prompt above a fully visible fretboard")
        },
        comboScenario(name: "combo-small-flame", startingCombo: 1, expect: "Small flame and '2 combo' badge in the header, fretboard not shifted"),
        comboScenario(name: "combo-tier-one-peak", startingCombo: 13, expect: "Small flame upright and centred at the left of its badge with '14 combo' in full, a small speed bar left of it, gap between flame and number, title in full on a paper capsule over the first dusk-blue step of space; the belt tag makes room by showing the belt picture without its name, then Today 1"),
        comboScenario(name: "combo-large-flame", startingCombo: 14, expect: "Large calm flame with '15 combo'"),
        comboScenario(name: "combo-re-energised", startingCombo: 24, expect: "Large flame with '25 combo', upright and centred at the left of its badge exactly as at 15"),
        comboScenario(name: "combo-rainbow", startingCombo: 49, expect: "Rainbow number and an upright, centred flame in its usual colours with '50 combo' in full, a small speed bar left of it, title in full on a paper capsule over a dusk sky whose stars stream outward from behind the fretboard (space at its third step); the belt tag makes room by showing the belt picture without its name, nothing in the header touching"),
        FrameScenario(name: "belt-promotion", fixture: FrameFixtureConfiguration(progress: .nearYellowBelt)) { walker in
            try walker.capture("before", expect: "White belt in the header tag")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("celebration", expect: "Star burst held behind the yellow belt in the header tag, 'Correct!' at the left of the prompt row beside Riff")
            try walker.tapButton("Next", effect: .changesThePicture)
            try walker.capture("after", expect: "Yellow belt in the header tag, celebration gone, drill usable")
        },
        FrameScenario(name: "progress-empty") { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "White belt, a heat map of hollow rings only (every note unseen), and under it one capsule reading Unseen 72, Learning 0, Mastered 0 with their sample dots, a divider, then 'SLOWER', a blue to yellow to orange bar and 'FASTER', all on one line, no stray data")
            try walker.scrollDown(points: coachDrillsPoints)
            try walker.capture("coach", expect: "Riff with a speech bubble inviting the player to see Pro, then Weak spots drill and Dust-off drill cards each with a quiet Pro lock badge and a one-line pitch, nothing clipped")
            try walker.scrollDown(points: coachInsightsPoints)
            try walker.capture("insights", expect: "Mastery card and 'Weekly report and pace' card, both with a Pro lock badge and readable titles over blurred grey bars: empty mastery bars, no number, label or sentence that can be read, because a free player's figures are not drawn at all; the top of a locked 'Totals' card under them")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "A locked 'Totals' card with blurred figures above an empty-state trend, nothing clipped at the bottom")
        },
        FrameScenario(name: "progress-midway", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "A mid-ladder belt with progress to next, heat map dots across all strings coloured by answer speed from orange (about a second) through pale yellow to blue-ish (over two seconds) and sized to match, mastered notes ringed in jade, unseen notes as hollow rings; the legend capsule with the three counts and the slower-to-faster bar")
            try walker.scrollDown(points: partWayDownProgressPoints)
            try walker.capture("part-scrolled", expect: "Lower strings of the heatmap at the top edge, legend fully visible, the Trend panel's title and metric chips on screen")
            try walker.scrollDown(points: coachDrillsPoints - partWayDownProgressPoints)
            try walker.capture("coach", expect: "Riff's invitation and the two locked drill cards with pitches, lock badges quiet, no numbers leaked")
            try walker.scrollDown(points: coachInsightsPoints)
            try walker.capture("insights", expect: "Mastery by string and 'Weekly report and pace' each behind a lock badge, drawn as blurred grey bars with empty mastery bars although this player has practised: no number, label or sentence can be read; the top of a locked 'Totals' card under them")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "Trend chart with every seeded day, as on the free build before, no lock on it, axis labels readable")
        },
        FrameScenario(name: "coach-pro-midway", fixture: FrameFixtureConfiguration(progress: .midway, subscribed: true)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.scrollDown(points: coachDrillsPoints)
            try walker.capture("coach", expect: "Riff's tip naming the weakest string, Weak spots card listing slow notes with a 'Drill weak spots' button, Dust-off card listing stale notes with a 'Dust off these notes' button, no lock badges")
            try walker.scrollDown(points: coachInsightsPoints)
            try walker.capture("insights", expect: "Mastery by string with six sharp rows, counts and reaction times, String/Note switch, 'Weekly report and pace' with this week's notes, days, reaction, newly mastered and a pace line saying when every note will be mastered")
            try walker.tapButton("Note", effect: .selectsTheButton)
            try walker.capture("by-note", expect: "Mastery by note: twelve notes in two columns with bars and counts, card not clipped")
            try walker.scrollToEnd()
            try walker.capture("trend", expect: "The same trend chart a free player sees, covering every stored day")
        },
        FrameScenario(name: "coach-pro-empty", fixture: FrameFixtureConfiguration(subscribed: true)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.scrollDown(points: coachDrillsPoints)
            try walker.capture("coach", expect: "Riff suggesting to start drilling, both drill cards unlocked with a 'nothing yet' sentence and no start button")
            try walker.scrollDown(points: coachInsightsPoints)
            try walker.capture("insights", expect: "Mastery rows at 0 with dashes for reaction, weekly report all zero with 'no earlier week' and a pace line that asks for more practice days")
        },
        FrameScenario(name: "coach-pro-complete", fixture: FrameFixtureConfiguration(progress: .complete, subscribed: true)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "Black belt, every heat map dot ringed in jade (mastered), their fills running from orange through pale yellow to a pale grey-blue with the seeded answer times, the legend under the board ending in 'Slower', a blue-to-orange bar, 'Faster'")
            try walker.scrollDown(points: coachDrillsPoints)
            try walker.capture("coach", expect: "Riff congratulating on full mastery, no weak spots, nothing to dust off")
            try walker.scrollDown(points: coachInsightsPoints)
            try walker.capture("insights", expect: "Every string bar full, weekly report with numbers and a pace line saying every note is mastered")
        },
        FrameScenario(name: "coach-weak-spots-drill", fixture: FrameFixtureConfiguration(progress: .midway, subscribed: true)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.scrollDown(points: coachDrillsPoints)
            try walker.tapButton("Drill weak spots", effect: .shows("Back to Progress"))
            try walker.capture("setup", expect: "Drill tab selected in the rail, title 'Weak spots', a sentence saying how many notes, 'Free practice' and 'Back to Progress' buttons in full, the fretboard showing dots only on those notes, Start button")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A prompt for one of the weak notes, usual drill layout")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "'Correct!' with Riff cheering at the left of the prompt row, Today count 1")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.tapButton("Back to Progress", effect: .hides("Back to Progress"))
            try walker.capture("back", expect: "Back on the Progress page with Progress selected in the rail")
        },
        FrameScenario(name: "coach-dust-off-drill", fixture: FrameFixtureConfiguration(progress: .midway, subscribed: true)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.scrollDown(points: coachDrillsPoints)
            try walker.tapButton("Dust off these notes", effect: .shows("Back to Progress"))
            try walker.capture("setup", expect: "Drill titled 'Dust-off', fretboard dots only on the stale notes, 'Free practice', 'Back to Progress' and Start buttons")
            try walker.tapButton("Free practice", effect: .hides("Back to Progress"))
            try walker.capture("free-practice", expect: "The ordinary drill setup again: quest strip, string and note pickers, title 'Fretboard Drill'")
        },
        FrameScenario(name: "coach-paywall", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.scrollDown(points: coachDrillsPoints)
            try walker.tapButton("Weak spots drill", effect: .shows("Restore purchases"))
            try walker.capture("paywall", expect: "Golden Riff in the crown and star shades beside the Pro title, five benefits (Weak spots drill, Dust-off drill, Mastery by string and note, Weekly report and pace, Pro looks), monthly and yearly price buttons, Restore purchases, Terms and Privacy links, simulated-purchase note, close button, nothing clipped")
            try walker.tapButton("Monthly", effect: .hides("Restore purchases"))
            try walker.capture("after-purchase", expect: "Paywall gone, the Coach cards unlocked with start buttons, no lock badges")
        },
        FrameScenario(name: "tuner", fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.capture("idle", expect: "Dial with tuning fork and hint, Start button, no debug readouts")
            try walker.tapButton("Start", effect: .shows("Stop"))
            try walker.capture("listening", expect: "Dial shows A2 near 110 Hz, needle centred in jade with 'In tune', input-level ring partly filled, Stop button")
        },
        tunerScenario(name: "tuner-flat", pitch: flatA2, expect: "A2 with the needle left of centre and '18 cents flat', all inside the dial"),
        tunerScenario(name: "tuner-sharp", pitch: sharpA2, expect: "A2 with the needle right of centre and '22 cents sharp', all inside the dial"),
        FrameScenario(name: "tuner-mic-denied", fixture: FrameFixtureConfiguration(microphone: .denied)) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("Open Settings"))
            try walker.capture("notice", expect: "Microphone access notice with a way to Settings, fully on screen")
        },
        FrameScenario(name: "drill-mic", mode: .instrument, fixture: FrameFixtureConfiguration(pitches: [inTuneA2])) { walker in
            try walker.capture("setup", expect: "Mic-mode setup: the touch-mode layout plus a round outlined ear button (hands-free, off) between the quest strip and the pickers, 'STRINGS Low E' and 'NOTE All notes' in full, nothing truncated")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.skipUntilPromptIsNot(semitone: semitoneOfA)
            try walker.capture("heard-wrong-note", expect: "Prompt for a note other than A, 'Detected A2', miss marker where A sits on the asked string")
        },
        FrameScenario(name: "drill-mic-name-note", mode: .instrument, fixture: FrameFixtureConfiguration(nameNoteOnly: true)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "'Name this note' with one marker on the fretboard and no note letter revealed")
        },
        FrameScenario(name: "drill-mic-denied", mode: .instrument, fixture: FrameFixtureConfiguration(microphone: .denied)) { walker in
            try walker.tapButton("Start", effect: .shows("Open Settings"))
            try walker.capture("notice", expect: "Microphone access notice on the drill screen, fully on screen")
        },
        FrameScenario(name: "settings") { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("top", expect: "Seven icons in the nav rail, all on screen, instrument tiles with sprites (guitar included) and the first options, labels not truncated")
            try walker.scrollDown(points: 260)
            try walker.capture("middle", expect: "The middle of Settings: the 'Path session goal' row with its choices, then directly the Game panel starting with Countdown (no separate 'Space mode' row of choices any more), labels in full, nothing hidden under the nav rail")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "The end of Settings down to the Pro row: the 'Speech rate' row of the Hands-free panel with Normal selected, the Advanced row under 'More', and a 'Practice reminder' panel whose 'Daily reminder' switch is off and shows no time, nothing hidden under the nav rail")
            try walker.turnOnSwitch("Left-handed")
            try walker.capture("left-handed", expect: "The 'Left-handed' row of the Game panel, just under the tail of the 'Play notes on tap' row, its switch on, its caption on one line; under it the 'Space mode' row that ends the panel, switched on; then the Hands-free panel, its switch off and greyed with the line saying hands-free needs the microphone, the Speech rate row and the Advanced row")
            try walker.scrollToEnd()
            try walker.tapSwitch("Daily reminder", effect: .changesThePicture)
            try walker.scrollToEnd()
            try walker.capture("reminder-on", expect: "'Daily reminder' switch on, a 'Remind me at' row under it with a time of 7:00 PM, no permission notice, Pro row still at the end, nothing cut off")
        },
        FrameScenario(name: "settings-tap-sound") { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.scrollDown(points: 415)
            try walker.capture("on", expect: "The whole Game panel with four rows in this order: Countdown, Touch mode (on), 'Play notes on tap' and Left-handed. 'Play notes on tap' has its switch on and the caption 'A right tap in touch mode sounds its note' on one line, dividers between all four rows, nothing clipped")
            try walker.tapSwitch("Play notes on tap", effect: .changesThePicture)
            try walker.capture("off", expect: "The same Game panel with the 'Play notes on tap' switch off and grey; Touch mode still on, every other row unchanged")
        },
        FrameScenario(name: "settings-reminder-denied", fixture: FrameFixtureConfiguration(habit: FrameFixtureConfiguration.Habit(notificationsDenied: true))) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.scrollToEnd()
            try walker.tapSwitch("Daily reminder", effect: .shows("Open Settings"))
            try walker.scrollToEnd()
            try walker.capture("notice", expect: "'Daily reminder' switch still off, under it a sentence saying notifications are turned off with an 'Open Settings' button in full, no time row, Pro row at the end")
        },
        FrameScenario(name: "progress-pro", fixture: FrameFixtureConfiguration(progress: .midway, subscribed: true)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.scrollToEnd()
            try walker.capture("totals", expect: "A 'Totals' card above the Trend panel with five sharp figures in one row: time practised 5 h 7 min, right 1840, wrong 212, success rate 90%, average time 1.70 s, no lock badge, nothing truncated")
        },
        FrameScenario(name: "progress-free", fixture: FrameFixtureConfiguration(progress: .midway)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.scrollToEnd()
            try walker.capture("totals-locked", expect: "The 'Totals' card above the Trend panel with a quiet Pro lock badge beside its title and five blurred grey bars where its figures would be: no number and no label can be read, because a free player's figures are not drawn at all")
        },
        FrameScenario(name: "drill-left-handed", fixture: FrameFixtureConfiguration(leftHanded: true)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Mirrored fretboard: the thick nut at the right edge, the double octave inlay near the left edge, single inlays between; low string still at the bottom and the asked string glowing across the whole width")
            try walker.tapWrongFret()
            try walker.capture("wrong-tap", expect: "A miss-coloured marker on the asked string at a fret other than the one the correct frame marks, nut still at the right edge")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Accent marker with the note letter on the asked string, counted from the nut at the right edge, 'Correct!' in the prompt row above the board")
        },
        FrameScenario(name: "progress-left-handed", fixture: FrameFixtureConfiguration(progress: .midway, leftHanded: true)) { walker in
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("top", expect: "Heatmap on a mirrored neck: nut at the right edge, octave inlays near the left edge, pace-coloured dots on all six strings, mastered ones ringed in jade")
        },
        FrameScenario(
            name: "banjo-left-handed",
            fixture: FrameFixtureConfiguration(leftHanded: true),
            launchArguments: ["-audio_listen_selected_instrument", "banjo"],
            instrument: .banjo
        ) { walker in
            try walker.capture("setup", expect: "Five-string mirrored neck with the nut at the right edge; the fifth string runs from the left edge and stops at the fifth fret wire, short of the nut")
        },
        instrumentScenario(.bass, setupExpect: "Four-string fretboard filling the same panel, bass string names in the picker"),
        instrumentScenario(.ukulele, setupExpect: "Four-string fretboard, string picker showing C as the lowest string"),
        instrumentScenario(.banjo, setupExpect: "Five strings, the fifth drawn only from the fifth fret onward, picker showing Low D"),
        instrumentScenario(.mandolin, setupExpect: "Four-string fretboard, string picker showing G"),
        FrameScenario(
            name: "banjo-short-string",
            fixture: FrameFixtureConfiguration(progress: .midway),
            launchArguments: ["-audio_listen_selected_instrument", "banjo"],
            instrument: .banjo
        ) { walker in
            try walker.tapButton("Strings", effect: .shows("Several strings"))
            try walker.tapButton("High G", effect: .hides("Several strings"))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Prompt on string 5 with only the short string glowing from the fifth fret")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Marker at or beyond the fifth fret on the short string, 'Correct!'")
        },
        FrameScenario(name: "solfege-drill", launchArguments: solfegeArguments) { walker in
            try walker.capture("setup", expect: "String chip reads 'Low mi', note chip 'All notes'")
            try walker.tapButton("Note", effect: .shows("All notes"))
            try walker.capture("note-chooser", expect: "Twelve solfège names in two rows, 'sol#' not truncated")
            try walker.tapButton("All notes", effect: .hides("All notes"))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Prompt note in solfège followed by 'on string 6'")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Marker label in solfège fits inside the marker")
        },
        FrameScenario(name: "solfege-tuner", fixture: FrameFixtureConfiguration(pitches: [inTuneA2]), launchArguments: solfegeArguments) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("Stop"))
            try walker.capture("listening", expect: "Dial shows 'la2' at 110 Hz, in tune")
        },
        FrameScenario(name: "solfege-settings", launchArguments: solfegeArguments) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("top", expect: "Note names section with 'do ré mi' selected, above the Game options")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "The end of Settings reachable after scrolling: Speech rate, the Advanced row, the Daily reminder switch and the Pro row, nothing cut off at the bottom")
        },
        FrameScenario(name: "settings-fret-range", launchArguments: upperHalfFretsArguments) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("top", expect: "Frets to drill section with three choices, '6–11' selected, no 'Limit targets' switch left")
            try walker.scrollToEnd()
            try walker.capture("scrolled", expect: "The end of Settings: Speech rate, the Advanced row, the Daily reminder switch and the Pro row, nothing cut off")
        },
        FrameScenario(name: "drill-fret-range", launchArguments: upperHalfFretsArguments) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Correct marker sits between frets 6 and 11")
        },
        FrameScenario(name: "drill-next-preview", fixture: FrameFixtureConfiguration(startingCombo: previewStreak)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Small 'Next' label with a note and string at the right of the prompt row, not touching the prompt or the header")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "'Next' preview still showing beside the answered prompt")
        },
        FrameScenario(name: "drill-sparks", fixture: FrameFixtureConfiguration(startingCombo: sparksCombo)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Free practice at a 7 combo: about fifteen small gold four-point stars peeking out from behind the fretboard's edge on all four sides, held still, none on the board itself, none touching the prompt, the 'Next' preview, the header or the buttons")
        },
        FrameScenario(
            name: "sprint",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingCombo: sprintRunningCombo,
                startingFastAnswers: sprintRunningCombo,
                startingTab: .path,
                sprint: FrameFixtureConfiguration.Sprint(secondsLeft: 42, correctCount: 2, best: 8)
            )
        ) { walker in
            try walker.capture("path", expect: "Stage 3 card, 'Low E string' with chips A and B, 'Best 8' and three stars, the first filled amber and two outlines, at the right of its title; on the map only stage 3's stop carries a filled star, every other stop three outlines; session card with 'Start session' and a quiet 'Sprint' button side by side, both labels in full")
            try walker.tapButton("Sprint", effect: .shows("Continue"))
            try walker.tapButton("Continue", effect: .shows("End"))
            try walker.capture("running", expect: "Title 'Sprint', a pill with a stopwatch '0:42' and '2 / 15', no combo badge, a small speed bar in the header between the pill and the belt tag, filled three quarters in green, nothing under the header but the prompt, a prompt for a stage 3 note, Skip and End only (no Next), nothing overlapping")
            for _ in sprintRunningCombo..<blazingCombo {
                try walker.tapCorrectFretMovingStraightOn()
            }
            try walker.capture("blazing", expect: "Pill '0:42' and '9 / 15', the small speed bar in the header full in a rainbow with a few small stars held still on its edges, clear of the pill and the belt tag, the next prompt already showing with no 'Correct!' hold")
            try walker.tapButton("End", effect: .shows("Again"))
            try walker.capture("new-best", expect: "The player tapped End: header pill '0:00' in the accent colour and '9 / 15', no speed bar, result card: Riff cheering, 'Sprint ended', a large 9 'right answers' on one line, a row of three stars under the heading with the first filled amber, 'New best for this stage' in jade with a trophy, '10 for two stars, 15 for all 3', 'Again' and 'Back to the Path' buttons in full, no fretboard")
            try walker.tapButton("Again", effect: .shows("Continue"))
            try walker.tapButton("Continue", effect: .shows("End"))
            try walker.tapButton("End", effect: .shows("Again"))
            try walker.capture("result", expect: "Header pill '0:00' and '2 / 15', result card headed 'Sprint ended' with 2 'right answers', one filled star and two outlines (the stage's best, 9, still earns one), 'Best for this stage: 9' in a quiet colour, '10 for two stars, 15 for all 3', both buttons")
            try walker.tapButton("Back to the Path", effect: .shows("Start session"))
            try walker.capture("path-after", expect: "Path selected. The sprint's right answers taught stage 3, so the trail reads 3 of 24 stages; only stage 3's stop carries a filled star, every other stop three outlines; Riff stands at stage 4, and the stage 4 card, 'Low E string' with chips C D E, shows three star outlines and no 'Best', since only stage 3 was ever sprinted")
            try walker.tapButton("Stage 3", effect: .changesThePicture)
            try walker.capture("path-after-sprinted-stage", expect: "Stage 3 selected on the map, its card headed 'Low E string' with 'Best 9' and one filled star of three, the best the sprint just set, above 'Free play' and 'All unlocked'")
        },
        FrameScenario(
            name: "sprint-target",
            fixture: FrameFixtureConfiguration(
                progress: .pathStarted,
                startingTab: .path,
                sprint: FrameFixtureConfiguration.Sprint(secondsLeft: 0, correctCount: 16, best: 12)
            )
        ) { walker in
            try walker.tapButton("Sprint", effect: .shows("Again"))
            try walker.capture("reached", expect: "A sprint whose minute ran out: header pill '0:00' in the accent colour and '16 / 15' in jade with a tick, no speed bar, result card headed 'Time is up' with 16 'right answers', three filled amber stars under the heading, 'New best for this stage' and 'Target of 15 reached' both in jade, 'Again' and 'Back to the Path'")
        },
        FrameScenario(name: "sprint-first", fixture: FrameFixtureConfiguration(startingTab: .path)) { walker in
            try walker.tapButton("Sprint", effect: .shows("Start"))
            try walker.capture("setup", expect: "Title 'Sprint', pill '1:00' and '0 / 15', no speed bar before the sprint starts, a sentence naming stage 1, 60 seconds, the target of 15 and that a miss costs only time, in full beside 'Free practice' and 'Back to the Path', dots on the stage's notes, Start button")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "The first prompt at once with no countdown, pill still '1:00' and '0 / 15', a small empty speed bar in the header between the pill and the belt tag, tap hint, Skip and End")
            try walker.tapWrongFret()
            try walker.capture("wrong-tap", expect: "A miss marker on the tapped fret, count still '0 / 15', the same prompt")
            try walker.tapButton("End", effect: .shows("Again"))
            try walker.capture("ended-early", expect: "The player tapped End straight away: header pill '0:00' and '0 / 15', result card headed 'Sprint ended' (not 'Time is up') with 0, three star outlines and none filled, 'Best for this stage: 0', '5 for one star, 15 for all 3'")
        },
        FrameScenario(name: "sprint-mic", mode: .instrument, fixture: FrameFixtureConfiguration(startingTab: .path)) { walker in
            try walker.tapButton("Sprint", effect: .shows("Start"))
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A sprint in microphone mode: pill '1:00' and '0 / 15', a small empty speed bar in the header, a prompt, waveform with 'Detected —', Skip and End")
        },
        FrameScenario(
            name: "first-launch",
            fixture: FrameFixtureConfiguration(startingTab: nil, path: FrameFixtureConfiguration.PathOptions(unseenLessons: true))
        ) { walker in
            try walker.capture("path", expect: "After the welcome choice a new player lands on the Path: Path selected first in the rail, '0 of 24 stages', a trail of stage signposts with Riff standing at stage 1, three star outlines under every stop, a fifth stop on a large amber sunburst badge named 'Boss' with a crown, the Trail and Neck buttons in a narrow panel at the right end of the map with Trail filled, a 'Free practice' button in the header, and under the map Riff's reason card across the whole row: 'Why stage 1 comes now · Open strings', 'Every other note is counted from these six.', two sentences on why it matters, 'Good time to learn: open chords E, A, D, Em, Am' and a 'Got it' button under Riff, the card ending above the bottom of the screen")
        },
        FrameScenario(name: "path-first-session", fixture: FrameFixtureConfiguration(startingTab: .path)) { walker in
            try walker.capture("map", expect: "The trail at the start: 0 of 24 stages done, a 'Root strings' label over the first stops, Riff at stage 1 which carries the 'current' signpost, later stages locked, three star outlines under every stop and each stop's name and learned count on one line ('Open strings 0/6', then 'Low E' three times), the fifth stop on a clearly larger sunburst badge, named 'Boss' with a crown and '0/7'; the stage card 'Stage 1 · Root strings', 'Open strings', the line 'Every other note is counted from these six.' on one line, six chips E A D G B E on one row, a 'Free play' button with lines beside it saying to learn 5 or sprint 15 to finish, bonus 5 for one star, a small 'Why it matters' link with a book at the top right, both cards ending above the bottom of the screen, nothing clipped, no Pro lock anywhere")
            try walker.tapButton("Start session", effect: .shows("Start"))
            try walker.capture("setup", expect: "Drill selected in the rail, title 'Session' with a '0 / 30' session tag in the header, a sentence saying which stage and how many notes are new, 'Free practice' and 'Back to the Path' in full, dots only on the session's notes, Start button")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "A prompt for one of the session's notes, an open string")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "'Correct!', session tag '1 / 30', Today count 1")
            try walker.tapButton("End", effect: .shows("Continue"))
            try walker.capture("ended", expect: "The start button now reads 'Continue', session tag still '1 / 30'")
            try walker.tapButton("Back to the Path", effect: .shows("Restart"))
            try walker.capture("under-way", expect: "Path selected in the rail, session card titled 'Session under way' with '1 of 30 notes right so far', 'Continue' and 'Restart' buttons side by side, labels in full; the stage 1 card with its one-line reason and six chips still ending above the bottom of the screen")
        },
        FrameScenario(name: "path-started", fixture: FrameFixtureConfiguration(progress: .pathStarted, startingTab: .path)) { walker in
            try walker.capture("map", expect: "2 stages done with 'done' signposts, Riff standing at stage 3, the stage card for stage 3, 'Low E string', with the line 'Fret 5 matches the next open string: check it by ear.', chips A and B with A part-learned, a 'Free play' button and lines beside it saying to learn 2 or sprint 15 to finish, bonus 5 for one star, all above the bottom of the card, a small 'Why it matters' link at the card's top right, session card listing new notes, notes from this stage and reviews above 'Start session' and 'Sprint', the stage card with three star outlines and no other tag at the right of its title")
            try walker.tapButton("Stage 1", effect: .changesThePicture)
            try walker.capture("done-stage", expect: "Stage 1 selected, 'Open strings', its six notes all learned, its one-line reason, 'Free play' and 'All unlocked' buttons side by side, both in full, a small 'Why it matters' link at the top right, the card ending above the bottom of the screen")
            try walker.tapButton("Stage 5", effect: .changesThePicture)
            try walker.capture("locked-stage", expect: "The locked stage 5 boss's card: 'Boss', its one-line reason, 'String 6 naturals, mixed.', saying it 'Opens when stage 4 is finished.' (the stage just before the boss), and that scoring 15 in its sprint tests out of it now, all above the bottom of the screen; the session card's quiet button now reads 'Test out' beside 'Start session', both labels in full")
        },
        FrameScenario(name: "path-ahead", fixture: FrameFixtureConfiguration(progress: .pathAhead, startingTab: .path)) { walker in
            try walker.capture("map", expect: "Stages 1 and 3 done (stage 3 through free practice), Riff standing at stage 4 and never behind a finished stage, stage 2 carrying the 'current' signpost that today's session teaches with '1/3', stage 4 open with '1/3', the 'Boss' stop fifth on its sunburst badge, locked")
            try walker.tapButton("Stage 4", effect: .changesThePicture)
            try walker.capture("open-stage", expect: "Stage 4 card titled 'Low E string' with chips C D E, E learned, the line 'B to C is the second one-fret step; fret 12 is E again.', a 'Free play' button with lines beside it saying that Riff comes back after stage 2 and to learn 3 or sprint 15 to finish; a small 'Why it matters' link at its top right; nothing below the bottom of the screen")
        },
        FrameScenario(
            name: "path-session-goal",
            fixture: FrameFixtureConfiguration(progress: .pathStarted, startingSessionCount: sessionGoal - 1, startingTab: .path)
        ) { walker in
            try walker.tapButton("Start session", effect: .shows("Continue"))
            try walker.capture("one-to-go", expect: "Session tag '29 / 30' in the header, start button reading 'Continue'")
            try walker.tapButton("Continue", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("goal-reached", expect: "A capsule saying the session goal of 30 notes is reached and the player can keep going, in full on a jade pill of at most two lines beside Riff and the check sticker at the left of the prompt row (the pill stands where 'Correct!' and the time would), clear of the prompt, session tag '30 / 30' in jade with a tick")
            try walker.tapButton("Next", effect: .changesThePicture)
            try walker.capture("past-goal", expect: "A new prompt: play goes on after the goal, the announcement gone, tag still ticked")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("counting-on", expect: "Session tag '31 / 30' with its tick, no second announcement")
            try walker.tapButton("End", effect: .shows("Continue"))
            try walker.capture("ended", expect: "'Continue' rather than 'Start', tag '31 / 30': the count was not reset")
            try walker.tapButton("Path", effect: .selectsTheButton)
            try walker.capture("path", expect: "Session card titled 'Session goal reached' with '31 notes right, goal of 30 reached', 'Continue' and 'Restart' buttons side by side, labels in full")
            try walker.tapButton("Continue", effect: .shows("Back to the Path"))
            try walker.tapButton("Free practice", effect: .hides("Back to the Path"))
            try walker.capture("free-practice", expect: "One tap from the session to free practice: quest strip and pickers back, no session tag, Today count 2")
        },
        FrameScenario(name: "path-session-sixty", fixture: FrameFixtureConfiguration(startingTab: .path, sessionGoal: 60)) { walker in
            try walker.capture("map", expect: "Session card naming a goal of 60 right answers")
            try walker.tapButton("Start session", effect: .shows("Start"))
            try walker.capture("setup", expect: "Session tag '0 / 15'")
        },
        FrameScenario(name: "path-finished", fixture: FrameFixtureConfiguration(progress: .complete, startingTab: .path)) { walker in
            try walker.capture("map", expect: "The trail finished: 24 of 24 stages done, Riff cheering at the last stop, a 'Boss' on its sunburst badge under a 'Whole neck' label with '72/72', the badge not touching the label, star outlines under every stop, the stage card 'Stage 24 · Whole neck' titled 'Final boss' with the line 'The last step is speed: one note, six strings, in time.', 'Free play' and 'All unlocked' buttons side by side, session card saying nothing is due with Start session dimmed and Free practice in the header; the page as wide as the screen, rail in its usual place")
        },
        FrameScenario(
            name: "path-finished-solfege",
            fixture: FrameFixtureConfiguration(progress: .complete, startingTab: .path),
            launchArguments: solfegeArguments
        ) { walker in
            try walker.tapButton("Stage 11", effect: .changesThePicture)
            try walker.capture("map", expect: "The finished Path with do ré mi names: stage 11, the lowest string's five sharp notes fa# sol# la# do# ré# on one row of smaller chips, each name in full, inside the stage card above 'Free play' and 'All unlocked', the card ending above the bottom of the screen like the session card beside it, nothing wider than the screen")
            try walker.tapButton("Stage 4", effect: .changesThePicture)
            try walker.capture("reason-in-solfege", expect: "Stage 4's card with chips do ré mi and its one-line reason naming the notes the same way: 'si to do is the second one-fret step; fret 12 is mi again.'")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("fuller-reason-in-solfege", expect: "The fuller reason for stage 4 across the row, note names in do ré mi where a note is meant and chord names left as written ('E-shape barre chord'), ending above the bottom of the screen")
        },
        FrameScenario(
            name: "path-bass",
            fixture: FrameFixtureConfiguration(startingTab: .path),
            launchArguments: ["-audio_listen_selected_instrument", "bass"],
            instrument: .bass
        ) { walker in
            try walker.capture("map", expect: "The bass's own trail of 24 stages under 'Open position', starting on its lowest string ('E 0/3', then 'A 0/3'), a 'Boss' stop on its sunburst badge third after those two strings, header naming Bass; the stage 1 card 'E string' with chips E F G and the line 'The lowest roots first: most bass lines sit down here.', a small 'Why it matters' link with a book at the card's top right")
            try walker.tapButton("Why it matters", effect: .shows("Got it"))
            try walker.capture("reason", expect: "Riff's reason card across the whole row under the bass's trail: 'Why stage 1 comes now · E string', the line 'The lowest roots first: most bass lines sit down here.' in bold, then 'A bass line usually plays the root of the chord on beat one. E, F and G are the lowest natural notes on the bass, so E, F and G chords get their deepest root here.', no 'Good time to learn' line, 'Got it' under Riff, the card ending above the bottom of the screen")
            try walker.tapButton("Got it", effect: .shows("Why it matters"))
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The bass's four-string neck: E, F and G at frets 0, 1 and 3 of the lowest string as dark named dots inside accent outlines, fog elsewhere, eight boss pills in two columns of four under 'Bosses', every pill inside the panel")
        },
        FrameScenario(name: "collection-empty") { walker in
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.capture("shelf", expect: "Collection selected in the rail, Shelf/Riff/Looks switch, a belt rack with only the white belt earned and each belt naming Riff's outfit, the first wooden shelf of grey trophies each with progress and the marker or flame it unlocks")
            try walker.scrollDown(points: shelfEndPoints)
            try walker.capture("shelf-scrolled", expect: "The last shelf, 'Notes and strings mastered', with titles and goals; the trophies that once opened boards (one string, four strings) name no look now, the others name their marker, nothing clipped at the bottom")
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.capture("riff", expect: "Plain orange Riff at the left, under him the nest with 0 golden feathers saying when they start and the nearest far goal with a progress bar, a count and its outfit named in full; quest strip with the one-sentence rule beside it; wardrobe tiles: Orange in use, others locked naming their source (Gift n, a belt, a far goal, or Pro)")
            try walker.scrollDown(points: wardrobeEndPoints)
            try walker.capture("far-goals", expect: "Near the end of the page: the Neck row and the far goals in two columns (notes, days, black belts, Path, golden feathers), each with a bar, a count and the outfit it brings, no label cut short")
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "Three groups Fretboard, Markers, Flame; beside the Fretboard heading one line in full saying boards open with Path stars counted on every instrument, 'You have 0' and that Pro adds one, and beside Markers 'Markers come with trophies.'; defaults in use; the six star boards locked, each reading '0 / 5 stars', '0 / 12 stars' and so on over 'on the Path' in full; markers and flames locked; Midnight and Golden showing a quiet Pro lock")
        },
        FrameScenario(name: "collection-part-earned", fixture: FrameFixtureConfiguration(progress: .midway, collection: .partEarned), launchArguments: dressedArguments) { walker in
            try walker.capture("drill", expect: "Daily-quest strip with two of three rings filled, Today count 12, teal Riff not yet visible")
            try walker.tapButton("Daily quests", effect: .shows("Close quests"))
            try walker.capture("quests", expect: "Quest panel under the strip with the three quests side by side, two ticked, Warm-up at 12 / 20, a line about the next gift and a close button; the panel covers neither the nav rail nor the Start button")
            try walker.tapButton("Close quests", effect: .hides("Close quests"))
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.capture("shelf", expect: "Belts up to green earned on the rack, several trophies of the first shelves earned and in colour")
            try walker.scrollDown(points: shelfEndPoints)
            try walker.capture("shelf-scrolled", expect: "The last shelf with what the seeded progress has mastered")
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.capture("riff", expect: "Teal Riff wearing headphones and round specs; Teal and Headphones tiles 'In use', earned ones 'Yours', locked tiles naming their source in full")
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "Markers and flames whose trophies are earned are unlocked, the rest locked naming their trophy; every star board is locked at 0 stars, Walnut included, because this player started after boards moved to stars")
        },
        FrameScenario(name: "collection-all-earned", fixture: FrameFixtureConfiguration(progress: .complete, collection: .allEarned, ownsBoardsThroughTrophies: true)) { walker in
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.capture("shelf", expect: "Every belt on the rack, every trophy in colour, no celebration burst")
            try walker.scrollDown(points: shelfEndPoints)
            try walker.capture("shelf-scrolled", expect: "The last shelf, all earned")
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.capture("riff", expect: "All twelve gift outfits and belt outfits unlocked; Golden feathers and Crown show a quiet Pro lock; far-goal outfits locked naming their goal")
            try walker.scrollDown(points: wardrobeEndPoints)
            try walker.capture("riff-scrolled", expect: "Near the end of the Riff page: Neck row and the far goals, labels in full")
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "Everything unlocked except Midnight board and Golden flame: the six boards read 'Yours' although the Fretboard line says 'You have 0', because this player owned them through trophies before boards moved to stars")
            try walker.tapButton("Midnight board", effect: .shows("Restore purchases"))
            try walker.capture("paywall", expect: "The Pro paywall opened from a locked look")
        },
        FrameScenario(name: "collection-pro", fixture: FrameFixtureConfiguration(progress: .complete, collection: .allEarned, subscribed: true, ownsBoardsThroughTrophies: true), launchArguments: proLookArguments) { walker in
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.capture("riff", expect: "Golden Riff wearing the crown and star shades, no Pro locks")
            try walker.tapButton("Top hat", effect: .changesThePicture)
            try walker.capture("riff-changed", expect: "Riff now wears the top hat, Top hat tile 'In use'")
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "Midnight board and Golden flame in use, no locks")
        },
        FrameScenario(name: "collection-new-unlocks", fixture: FrameFixtureConfiguration(progress: .midway, collection: .partEarned, unseenUnlocks: true)) { walker in
            try walker.capture("drill", expect: "A small accent dot on the Collection icon in the nav rail")
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.capture("shelf", expect: "Dots on the Riff and Looks chips of the switch, a held star burst behind each trophy not yet celebrated")
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.capture("riff", expect: "'New' tags on the unlocked outfits, not covering their names")
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "'New' tags on unlocked looks; the Riff chip no longer has a dot")
            try walker.tapButton("Shelf", effect: .selectsTheButton)
            try walker.capture("shelf-again", expect: "The trophies are celebrated only once: no bursts on the second visit")
        },
        FrameScenario(name: "collection-veteran", fixture: FrameFixtureConfiguration(progress: .complete, collection: .veteran), launchArguments: farGoalOutfitArguments) { walker in
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.capture("riff", expect: "Emerald Riff in the wizard hat and medal, the nest showing 63 golden feathers, the nearest far goal (3 black belts, 2 / 3) with its bar part-filled")
            try walker.scrollDown(points: wardrobeEndPoints)
            try walker.capture("far-goals", expect: "Far goals: 10,000 and 25,000 notes, 200 days, 2 black belts, Path finished and 50 golden feathers marked 'Reached' in jade; 50,000 notes, 365 days, 3 black belts and 200 golden feathers still counting")
            try walker.tapButton("Drill", effect: .selectsTheButton)
            try walker.tapButton("Daily quests", effect: .shows("Close quests"))
            try walker.capture("quests", expect: "The gift line now promises a golden feather for the nest: gifts never run out")
        },
        FrameScenario(name: "trophy-earned", fixture: FrameFixtureConfiguration(collection: .trophyReady)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("announced", expect: "'Trophy earned: First notes' on a jade pill in full beside Riff and the check sticker at the left of the prompt row, clear of the prompt, Today count 10, an accent dot on the Collection icon")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.scrollDown(points: notesPlayedShelfPoints)
            try walker.capture("shelf", expect: "The 'First notes' trophy in colour on the Notes played shelf with a small star burst held behind it, naming Jade markers")
            try walker.tapButton("Looks", effect: .selectsTheButton)
            try walker.capture("looks", expect: "Jade markers unlocked with a 'New' tag")
            try walker.tapButton("Jade markers", effect: .changesThePicture)
            try walker.capture("chosen", expect: "Jade markers 'In use'")
            try walker.tapButton("Drill", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("in-the-drill", expect: "The correct marker on the fretboard is jade")
        },
        FrameScenario(name: "gift-opened", fixture: FrameFixtureConfiguration(collection: .giftReady)) { walker in
            try walker.capture("drill", expect: "Quest strip with two rings done and the third nearly full, gift at 2/3, Today count 19")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("announced", expect: "'Gift for Riff: Teal feathers' on a jade pill in full beside Riff and the check sticker at the left of the prompt row, clear of the prompt, Today count 20")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.capture("ended", expect: "Quest strip with three rings ticked and the gift back at 0/3")
            try walker.tapButton("Collection", effect: .selectsTheButton)
            try walker.tapButton("Riff", effect: .selectsTheButton)
            try walker.capture("riff", expect: "A banner saying a gift was opened with Teal feathers inside and a 'Wear it' button, Teal feathers tile tagged 'New'")
            try walker.tapButton("Wear Teal feathers", effect: .hides("Wear Teal feathers"))
            try walker.capture("worn", expect: "Riff is teal, the Teal tile 'In use', the banner gone")
        },
        FrameScenario(name: "drill-quest-done", fixture: FrameFixtureConfiguration(startingCombo: questCombo - 1)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "'Quest done: On a roll' on a jade pill in full beside the check sticker at the left of the prompt row, not overlapping Riff or the prompt; nothing new in the bottom row")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.capture("ended", expect: "Quest strip shows one ring filled")
        },
        FrameScenario(name: "drill-looks-pro", fixture: FrameFixtureConfiguration(progress: .complete, collection: .allEarned, subscribed: true, startingCombo: 14), launchArguments: proLookArguments) { walker in
            try walker.capture("setup", expect: "Midnight fretboard, legible strings and fret markers")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Golden Riff with crown and star shades at the left end of the prompt row, small and not touching the prompt or the header")
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Slate marker with a readable note letter, large golden flame with '15 combo'")
        },
        FrameScenario(name: "drill-looks-earned", fixture: FrameFixtureConfiguration(collection: .partEarned, startingCombo: 1, ownsBoardsThroughTrophies: true), launchArguments: earnedLookArguments) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Walnut fretboard (kept from the 500 notes trophy, with no Path stars), jade marker, small blue flame with '2 combo'")
        },
        FrameScenario(name: "drill-looks-locked-choice", launchArguments: proLookArguments) { walker in
            try walker.capture("setup", expect: "A free player with stored Pro choices sees the default rosewood board")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.capture("prompt", expect: "Plain orange Riff, no crown")
        },
        FrameScenario(name: "welcome-dressed", fixture: FrameFixtureConfiguration(collection: .partEarned), launchArguments: dressedArguments, staysOnWelcome: true) { walker in
            try walker.capture("first-launch", expect: "Teal Riff wearing headphones and specs on the welcome screen")
        },
        FrameScenario(name: "settings-pro") { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.scrollToEnd()
            try walker.capture("free", expect: "Pro section at the end with Riff, a one-line description and a 'See what Pro adds' button, nothing cut off")
            try walker.tapButton("See what Pro adds", effect: .shows("Restore purchases"))
            try walker.capture("paywall", expect: "The Pro paywall opened from Settings")
            try walker.tapButton("Yearly", effect: .hides("Restore purchases"))
            try walker.capture("active", expect: "'Pro is active', 'Simulated purchase (debug build)' and a clearly marked 'Debug: cancel simulated Pro' button")
            try walker.tapButton("Debug: cancel simulated Pro", effect: .shows("See what Pro adds"))
            try walker.capture("cancelled", expect: "Back to the free row with 'See what Pro adds'")
        },
        FrameScenario(name: "settings-instruments", launchArguments: ["-audio_listen_selected_instrument", "banjo"]) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.capture("banjo-selected", expect: "Five instrument tiles each with its sprite and name, Banjo selected, nothing truncated")
        },
        FrameScenario(name: "settings-advanced", fixture: FrameFixtureConfiguration(tuning: dropD, customTuning: openCTuning)) { walker in
            try walker.tapButton("Settings", effect: .selectsTheButton)
            try walker.scrollToEnd()
            try walker.capture("row", expect: "An 'Advanced' row under a 'More' heading, above the Pro row, reading 'Tuning: Drop D' with a chevron, nothing cut off")
            try walker.tapButton("Advanced", effect: .shows("Add tuning"))
            try walker.capture("tunings", expect: "Full-screen 'Advanced' page with 'Add tuning' and 'Done' in the header, 'Guitar tuning' heading, eight tunings in two columns (Standard, Drop D, D standard, DADGAD, Open G, Open D, Half step down, and the custom 'C G C G C E') each with its open notes from the lowest string, a check mark on Drop D only, a bin only on the custom tuning, names not truncated, the sentence about each tuning keeping its own progress in full at the right of the heading")
            try walker.tapButton("Add tuning", effect: .shows("Save tuning"))
            try walker.capture("editor", expect: "'New tuning' with Cancel and a disabled 'Save tuning', six string panels from string 6 at the left to string 1, each with plus, the note with its octave (E2 A2 D3 G3 B3 E4), 'standard' and minus, and a line saying it is already in the list as Standard")
            try walker.tapButton("Lower string 6", effect: .changesThePicture)
            try walker.capture("editor-changed", expect: "String 6 reads D#2 with '-1' in the accent colour, the other strings unchanged, 'Save tuning' enabled, the line now gives the one-octave rule")
            try walker.tapButton("Save tuning", effect: .shows("Add tuning"))
            try walker.capture("added", expect: "Back on the tuning list with nine tunings, the new 'D# A D G B E' checked and carrying a bin, Drop D no longer checked, all nine rows whole and the sentence 'Each tuning keeps its own progress, belt and Path. Switching resets nothing.' in full on the heading's line")
            try walker.tapButton("Delete D# A D G B E", effect: .hides("Delete D# A D G B E"))
            try walker.capture("deleted", expect: "Eight tunings again, the deleted one gone, the check mark back on Standard")
            try walker.tapButton("Done", effect: .hides("Add tuning"))
            try walker.capture("closed", expect: "Settings again, scrolled to the end, the Advanced row now reading 'Tuning: Standard'")
        },
        FrameScenario(name: "drill-drop-d", fixture: FrameFixtureConfiguration(tuning: dropD), instrument: .guitarInDropD) { walker in
            try walker.capture("setup", expect: "A 'Drop D' tag with a tuning fork beside the title 'Fretboard Drill' in full, the Strings chip reading 'Low D', header not crowded, whole fretboard and Start button visible")
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.skipUntilPromptIsNot(semitone: openLowDSemitone)
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "A fretted note is asked, never the open D: the marker for the asked note on string 6 sits two frets higher than in standard tuning (E on fret 2, F on fret 3, G on fret 5, C# on fret 11), 'Correct!', the title 'Fretboard Drill' and the 'Drop D' tag both in full in the header")
        },
        FrameScenario(name: "tuner-drop-d", fixture: FrameFixtureConfiguration(pitches: [flatD2], tuning: dropD)) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.capture("idle", expect: "Beside the title a 'Drop D' tag and the six open strings from the lowest, D2 A2 D3 G3 B3 E4, none highlighted, the dial and Start button as in standard tuning")
            try walker.tapButton("Start", effect: .shows("Stop"))
            try walker.capture("listening", expect: "The first D2 chip highlighted, the dial showing D2 near 72.8 Hz with the needle left of centre and '15 cents flat'")
        },
        FrameScenario(name: "path-drop-d", fixture: FrameFixtureConfiguration(startingTab: .path, tuning: dropD)) { walker in
            try walker.capture("map", expect: "Path header reading 'Guitar · Drop D' in full beside the title, 0 of 24 stages done even though nothing was reset, stage 1 named 'Open strings' with chips D A D G B E, the open strings as Drop D tunes them, a line saying the order follows standard tuning in place of a reason, no 'Why it matters' link, 'Free practice' and the stage count not clipped")
            try walker.tapButton("Stage 2", effect: .changesThePicture)
            try walker.capture("second-stage", expect: "Stage 2 keeps its frets and takes its names from the tuning: 'Low D string' with chips D, D# and F, the same standard-tuning line, locked until stage 1 is finished")
            try walker.tapButton("Neck view", effect: .selectsTheButton)
            try walker.capture("neck", expect: "The Drop D neck: open strings as dark named dots, the lowest reading D, an accent outline on frets 0, 1 and 3 of the lowest string, fog elsewhere")
        }
    ] + toolboxScenarios + pathScenarios + handsFreeScenarios + starScenarios + speedScenarios

    static func scenarios(named commaSeparatedNames: String) throws -> [FrameScenario] {
        let names = Set(commaSeparatedNames.split(separator: ",").map(String.init))
        guard !names.isEmpty else { return scenarios }
        let unknown = names.subtracting(scenarios.map(\.name))
        guard unknown.isEmpty else { throw FrameWalkError.unknownScenarios(unknown.sorted()) }
        return scenarios.filter { names.contains($0.name) }
    }

    private static func instrumentScenario(_ instrument: FrameInstrument, setupExpect: String) -> FrameScenario {
        FrameScenario(
            name: instrument.identifier,
            fixture: FrameFixtureConfiguration(progress: .midway),
            launchArguments: ["-audio_listen_selected_instrument", instrument.identifier],
            instrument: instrument
        ) { walker in
            try walker.capture("setup", expect: setupExpect)
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("correct", expect: "Marker on the right fret for this instrument's tuning, 'Correct!'")
            try walker.tapButton("End", effect: .shows("Start"))
            try walker.tapButton("Progress", effect: .selectsTheButton)
            try walker.capture("progress", expect: "Heat map with this instrument's string count, seeded dots coloured and sized by answer speed with jade rings on the mastered ones, and the legend capsule with its slower-to-faster bar")
        }
    }

    private static func tunerScenario(name: String, pitch: FrameFixtureConfiguration.ScriptedPitch, expect: String) -> FrameScenario {
        FrameScenario(name: name, fixture: FrameFixtureConfiguration(pitches: [pitch])) { walker in
            try walker.tapButton("Tuner", effect: .selectsTheButton)
            try walker.tapButton("Start", effect: .shows("Stop"))
            try walker.capture("listening", expect: expect)
        }
    }

    private static func comboScenario(name: String, startingCombo: Int, expect: String) -> FrameScenario {
        FrameScenario(name: name, fixture: FrameFixtureConfiguration(startingCombo: startingCombo)) { walker in
            try walker.tapButton("Start", effect: .shows("End"))
            try walker.tapCorrectFret()
            try walker.captureWhileCorrect("flame", expect: expect)
        }
    }
}
#endif
