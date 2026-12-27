# The unlocking Path, the daily habit and the Toolbox: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to
> implement one package of this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add the features of
`docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md` to the `combined` build
once, on `next-core`, then make three variants of the experience on `next-trail`, `next-neck`
and `next-daily`, each with walkthrough videos.

**Architecture:** Shared features are Domain types plus thin Presentation views, built in
packages that own disjoint files and meet only at the interfaces named below. Each package is
built in its own worktree and merged into `next-core` in the order given. Variants add only
Presentation code and one rule value each.

**Tech stack:** Swift, SwiftUI, XCTest, AVFoundation (speech, synthesised chords),
UserNotifications, the existing frame and walkthrough harness (`scripts/frames.py`,
`scripts/walkthroughs.py`).

This plan fixes package boundaries, file names and the signatures packages share. It does not
spell out every line of code: each package's worker writes its code test-first against the
interfaces and acceptance checks here.

## Global constraints

- Base: branch `next-core`, cut from `combined` at `97ff027`, after the drill refactor.
- Never push. Never merge into `dev`, `combined` or `main`. Commit on `next-*` branches only.
- No code comments. DRY, YAGNI, KISS. Explicit errors, no silent failure.
- Domain imports Foundation and Combine only; Presentation never imports the audio engine;
  `cd scripts && python3 -m pytest` enforces it.
- Every `xcodebuild`/`xcrun` call: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`,
  plus `-skipPackagePluginValidation -skipMacroValidation`.
- New Swift files under `audio_listen/` need no project-file edit.
- Every new screen or state gets a `FrameCatalogue` entry and approved frames, light and dark.
  Approve by name, only frames that were opened. Use `--only` while iterating and a
  `--simulator-prefix` unique to the worktree with `--simulators-per-appearance 1`.
- Under a frame fixture: no speech, no notification scheduled, sprint clock held, no sound.
- Nothing free today becomes paid. Pro gains only the totals card and saving more than one
  progression.
- Note names stay English and solfège.
- Sprint: 60 seconds, target 60 right answers, every stage, bosses included.
- A locked Path stage can be passed early by reaching the sprint target.
- Commit messages end with `Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>`.
- Each package appends one entry to `docs/decisions.md` for any choice it had to make.

## Shared interfaces

Packages may rely on these names. A package that produces one must match it exactly.

```swift
// Domain/Models/Handedness.swift (P1)
enum Handedness: String, CaseIterable { case right, left }
// FretboardGeometry gains: init(size:stringCount:fretCount:handedness: Handedness = .right)
// point(string:fret:) and hitTest(point:) mirror x when handedness == .left.
// EnvironmentValues.handedness: Handedness (Presentation/Root/LaunchEnvironment.swift)

// Domain/Models/Tuning.swift (P2)
struct Tuning: Equatable, Codable, Identifiable {
    let id: String            // "standard" for the instrument's own tuning
    let name: String
    let openMidiNumbers: [Int] // string 1 first, same order as Instrument.strings
}
extension Instrument {
    var familyID: String { get }               // the untuned instrument's id, e.g. "guitar"
    func retuned(to tuning: Tuning) -> Instrument // id == familyID for standard,
                                                  // "\(familyID)@\(tuning.id)" otherwise
}
enum Tunings { static func common(for instrument: Instrument) -> [Tuning] }

// Domain/Models/SprintRun.swift (P4)
struct SprintRun: Equatable {
    static let seconds: TimeInterval = 60
    static let target = 60
    let startedAt: Date
    private(set) var correctCount: Int
    func remaining(now: Date) -> TimeInterval
    func isOver(now: Date) -> Bool
    mutating func recordCorrect()
    var hasReachedTarget: Bool { get }
}
enum DrillSession {               // replaces FocusedDrill.session: SessionProgress?
    case count(SessionProgress)
    case sprint(SprintProgress)   // ObservableObject wrapping SprintRun, like SessionProgress
}
protocol SprintBestKeeping {
    func best(forStage stageID: Int, instrument: Instrument) -> Int
    func record(score: Int, forStage stageID: Int, instrument: Instrument) -> Bool // true if new best
}

// Domain/UseCases/SpeedMeter.swift (P4)
struct SpeedMeter: Equatable {
    static let fullAtCombo = 12
    let combo: Int
    var level: Double { get }     // 0...1
    var isBlazing: Bool { get }   // level == 1
}

// Domain/Protocols/PromptSpeaking.swift (P5)
protocol PromptSpeaking: AnyObject {
    func speak(_ text: String, rate: SpeechRate, whenFinished: @escaping () -> Void)
    func stop()
}
enum SpeechRate: String, CaseIterable { case slow, normal, fast }

// Domain/Protocols/PracticeReminderScheduling.swift (P3)
protocol PracticeReminderScheduling {
    func requestPermission() async -> Bool
    func schedule(dailyAt time: DateComponents, skippingToday: Bool)
    func cancel()
}
// Domain/UseCases/DayStreak.swift (P3)
enum DayStreak { static func length(practisedDayStarts: [Date], today: Date, calendar: Calendar) -> Int }

// Domain/UseCases/PracticeTotals.swift (P3)
struct PracticeTotals: Equatable {
    let secondsPractised: TimeInterval
    let correct: Int
    let wrong: Int
    var successRate: Double { get }
    let averageAnswerSeconds: TimeInterval
}

// Domain/Models/GuidedPath.swift (P6, rewritten)
enum PathStageKind: Equatable { case region, boss }
// PathStage gains: let kind: PathStageKind; let lessonID: String?
enum PathPassRule: String { case learnThenStars, sprintOnly, either }
// PathProgress.init(stages:stats:sprintBests:rule:) ; test-out: a stage whose best sprint
// score >= SprintRun.target is complete under every rule.
// PathProgress.unlockedItems: [DrillItemKey]  (everything in completed stages)
struct PathLesson: Identifiable, Equatable { let id: String; let title: String; let body: String }
enum PathLessons { static let all: [PathLesson] }

// Presentation/Toolbox/ToolboxTool.swift (P7)
enum ToolboxTool: String, CaseIterable, Identifiable {
    case chordChart, scaleExplorer, progression, backingTrack
    var title: String { get }; var systemImage: String { get }
}
struct ToolboxToolView: View { init(tool: ToolboxTool) }  // the only entry point variants use
```

## Order of work

| Step | Packages | Runs | Depends on |
|---|---|---|---|
| 0 | Drill refactor | one worker | `combined` |
| 1 | P1, P2, P3, P7 | four workers in parallel, one worktree each | step 0 committed |
| 2 | Merge P1, P2, P3, P7 into `next-core`; full tests and full frame run | lead | step 1 |
| 3 | P4 | one worker | step 2 |
| 4 | P5, P6 | two workers in parallel | P4 merged |
| 5 | Merge; full tests and full frame run | lead | step 4 |
| 6 | V-A, V-B, V-C | three workers in parallel | step 5 |
| 7 | Walkthrough videos, comparison page | lead | step 6 |

Cut order if time runs out: the three reach sketches, then backing track, then chord
progression. The comparison page states anything cut.

## Package 0: drill refactor (in progress)

- [ ] `DrillView.swift` split into header, setup row, prompt area and control row files.
- [ ] Answer bookkeeping in `Domain/UseCases/RecordAnswerUseCase.swift`, with direct tests.
- [ ] Every fretboard takes x-positions and hit testing from `FretboardGeometry`.
- [ ] Unit tests pass; scripts tests pass; full frame run reports zero changed frames.
- [ ] Commit on `next-core` with the spec, this plan and the decision-log entries.

## Package 1: left-handed mode

**Files.** Create `Domain/Models/Handedness.swift`, `Infrastructure/Game/HandednessStore.swift`,
`audio_listenTests/HandednessTests.swift`. Modify `Presentation/Drill/FretboardGeometry.swift`,
`Presentation/Root/LaunchEnvironment.swift`, every view that builds a `FretboardGeometry`
(drill board, `MasteryView`, `ChordFretboardView`, `PathMapView` if it draws a neck),
`Presentation/Settings/SettingsView.swift` (one switch, "Left-handed"),
`Infrastructure/Game/GameSettingsKeys.swift`, `DI/FrameFixture.swift` (option `leftHanded`),
`audio_listenUITests/Frames/FrameCatalogue.swift`.

- [ ] Test first: `point(string:fret:)` for `.left` equals `size.width - x` of `.right`;
      `hitTest` of a mirrored point returns the same `FretPosition`; fret-number labels and
      inlays follow.
- [ ] Geometry, store, environment value, Settings switch.
- [ ] Frames: `settings--left-handed`, `drill-left-handed--prompt`, `drill-left-handed--correct`,
      `progress-left-handed--top`. Fret 0 must be at the right edge, low string unchanged.
- [ ] Unit tests, scripts tests, frames for the new and any changed scenarios. Commit.

## Package 2: tunings

**Files.** Create `Domain/Models/Tuning.swift`, `Domain/Models/Tunings.swift`,
`Infrastructure/Game/TuningStore.swift`, `Presentation/Settings/AdvancedSettingsView.swift`,
`Presentation/Settings/TuningEditorView.swift`, `audio_listenTests/TuningTests.swift`.
Modify `Domain/Models/Instrument.swift` (`familyID`, `retuned(to:)`),
`Infrastructure/Game/SelectedInstrumentStore.swift` (hands out the retuned instrument),
`Domain/Models/PlayerRecord.swift` and `Infrastructure/Game/PlayerRecordStore.swift`
(`blackBeltInstrumentIDs` and `finishedPathInstrumentIDs` store `familyID`),
`SettingsView.swift` (an "Advanced" row), `FrameFixture.swift`, `FrameCatalogue.swift`.

- [ ] Test first: standard tuning leaves `id` and every note unchanged, so existing saved
      progress still loads; drop D lowers string 6 by two semitones and gives id
      `guitar@drop-d`; progress saved under one tuning is not visible under another; a black
      belt in two tunings of one instrument counts as one instrument for the far goals.
- [ ] `Tunings.common`: guitar (standard, drop D, D standard, DADGAD, open G, open D, half step
      down); bass (standard, drop D); ukulele (standard, low G); banjo (open G, double C);
      mandolin (standard). Custom tunings: one note and octave per string, each within twelve
      semitones of standard and not below MIDI 28.
- [ ] Advanced page: tuning list for the selected instrument with a check mark, "Add tuning",
      delete for custom ones. The drill header names a non-standard tuning.
- [ ] Frames: `settings-advanced--tunings`, `settings-advanced--editor`,
      `drill-drop-d--setup`. Unit tests, scripts tests. Commit.

## Package 3: day streak, daily reminder, Pro totals

**Files.** Create `Domain/UseCases/DayStreak.swift`, `Domain/UseCases/PracticeTotals.swift`,
`Domain/Protocols/PracticeReminderScheduling.swift`,
`Infrastructure/Notifications/LocalNotificationReminder.swift`,
`Infrastructure/Game/ReminderSettingsStore.swift`,
`Presentation/Settings/ReminderSettingsRow.swift`, `Presentation/Coach/TotalsCard.swift`,
`Presentation/Root/DayStreakBadge.swift`, tests for the two use cases and the store.
Modify `PlayerRecord.swift` and `PlayerRecordStore.swift` (keep practised day starts, wrong
answers and seconds practised), `RecordAnswerUseCase.swift` (wrong answers reach the record),
`AppDependencyContainer.swift`, `SettingsView.swift`, `FrameFixture.swift`,
`FrameCatalogue.swift`.

- [ ] Test first: streak counts back from today or yesterday over consecutive days and is 0
      after a missed day; totals from a seeded record; success rate with zero answers is 0.
- [ ] Reminder: off by default. Turning it on asks iOS for permission; denied shows a line
      with a link to Settings and leaves the switch off. One repeating local notification at
      the chosen time, text "A few minutes on the fretboard?". Recording an answer today moves
      the next one to tomorrow. Under a fixture the scheduler is a no-op.
- [ ] `DayStreakBadge(count:)`: a flame and a number; placement is the variants' job. On
      `next-core` it sits beside the day's count in the drill header.
- [ ] `TotalsCard`: time practised, right, wrong, success rate, average time; locked card for
      free players in the style of the Coach cards.
- [ ] Frames: `settings--reminder-on`, `progress-pro--totals`, `progress-free--totals-locked`,
      `drill-streak--setup`. Unit tests, scripts tests. Commit.

## Package 7: Toolbox

**Files.** Create `Domain/Models/Scale.swift`, `Domain/Models/Scales.swift`,
`Domain/UseCases/ScaleNotes.swift`, `Domain/Protocols/ChordAudioPlaying.swift`,
`Infrastructure/Audio/SynthChordPlayer.swift`, `Presentation/Toolbox/ToolboxTool.swift`,
`ToolboxToolView.swift`, `ChordChartExplorerView.swift`, `ScaleExplorerView.swift`,
`ProgressionEditorView.swift`, `BackingTrackView.swift`, `BackingTrackSession.swift`,
`Infrastructure/Game/SavedProgressionStore.swift`, tests for scales, the session and the store.
Reuse `Voicings`, `ChordFretboardView`, `Progression`, `Key`, `ChordPlacement`,
`ProgressionSession`. Do not add a tab; `ToolboxToolView(tool:)` is the entry point. Add a
debug-only fixture start so frames can open each tool.

- [ ] Test first: C major scale notes; A minor pentatonic positions on guitar within frets
      0–12; a I–V–vi–IV progression in G resolves to G, D, Em, C; the backing-track session
      advances one chord per bar at the set tempo using the injected clock.
- [ ] Scales: major, natural minor, major and minor pentatonic, blues, dorian, mixolydian.
- [ ] Chord chart: root and quality pickers, every voicing drawn, tap to hear.
- [ ] Scale explorer: root and scale pickers, whole neck with roots marked and note names,
      switch to one position at a time.
- [ ] Progression: key picker, timeline of chords, add, remove, reorder, "Suggest one", play.
      One progression is saved free; more need Pro.
- [ ] Backing track: loops the progression with synthesised chords and a click at 60–180 BPM
      and shows the matching scale. Silent under a fixture.
- [ ] Frames for each tool's main states, light and dark. Unit tests, scripts tests. Commit.

## Package 4: sprint and speed bar

**Files.** Create `Domain/Models/SprintRun.swift`, `Domain/UseCases/SpeedMeter.swift`,
`Domain/Protocols/SprintBestKeeping.swift`, `Infrastructure/Game/SprintBestStore.swift`,
`Presentation/Drill/SprintProgress.swift`, `SprintHeaderView.swift`, `SprintResultCard.swift`,
`SpeedBarView.swift`, `ComboSparksBackdrop.swift`, tests. Modify `FocusedDrill.swift`
(`session: DrillSession?`), `RecordAnswerUseCase.swift`, `DrillViewModel.swift`, the drill
header and control-row views, `PathSessionBuilder.swift` (can build a sprint),
`FrameFixture.swift`, `FrameCatalogue.swift`.

- [ ] Test first: a run is over at 60 seconds by the injected clock; answers after that are
      not counted; reaching 60 sets `hasReachedTarget`; a new best is stored and reported; the
      meter is 0 at combo 0 and 1 at combo 12.
- [ ] In a sprint the header shows time left and the count against 60; no countdown before
      prompts; a correct answer moves on at once. At time up: result card with score, best,
      "Again" and "Back to the Path".
- [ ] Speed bar under the header in a sprint; hue shifts as it fills; at full it cycles
      through the rainbow and throws sparks. In free practice the same meter drives sparks in
      the backdrop. Both still when `ambientMotionEnabled` is false.
- [ ] Frames: `sprint--running`, `sprint--blazing`, `sprint--result`, `sprint--new-best`,
      `drill-sparks--prompt`. Unit tests, scripts tests. Commit.

## Package 5: hands-free

**Files.** Create `Domain/Protocols/PromptSpeaking.swift`, `Domain/UseCases/SpokenPrompt.swift`
(text for a prompt in either note-name style, and for right and wrong),
`Infrastructure/Audio/SpeechPromptSpeaker.swift`,
`Infrastructure/Game/HandsFreeSettingsStore.swift`,
`Presentation/Drill/HandsFreeCoordinator.swift`, `HandsFreeToggle.swift`, tests with a fake
speaker. Modify `DrillViewModel.swift`, `SettingsView.swift` (speech rate),
`AppDependencyContainer.swift`, `FrameFixture.swift`, `FrameCatalogue.swift`.

- [ ] Test first: "A, sixth string" and "la, sixth string"; listening starts only after the
      speaker reports it has finished; a right answer says "Right" then the next prompt; a
      wrong one says the note heard; turning it off stops speech at once.
- [ ] Microphone mode only; in tap mode the switch explains why it is unavailable.
- [ ] `HandsFreeToggle` is a self-contained control; placement is the variants' job. On
      `next-core` it sits on the drill's setup row.
- [ ] Frames: `drill-hands-free--listening`, `drill-hands-free--tap-mode-notice`. Commit.

## Package 6: Path rules, bosses and lessons

**Files.** Modify `Domain/Models/GuidedPath.swift`, `Domain/UseCases/PathSessionBuilder.swift`,
`Presentation/Path/PathView.swift` (keeps working with the new stages; no redesign),
`audio_listenTests/GuidedPathTests.swift`. Create `Domain/Models/PathLesson.swift`,
`Presentation/Path/PathLessonCard.swift`.

- [ ] Test first: on guitar each chapter is regions of one string's notes followed by a boss
      holding all of them, and the last stage is a boss over the whole neck; a stage is
      complete per `PathPassRule`; a best sprint of 60 completes any stage regardless of
      order; `unlockedItems` is the union of completed stages; five-string and four-string
      instruments produce no empty stage.
- [ ] Lessons: reading a prompt, strings and frets, the sprint, sharps, the boss, hands-free,
      each attached to the first stage that needs it and shown once.
- [ ] "Practise these notes" on a completed stage opens free practice focused on
      `unlockedItems`.
- [ ] Default rule on `next-core` is `.either`. Frames for the Path with a boss, a lesson card
      and a tested-out stage. Unit tests, scripts tests. Commit.

## Variants

Each variant worker starts from `next-core` after step 5, changes Presentation only, sets one
`PathPassRule`, and delivers frames and walkthroughs.

| | V-A `next-trail` | V-B `next-neck` | V-C `next-daily` |
|---|---|---|---|
| Rule | `.learnThenStars` | `.sprintOnly` | `.either` |
| Path view | Existing trail; boss stops drawn larger; one to three stars per stage from best sprint (20, 40, 60) | `NeckMapView`: one long fretboard, locked regions fogged, completed lit, bosses as brackets | `TodayPlanView`: three blocks (new stage, review, extra) over a chapter ladder |
| Toolbox | New `toolbox` tab listing the four tools | Tools are Path stops that unlock, then listed in a `toolbox` tab | Explorers behind a button on the drill; progression and backing track in the `chords` tab, now shipping |
| Hands-free | `HandsFreeToggle` on the drill setup row | "Play it by ear" on each completed region | Third block of the plan, and the toggle on the drill |
| Day streak | `DayStreakBadge` beside Riff on the Path | In the drill header | Seven day-dots across the plan |
| Reach sketch | Chord drill: name shown, tap each note of the shape | Interval drill: root shown, tap the interval | Ear drill: note played, tap it |

For each variant:

- [ ] Build the row above. Catalogue entries and approved frames for every new state.
- [ ] Walkthroughs in `WalkthroughCatalogue.swift`: `first-unlock`, `sprint-speed-bar`, `boss`,
      `hands-free`, `left-handed-and-tuning`, `explorers`, `progression-backing-track`,
      `reminder`. Record with `python3 scripts/walkthroughs.py`.
- [ ] Unit tests, scripts tests, full frame run. Commit. Report what was not done.

## Finish

- [ ] Comparison page, private, three columns, same layout as the earlier rounds: videos,
      frames, what each variant does not do, and anything cut.
- [ ] Report to the owner: branches, test results, frames opened and defects seen.
