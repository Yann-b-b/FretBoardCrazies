# FretBoardMastery

iOS and macOS SwiftUI app. Xcode project `audio_listen.xcodeproj`, scheme `audio_listen`.
On this machine every `xcodebuild` and `xcrun` call needs
`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.

## Every visible state has a frame

Nothing the player can see ships unseen. The frame catalogue in
`audio_listenUITests/Frames/FrameCatalogue.swift` lists every state of the app, how to reach it,
and what must be visible in it. `scripts/frames.py` captures the catalogue in light and dark on
a landscape iPhone simulator and compares each frame with its approved copy in `frames/approved/`.

- A change that adds or alters anything visible adds or updates catalogue entries in the same
  piece of work. A state the catalogue cannot reach yet gets a new fixture option in
  `audio_listen/DI/FrameFixture.swift` rather than being left out.
- Before calling visual work done, run `python3 scripts/frames.py`, open every frame it reports
  as new or changed, and check it against its `expect` text. Say which frames were looked at
  and what was wrong with them.
- A full run builds once and walks the catalogue on four simulators in parallel (about four
  minutes). While iterating, capture only what changed: `python3 scripts/frames.py --only
  settings,drill-touch`. Two checkouts capturing at once each need their own
  `--simulator-prefix`, and `--simulators-per-appearance 1` keeps the machine responsive.
- Approve by name, `python3 scripts/frames.py --raw-dir build/frames/raw --approve light/x.jpg
  dark/x.jpg`, and only frames that have been opened. A bare `--approve` accepts everything and
  has already let an upside-down frame into the baseline once. Commit `frames/approved/` with
  the change.
- A frame that differs with no code change is a harness flake (the simulator flipping
  orientation, a capture landing late). Fix the harness; do not approve it.
- A catalogue step says what its tap must bring about, `tapButton("Start", effect: .shows("End"))`.
  The walker waits for that, taps once more if nothing happened, and stops the scenario if it
  still has not. Pages move with `scrollToEnd()` or `scrollDown(points:)`, never a bare swipe. A simulated drag moves a page
  only in 20-point steps, so `scrollDown` takes a multiple of 20 and refuses anything else; both calls
  measure how far the page really moved and stop the scenario if it is not where it was sent.
  A tap that changes screen names something on the new screen, `.shows("Bass")`, so the next step
  cannot run before the screen has changed.
  A frame is taken once the picture has stopped changing; a fixed `after:` wait is only for
  system chrome that fades on its own schedule, such as a menu's scroll bar.
- Under a fixture it is always noon on 15 June 2026 (`FrameFixture.referenceDate`), nothing moves
  on its own and no sound plays. A view that needs the time reads the `clock` environment value,
  never `Date.now`; a new animation or sound checks `ambientMotionEnabled` or
  `soundEffectsEnabled`.
- The script looks for the system's home indicator in every captured frame. If it finds one it
  restarts that simulator and captures its share again; a second sighting fails the run. The
  indicator is never masked out of the comparison and there are no per-frame allowances.
- A defect seen in a frame is reported even when it is outside the current task.

## Walkthrough videos

`python3 scripts/walkthroughs.py` records a short video of each walkthrough in
`audio_listenUITests/Frames/WalkthroughCatalogue.swift` into `build/walkthroughs/<name>.mp4`
(landscape, light, not committed) and cuts six stills per video into
`build/walkthroughs/stills/<name>/`.

- A walkthrough is a name, a fixture and ordered steps: `.pause`, `.tap(label, effect:)`,
  `.tapWithoutWaiting(label)`, `.answerCorrectly(times:)`, `.swipeUp`. Its fixture sets
  `motion: true` and `showsTouches: true`, so animations run and every touch draws a dot and
  ring. Frames never set either. `.tap` cannot use `.changesThePicture`, because a moving
  screen never stands still; use `.shows`, `.hides` or `.selectsTheButton`.
- While working on one, record only it: `python3 scripts/walkthroughs.py --only path-session`.
  `--simulator-name` picks the simulator (default `Walkthrough 1`, created when missing).
- A walkthrough runs 20 to 60 seconds; the script says so when one does not and exits 1.
- Recording starts when the app launches, so a video opens on the app. An answer is confirmed
  by the prompt changing, because "Correct!" is gone before a moving app can be queried.
- After recording, open the stills and check that each shows what the walkthrough is meant to
  show. A change to a flow a walkthrough covers updates its steps in the same piece of work.

## A new feature is checked against what the app already does

Before proposing or building a mode, screen or control, look for what already gives the player
the same practice, and say so in the proposal.

- The frame catalogue lists everything the app shows; `PathOrders+*.swift` lists what each Path
  stage and boss asks; the setup row's Strings, Note and fret-range choices decide what free
  practice asks. Read the ones the idea touches before designing.
- The proposal says what already covers the idea, what is new, and where in the player's journey
  it belongs (a Path stage, a way of doing a Path stage, free practice, a tool).
- An idea that existing choices already produce is offered as a preset or a Path step, not as a
  new mode. Find them all was built as a free-practice mode although choosing one note and all
  strings already asked the same thing, and the last Path boss is "one note on every string".

## Tests

- App unit tests: `xcodebuild test -project audio_listen.xcodeproj -scheme audio_listen
  -destination "platform=iOS Simulator,name=iPhone 17 Pro" -only-testing:audio_listenTests`
- Script and layering tests: `cd scripts && python3 -m pytest`. `test_architecture.py` fails when
  a layer imports a framework it should not (Domain stays on Foundation and Combine,
  Presentation never imports the audio engine).
