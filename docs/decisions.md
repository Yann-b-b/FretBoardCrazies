# Decisions

## 2026-08-10 — Rename the app to FretBoardMastery and realign the bundle identifier before registering it
**Choice:** The app ships as **FretBoardMastery**, and the permanent bundle identifier becomes
`com.yannbaglinbunod.fretboardmastery`, replacing `com.yannbaglinbunod.fretboardcrazies`. The
rename covers the display name, the welcome screen, the microphone-permission copy, the store
listing, the review notes, and the published privacy and support pages. The GitHub repository keeps
the name `FretBoardCrazies`, so the Pages URLs stay
`https://yann-b-b.github.io/FretBoardCrazies/{privacy,support}/`.

**Why:** The bundle identifier can never be changed once an App Store Connect record exists, and no
record had been created yet — this was the last moment the two could be aligned for free. Shipping
an identifier that names a product called Crazies under an app called Mastery would have persisted
into crash reports, extensions, and iCloud containers for the life of the app. The repository name
was left alone because renaming it would break two URLs that are already live and verified, for no
benefit Apple can see.

**Considered:** Keeping `fretboardcrazies` as the identifier was rejected for the permanent mismatch
above. Renaming the GitHub repository to match was rejected because the Pages URLs are already
serving and a rename risks them for cosmetic consistency. Keeping the name FretBoard Crazies was
argued for on discoverability grounds — it is a distinctive term the app would rank first for,
whereas "Fretboard Mastery" is a phrase an incumbent (`Fretbrrd: Fretboard Mastery`) already holds,
in a category that also contains a direct mechanical competitor (`Freta`, which likewise validates
played notes by pitch detection rather than tapping). That argument was heard and the name was
chosen anyway; an App Store name, unlike a bundle identifier, can be changed in any later version
that is not in review.

**Prompted by:** The App Store Connect New App form was about to be submitted with the leftover
placeholder identifier `v.audio-listen` and macOS ticked alongside iOS, which surfaced both the
identifier question and the name change before either became permanent.

**Touches:** `audio_listen.xcodeproj/project.pbxproj` (six bundle identifiers, display name,
microphone usage string), `audio_listen/Presentation/Welcome/WelcomeView.swift`,
`audio_listen/Domain/Protocols/MicrophonePermission.swift`,
`audio_listenTests/MicrophonePermissionTests.swift`, `scripts/capture_screenshots.py`,
`scripts/build_app_icon.py`, `scripts/generate_art.py`, `docs/store/*`, `site/*`, `README.md`.

**Note:** The App Store record must be created with **iOS only**. macOS needs its own icon set,
screenshots, and review cycle, and shipping it was never a v1 decision.

## 2026-08-09 — Host the mandatory store URLs on GitHub Pages from a dedicated site/ folder
**Choice:** The privacy-policy and support URLs App Store Connect requires are served by GitHub
Pages from a `site/` folder containing hand-written HTML, deployed by a GitHub Actions workflow that
runs on pushes to `main`. The canonical copy of that content stays in `docs/store/*.md`; `site/` is
the published rendering of it, and the two must be updated together.

**Why:** Branch-based Pages can only serve the repository root or `/docs`, and `/docs` holds this
decision log, the superpowers specs, and the v2 roadmap — pointing Pages at it would publish all
internal planning as a browsable website. An Actions-based deploy can publish an arbitrary
directory, so `site/` exposes exactly the two pages Apple needs and nothing else. GitHub Pages is
free on this already-public repository and requires no domain purchase.

**Considered:** Serving `/docs` was rejected for the exposure above. A raw GitHub file or gist URL
was rejected because Apple accepts it but it renders as a source-code view, which reads as
unfinished to a reviewer clicking through from the listing. Buying a domain was rejected as cost and
DNS work that buys nothing before the app has any users. Notion or Carrd was rejected because it
puts a submission-blocking dependency outside version control.

**Prompted by:** App Store Connect refuses a submission without both URLs, and a reviewer clicking a
dead privacy-policy link is a rejection.

**Touches:** `site/` (new), `.github/workflows/pages.yml` (new), `docs/store/description.md` (URL
table), `docs/store/privacy-policy.md` and `docs/store/support.md` as the source of the page copy.

**Note:** The workflow triggers on `main`, so the site publishes when the release merge lands there
— it must be live before the app is submitted, not after.

## 2026-08-08 — Ship the first submission as 1.1.0 with only the four original screens
**Choice:** The first App Store release contains the guitar drill, progress, tuner, and settings.
The Chords and Suggest destinations are hidden behind a single `ReleaseScope.shippingTabs` list
rather than deleted, so their code stays compiled and their tests keep running. It ships as version
**1.1.0**, build **3** — not 1.0.0, because `v1.0.0` was tagged and pushed to `origin` before an App
Store record existed and a marketing version is never reused. Chords and Suggest are revealed in
2.0.0 by adding two entries to that list.

**Why:** The chord engine is the newest and least exercised part of the app, and every screen in a
first submission is surface area for a reviewer to find a rough edge — narrowing the release lowers
the odds of a rejection that costs a review cycle. Hiding rather than deleting keeps the work
building and tested instead of rotting on a branch, and makes the later reveal a one-line change.

**Considered:** Shipping all six destinations was rejected as needless review risk for features that
are not the app's core promise. Deleting the chord code or parking it on a branch was rejected
because it would drift out of sync with the app it has to rejoin. Reusing 1.0.0 for the store was
rejected because the tag is already published; retagging would rewrite a pushed ref for no benefit
visible to users, since Apple has never seen any version of this app.

**Prompted by:** A scoping decision during App Store readiness work — the request was that the first
store version carry only the screens the repository started with.

**Touches:** `audio_listen/ContentView.swift` (single `AppTab` description replacing three parallel
ones), new `ReleaseScope`, `audio_listen.xcodeproj/project.pbxproj` (`MARKETING_VERSION`,
`CURRENT_PROJECT_VERSION`), `scripts/release.py` (version monotonicity guard),
`docs/store/versioning.md`.

**Long form:** `docs/superpowers/specs/2026-08-08-app-store-readiness-design.md`.

## 2026-08-08 — Fork the welcome screen on input mode so the app is usable without an instrument
**Choice:** The welcome screen stops offering a single "Get started" button and instead forks into
two entry points — one for playing a real instrument, one for tapping the fretboard on screen. The
chosen path writes `GameSettingsKeys.touchMode` before routing into the app, so touch mode becomes a
first-class way in rather than a toggle buried in the sixth Settings pane. Scope for the App Store
push is the code work plus the submission assets (store copy, privacy policy, support page, review
notes, screenshot capture); a VoiceOver accessibility pass is explicitly deferred.

**Why:** App Review tests in an office with no guitar. With microphone input as the only way to
answer a drill prompt, a reviewer sees a screen that never responds and files a Guideline 2.1
rejection. Forking the welcome screen fixes this without adding a step, because the user was already
tapping one button there — it becomes a choice between two. It also serves real users with a dead
microphone, a noisy room, or a borrowed device, which an App Review note would not.

**Considered:** Auto-falling back to touch mode after a silence timeout was rejected as implicit
behaviour that fires on a legitimate pause between attempts. Defaulting touch mode on was rejected
because it hides the app's premise — listening to your playing — behind a toggle most users would
never find. Relying on App Review notes alone was rejected as the cheapest option that fixes nothing
for real users and depends on the reviewer reading them. The accessibility pass was deferred because
it does not gate approval and is large enough to deserve its own cycle.

**Prompted by:** A readiness review found the Release build and test suite green and the store
metadata largely settled, leaving the no-instrument path as the only likely cause of rejection —
alongside microphone-denial handling that was written but never committed.

**Touches:** `audio_listen/Presentation/Welcome/WelcomeView.swift`,
`audio_listen/Presentation/Root/RootView.swift`, `audio_listen/Presentation/Root/RootViewModel.swift`,
the uncommitted microphone-permission files under `audio_listen/Domain/Protocols/` and
`audio_listen/Infrastructure/Audio/`, `scripts/release.py` (archive/export, iOS simulator lookup),
and new store-submission assets under `docs/`.

**Note:** `scripts/release.py --verify` aborts at `could not list iOS simulators` because the
`simctl` subprocess is the one call in `_verify_both_platforms` that does not receive the `env`
carrying `DEVELOPER_DIR`. The macOS leg passes, then the run dies before the iOS leg, so iOS tests
have never run. Fixing that is part of this work.

## 2026-08-06 — Lock the App Store identity and shipping surface for v1
**Choice:** The permanent bundle identifier is `com.yannbaglinbunod.fretboardcrazies`, replacing the
placeholder `v.audio-listen`. v1 ships to iPhone and iPad only (`TARGETED_DEVICE_FAMILY = "1,2"`),
with visionOS dropped from the build configuration. The iOS deployment target stays at 18.2.

**Why:** The bundle identifier can never be changed once registered with Apple, so it had to be
settled before an App Store Connect record exists; reverse-DNS on the developer's own name is
correct without depending on owning a domain. iPad was kept because the app already builds and runs
there and the extra cost is one screenshot set. visionOS was dropped because the asset catalog has
no visionOS icon layers, so a Vision Pro build could not ship regardless. The 18.2 target stays
because lowering it would require re-verifying every API call for availability, which is work that
does not block the first submission.

**Considered:** `com.fretboardcrazies.app` was rejected because it presumes ownership of a domain
that is not registered. iPhone-only was rejected as needlessly narrow given iPad already works.
Keeping all four platforms was rejected because visionOS and macOS each need their own icons,
screenshots, and review cycle, which would delay v1 without adding reach. Lowering the target to
iOS 17.0 was considered for wider device reach and deferred to a later release.

**Prompted by:** An App Store readiness audit found the project was carrying Xcode's placeholder
bundle identifier, no privacy manifest, no display name, and a device family claiming visionOS
without a corresponding app icon.

**Touches:** `audio_listen.xcodeproj/project.pbxproj` (bundle identifier, device family, supported
platforms, display name, export-compliance key), `audio_listen/PrivacyInfo.xcprivacy` (new),
`audio_listen/ContentView.swift` (nav rail tap targets).

**Note:** `macosx` stays in `SUPPORTED_PLATFORMS` even though macOS is not a v1 App Store target —
`scripts/release.py --verify` runs the unit test suite against `platform=macOS`, and removing it
would break that check. Shipping to the Mac App Store remains a separate, explicit decision.

## 2026-08-15 — Answer App Review's seven questions in the notes field, permanently
**Choice:** `docs/store/review-notes.txt` is expanded from a guitar-free testing guide into the full
review package, answering Apple's seven Guideline 2.1 questions in their own numbering: screen
recording, devices tested, function and audience, setup, external services, regional differences, and
third-party material. It stays the single copy of that text; `review-notes.md` stops duplicating it
and becomes the procedure for replying plus a table mapping each factual claim to the one-line
command that verifies it. No new build is cut.

**Why:** The rejection was Guideline 2.1 *Information Needed*, not a defect — the binary was never
the objection, so a resubmission would have burned a review cycle without changing anything. Apple's
message says to include this information "for future submissions", and the notes field persists
across versions, which makes the expanded text a permanent fixture rather than a one-off reply. The
answers assert checkable things (no network calls, two MIT libraries, a 75/25 prompt split, no
accounts or IAP); pairing each with its verification command is what stops the notes drifting from
the code and turning an information request into a credibility problem on a later submission.

**Considered:** Replying only in Resolution Center was rejected because the next version would arrive
with the same thin notes and invite the same rejection. Keeping the long form in `review-notes.md`
and hand-trimming a paste version was rejected as two copies that will diverge — the field is plain
text and caps at 4000 characters, so the `.txt` has to be the authoritative one. Naming a physical
test device on our behalf was rejected outright: the recording Apple asked for would contradict a
guess, so the line carries an explicit placeholder the developer must fill.

**Prompted by:** FretBoardMastery 1.1.0 (build 3) was rejected under Guideline 2.1 on 2026-08-15,
hours after submission, with a seven-item information request and a demand for a screen recording
captured on a physical device running current iOS.

**Touches:** `docs/store/review-notes.txt`, `docs/store/review-notes.md`,
`docs/store/submission-checklist.md`.

**Note:** The app has still never been run on a physical device — every test has been simulator or
macOS. Producing the recording is therefore also the first real-hardware run, and is the one step
here that could surface a genuine bug.

## 2026-09-06 — Pick note-naming system by locale on first read, with a Settings override
**Choice:** The app gains a notation preference (letters vs fixed-do solfège) that defaults from
the device locale (fr/es/it/pt → solfège, everything else → letters) the first time it is read,
and is overridable from a picker in SettingsView. The preference is display-only: `NoteName`
remains the single identity for the twelve pitches, and solfège appears solely where
`displayName` strings are rendered. Solfège spellings mirror the letter strings one-for-one:
do, do#, ré, ré#, mi, fa, fa#, sol, sol#, la, la#, si — accented ré, `#` for sharps, octave
suffix unchanged (`la4`). Long-form accidentals ("do dièse") were rejected because two-character
labels are a layout assumption across fret labels, answer buttons, and the tuner readout;
unaccented "re" was rejected as a misspelling to the very users the feature serves.

**Why:** Solfège users are defined by where they learned music, which locale approximates well
enough to make the common case zero-config, while the override respects players who learned the
other system. Display-only keeps game logic, answer checking, and every UserDefaults store
untouched, since they all traffic in `NoteName` raw values, never strings.

**Considered:** A parallel `SolfegeNoteName` enum was rejected because it duplicates identity —
every store, comparison, and signature would need to know which enum it holds or convert between
them. A Settings-only toggle (no locale default) was rejected as leaving the majority of solfège
users to discover a buried setting. Locale-only with no override was rejected as magic with no
escape hatch and painful to test.

**Prompted by:** Feature request to display "do re mi" note names, raised 2026-09-06, with the
explicit constraint of changing as little existing code as possible.

**Touches:** `audio_listen/Domain/Models/Note.swift` (display path), a new notation store in
`Infrastructure/Game/`, `Presentation/Settings/SettingsView.swift`; remaining display call sites
to be enumerated in the design spec.

## 2026-09-06 — Deliver the notation choice as observed state, not a hidden global
**Choice:** The notation preference flows to the UI as a parameter: `displayName(style:)` on
`NoteName`/`Note`/`ChordNaming`, with a `NotationSettings` ObservableObject injected via the
environment (views) and the DI container (TunerViewModel, DrillViewModel). Roughly a dozen
call sites change by one line each; the no-argument `displayName` stays as the `.letters`
default. Long form: `docs/superpowers/specs/2026-09-06-notation-style-design.md`.

**Why:** SwiftUI re-renders only on tracked dependencies. The call-site edits are what register
the dependency, so every screen flips the moment the Settings picker changes. The chord screens
behind `AppTab.shippingTabs` are converted too — they are compiled, tested, and one line from
shipping, so skipping them plants a bug that detonates at reveal.

**Considered:** Having `displayName` read a global `NotationStyle.current` was rejected despite
being the smallest diff: the read is invisible to SwiftUI, so continuously-updating screens
(tuner) would flip while static ones kept letters — the app disagreeing with itself. A
`NoteNameFormatting` protocol through the DI container was rejected as more files and churn for
identical behavior.

**Prompted by:** The "do re mi" display feature (entry above) needed a route from the stored
preference to twelve render sites without touching game logic.

**Touches:** `Domain/Models/Note.swift`, `Domain/Models/NotationStyle.swift` (new),
`Domain/UseCases/ChordNaming.swift`, `Infrastructure/Game/NotationStyleStore.swift` (new),
`Presentation/Settings/NotationSettings.swift` (new), `SettingsView`, `ContentView`,
`DrillView`, `DrillViewModel`, `TunerViewModel`, `ChordSuggesterView`, `ChordProgressionView`,
`DI/AppDependencyContainer.swift`.

## 2026-09-20 — Mix touch-mode game sounds over other apps' audio with `.ambient`
**Choice:** Touch mode configures the shared `AVAudioSession` with the `.ambient` category so
combo dings layer over whatever the user is already playing (Spotify, Apple Music) instead of
pausing it. Mic-driven paths (tuner, guitar drill) keep `.playAndRecord` untouched — recording
legitimately owns the session there.
**Why:** Today touch mode never configures the session, so the first `AVAudioPlayer.play()`
implicitly activates it under the default `.soloAmbient`, a non-mixable category whose
activation tells iOS to pause other apps' audio. `.ambient` is the mixable sibling built
exactly for game feedback sounds, and it obeys the ring/silent switch — a muted phone stays
quiet, which matches user expectations for a game.
**Considered:** `.playback` + `.mixWithOthers` also mixes but ignores the silent switch, so
dings would sound on a muted phone; that suits apps whose audio is the product, not feedback
blips. Doing nothing per-mode (one app-wide `.ambient` at launch) fails once the tuner runs,
because categories are sticky and the session would stay `.playAndRecord` afterwards.
**Prompted by:** Playing touch-mode drills while listening to music kills the music on the
first correct-answer ding, reported 2026-09-20.
**Touches:** Touch-mode session configuration (placement under design — likely
`Infrastructure/Input/TouchInputSource.swift`), leaving
`Infrastructure/Audio/AudioKitPitchAdapter.swift` and `ComboSoundPlayer.swift` behavior intact.

## 2026-09-26 — Put the target-note picker on the drill screen, not a new screen
**Choice:** The note-focus control lives on the drill screen beside the existing string
selector, as another inline setup option. No new screen, no Settings entry.
**Why:** The drill screen is already where the player scopes a session (string choice lives
there, `DrillView.swift:28-32`); a second surface for session scope would split one mental
task across two places. The user chose it explicitly to keep cognitive load down — changing
focus mid-practice must not require leaving the drill.
**Considered:** A dedicated screen was rejected as new interface for a single choice. Settings
placement was rejected because note focus changes per practice session, not per preference —
players would round-trip constantly.
**Prompted by:** Feature request 2026-09-22: pick one note (e.g. E) and have the drill
randomize only the string — "play E on one of the highlighted strings."
**Touches:** `Presentation/Drill/DrillView.swift`; the dormant
`Infrastructure/Game/GameAllowedNoteNamesStore.swift` gains its first writer;
`Domain/UseCases/SelectNextPromptUseCase.swift` suppresses name-the-note prompts under
single-note focus (a one-answer quiz is a giveaway rep). Long form:
`docs/superpowers/specs/2026-09-26-note-focus-picker-design.md`.

## 2026-12-22 — Do hands-on work on the primary laptop; keep the subsidiary as a background worker
**Choice:** UI iteration, simulator runs and device builds happen on the primary laptop. The
always-on subsidiary (reachable as `ssh subsidiary` over Tailscale) holds a full clone at the
same path with Xcode, an iOS simulator runtime, fastlane and Claude Code, and is used only for
unattended sessions and test runs. GitHub is the hub between the two: push from whichever
machine did the work, pull on the other before starting.
**Why:** Most open work is visual and tactile (layout, fretboard, sound, mic). Seeing it from
the subsidiary means screen-sharing a simulator over the tailnet, and a phone pairs with one
Mac at a time.
**Considered:** Moving all development to the subsidiary was the original request and was set
up end to end, then dropped once the cost of viewing changes remotely was clear.
**Prompted by:** Request on 2026-12-21 to run everything from the subsidiary, reconsidered on
2026-12-22 after the setup was working.
**Touches:** No repo files. The subsidiary has no code-signing identity, so it builds for the
simulator only.

## 2026-12-22 — Run the design clean-up as a three-way comparison on branches, with code fixes on dev
**Choice:** Code-quality fixes that cause no visible change land directly on `dev` (reviewed
with Paul Hudson's `swiftui-pro` skill). Visual changes are produced twice, on `deslop-wholiver`
(guided by `wholiver/swiftui-design-skill`) and `deslop-uicraft` (guided by `ios-ui-craft`), and
judged against the current look from identical screenshots. Nothing visual merges to `dev`
until one direction is picked.
**Why:** The owner cares about the output more than the code and wants to choose by looking.
Keeping the code pass visually neutral gives all three variants the same baseline, so any
difference in the screenshots is a design difference.
**Considered:** A single design pass with one skill was the first proposal; the owner asked for
both skills side by side. `ios-ui-craft` was flagged as riskier because its own maintainers
disabled it as an "aesthetic manifesto" (dark-first, Liquid Glass) that could pull the app away
from its illustrated identity; it is included anyway so the comparison shows that directly.
**Prompted by:** The unreleased note picker pushed the drill setup screen off a landscape
iPhone, which exposed that layout had never been checked from screenshots.
**Touches:** `audio_listenUITests/ScreenWalkUITests.swift` (opt-in screen walk, enabled with
`TEST_RUNNER_SCREEN_WALK_DIR`), `Presentation/Drill/DrillView.swift`, 22 files in the code pass.

## 2026-12-22 — Trigger a swiftui-pro review from superpowers' completion skills with a hook
**Choice:** A `PostToolUse` hook on the `Skill` tool, scoped to this repository
(`.claude/settings.local.json` running `.claude/hooks/swiftui-review.sh`), fires when
`superpowers:verification-before-completion`,
`finishing-a-development-branch` or `requesting-code-review` loads. If Swift files changed
relative to the upstream branch, it tells Claude to dispatch a subagent that reviews exactly
those files with `swiftui-pro`, then apply what it agrees with and rerun tests.
**Why:** Hooks cannot detect "a superpowers workflow has finished"; the completion-phase skills
loading is the closest observable event. A per-session fingerprint of the diff stops repeats.
**Considered:** A `Stop` hook that blocks until a review has run was rejected as heavier and
prone to blocking unrelated turns. Putting the rule in CLAUDE.md was rejected because it relies
on memory rather than firing on an event.
The hook was first installed in user settings and moved into this repository the same day,
because superpowers is used in unrelated projects where a SwiftUI review should not fire. The
settings entry names the script by absolute path: the documented `$CLAUDE_PROJECT_DIR` form
resolves to the worktree in a session started inside `.claude/worktrees/`, where the script does
not exist.
**Prompted by:** Request on 2026-12-22 for the review to run automatically after superpowers work.
**Touches:** `.claude/settings.local.json`, `.claude/hooks/swiftui-review.sh`. Both sit under the
gitignored `.claude/`, so they exist on this laptop only and are not in a clone.

## 2026-12-22 — Dress the control layer as paper-cut stickers, keep glass to the nav rail (ios-ui-craft pass)
**Choice:** On branch `deslop-uicraft`, every control and readout is restyled to match the
existing illustrated art instead of stock iOS: one persimmon accent (`AccentColor`), warm
adaptive ink/paper colours, SF Rounded heavy type, capsule "sticker" buttons and paper panels
with a hard offset cut shadow, and a rosewood fretboard with brass frets. Liquid Glass is used
once, on the floating nav rail (`glassEffect` behind `#available(iOS 26, macOS 26)`, falling
back to `ultraThinMaterial`). All design constants live in `Presentation/Theme/Theme.swift`.
**Why:** The backgrounds, belts and flames already give the app a paper-cut identity; the
generic part was the system-blue layer above them. Extending the art's own language (die-cut
shapes, hard shadows, warm palette) removes the mismatch without new assets or dependencies.
Glass stays on navigation only because glass over game content would fight the illustration.
**Considered:** Glass buttons and chips across the drill screen — rejected, it reads as stock
iOS 26 and competes with the artwork. A dark "stage" scrim over the backgrounds — rejected,
the assets already ship dark variants. Bundled display fonts — rejected, no font files; SF
Rounded carries the playful tone.
**Prompted by:** The de-slop comparison request (old look vs. two skill-guided passes), and the
landscape constraint that the whole drill screen must fit with no scrolling: the combo badge
moved into the header and status + Skip/End/Next share one row so the fretboard gets the
remaining height.
**Touches:** `Presentation/Theme/` (new), `ContentView.swift` nav rail, Welcome, Drill,
`FretboardView`, Progress (`MasteryView`, `TrendView`), Tuner, Settings,
`MicrophoneAccessNotice`, colour sets in `Assets.xcassets`. No game logic, audio, persistence
or navigation changes.

## 2026-12-24 — Adopt the ios-ui-craft look; drop the wholiver direction
**Choice:** `deslop-uicraft` is merged into `dev` and becomes the app's look. `deslop-wholiver`
is kept as an unmerged branch for reference and gets no further work.
**Why:** The owner compared all three looks side by side, then ran the UI Craft build on an
iPhone 17, and preferred it, the fretboard in particular. It also keeps dark mode and cleans
up the idle "Detected" and "0.0 Hz" readouts, which the wholiver pass left in place.
**Considered:** The wholiver pass (serif titles, drill controls in one row above the board,
light-only). A mix of wholiver's drill layout with UI Craft's styling was offered and not taken.
**Prompted by:** Owner's decision on 2026-12-24 after trying the build on device.
**Touches:** Everything listed in the ios-ui-craft entry above.

## 2026-12-24 — Make every visible state reachable by a frame catalogue with approved baselines
**Choice:** The single happy-path screen walk is replaced by a frame catalogue
(`audio_listenUITests/Frames/FrameCatalogue.swift`): a list of scenarios, each naming a state,
the steps to reach it and what must be visible. A debug-only launch fixture
(`audio_listen/DI/FrameFixture.swift`, read from the `FRAME_FIXTURE` environment variable) seeds
progress, sets a starting combo, freezes the clock and replaces the microphone with scripted
pitches, so combo tiers, belt promotion, a listening tuner and mic-denied notices are reachable
on a simulator. `scripts/frames.py` captures the catalogue in light and dark, compares each
frame with `frames/approved/`, and lists the new and changed ones for review. The rule that
every visible change extends the catalogue lives in `CLAUDE.md`.
**Why:** The owner does not want any state shipped that has not been looked at. The old walk
reached ten frames; correct answers, combo flames, promotion, dark mode and bass were only
checkable by hand on a phone.
**Considered:** Reaching the states by really playing (fifty fast correct taps for the rainbow
flame) was rejected as slow and timing-dependent. Snapshot-testing views in isolation was
rejected because it skips the real navigation and layout the overflow bug came from. Pixel
equality as a pass/fail gate was rejected because sprites and flames animate; the comparison
only decides which frames a reviewer must open.
**Prompted by:** The owner's request on 2026-12-24 after the 1.2.0 checklist listed states that
no screenshot covered.
**Touches:** `audio_listen/DI/` (`LaunchOverrides`, `FrameFixture`, container),
`DrillViewModel` (`startingCombo`), `FretboardView` (accessibility identifier),
`audio_listenUITests/Frames/`, `scripts/frames.py`, `scripts/test_frames.py`,
`scripts/test_architecture.py`, `frames/approved/`, `CLAUDE.md`. Release builds contain none of
the fixture code.

## 2026-12-24 — Add ukulele, banjo and mandolin; count progress by reachable notes
**Choice:** `Instruments.all` gains ukulele (G C E A, high G), 5-string banjo in open G and
mandolin (four single strings). The banjo's fifth string starts at fret 5 and the fretboard
draws it, and the fret lines under it, only from there. `DrillTuning.universeSize` now counts the
distinct note names each string can reach within frets 0–11 instead of strings × 12.
**Why:** The banjo's short string reaches seven note names below fret 12, not twelve, so the
old count made the top belts unreachable on banjo. Guitar and bass totals are unchanged.
**Considered:** Treating the short string as full length (wrong picture, unreachable prompts).
Leaving the short string out of the drill (it is the string banjo players most need to learn).
**Prompted by:** Owner's request for banjo and ukulele; mandolin proposed and accepted.
**Touches:** `Instruments.swift`, `DrillTuning.swift`, `FretboardView.swift`, Settings picker,
frame catalogue. Pitch detection at these instruments' ranges has not been tried on a real one.

## 2026-12-24 — Build do-re-mi notation as specified in September
**Choice:** Implemented `docs/superpowers/specs/2026-09-06-notation-style-design.md`: a
`NotationStyle` defaulting from the device language (fr, it, es, pt, ro → solfège) with a
Settings override. One addition to the spec: string-picker labels follow the style too.
**Why:** The spec was approved and unbuilt; leaving string names in letters beside solfège
prompts would have read as a bug.
**Considered:** Converting the hidden chord screens as the spec lists — not done, they are
unreachable in the shipping build and still use letters.
**Prompted by:** Owner's go-ahead on 2026-12-24.
**Touches:** `NotationStyle.swift`, `NotationStyleStore.swift`, `NotationSettings.swift`,
`DrillView`, `TunerView`, both view models now publish a `Note` instead of a string.

## 2026-12-24 — Fret range, next-note preview and achievements
**Choice:** (1) The "Limit targets to frets 0–11" switch becomes a four-way "Frets to drill"
choice in Settings: 0–5, 6–11, 0–11, All. A player who had the old switch off starts on All.
Progress is shared across ranges. (2) Once the combo reaches 5, the drill picks the following
prompt early and shows it beside the current one; the previewed prompt is the one played next
and is never the same item as the current one. (3) A fifth nav-rail page lists achievements per
instrument and per input mode (playing, tapping): 100 correct answers in one day, and a
50 combo. Progress is stored at `audio_listen_achievements.<instrument>.<mode>`.
**Why:** These are items 3, 4 and 5 of `ideas.md`. A range choice in Settings keeps the drill
header to two pickers. Tying the preview to the existing combo avoids a second notion of "fast".
A catalogue of achievement rules means a new one needs no view changes.
**Considered:** Fret range as a third chip on the drill screen (no room in landscape).
"Reach 100" as a lifetime total — the owner's wording is ambiguous; one day was chosen because
the header already counts "Today", and it is a one-line rule change. An unlock toast during the
drill — left out until the page itself has been tried.
**Prompted by:** Owner's request on 2026-12-24.
**Touches:** `FretRange.swift`, `FretRangeStore.swift` (replacing `MaxFretProviding` and its
provider), `SelectNextPromptUseCase`, `DrillViewModel`, `DrillView`, `Achievement.swift`,
`AchievementProgressStore.swift`, `AchievementsView.swift`, `AppTab`, `SettingsView`,
`FrameFixture`, frame catalogue.

## 2026-12-24 — Explore achievements and subscription as four parallel route branches
**Choice:** `dev` gets only what every route shares: a subscription core (`SubscriptionService`
protocol, a StoreKit 2 implementation for release builds, a simulated service for debug builds,
`SubscriptionState` in the environment) and a sprite studio (`art/studio`, stickers painted by
code in the existing house style). Four branches then each build a complete, working take on
achievements plus a paid tier: `route-sticker-album` (Pro unlocks instruments),
`route-coach` (Pro unlocks insight), `route-supporter` (nothing locked, cosmetics for
supporters) and `route-daily-quests` (daily free allowance, Pro unlimited). The owner compares
them running side by side and picks one, a mix, or none.
**Why:** What a subscription sells changes the achievements design and where the paywall sits,
so the options cannot be judged from a description. A shared core keeps the purchase plumbing
identical so the comparison is about product, not wiring.
**Considered:** One branch with a switch between designs (entangles four designs in one code
base that will mostly be deleted). Watercolour sprites as in the PDoomVideo reference (clashes
with the flat glossy stickers already shipped; the method was kept, the look was not).
Generating sprites with the old image-generation script (needs a paid external service and
gives no parameterised poses).
**Prompted by:** Owner's request on 2026-12-24 for three to five coded routes to compare.
**Touches:** `Domain/Models/SubscriptionOffer.swift`, `Domain/Protocols/SubscriptionService.swift`,
`Infrastructure/Subscription/`, `Presentation/Subscription/SubscriptionState.swift`,
`AppDependencyContainer`, `ContentView`, `scripts/test_architecture.py`, `art/studio/`.
Real purchases still need products created in App Store Connect; prices are placeholders.

## 2026-12-24 — Capture frames in parallel and remove every timing-dependent difference
**Choice:** `scripts/frames.py` builds the app once, then walks the catalogue on four simulators at
the same time (two per appearance, each taking every second scenario). The script puts each
simulator in light or dark before the walk; the test no longer switches appearance itself.
`--only a,b` captures named scenarios, `--simulator-prefix` lets two checkouts capture side by
side. Under a fixture the app hides the home indicator and holds ambient motion still (welcome
sprites, the listening icon). Menu frames wait for the scroll bar to fade.
**Why:** A full run took about ten minutes because some ninety app launches ran one after
another; in parallel it takes a little over four. Each "flake" had a cause: the home indicator
comes and goes on the system's schedule, the appearance switch raced the app launch, sprites
were captured at whatever phase the clock gave, and the banjo baselines had been approved
mid-animation, so every correct later run differed from them.
**Considered:** Masking the home-indicator strip in the comparison (route-supporter's fix; hides
real content under the strip). One xcodebuild run per appearance on one simulator (fixes the
appearance race but is no faster). Raising motion allowances (hides real changes).
**Prompted by:** The four route sessions each hit different false differences while running at
once; the owner asked for the harness to be fixed and made faster.
**Touches:** `scripts/frames.py`, `audio_listenUITests/Frames/`, `LaunchOverrides`,
`FrameFixture`, `audio_listenApp`, `FloatingBeltsView`, `DrillView`, `CLAUDE.md`.

## 2026-12-24 — Second round of routes: one direction, four takes
**Choice:** After comparing the first four routes the owner fixed the direction; four new
branches (`mix-*`) each build it whole and differ only where it is still open.
Fixed for all: one set of achievements, not per instrument, shown as a trophy shelf that also
holds the belts; the fretboard, marker and flame looks from `route-supporter`, with more
options and one fretboard and one flame kept for Pro; Pro sells the Coach features from
`route-coach` (weak-spots drill, by-string breakdown, full history) shown as locked cards, and
is refined and expanded; the instrument sprites from `route-sticker-album`; a new, cuter coach
character that is not a guitar pick; nothing a free player has today is capped or locked;
no "support the app" framing; locked Pro items are visible on each page but quiet.
Open, and varied between branches: whether daily quests exist and what they earn, whether the
trail returns as a Pro feature, whether there is a mascot to dress, and how new notes are
introduced.
**Why:** The owner liked parts of every route and none whole.
**Considered:** Per-instrument sticker albums (owner: players stay on one instrument, design
disliked). A 60-notes-a-day free allowance (owner: free players must keep the basic functions).
A pay-to-support tier (owner: Pro must buy a better experience).
**Prompted by:** Owner's review of the four routes on 2026-12-24.
**Touches:** new branches only; `dev` is unchanged by this entry.

## 2026-12-24 — Make the frame walk independent of the machine's language, the date and audio
**Choice:** Three things the walk silently depended on are pinned. (1) Every scenario launches the
app with `-AppleLanguages (en-US) -AppleLocale en_US`, set in `FrameWalkUITests`. (2) The fixture
clock and the seeded history use `FrameFixture.frozenNow`, noon on 2026-12-24, instead of the
moment of launch. (3) `LaunchOverrides.comboSoundsEnabled` is false under a fixture, so the drill
does not play combo sounds during a walk. Ordinary launches and release builds are unchanged.
**Why:** The unattended harness ran the walk on a Mac whose first language is French and which has
no audio output in its session. New simulators inherit the host language, so the app chose
do-re-mi names and every letter-name scenario failed to find its buttons. Playing a combo sound
blocked the simulator's main thread for longer than the four-second success hold (a unit test
that played the seven sounds took 152 s), so every scenario with a starting combo ended before
`Correct!` could be captured. The trend chart's axis labels are dates counted back from today,
so `progress-midway--scrolled` would have differed from its baseline on any later day. The
frozen date is the day the baselines were approved, which leaves them valid.
**Considered:** Setting the language on the simulator from `scripts/frames.py` and rebooting it
(tried; after the reboot the home indicator stayed visible on some simulators for whole runs, the
flake the previous entry removed). Leaving the combo scenarios out of unattended runs (twelve
frames would never be checked where most changes are made). A fixture option per scenario for
sound (no scenario needs sound; frames are silent).
**Prompted by:** The verification-suite task run by the harness on 2026-12-24.
**Touches:** `audio_listenUITests/Frames/FrameWalkUITests.swift`, `audio_listen/DI/FrameFixture.swift`,
`audio_listen/DI/LaunchOverrides.swift`, `audio_listen/audio_listenApp.swift`,
`audio_listen/Presentation/Drill/DrillView.swift`, `ComboSoundPlayer.swift` (environment key),
`audio_listenTests/FrameFixtureTests.swift`.

## 2026-12-24 — Extend the frame catalogue with eight scenarios; leave three frames unapproved
**Choice:** The catalogue gains `drill-single-note`, `drill-several-strings`, `drill-skip`,
`drill-mic-correct`, `drill-mic-name-note-correct`, `tuner-stopped`, `settings-playing-mode` and
`progress-trend-metrics` (eleven frames per appearance). Ten are approved in both appearances.
`drill-several-strings--setup` is captured but deliberately not approved: the string chip
truncates the six-string choice to "E · A · D · G ·…", which fails its own `expect`. The two
`drill-pickers` frames are also left as they were although they report as changed on the harness
Mac: the system menu draws its rows about four points further left there than in the baselines,
with no code change, in English and in French alike.
**Why:** These were states a player can reach that no frame showed: a chosen note, a chosen string
group, a skip, a correct answer heard through the microphone in both prompt directions, a tuner
stopped after listening, Settings in playing mode with the countdown on, and the two other trend
metrics. Approving a frame that contradicts its `expect` would turn a defect into a baseline.
**Considered:** Rewording the `expect` to describe the truncation (hides the defect). Approving the
shifted menu frames (the cause is not a change in the app; most likely a different simulator
runtime build from the one the baselines came from, which the owner can confirm on their Mac).
**Prompted by:** The verification-suite task run by the harness on 2026-12-24.
**Touches:** `audio_listenUITests/Frames/FrameCatalogue.swift`, `frames/approved/`. Not covered:
the Chords and Suggest tabs (not in `ReleaseScope.shippingTabs`, unreachable in the app) and
iPad, which ships but has no frames because `scripts/frames.py` captures one iPhone only.

## 2026-12-30 — Reach the black belt and a failed audio engine through the fixture; leave two frames that contradict their `expect` unapproved
**Choice:** `FrameFixture` gains a fourth progress seed, `mastered` (every note of the instrument in
the top box), and a third microphone state, `unavailable` (permission granted, but the pitch
detector throws when started, with the error AVFAudio gives when the input cannot be opened). The
catalogue gains `black-belt`, `tuner-engine-error`, `drill-mic-engine-error`,
`drill-mic-next-preview` and `tuner-silent`: seven frames per appearance. Eleven are approved.
Three are captured and left unapproved because they fail their own `expect`:
`tuner-silent--listening` in both appearances (the dial says "In tune" in green at 0.0 Hz before
any note has been heard) and `tuner-engine-error--message` in dark only (part of the accent-coloured
message sits on the orange backdrop shape and is hard to read).
**Why:** These were the visible states left without a frame: the end of the belt ladder ("Max
rank", every dot mastered), the two "Could not start…" messages, the next-note preview when the
next prompt is a name-the-note one, and a tuner that is listening to silence. The failure is
modelled as a microphone state, not a new field, so every fixture JSON the walker already sends
still decodes.
**Considered:** A separate `detectorFails` flag (every existing fixture JSON and its tests would
change for one scenario). Approving the two frames with a reworded `expect` (turns a defect into a
baseline, the same reason `drill-several-strings--setup` stays unapproved). A made-up error
sentence for the fixture (the real one is longer and is what a player would see).
**Prompted by:** The verification-suite task run by the harness on 2026-12-30.
**Touches:** `audio_listen/DI/FrameFixture.swift`, `audio_listenUITests/Frames/`,
`audio_listenTests/FrameFixtureTests.swift`, `frames/approved/`. Also in this run, outside the
frames: `scripts/build_app_icon.py` got an entry-point guard so `scripts/test_build_app_icon.py`
can import it. Still not covered: the Chords and Suggest screens (not in
`ReleaseScope.shippingTabs`), iPad and macOS layouts (the walk captures one landscape iPhone),
`AudioKitPitchAdapter`, `SystemMicrophonePermission` and `StoreKitSubscriptionService` (each needs
real audio hardware, a system prompt or the App Store), and `FrameFixture.seedPersistentState`
(it wipes the standard defaults that other unit tests read in parallel; every seeded frame
exercises it instead).
