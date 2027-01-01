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

## 2026-12-26 — Combine the second-round versions into one build
**Choice:** One branch, `combined`, built on `dev` after the defects the four `mix-*` builds found
are fixed there. It takes the trophy shelf and the per-trophy look unlocks from
`mix-shelf-coach`; Riff, his wardrobe, the daily quests and the gifts from `mix-mascot`, with
long-running goals added so Riff never runs out of things to earn; the guided Path from
`mix-guided-path` as the way a new player starts, opening on first launch and sharing the drill
with free practice; and the Coach drills and insights (weak spots, dust-off, by string) as Pro.
There is no in-app currency. A Path session aims at 30 correct answers by default (60 optional)
and the player can keep going past it.
The Path is free, because the owner wants a newcomer to learn through it; Pro is the Coach, the
two Pro looks and Riff's Pro outfits. This last point was my reading, not stated by the owner.
**Why:** The owner picked these parts by name after comparing the four builds.
**Considered:** "Picks" as a currency for looks (owner disliked it). Keeping the Path behind Pro
as in `mix-guided-path` (conflicts with it being the first thing a newcomer meets). Four
different harness patches, one per branch (replaced by one fix on `dev`).
**Prompted by:** Owner's review of the four `mix-*` builds on 2026-12-26.
**Touches:** `dev` (defect and harness fixes), new branch `combined`.

## 2026-12-26 — One harness fix on dev: a held, silent app on a fixed day, and a walker that confirms every action
**Choice:** Under a frame fixture the app now runs at noon on 15 June 2026
(`FrameFixture.referenceDate`, also handed to views as a `clock` environment value), plays no
combo sound, holds the combo flame and the belt-promotion burst still, and never moves on by
itself: the countdown does not tick and a correct answer stays on screen until the walk taps
Next. Page scrolls come to rest on a 20-point grid or at the end of the page. In the walk every
tap names its effect (`tapButton("Start", effect: .shows("End"))`); the walker waits for the
effect, repeats the tap once if nothing happened and stops the scenario otherwise. A frame is
written when two consecutive screenshots are identical. Per-frame motion allowances are gone.
**Why:** Each of the four `mix-*` branches patched the same instabilities differently. Their
causes were: seed dates taken from the real clock (trend axis changed daily); a success state
that lasted four real seconds while the walker's work took anything from one to thirty; drags
ending one to three points apart; taps the simulator dropped; and frames approved mid-animation.
Holding the app still removes the races instead of widening the windows around them.
**Considered:** A longer success hold (guided-path used six seconds; a full run here still lost
two scenarios at four, and any number is a guess). Retrying only the taps that had failed so
far, as each branch did (the next dropped tap is somewhere else). Waiting for the screen to
change as the only confirmation (a transition already under way looks like an effect, so it is
used only where the app exposes nothing better: a wrong tap, Skip, Next). Keeping allowances for
the flame and the burst (they hid real header changes).
**Prompted by:** The harness reports of `mix-shelf-coach`, `mix-quest-wardrobe`, `mix-mascot` and
`mix-guided-path`, and a baseline run of `dev` on 2026-12-26 that failed in seven scenarios.
**Touches:** `FrameFixture`, `LaunchOverrides`, `AppDependencyContainer`, `audio_listenApp`,
`Presentation/Root/LaunchEnvironment.swift`, `Presentation/Theme/ScrollRest.swift`, `DrillView`,
`audio_listenUITests/Frames/`, `scripts/frames.py`, `CLAUDE.md`.

## 2026-12-26 — Home indicator: look for it in every frame and restart the simulator, never mask
**Choice:** The app keeps asking for the indicator to be hidden under a fixture.
`scripts/frames.py` now checks every captured frame for the indicator's bar (a bar of the
indicator's exact width at its exact place that contrasts with the rows above and below). If any
frame shows it, the script restarts the simulators that captured those frames and walks their
share again; if the bar is still there the run fails and names the frames.
**Why:** What the branches reported could not be reproduced on `dev`: in three full runs and
four probe runs (fresh simulators, a focused simulator window, frames taken 0 to 4 seconds after
launch, taps and swipes) the indicator was never drawn, so a tap does not bring it back and
waiting for it is not the fix. The saved frames of `mix-mascot` show the opposite case: one
simulator drew it in every frame of a walk, for 50 seconds, while its twin never did. So a
simulator either honours the request for a whole boot or ignores it. The cause of the bad boots
is not known. `mix-shelf-coach`'s repeated request "worked" in two runs, but so does doing
nothing, so it proves nothing and was not taken.
**Considered:** Masking the strip in the comparison (`mix-quest-wardrobe`, `mix-mascot`; hides
content and approves frames that contain the bar). Waiting 2.5 seconds after each touch
(`mix-guided-path`; the bar does not follow touches). Asking again after launch
(`mix-shelf-coach`; unproven). The restart is likewise unproven against a live case, because no
case occurred; if it does not help, the run now fails loudly instead of letting the bar into the
baseline.
**Prompted by:** Home-indicator differences reported by all four `mix-*` branches.
**Touches:** `scripts/frames.py`, `scripts/test_frames.py`, `CLAUDE.md`.

## 2026-12-26 — Drill defects fixed on dev before the combined build
**Choice:** (1) Combo sounds load and play on their own queue instead of the main thread.
(2) The drill's state machine accepts a new prompt while one is playing and a new number while
counting down. Before, Skip and Next pressed during a prompt recorded the miss but left the old
prompt on screen, and the countdown stayed on 3. (3) End clears the combo. (4) The prompt after
a correct answer, a Skip or Next is never the item just shown, unless it is the only one
allowed. (5) Fretboard inlays sit midway between the two middle strings, also with five
strings. (6) The microphone notice on the drill screen lies over the idle fretboard instead of
above it. (7) One sparkle was painted out of the dark Progress backdrop because it sat exactly
behind the navigation rail and stuck out on its left. (8) The catalogue now describes the
countdown as it is: a number in the control row about the size of the prompt letter.
**Why:** All were visible to players. The main-thread audio call is also what stalled the frame
walk for up to 30 seconds when several simulators shared the audio device.
**Considered:** Muting sound only under a fixture (leaves the stall for players). A large
countdown over the fretboard (a redesign nobody asked for; the approved frame already showed the
small one). Moving or mirroring the Progress backdrop in code (moves the bar-chart mark under
the title). Regenerating the backdrop (needs the paid image service).
The banjo "Green on setup, Blue on Progress" report was not a disagreement between screens: the
fixture seeded five notes the short string cannot reach, which left the banjo one point under
Blue, so the single correct answer in the walk promoted it and the frame waited for the
celebration to pass. The fixture now seeds only reachable notes.
**Prompted by:** Defects the four `mix-*` sessions reported against `dev`; the Skip and
countdown fault was found while writing the test for the repeated prompt.
**Touches:** `ComboSoundPlayer`, `DrillStateMachine`, `DrillViewModel`, `DrillView`,
`FretboardGeometry`, `FretboardView`, `DebouncedPitchDetector` (takes a clock and a scheduler so
its test no longer sleeps), `FrameFixture`, `art/bg-progress-dark.png` and its copy in the asset
catalogue.

## 2026-12-26 — The combined build: one rule for what unlocks what
**Choice:** One app from the four `mix-*` versions, ported onto `dev` file by file rather than
merged. Riff (from `mix-mascot`) is the only character; the owl and the fox are gone. One rule
says what unlocks what: trophies unlock looks for the drill (boards, markers, flames); belts,
gifts and far goals dress Riff; Pro is the Coach, the Midnight board, the Golden flame and
Riff's golden feathers, crown and star shades. The 18 trophies and eight belts come from
`mix-shelf-coach`, each trophy naming the one look it unlocks (23 looks). The Collection tab
holds Shelf, Riff and Looks. There is no currency: `mix-quest-wardrobe`'s coins were not taken,
only its drill names (weak spots, dust-off, by string). One `PlayerRecord` for the player, not
one per instrument or input mode, holds every count; on every launch
`PlayerRecordStore.bringUpToDate` rebuilds it from the dev build's daily histories when it is
missing and folds in each instrument's belt, mastered notes and strings and Path state, so a
player coming from the dev build keeps their history and gets their trophies, outfits and Path
progress without playing a note. "Today" is the player's count for the day from that record,
in the drill header and everywhere else. An announcement in the drill (quest done, gift,
trophy, far goal, session goal) holds the answer for three seconds instead of one, so it can be
read; Next still moves on at once.
**Why:** The owner picked these parts and rejected the currency. A single rule is what makes
three reward systems readable on one screen. One record is what the owner asked for
("achievements one record for the player") and is what lets Path sessions, Coach drills and
free practice all count toward the same belts, quests and trophies.
**Considered:** Keeping `mix-mascot`'s eight keepsake trophies (fewer goals, none naming a
look). Letting trophies dress Riff as well (two sources for one wardrobe slot, no rule to
state). Nine tiles in a row on the Looks page (names had to shrink to fit; six in a row and the
titles above the rows keep every label at full size).
**Prompted by:** The owner's notes on the four versions and the combined brief.
**Touches:** `Domain/Models/{Achievement,Cosmetic,PlayerRecord,Quest,FarGoal}.swift`,
`Domain/UseCases/InstrumentStanding.swift`, `Infrastructure/Game/PlayerRecordStore.swift`,
`Presentation/Collection/`, `Presentation/Companion/`, `Presentation/Coach/`, `art/studio`.
Long form: `docs/superpowers/specs/2026-12-26-combined-build-design.md`.

## 2026-12-26 — Riff's goals never end: twelve gift outfits, then golden feathers, and eleven far goals
**Choice:** Every three daily quests open a gift. The first twelve gifts each hold a named
outfit. From the thirteenth on every gift holds a golden feather for Riff's nest, without end;
the nest is a count shown on Riff's page and cannot be spent. Eleven far goals run on five
tracks and each brings an outfit: 10,000, 25,000, 50,000 and 100,000 notes; 200 and 365 days
practised; a black belt on two and on three instruments; the Path finished on one instrument;
50 and 200 golden feathers. Riff's page always shows the nearest far goal with a bar and a
count, and lists them all at the end. None of these needs Pro. At three quests a day the gift
outfits take twelve days and 200 golden feathers take about seven months of daily play;
100,000 notes at a hundred a day is close to three years.
**Why:** The owner asked for Riff to be "eternal" with "really drawn out goals". A gift that
always holds something keeps the daily quests worth doing after the wardrobe is complete, and
the feather count feeds two far goals so it is progress and not decoration. Feathers are not a
currency because nothing is bought with them.
**Considered:** Repeating outfits in new colours forever (endless art, and no real end). A
prestige reset of belts (takes away what the player earned). Levels for Riff with a number
(one more meter that means nothing). Far goals behind Pro (the brief forbids it).
**Prompted by:** The owner's note on the companion and the brief's item on eternal goals.
**Touches:** `Domain/Models/{FarGoal,Quest,Cosmetic}.swift`,
`Presentation/Collection/WardrobeView.swift`, sprites for the new outfits in `art/studio`.

## 2026-12-26 — The Path is free, opens the app, and its sessions run in the ordinary drill
**Choice:** The Path is the first tab and is free. The first launch lands on it after the
welcome choice; later launches open the tab the player was last on (`LastOpenTabStore`). A Path
session is not a separate screen: Start session switches to the Drill tab with the session's
notes in focus, a count in the header ("12 / 30") and two buttons, Free practice and Back to
the Path. Coach drills open the same way with Back to Progress. The goal is 30 right answers,
or 60 from Settings. Reaching it is announced once and play goes on; the count keeps rising.
The count belongs to the session, not to the screen, so leaving the Drill tab or pressing End
does not reset it and the start button reads Continue; only Restart on the Path starts
again. Learning in free practice counts on the Path because both read the same per-note
progress. A stage is done when three quarters of its notes are learned. The session teaches
the first stage that is not done (`currentStage`); Riff stands at the stage after the last one
done (`furthestStage`), so he is never behind a stage the player finished in free practice;
stages between the two are shown as open.
**Why:** The owner wants a newcomer to start here and wants the Path "hand in hand" with the
fretboard drill. One drill screen means one set of controls to learn and every answer counting
toward belts, quests, trophies and the day's number with no second code path.
**Considered:** `mix-guided-path`'s full-screen session (a second drill, its count lost on
leaving, Path behind Pro). Moving Riff back to the first unfinished stage (he would stand
behind finished stages, the defect the brief names). Ending the drill at the goal (the owner
wants to go on).
**Prompted by:** The owner's note on the guided path and the brief's Path items.
**Touches:** `Domain/Models/{GuidedPath,SessionGoal}.swift`,
`Domain/UseCases/PathSessionBuilder.swift`, `Presentation/Path/`,
`Presentation/Drill/{FocusedDrill,DrillView,DrillViewModel}.swift`, `ContentView.swift`,
`Presentation/Root/AppTab.swift`, `Infrastructure/Game/LastOpenTabStore.swift`.

## 2026-12-26 — Walkthrough videos recorded from the same catalogue machinery as frames
**Choice:** `scripts/walkthroughs.py` records one video per walkthrough declared in
`audio_listenUITests/Frames/WalkthroughCatalogue.swift`. A walkthrough is data: a name, a
fixture and ordered steps (pause, tap with an expected effect, answer correctly, swipe). The
script boots one simulator in light appearance, starts `simctl io recordVideo`, runs the one UI
test that performs the walkthrough, interrupts the recorder and waits for the file. The
simulator records the screen sideways, so `scripts/video_tool.swift` turns the video upright
and cuts six stills from it for checking. Two fixture options exist only for this: `motion`
(animations on, real timers, a clock that runs from the fixture's day) and `showsTouches` (a
dot and ring drawn where a finger lands, by a gesture recogniser on the window). Frames keep
both off. Videos land in `build/walkthroughs/` and are not committed.
**Why:** The owner wants to watch the app, not read frames. Reusing the fixture and the walker
means a walkthrough breaks when the app changes, like a frame does.
**Considered:** `shot-scraper video` from the article the owner linked (drives a web page, not
an iOS app; its idea, a scripted storyboard with pauses and a visible cursor, is what was
kept). A screen recording of the Simulator window (captures the desktop, needs the window in
front). ffmpeg for turning and stills (not installed; AVFoundation is on every Mac with Xcode).
**Prompted by:** The owner's request for videos and the brief's walkthrough section.
**Touches:** `scripts/walkthroughs.py`, `scripts/video_tool.swift`,
`scripts/test_walkthroughs.py`, `audio_listenUITests/Frames/Walkthrough*.swift`,
`audio_listen/Presentation/Root/TouchIndicator.swift`, `DI/FrameFixture.swift`, `CLAUDE.md`.

## 2026-12-26 — The trend stays whole for free players; "full history" is not a Pro item
**Choice:** The Trend chart on Progress shows every stored day to everyone, as on `dev`. The
seven-day free window from `mix-mascot` and its "Full history" lock were removed, and the
paywall lists five benefits instead of six.
**Why:** The brief asks for two things that cannot both hold: "full trend history" as part of
Pro, and nothing that is free on `dev` capped or locked. `dev` stores and shows the whole
history. The owner's phone has that history, so a cap would take away something they see
today. Keeping what players already have won.
**Considered:** A seven-day or thirty-day free window (caps what `dev` shows). A new long-range
Pro chart by week or month beside the free one (new work nobody asked for; a possible later
Pro item that takes nothing away).
**Prompted by:** Finding, while checking frames, that `dev` never limited the trend.
**Touches:** `Presentation/Drill/{TrendView,MasteryView}.swift`,
`Presentation/Subscription/ProPaywallView.swift`, `Domain/UseCases/TrendWindow.swift` (removed).

## 2026-12-26 — Walkthrough recording starts when the app launches, and answers are confirmed by the next prompt
**Choice:** `scripts/walkthroughs.py` starts the UI test first, waits until the simulator lists
the app as running, and only then starts the recorder, so a video opens on the app and not on
ten seconds of home screen. A walkthrough answer is confirmed by the prompt changing, not by
seeing "Correct!". `FrameWalker.tapFret` lost its `private` so the walkthrough test can tap a
fret without copying the fretboard geometry; nothing else in dev's walker changed. The video
tool turns the recording a quarter turn anticlockwise and reports the length of the exported
track, because the recorder's own file can claim a longer length than it holds pictures for.
**Why:** With motion on, "Correct!" is on screen for one second and the test's queries take
longer than that, so the walker's own `tapCorrectFret` missed it, tapped the old fret again and
recorded a wrong answer. The next prompt is never the one just asked, so its change is a
reliable sign.
**Considered:** Holding the success state under walkthroughs (the video would no longer show
the real pace). Trimming the home screen off afterwards (needs the launch time anyway).
**Prompted by:** The first recording: upside down, ten seconds of home screen, and a wrong
answer after the first correct one.
**Touches:** `scripts/walkthroughs.py`, `scripts/video_tool.swift`,
`audio_listenUITests/Frames/WalkthroughUITests.swift`, `FrameWalker.swift` (one access level).

## 2026-12-26 — The drill header never squeezes the belt pill; a Path session is titled "Session"
**Choice:** The belt and Today pill keeps its natural width and gives way last. The focused
Path drill is titled "Session" with its count beside it. Riff's wardrobe shows four tiles a
row. The goal announcement reads "Goal of 30 reached. Keep going!".
**Why:** Review of the full frame run showed "TODAY" breaking into "TO-DAY" and "TO DA Y", the
day's count shown as "…", outfit names cut ("Headpho…", "Rose bea…"), the announcement cut, and
in the path-session video the combo badge cut to "3 co…" beside the longer title.
**Considered:** Shrinking the text (the brief forbids shrunken labels). Dropping Today from the
pill during a session (Today must look the same everywhere).
**Prompted by:** Frame review and the first walkthrough stills.
**Touches:** `DrillView`, `PathView`, `WardrobeView`, `FocusedDrill`, `FrameCatalogue`.

## 2026-12-26 — Captions on the backdrop use full ink; wide stage cards wrap their note chips
**Choice:** Text that sits straight on a screen's backdrop rather than on a panel (the drill's
focus caption, the instrument name beside "Path", the rule beside "Drill looks") uses the full
ink colour. The session tally beside the "Session" title sits in its own small panel. A Path
stage card whose note chips do not fit one row splits them over two. The catalogue gained
`path-finished-solfege`, the finished Path with do ré mi names, because that is the widest the
chips get.
**Why:** In dark the backdrops have orange and green shapes behind those captions, and soft ink
on them was hard to read; "Guitar" was orange on orange. The five-chip sharps stages made the
whole Path page wider than the screen, which pushed the title and the session card off the
edges.
**Considered:** Moving the captions into panels (more chrome for one line of text). Shrinking
the chips (smaller than the rest of the app's chips, and still too wide in do ré mi).
**Prompted by:** Opening the dark frames of the first full run of the combined build.
**Touches:** `DrillView`, `PathView`, `CollectionView`, `FrameCatalogue`.

## 2026-12-26 — Third round: build the competitor-inspired features once, vary only the experience
**Choice:** The next round starts from `combined`, not `dev`. Features the owner called
essential and that have one obvious form (left-handed mode, tunings, the daily notification,
hands-free speech and listening, the one-minute sprint, the speed bar, boss stages, Pro totals,
the chord and scale explorers, chord progression, backing track) are built once on a shared
branch, `next-core`. Three variant branches (`next-trail`, `next-neck`, `next-daily`) then
differ only where the design is open: how the Path looks and unlocks, what a sprint is for,
where the Toolbox and hands-free live, how the day streak is shown, and which reach feature
(chord, interval or ear drill) is sketched. Each tuning is tracked like its own instrument, so
changing tuning resets nothing. Draft, awaiting the owner's review.
**Why:** Building fifteen features three times would triple the cost and the three copies would
drift; the owner's comparison is about the experience, not about three left-handed modes.
**Considered:** Three fully independent builds as in the `route-*` round (three times the work,
no extra information). One build with no variants (the owner asked for three). Resetting
achievements on a tuning change (the owner called it a hard problem; per-tuning progress avoids
the question). A note picker and video lessons (owner: too complex; not wanted).
**Prompted by:** The owner's notes on the competitor inspection of 2026-12-26.
**Touches:** new branches only. Long form:
`docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`.

## 2026-12-26 — Split the drill screen and move answer bookkeeping into one use case before the third round

**Choice:** A refactor with no change in behaviour or pixels, done on `next-core` before any
third-round feature. `DrillView.swift` (604 lines) keeps state, `body` and wiring (208 lines) and
hands values and closures to new views in the same folder: `DrillHeader` (title, session tally,
rank tag), `ComboBadge`, `DrillSetupRow` (quest button, string and note pickers), `DrillFocusRow`
(with `DrillFocus`), `DrillPromptView` (prompt, board, upcoming preview) and `DrillControlRow`
with the countdown, listening and success statuses. What a right or wrong answer writes (note
stats, daily history, player record, quests, session tally, belt) moved out of `DrillViewModel`
into the Domain type `RecordAnswerUseCase`, which also decides whether an answer was fast and
what the combo becomes, and returns a `CorrectAnswerOutcome` for the view model to show. The two
stores it writes to are reached through new Domain protocols (`DailyHistoryRecording`,
`PlayerRecordKeeping`), and `SessionProgress` moved from Presentation to Domain so the use case
can hold it. `FretboardGeometry` now owns every x-coordinate of a neck: `fretWireX`,
`stringStartX`, `headEdgeX` and `bodyEdgeX` replace the arithmetic that `FretboardView` and
`ChordFretboardView` each did themselves.
**Why:** Sprints, the speed bar, hands-free and left-handed mode all land on the drill screen. A
sprint or hands-free session that records answers through the same use case cannot drift from
the drill in what counts towards quests, the day's total or the belt. A left-handed switch
becomes a change inside `FretboardGeometry` rather than in each view that draws a neck. Smaller
drill views let three variant branches change the header or the prompt without colliding in one
file.
**Considered:** Constructing the use case inside the view model to keep its initialiser as it
was; rejected because the sprint and hands-free view models need the same instance wiring, so
the container builds it (`makeRecordAnswerUseCase`). Letting the Domain type name the concrete
stores; rejected because Domain would then depend on Infrastructure in all but its imports.
Moving the belt-promotion flags and the note-picker flag into subviews; left in `DrillView`
because their lifetime would change. Only the animation phases that one view both sets and reads
(`ComboBadge`, `DrillSuccessStatus`) became local state. Deliberately left alone: the announcement
choice (`DrillAnnouncement`, presentation copy), the fixed 12- and 15-fret counts in the two
fretboard views, `ChordFretboardView`'s own inlay height and colours, settings keys, and
`ContentView`.
**Prompted by:** The owner's worry that the third round's features would bloat the app and make
it fragile.
**Touches:** `audio_listen/Presentation/Drill/` (`DrillView`, `DrillViewModel`, six new view
files, `FretboardGeometry`, `FretboardView`, `FocusedDrill`),
`audio_listen/Presentation/Chords/ChordFretboardView.swift`,
`audio_listen/Domain/UseCases/RecordAnswerUseCase.swift`,
`audio_listen/Domain/Protocols/AnswerRecordKeeping.swift`,
`audio_listen/Domain/Models/SessionProgress.swift`, the two stores' conformances,
`AppDependencyContainer`, `audio_listenTests/RecordAnswerUseCaseTests.swift`.

## 2026-12-27 — Toolbox: four tools on the drill's own neck, sound behind a Domain protocol

**Choice:** Package 7 of
`docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md` (spec:
`docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`, Tier 2). The chord chart,
scale explorer, progression editor and backing track all draw through `ToolboxBoardView`, which
is the drill's `FretboardView` with labelled dots laid over it from the same `FretboardGeometry`.
`FretboardView` gained one optional parameter, `fretCount` (12 by default, so the drill is
unchanged), and an inlay at fret 15. The tools show `min(instrument.fretCount, 15)` frets of
whichever instrument is selected. `ToolboxToolView(tool:)` is the only entry point; it takes its
dependencies from the container, so a variant can place it anywhere. No tab was added: the frame
fixture's `startingTool` opens a tool in place of the selected tab until a tab is tapped.
Fingered chord shapes are offered only when the instrument's strings equal the standard guitar's
(`Voicings.suit`); every other instrument, and later any retuned guitar, gets the chord's notes
across the neck and one line saying so. Major and minor triads were added beside the 23 engine
qualities (`ChordQualities.triads`, found by `byId` but kept out of `all`), with barre shapes on
the low E string and, for the five commonest chords, on the A string (`Voicings+Chart.swift`).
A scale "position" is a five-fret window starting at each scale note on the lowest full-length
string, which holds every note of the scale on all five instruments. Playback timing is the pure
`BackingTrackRun` (beats from the injected clock, one chord per four-beat bar, 60–180 BPM);
`BackingTrackSession` polls it through the injected scheduler and is shared by the editor's Play
and the backing track. Sound is `ChordAudioPlaying` in Domain, `SynthChordPlayer` (AVAudioEngine
source node, decaying sine partials, a strum and a click) in Infrastructure, and
`SilentChordPlayer` whenever `soundEffectsEnabled` is off, which a frame fixture always is. Saved
progressions live in `SavedProgressionStore`; the first is free, a new one beyond that throws
`proRequired` unless Pro, and replacing or deleting an existing one is always allowed.
**Why:** One neck renderer means left-handed mode, tunings and board looks reach the tools with no
further work beyond passing the handedness to one more `FretboardGeometry`. Keeping triads out of
`ChordQualities.all` leaves the suggestion engine's 23-quality contract and its tests untouched.
A fret window is the only definition of a position that is right for fourths, fifths, re-entrant
and drone-string tunings alike. Computing the beat from the clock rather than counting timer
ticks keeps tempo changes and tests exact.
**Considered:** A new Toolbox neck view with its own drawing, or extending `ChordFretboardView`;
rejected as a third and second renderer with their own colours and fixed six strings. Showing all
24 frets of a guitar; rejected because note names stop being readable in landscape. Classic
two- and three-note-per-string boxes; rejected because they are only defined for fourths tunings.
Flat spellings (E♭, B♭) for chords and scales; left out because the whole app names notes with
sharps only and `ChordNaming` follows that. Reusing `ProgressionSession`; not used, because it
steps by hand and holds reveal state the tools do not have. Sample-accurate scheduling of the
click inside the audio engine; left for later, the first version sounds each beat when the
polled clock reaches it (10 ms poll).
**Prompted by:** The owner's wish for a chord chart, scale explorer, chord progression and
backing track after the competitor walk, and the lead's instruction that the tools must not fork
another fretboard while left-handed mode and tunings are being built beside them.
**Touches:** `audio_listen/Presentation/Toolbox/`, `audio_listen/Domain/Models/` (`Scale`,
`Scales`, `CommonProgressions`, `ProgressionDraft`, `SavedProgression`, `BackingTrackRun`,
`Voicings+Chart`, and `Codable` on `Key`, `Mode`, `ProgressionStep`),
`audio_listen/Domain/UseCases/` (`NeckNotes`, `ScaleNotes`, `ChordSound`, `KeyChords`),
`audio_listen/Domain/Protocols/ChordAudioPlaying.swift`, `audio_listen/Infrastructure/Audio/`
(`SynthChordPlayer`, `SilentChordPlayer`), `audio_listen/Infrastructure/Game/SavedProgressionStore.swift`,
`audio_listen/DI/AppDependencyContainer+Toolbox.swift`, `audio_listen/DI/FrameFixture+Toolbox.swift`,
one line each in `FrameFixture.swift`, `FretboardView.swift` (three) and `DrillSetupRow.swift`
(`SetupChip` no longer private), `ContentView.swift`, `FrameCatalogue+Toolbox.swift`.
## 2026-12-27 — Mirror every neck inside FretboardGeometry, switched by one stored flag
**Choice:** Left-handed mode is a `Handedness` value (`Domain/Models/Handedness.swift`) that
`FretboardGeometry` takes at construction. Every x it hands out (`point`, `fretWireX`,
`stringStartX`, `headEdgeX`, `bodyEdgeX`) and the x it reads in `hitTest` pass through one
private mirror, so the nut, fret wires, inlays, markers, the heatmap, the banjo's short string
and taps all flip together and y is untouched. The setting is a Bool under
`GameSettingsKeys.leftHanded`, written by the Settings switch and by `HandednessStore`; the
`handednessFromSettings()` modifier on the root view turns it into the `handedness` environment
value that `FretboardView` and `ChordFretboardView` read. Long form:
`docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`, item 8, and Package 1 of
`docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md`.
**Why:** The drill refactor left the geometry as the only place that knows an x-coordinate, so a
mirror there cannot miss a layer of the drawing or let the drawing and the hit test disagree.
An environment value set once at the root reaches every neck, including ones inside sheets,
without threading a parameter through `MasteryView`, `DrillPromptView` and the chord screens.
**Considered:** Flipping the finished view with `scaleEffect(x: -1)`; rejected because it also
mirrors the note letter inside a marker and leaves taps to be un-mirrored separately. Storing
the raw value of `Handedness` as a string; rejected because the control is a switch and a Bool
key binds to it directly, the same shape as `touchMode`. Reading the stored flag in each
fretboard view; rejected because the plan's shared interface names an environment value and the
Toolbox package's necks pick it up for free. A fixture field was needed in `FrameFixture` itself
(a Decodable struct cannot gain a stored property in an extension); only the seeding lives in
`DI/FrameFixture+LeftHanded.swift`. The frame walker gained `turnOnSwitch` and mirrors its own
fret taps when the fixture is left-handed. Beyond the four frames the plan names, the catalogue
also holds a left-handed wrong tap and a left-handed banjo, because those are the two places a
partial mirror would show. No neck in the app draws fret numbers, so there was nothing to mirror
there.
**Prompted by:** Package 1 of the path-unlock round; the spec marks left-handed as very
important.
**Touches:** `audio_listen/Domain/Models/Handedness.swift`,
`audio_listen/Infrastructure/Game/HandednessStore.swift`, `GameSettingsKeys.swift`,
`audio_listen/Presentation/Drill/FretboardGeometry.swift`, `FretboardView.swift`,
`audio_listen/Presentation/Chords/ChordFretboardView.swift`,
`audio_listen/Presentation/Root/LaunchEnvironment.swift`, `audio_listenApp.swift`,
`SettingsView.swift`, `DI/FrameFixture.swift`, `DI/FrameFixture+LeftHanded.swift`,
`audio_listenUITests/Frames/` (catalogue, fixture configuration, walker),
`audio_listenTests/HandednessTests.swift`.
## 2026-12-27 — A tuning is its own instrument for progress, and one instrument for the player

**Choice:** `Instrument.retuned(to:)` gives a tuned instrument the id `"\(familyID)@\(tuning.id)"`
and keeps the plain family id for standard tuning, so everything saved before tunings existed
still loads. Note progress, daily history, belt and Path are stored under that id and so are
separate per tuning. `PlayerRecord.blackBeltInstrumentIDs` and `finishedPathInstrumentIDs` store
the family id, so the far goals count instruments. The strings chosen for the drill
(`GameAllowedStringsStore`) are kept per family, not per tuning. A custom tuning's id and name
are derived from its notes (`custom-64-60-55-48-43-36`, "C G C G C E"). The selected tuning of
every family is one dictionary under one key (`TuningStore.selectionKey`). The tuner measures
against the nearest open string only when the tuning is not standard; in standard tuning it
stays chromatic. The Advanced page opens over Settings as a full-screen cover, and the editor
replaces the list inside it. Spec: `docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`,
section "Tunings and progress"; plan: `docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md`,
Package 2.
**Why:** The composite id needs no migration and no change to the three stores that already key
by `instrument.id`. Allowed strings per family: the choice is "which strings am I practising",
which a retune does not change, and a per-tuning copy would silently fall back to the lowest
string each time the tuning changes. Derived custom ids mean no name field and no keyboard, an
identical tuning cannot be added twice, and deleting a custom tuning then adding the same notes
again finds its progress still there. One selection key lets `ContentView` observe tuning changes
with a single `@AppStorage` and drop a focused drill built for the old tuning. A chromatic tuner
in standard tuning leaves the existing tuner frames untouched.
**Considered:** A stored `familyID` on `Instrument`; rejected because splitting the id is enough
and the stored form would have to be kept in step with it. Renaming `InstrumentStanding.instrumentID`;
rejected to keep the edit in `PlayerRecord` to the two inserts, since another package edits the
same file. Allowed strings per tuning. Free-text names for custom tunings. Showing the open-string
targets in the tuner in standard tuning too, which is arguably the better tuner but changes five
approved frames; it is a one-line change in `AppDependencyContainer.makeTunerViewModel`. Pushing
the Advanced page on a navigation stack; the app has none on iOS and the paywall already uses a
cover. Retuning the chord tabs; voicings are standard-guitar shapes, so they stay on
`Instruments.guitar`. The bass drop D (MIDI 26) sits below the custom-tuning floor of 28; the
floor applies to custom tunings only, as the plan lists that tuning by name.
**Prompted by:** Package 2 of the third round; `SelectedInstrumentStore` resolved ids only against
`Instruments.all`, so a tuned instrument had nowhere to live.
**Touches:** `Domain/Models/Tuning.swift`, `Tunings.swift`, `Instrument.swift`, `PlayerRecord.swift`,
`Domain/UseCases/StringTuner.swift`, `Infrastructure/Game/TuningStore.swift`,
`SelectedInstrumentStore.swift`, `GameAllowedStringsStore.swift`,
`Presentation/Settings/AdvancedSettingsView.swift`, `TuningEditorView.swift`, `TuningTag.swift`,
`SettingsView.swift`, `Presentation/Drill/DrillHeader.swift`, `DrillView.swift`,
`Presentation/Tuner/`, `Presentation/Path/PathView.swift` (header names the tuning),
`ContentView.swift`, `AppDependencyContainer.swift`, `DI/FrameFixture.swift`,
`DI/FrameFixture+Tunings.swift`, the frame catalogue, `audio_listenTests/TuningTests.swift`.
## 2026-12-27 — Day streak, daily reminder and Pro totals count from the player record, on the store's calendar

**Choice:** Package 3 of `docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md`
(spec: `docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`).
`PlayerRecord` gains two fields with defaults, so records saved earlier still decode:
`practisedDayStarts` (the last 400 day starts with a right answer) and `practice`, a
`PracticeTally` of right answers, wrong answers, seconds practised and summed answer time.
- A practised day is a day with at least one right answer, the same rule `practiceDayCount`
  already uses. The streak (`DayStreak.length`) counts back from today, or from yesterday when
  today has no answer yet, and is 0 after a missed day.
- The streak is always computed on the calendar `PlayerRecordStore` was built with, both when
  the drill opens and after an answer (`PlayerRecordKeeping.dayStreak(now:)`). Today's count
  still has its two sources; that was left alone.
- Seconds practised: each answer adds the time since the previous answer when that is 60
  seconds or less; otherwise it starts a new sitting and adds only its own reaction time (a
  skipped prompt that starts a sitting adds nothing). Time spent reading the screen between
  answers therefore counts, a break does not.
- All five totals come from the tally, so they count from this version on. Right answers in the
  card are not `totalCorrect`: mixing lifetime right answers with wrong answers counted only
  from now would inflate the success rate.
- "Wrong" is what `RecordAnswerUseCase.recordMiss` records, which today is a skipped prompt. A
  wrong tap or a wrong note heard is still not recorded anywhere.
- The reminder is one repeating notification. iOS cannot start a repeating notification
  tomorrow, so when today is already practised and today's reminder time is still ahead, the
  repeating one is replaced by fourteen single notifications starting tomorrow; the next launch
  on a day not yet practised puts the repeating one back. Only the first right answer of a day
  reschedules. The decision of what to schedule is a pure function
  (`LocalNotificationReminder.fireTimes`).
- The first answer of the day reaches the reminder through `ReminderRefreshingPlayerRecord`, a
  wrapper round the record store, so `RecordAnswerUseCase` did not gain a dependency.
- Under a frame fixture the scheduler is `HeldReminderScheduler`, which schedules nothing and
  answers the permission question from the fixture, so the system prompt cannot appear.
- The streak badge is hidden at a streak of 0. Fixtures seed no practised days unless a
  scenario sets `habit.streakDays`.
**Why:** One record already holds everything about the player across instruments, is saved
with logged errors, and is what the drill reads after every answer. Keeping the reminder
behind a Domain protocol keeps UserNotifications out of Domain and Presentation.
**Considered:** Deriving the streak from each instrument's daily history; rejected because the
history is per instrument and its store drops read and write failures silently. Backfilling
practised days from that history for existing players; rejected because seeded fixtures with
thirty days of history would then show a streak in every existing drill frame, and totals
start from now anyway (a record rebuilt from history on first launch does keep its days).
Counting reaction times only for time practised; rejected because it leaves out the time the
answer stays on screen and reads far lower than the time actually spent. Passing the reminder
into `RecordAnswerUseCase`; rejected to keep that file's change to the two lines the sprint
package will merge with.
**Prompted by:** Package 3 of the third round; the owner asked for a habit loop and Pro totals.
**Touches:** `audio_listen/Domain/UseCases/DayStreak.swift`, `PracticeTotals.swift`,
`Domain/Protocols/PracticeReminderScheduling.swift`, `AnswerRecordKeeping.swift`,
`Domain/Models/PlayerRecord.swift`, `RecordAnswerUseCase.swift`,
`Infrastructure/Notifications/`, `Infrastructure/Game/ReminderSettingsStore.swift`,
`PlayerRecordStore.swift`, `Presentation/Settings/ReminderSettingsRow.swift`,
`Presentation/Coach/TotalsCard.swift`, `CoachCards.swift`, `Presentation/Root/DayStreakBadge.swift`,
the drill header and view model, `MasteryView`, `SettingsView`, `AppDependencyContainer`,
`LaunchOverrides`, `DI/FrameFixture+Habit.swift`, the frame catalogue and walker.
## 2026-12-27 — Run the one-minute sprint through the drill's own view model, with pacing and input as seams
**Choice:** A sprint is a `FocusedDrill` whose `session` is `DrillSession.sprint(SprintProgress)`; the
same `DrillViewModel`, `RecordAnswerUseCase` and drill views run it. Three seams were cut for it
and for hands-free after it. `DrillPacing` (a value: countdown or not, hold after a right answer,
hold for an announcement) replaces the view model's `countdownEnabled` and `successHoldSeconds`;
`.sprint` holds for zero seconds, and a zero hold advances in the same call instead of through
the scheduler. `DrillInputFactory` (`DI/`) owns the choice of tap or microphone input, the
name-the-note probability and the focus filters that `makeDrillViewModel` used to decide inline.
`SprintProgress` owns the run: it starts at the first prompt, refuses answers after time is up,
and records the best through `SprintBestKeeping` when it finishes. The view model only starts it,
ticks it five times a second through the injected scheduler, and stops the drill when it reports
it is over. "End" finishes a sprint with the score so far rather than abandoning it, and a
sprint whose minute ran out while the player was on another tab is finished when the drill
opens. The Path offers "Sprint" beside "Start session" for the stage whose card is showing
(the current stage unless the player picks another, which is what lets a locked stage be tested
out later), and the stage card carries that stage's best. Best scores are stored per stage index
and `instrument.id`, so a retuned instrument keeps its own. In free practice the sparks sit
behind the fretboard and reach eight points past its edge, starting at a three combo; in a
sprint the speed bar has its own row under the header.
**Why:** One recording path means a sprint answer cannot count differently from a drill answer
towards belts, quests, trophies and the day. A pacing value was enough: the sprint differs from
a session only in two durations and a flag, so a strategy object would have been indirection
with one caller. Sparks behind the board cannot cover the prompt, the header or the controls at
any combo, which stars scattered over the backdrop would have done, since every free area of
the drill's backdrop is a row of text.
**Considered:** A separate `SprintViewModel`; rejected because it would copy the input plumbing,
the microphone permission flow and the prompt selection. Having `RecordAnswerUseCase` store the
best; rejected to keep that file's change to two lines while the habit package edits it too.
`SprintProgress` in `Presentation/Drill` as the plan's file list says; placed in `Domain/Models`
beside `SessionProgress` because the Domain use case holds it. Offering "Sprint" while a counted
session is under way; left out because the session card has no room for a third button and
starting a sprint replaces the session under way. Sparks from the first right answer; rejected
because every "correct" frame of the app would then carry one or two stray stars.
**Prompted by:** Package 4 of `docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md`
(spec: `docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`).
**Touches:** `Domain/Models/SprintRun.swift`, `SprintProgress.swift`, `Domain/UseCases/SpeedMeter.swift`,
`RecordAnswerUseCase.swift`, `PathSessionBuilder.swift`, `Domain/Protocols/SprintBestKeeping.swift`,
`Infrastructure/Game/SprintBestStore.swift`, `DI/DrillInputFactory.swift`, `AppDependencyContainer.swift`,
`DI/FrameFixture+Sprint.swift`, `Presentation/Drill/` (`DrillPacing`, `DrillViewModel`, `DrillView`,
`DrillHeader`, `DrillControlRow`, `DrillPromptView`, `SprintHeaderView`, `SprintResultCard`,
`SpeedBarView`, `ComboSparksBackdrop`, `SparkCanvas`), `Presentation/Path/PathView.swift`,
`ContentView.swift`, `FrameCatalogue.swift`, `FrameWalker.swift`.

## 2026-12-27 — Five packages merged; captures run one at a time; a wrong tap counts toward the totals
**Choice:** Left-handed mode, tunings, the habit package, the Toolbox and the sprint are merged
into `next-core` (557 unit tests, 106 script tests). The Toolbox board takes the player's
handedness. A wrong tap in tap mode counts as one wrong answer per prompt in the Pro totals
and does not touch the note's learning state; in microphone mode only skips count, because
stray detections are not answers. From here on only one frame capture runs at a time and
simulators are shut down between runs.
**Why:** Five packages capturing at once took the Mac to its per-user process limit (about
2,666; each booted simulator holds about 220) and no shell could start, so four packages
finished without approved frames. The totals card showed "wrong" as skips only, which made the
success rate meaningless.
**Considered:** Counting every wrong microphone detection (overtones and room noise would
count as mistakes). Demoting the note on a wrong tap (changes how notes are learned, which
nobody asked for).
**Prompted by:** The package reports of 2026-12-27 and the stalled run.
**Touches:** `DrillViewModel`, `RecordAnswerUseCase`, `ToolboxBoardView`, the merge.

## 2026-12-27 — The drill header gives way in steps; a finished sprint reads 0:00; locked totals are never drawn
**Choice:** Five direction choices from the frame review of the merged packages.
(1) `DrillHeader` lays itself out with `ViewThatFits` over three densities: the belt tag reads
"White belt", then "White", then shows the belt picture alone with the tuning tag reduced to its
fork and the title allowed to scale. The combo badge and the title are never the ones to
shrink before that last step, the badge is only in the row from a combo of 2, and it reserves
the room its growth to 1.25× needs.
(2) `SprintResult` carries `endedEarly`; the card is headed "Sprint ended" after a tap on End
and "Time is up" only when the minute ran out. A finished sprint shows 0:00 in the pill either
way.
(3) A free player's Totals card is given placeholder text, redacted and blurred; the real
figures never reach the view.
(4) The Advanced page's sentence about each tuning keeping its own progress sits on the
heading's line instead of under the grid.
(5) The Toolbox chord rows fade out over their last 24 points instead of ending on a hard edge.
Also: `scripts/frames.py` finds the home indicator by its shape (five rows all lighter or all
darker than every row around them, in at least half of the indicator's columns, not running
past either end) instead of by a 25-level contrast; fixtures with a practice history (`midway`,
`complete`) always seed the practice totals, and the `seededTotals` fixture switch is gone.
**Why:** (1) The belt tag was the only fixed-size, top-priority item, so when the day flame
widened it the combo badge lost letters, and an invisible "0 combo" badge took the room the
title needed beside a tuning tag. The belt's name is the least needed text while a combo is
running: its picture stays. (2) Under a fixture the clock stands still, so the catalogue can
only end a sprint with End; the frames then showed "Time is up" beside a pill frozen at 0:42.
The two endings are different facts, and once the result card is up there is no time left to
play. (3) A 5-point blur left 1840 and 212 readable. (4) With nine tunings the sentence was cut
by the bottom edge; on the heading's line it is always whole and ten tunings fit without
scrolling. (5) Seven seventh chords need about 600 px and the row has about 475, so the row has
to scroll in most keys; a fade says so, a slice looks broken. The dark-mode indicator differs
from dark paper by as little as 5 levels and turns from lighter to darker over artwork, which no
single contrast floor can catch without also catching card shadows.
**Considered:** Dropping the word "belt" everywhere (changes every drill frame for a problem
that only shows with a combo). Letting the title truncate (the reviewer's defect 4). Keeping
the frozen remaining time on an early end (truthful, but reads as a paused sprint beside a
result card). A stronger blur over the real totals (still draws them; a later change to the
blur would leak them again). `scrollToEnd()` in the catalogue for the tuning sentence (shows it
in the frame, leaves it cut for the player). Narrowing the Triads/Sevenths switch or the chips
(saves about 50 px of the 125 needed, and nothing in keys with sharps). Making the fixture
script the first prompt for the Drop D frame (the walker's existing `skipUntilPromptIsNot`
already reaches a fretted note). Lowering the detector's contrast floor alone (flags the shadow
under the collection cards).
**Prompted by:** The reviewer's list of 2026-12-27 on the frames of the five merged packages:
truncated combo badge and title, readable locked totals, cut caption, sliced chip, zero totals
beside a full weekly report, "Time is up" after End, and fourteen dark frames carrying the home
indicator that the detector passed.
**Touches:** `Presentation/Drill/DrillHeader.swift`, `ComboBadge.swift`, `SprintResultCard.swift`,
`DrillViewModel.swift`, `Domain/Models/SprintRun.swift`, `SprintProgress.swift`,
`Presentation/Settings/TuningTag.swift`, `AdvancedSettingsView.swift`,
`Presentation/Coach/TotalsCard.swift`, `Presentation/Toolbox/ToolboxControls.swift`,
`ProgressionEditorView.swift`, `DI/FrameFixture.swift`, `DI/FrameFixture+Habit.swift`,
`FrameCatalogue.swift`, `FrameCatalogue+Toolbox.swift`, `FrameFixtureConfiguration.swift`,
`scripts/frames.py`, `scripts/test_frames.py`.
## 2026-12-27 — Path stages are regions and bosses with identities of their own; one pass rule is handed in; a view model carries the Path
**Choice:** `GuidedPath.stages(for:)` now lays each chapter out as one-string regions in blocks of
two or three, each block followed by a boss holding every note of the block (six strings: two
bosses of three; five: three and two; four: two and two), and ends on one boss over the whole
neck in a fourth chapter, `PathChapter.wholeNeck`. Guitar has 25 stages. A stage's `id` no longer
is its position: a region is `chapter * 100 + string`, a boss `chapter * 100 + 50 + its number in
the chapter` (`PathStageIdentity`), and sprint bests stay keyed by that `Int` through the
unchanged `SprintBestKeeping`. `PathProgress.init(stages:stats:sprintBests:rule:)` takes a
`PathPassRule`; a best sprint of 60 completes any stage under every rule, `.sprintOnly` accepts
nothing else, and `.learnThenStars` and `.either` both also accept three quarters of the notes
learned, so those two differ only in what a variant says and draws. The rule on this branch is
the one line `ReleaseScope.pathPassRule = .either`. `PathProgressBuilder` (sprint bests plus the
rule) builds the progress everywhere it is needed: the Path, `InstrumentStanding.hasFinishedPath`
(so `RecordAnswerUseCase` and `PlayerRecordStore.bringUpToDate` take it) and the frame fixture.
`PathViewModel` loads stats and bests, holds the selected stage and the lesson on show, and
builds the three drills a stage can start (`sessionDrill()`, `sprintDrill(for:)`,
`unlockedNotesDrill()`); `PathView` only draws. Six lessons (`PathLessons`) are attached when the
stages are built: the first four regions carry reading a prompt, strings and frets, the sprint
and hands-free; the first boss carries the boss; the first sharps region carries sharps. A lesson
shows once, in place of the stage card, when the player selects or rests on a stage that is not
locked; "Got it" records it in `PathLessonStore`; the stage card's "Lesson" link shows it again.
The stage card has about 136 points of height on a landscape phone, so nothing got a row of its
own: "Lesson" is a link in the eyebrow row, the eyebrow uses the chapter's short title, a
completed stage shows "Practise these notes" where its note was, and "Got it" sits under Riff.
A completed five-sharp stage in solfège (two rows of chips plus the button) still runs past the
bottom of the screen; that frame is left unapproved.
**Why:** Inserting bosses moves every later stage, so a best keyed by position would have landed
on another stage; an `Int` identity built from chapter and string survives any reordering and
leaves the sprint package's protocol and store untouched. One rule value and one builder keep a
variant's change to a line and keep the "Path finished" far goal honest under `.sprintOnly`.
Because a boss needs three quarters of the same notes its regions need three quarters of, a boss
is already complete when its regions were learned: a player of the previous build sees every
learned stage and its boss done with nothing to replay, and Riff still stands past the last
finished stage. The lesson replaces the stage card rather than covering the page, so nothing on
the Path is ever blocked by it.
**Considered:** A string identity ("lowNaturals.string6"); clearer to read but it changes
`SprintBestKeeping`, `SprintProgress`, the container and `ContentView` while the hands-free
package edits them. A boss that must be sprinted under every rule; it would put returning
players behind a boss they never saw. Leaving `hasFinishedPath` on learned notes only; under
`.sprintOnly` the far goal could then never be reached. A lesson as an overlay with a scrim; the
palette has no scrim colour and it would cover "Start session" in every walkthrough. One boss
per chapter on four-string instruments; rejected to keep "a boss follows two or three regions"
true everywhere.
**Prompted by:** Package 6 of `docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md`
(spec: `docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`, Tier 1 items 1, 2, 5, 6).
**Touches:** `Domain/Models/GuidedPath.swift`, `PathLesson.swift`, `Domain/Protocols/PathLessonKeeping.swift`,
`Domain/UseCases/PathSessionBuilder.swift`, `InstrumentStanding.swift`, `RecordAnswerUseCase.swift`,
`Infrastructure/Game/PathLessonStore.swift`, `PlayerRecordStore.swift`, `GameSettingsKeys.swift`,
`Presentation/Path/` (`PathViewModel`, `PathView`, `PathMapView`, `PathLessonCard`),
`Presentation/Root/AppTab.swift`, `ContentView.swift`, `DI/AppDependencyContainer.swift`,
`DI/FrameFixture.swift`, `DI/FrameFixture+Path.swift`, `FrameCatalogue.swift`, `FrameCatalogue+Path.swift`,
`FrameFixtureConfiguration.swift`, the Path tests.
## 2026-12-27 — Hands-free is the microphone drill with a coordinator that speaks before it listens
**Choice:** Hands-free is not a second drill. `DrillViewModel` takes an optional
`HandsFreeCoordinator` and consults it at the two points the sprint author named: where a prompt
begins playing and where an answer is handled. With hands-free on, the prompt is spoken
("A, sixth string") and the view model subscribes to the input only when the speaker reports it
has finished; the prompt's start time is reset at that moment, so the reaction time runs from the
end of the speech. The input engine itself is started before the first utterance, so the audio
session is already in play-and-record when the synthesiser speaks; "not listening" means not
subscribed, not engine off. A right answer says "Right" (plus a short spoken form of an
announcement) and the next prompt follows when that speech ends: the speech replaces the
one-second hold. In a sprint nothing is said for a right answer. The first wrong note of a
prompt is named once as "That was C", with listening paused while it is said; later wrong
notes on the same prompt are silent. A name-the-note prompt is asked as find-the-note while
hands-free is on. End, Skip, Next, time up, leaving the Drill tab and the app entering the
background stop speech at once; the last two also return the drill to its setup screen, because
a prompt whose speech was cut would otherwise wait for a "finished" that never comes. Speech
goes through `PromptSpeaking`; the app uses `SpeechPromptSpeaker` (AVSpeechSynthesizer) and,
whenever sound effects are off, as under every frame fixture, `SilentPromptSpeaker`, which
reports "finished" in the same call. The stored switch and speech rate are two UserDefaults
keys read by `HandsFreeSettingsStore`; the coordinator exists only in microphone mode.
`HandsFreeToggle` has two layouts: `.compact`, a round ear button for the drill's setup row,
and `.row`, a switch with a caption that becomes "Hands-free needs the microphone…" in tap
mode. Settings has a "Hands-free" section with the row and the speech rate. `FocusedDrill`
gained `playsByEar`, which turns hands-free on for that drill whatever the switch says.
**Why:** One view model keeps answers recorded the same way in every mode. Starting the engine
before speaking avoids a second owner of the audio session: the pitch adapter already sets
play-and-record with the speaker as default route each time a drill's engine starts, so the
speaker never touches the session. Only a round button fits the setup row on a landscape
iPhone beside the quest strip and two pickers, and only because in microphone mode the row's
gaps drop from 12 to 8 points and the two picker chips lose 4 points of padding on each side;
the tap-mode row is laid out as before. "That was C" rather than a bare "C" cannot be mistaken
for a new prompt.
**Considered:** A `DrillPacing` flag for speech (pacing is a value with no callbacks; it cannot
wait for a speaker). Having the speaker set the audio session itself (two owners of one
shared session). Rebuilding the view model when the switch
flips, as touch mode does (loses the drill under way when a variant puts the switch beside
it). A fixture option for hands-free (not needed: the scenarios tap the switch, and a launch
argument would pin the value so it could not be switched off).
**Prompted by:** Package 5 of `docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md`
(spec: `docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`).
**Touches:** `Domain/Protocols/PromptSpeaking.swift`, `Domain/Models/HandsFreeSettings.swift`,
`Domain/UseCases/SpokenPrompt.swift`, `Infrastructure/Audio/SpeechPromptSpeaker.swift`,
`SilentPromptSpeaker.swift`, `Infrastructure/Game/HandsFreeSettingsStore.swift`,
`GameSettingsKeys.swift`, `DI/AppDependencyContainer+HandsFree.swift`,
`AppDependencyContainer.swift`, `Presentation/Drill/` (`HandsFreeCoordinator`, `HandsFreeToggle`,
`DrillViewModel`, `DrillView`, `DrillSetupRow`, `DrillControlRow`, `FocusedDrill`),
`Presentation/Settings/` (`SettingsView`, `SpeechRateRow`), `FrameCatalogue+HandsFree.swift`.
## 2026-12-27 — Variant A `next-trail`: the trail keeps its shape, stars are what a sprint is for, and the Toolbox is a seventh tab
**Choice:** The pass rule on this branch is `ReleaseScope.pathPassRule = .learnThenStars`. The
trail map stays as it was and gains three things. Every stop carries `PathStarRow`, three stars
filled from the stage's best sprint by `PathStars` (20, 40, 60) with outlines for the ones not yet
earned, and the stop's name and learned count share one line under them so the map keeps its
150 points of height. A boss stop is drawn on a twelve-point amber sunburst (`BossBadgeShape`,
64 points against a region's 50) with a crown before its name. `DayStreakBadge` sits in a small
paper tag at Riff's shoulder on the map whenever the streak is above zero; `ContentView` hands the
count to `PathView` from the player record. The stage card shows the same stars beside "Best N"
(stars alone before the first sprint, so the stage's title keeps one line), says "Sprint for
stars: next star at N" on an unfinished stage and "Next star at N" or "All 3 stars" beside
"Practise these notes" on a finished one. The sprint button stays plain text: an icon on it
truncated "Start session" beside it. The sprint result card shows the stage's stars under its heading and
"Next star at N, target 60" in place of "N short of the target". The Toolbox is `AppTab.toolbox`,
third in the rail: `ToolboxView` lists the four tools as cards and opens `ToolboxToolView`; the
tool's header (`ToolboxScreen`) shows a round back button whenever the `leaveToolboxTool`
environment action is set. The open tool is held by `ContentView`, so it is still open after a
visit to another tab, and the fixture's `startingTool` now opens the Toolbox tab on that tool.
Leaving the Drill tab in microphone mode now ends the drill and stops its input engine
(`DrillViewModel.leaveDrill`), because a Toolbox tool's chord player takes the audio session for
playback. Hands-free stays the round ear button on the drill's setup row in microphone mode.
**Why:** Under `.learnThenStars` a stage finishes when its notes are learned and a boss finishes
with its regions, so nothing but the stars asks the player to come back; they therefore show
everywhere a stage shows, always as three places with the empty ones outlined. Stars and the
count on one line cost no height, where a row of their own would have pushed the boss's text out
of the map panel. The sunburst sits behind the marker rather than above it because every chapter
label, and the last boss's own "Whole neck" label, occupies the band above a raised stop. The
back button lives in the one header all four tools share, so no tool needed a change.
**Considered:** A crown above the boss marker (collides with the chapter label on the last
stage). The streak in the Path header (not beside Riff, which is what the owner asked for). Stars
only on finished stages (an unfinished stage's sprint would then look like it earns nothing).
Presenting tools as a sheet over the Toolbox list (a second navigation idiom, and a sheet over a
running drill is the audio hazard the Toolbox package warned about). Keeping the drill's engine
running across tabs as before (two owners of the audio session once the Toolbox is one tap away).
**Prompted by:** The variants table of `docs/superpowers/plans/2026-12-27-path-unlock-and-toolbox.md`
(spec: `docs/superpowers/specs/2026-12-26-path-unlock-and-toolbox-design.md`, column A).
**Touches:** `Presentation/Root/AppTab.swift`, `ContentView.swift`, `Presentation/Path/`
(`PathMapView`, `PathView`, `PathStarRow`), `Presentation/Toolbox/` (`ToolboxView`,
`ToolboxControls`), `Presentation/Drill/` (`SprintResultCard`, `DrillViewModel`, `DrillView`),
`DI/FrameFixture.swift`, `DI/FrameFixture+Path.swift`, the frame and walkthrough catalogues,
`AppTabTests`, `DrillViewModelTests`.

## 2026-12-27 — Draw nothing of a free player's figures in locked coach cards, and keep a stage's notes on one row
**Choice:** `coachContentLocked` now redacts its content to placeholder bars before blurring it, so
every locked coach card gets the treatment the Totals card had. `MasteryView` hands the Mastery
and Weekly report cards empty shares and an empty history while the player is not subscribed, so
neither a number nor a filled mastery bar exists to be read through the blur. A Path stage card
whose note chips do not fit one row at full size draws them on one row of smaller chips whose
names may shrink to 70 percent of caption size, instead of wrapping to two rows. A sprint fixture seeds its best
on the stage it sprints (the current one) only.
**Why:** A blur of 5 points left the weekly sentence and the mastery counts legible. One modifier
keeps the three cards from drifting apart again. Two chip rows made the card about 40 points
taller than a landscape iPhone has under the map, whatever the note names; the page has no
spare row to give back, so the width had to. Seeding every stage made a stage that was never
sprinted show a best, which read as a bug in how bests are keyed (they are keyed by `stage.id`
and that was correct).
**Considered:** A stronger blur (still leaks the shape and length of the real figures). Hiding
figures inside each card as `TotalsCard` does (three copies of the same rule). A text-link
"Practise these notes" to save a row (changes every finished stage card). Narrowing the session
column so five full-size chips fit (truncates "Start session").
**Prompted by:** The frame review of `next-core`: `path-finished-solfege--map` ran off the
screen, `progress-*--insights` showed real numbers, `sprint--path-after` showed 23 / 60 on
stage 5.
**Touches:** `Presentation/Coach/CoachCards.swift`, `TotalsCard.swift`,
`Presentation/Drill/MasteryView.swift`, `Presentation/Path/PathView.swift`,
`DI/FrameFixture+Sprint.swift`, `DI/FrameFixture.swift`, `FrameCatalogue.swift`.

## 2026-12-27 — Three variants built from `next-core`; captures narrowed and videos given their own slot
**Choice:** `next-trail`, `next-neck` and `next-daily` were cut from `next-core` before its last
baseline fixes and each merged those fixes afterwards. Each variant recaptured only the scenarios
it changes rather than the whole catalogue, and video recording got a lock of its own
(`video.lock`) beside the frame-capture lock, both taken with an atomic `mkdir`. The comparison
page for the owner is https://claude.ai/artifact/BdhSVxUg1HMqMjWEzLKD3e (private).
**Why:** Waiting for the base to be fully approved would have cost about forty minutes of idle
variant work, and the queue for one simulator slot, not the size of a capture, was what slowed
the run. A recording uses one simulator, so frames plus one recording stays at three, far under
the ten that froze the machine. The `pgrep` guard used earlier could match its own waiter.
**Considered:** Full catalogue runs per variant (three more 25-minute runs for a rail that gains
one icon); relying on unit tests for unchanged screens (every defect found this round was
visual and passed the unit tests).
**Prompted by:** The owner asking on 2026-12-27 whether capturing could be kept local to the
change.
**Touches:** The three variant branches; scenarios outside each variant's representative set
still carry six-icon baselines and will show as changed on a full run.

## 2026-12-28 — Next round varies the learning order; a star finishes a stage
**Choice:** The next variants differ in the order the Path teaches notes, chosen from research
into how the fretboard is memorised; if the research shows a consensus only one build is made.
Shared by all: stars at 10, 30 and 60 right answers in a minute, at least one star needed to
finish a stage, the speed bar small beside the flame and shown in free practice too (fast is
under 1 second by touch, under 2 by microphone), a space background that deepens with a fast
run in three strengths, the trail with a flip to the neck, variant A's boss, a right tap in
touch mode sounding its note and a wrong one staying silent. Long form:
`docs/superpowers/specs/2026-12-28-stars-speed-bar-and-neck-flip-draft.md`.
**Why:** The owner judged that the trail and neck flip only earn their place if the order of
the segments has a reason that leads on to chords. Layout was explored last round.
**Considered:** Three more layout variants (already compared); stars as a bonus on top of
learning (the owner wants the sprint to be the gate).
**Prompted by:** The owner's review of `next-trail`, `next-neck` and `next-daily` on 2026-12-28.
**Touches:** `Domain/Models/GuidedPath.swift`, `SpeedMeter.swift`, `Cosmetic.swift`, the Path
and Drill presentation, a new single-note player.

## 2026-12-28 — Stars stay a bonus, tools are all open, the voice speaks only the target
**Choice:** Reverses part of the entry above: a star is not needed to finish a stage; the
`.either` rule stays and stars at 10, 30 and 60 sit on top. All four tools are open from day
one. Hands-free no longer says "Right" or "That was D". Space mode follows the combo (answers
under 3 seconds), while the speed bar follows sub-second answers. The learning-order research is
in `docs/research/2026-12-28-fretboard-learning-order.md`; the order itself is not yet chosen.
**Why:** Requiring a star would have shown returning players' learned stages as unfinished.
**Considered:** Requiring a star while keeping old unlocks (two kinds of finished stage).
**Prompted by:** The owner's second set of answers on 2026-12-28.
**Touches:** The draft spec; `SpokenPrompt.swift`, `HandsFreeCoordinator`, `ToolboxUnlock.swift`.

## 2026-12-28 — One build on the roots-first order, adapted per instrument
**Choice:** The next round is a single build. The Path teaches the two root strings first,
naturals before accidentals, then the other strings as octaves of those, and closes with
one-note-on-every-string drilling. Each instrument gets its own order from the strings that
hold its chord roots. Stars unlock fretboard colours. Hands-free speaks note and string only.
The day streak moves to the opening screen.
**Why:** The research (`docs/research/2026-12-28-fretboard-learning-order.md`) found a majority
for these parts and treats string-first and note-first as two halves of one method; this order
gives every stage a reason that leads to chords.
**Considered:** Three variants (roots first, one note everywhere, zones); zones reach barre
roots last, and note-first leaves beginners searching.
**Prompted by:** The owner's choice on 2026-12-28.
**Touches:** `Domain/Models/GuidedPath.swift` and the per-instrument stage lists, `Cosmetic.swift`,
`SpokenPrompt.swift`.

## 2026-12-28 — Build the roots round on `next-roots` in packages
**Choice:** `next-roots` is cut from `next-trail`. Three packages run side by side in their own
worktrees (speed bar and space mode; tap sound and hands-free voice; stars, colours, day count
and answer-speed gradient). The Path order, its reasons and the trail-to-neck flip follow as a
fourth package once the research on stage reasons and on other instruments is in. Fretboard
colours unlock at 5, 12, 20, 32, 45 and 60 stars. Space mode steps at combos of 10 to 2000 in
free practice only. The answer-speed gradient is part of this round.
**Why:** The three packages share few files, and the Path order is the only part that waits
on research. `next-trail` already has the stars, the boss look the owner chose and the Toolbox
tab with every tool open.
**Considered:** One worker doing everything in sequence (slower, no merge risk); starting from
`next-core` (would mean rebuilding the trail and the boss).
**Prompted by:** The owner's go-ahead on 2026-12-28, with the instruction to run unattended.
**Touches:** Branches `next-roots`, `roots-pkg-speed`, `roots-pkg-audio`, `roots-pkg-stars`.

## 2026-12-28 — The Path is a written order per instrument, each stage with its reason, on a trail that flips to the neck
**Choice:** `GuidedPath` no longer derives stages from the tuning. Each instrument has a plain list
of stage plans (`PathOrders+Guitar.swift` and its siblings for bass, ukulele, banjo and mandolin):
an identity, a chapter, region or boss, string-and-fret positions, and the reason shown to the
player. Guitar follows `docs/research/2026-12-28-guitar-stage-reasons.md` (24 stages); the others
follow `docs/research/2026-12-28-other-instruments-order.md` (24, 20, 20 and 19 stages).
- A stage is its positions. In another tuning the positions stay and the names follow the
  tuning; the written reasons and the boss descriptions are hidden there, since they speak of
  standard tuning, and one line says so.
- A note in this app is a name on a string, so fret 12 is the same item as the open string. The
  plans list fret 12 where the research does and the neck view draws it, but every drill asks
  frets 0 to 11, which gives the final boss one answer per string. The banjo's short string
  has no D inside frets 0 to 11, so the listed S5/12 is dropped.
- The closing boss of every instrument, and the "one natural" and "one accidental" bosses before
  it, ask their items in order: one note on each string from the lowest, then the next note in
  fourths order (`PromptSequence`, `FocusedDrill.asksInOrder`). Other bosses stay shuffled.
- New stage ids are 1000 plus the stage's number in its list; the order before used 0 to 350.
  Sprint bests saved under old ids are never read again. Learned notes still complete whatever
  new stage holds them.
- The stage card gains one line, "why now", cut to fit one line. "Why it matters" and "Good
  time to learn" open in Riff's card, which now takes the whole row under the map and is shown
  unasked only when the player arrives at a stage. The old six lessons are gone. Note names
  written as `{E}` in a reason follow the notation setting; chord names stay as written.
- A narrow panel at the end of the map flips between the trail and the neck and the choice is
  kept in `pathMapStyle`. The neck fits the panel without scrolling, draws frets 0 to 12, colours
  a cell by the stage that introduces it (finished, reachable, fogged), outlines the selected
  stage as its runs of frets, and lists bosses as numbered pills. A caller can pass a colour per
  learned note (`colourOfLearnedNote`) for the answer-speed gradient.
**Why:** The owner asked for an order with a reason that leads on to chords; a derived order
cannot carry per-stage reasons or follow the research's stage boundaries. Positions rather than
note names keep "fret 5 equals the next open string" true of the picture in every tuning. The
reason card is too long for half the row on a landscape iPhone, and a one-line reason is all
the stage card has height for.
**Considered:** Keeping stages by note name under retuning (a "naturals" stage stays natural, but
the coordinator's rule and the fret-based reasons point the other way). Keying items by fret so
fret 12 is drilled apart from the open string (changes every saved statistic). A scrolling neck
with brackets for bosses as on `next-neck` (eight bosses on bass do not fit as brackets). Showing
the reason card on every newly selected stage (it would open while browsing the map).
**Prompted by:** The owner's third and fourth answers in
`docs/superpowers/specs/2026-12-28-stars-speed-bar-and-neck-flip-draft.md` and the two research
reports.
**Touches:** `Domain/Models/GuidedPath.swift`, `PathStagePlan.swift`, `PathStageReason.swift`,
`PathOrders+*.swift`, `PromptSequence.swift`, `SelectNextPromptUseCase.swift`,
`Presentation/Path/` (all files; `PathLessonCard`, `NeckMapView`, `NeckMapLayout`,
`PathMapStyle`, `PathStageNaming`, `PathStageWhyNowLine` are new or rewritten),
`DrillViewModel.swift`, `FocusedDrill.swift`, `DI/FrameFixture*.swift`, the frame catalogue.
## 2026-12-28 — Right taps sound a synthesised pluck; hands-free speaks the target and nothing else
**Choice:** A right tap in touch mode sounds its note through `PluckedNotePlayer`, behind the
Domain protocol `NotePlaying`. The sound is a sum of decaying harmonics of the exact
equal-tempered frequency (`PluckedStringVoice`), shaped per instrument family by
`PluckedStringTimbre`: guitar, bass, ukulele, banjo and mandolin each have their own pluck
position, harmonic roll-off, sustain and damping, and the mandolin sounds two strings three
cents apart. The player never sets the audio session. A touch drill keeps the `.ambient`
category `TouchInputSource` already chose, so notes follow the ring/silent switch like the combo
sounds; the microphone adapter still sets play-and-record each time it starts. The real player
is only handed to a drill in touch mode with sound effects on (`TapSound.isAvailable`); every
other drill gets `SilentNotePlayer`. The engine is started when the drill's input starts and
paused when the drill is left. The switch "Play notes on tap" (`playNotesOnTap`, on until
chosen) is read at each tap. Hands-free now speaks only "note, string": "Right", "That was D"
and the spoken announcements (quest done, trophy earned, goal reached) are gone, a right answer
moves on after the usual one-second hold, and a prompt not yet answered right is said once more
six seconds after the app started listening. A wrong note does not cancel that repeat, and the
reaction time of a repeated prompt still counts from its first saying.
**Why:** Harmonics summed at the note's frequency are in tune by construction, where a
Karplus-Strong delay line needs fractional-delay correction to stay within a cent on high
notes. Leaving the session alone means touch mode can never take the microphone's category
away. The microphone hears stray notes all the time, so "nothing heard" would have been an
unreliable test for an unanswered prompt.
**Considered:** Karplus-Strong (pitch error of tens of cents above the twelfth fret without
extra filtering); bundled samples (licence and size); `.playback` so notes ignore the silent
switch (a second category for touch mode, and a surprise for a muted phone); one shared
`AudioSessionUse` type for all three categories (would have meant rewriting the microphone
path, which cannot be checked without a device); repeating the prompt only when no note at all
was heard; restarting the reaction clock after the repeat (would count a prompt heard twice as
a fast answer).
**Prompted by:** The owner's fourth answers on 2026-12-28: a tap sound with its own switch and
one plucked sound per instrument; hands-free with no voice after the answer and one repeat
after six seconds.
**Touches:** `Domain/Protocols/NotePlaying.swift`, `Domain/UseCases/TapSound.swift`,
`Infrastructure/Audio/Plucked*.swift`, `SilentNotePlayer.swift`, `TapSoundStore.swift`,
`DI/AppDependencyContainer+TapSound.swift`, `DrillViewModel.swift`, `HandsFreeCoordinator.swift`,
`SpokenPrompt.swift`, `SettingsView.swift`. Nobody has heard the sound yet; the timbre numbers
are a first guess to tune on a phone.
## 2026-12-28 — Stars open boards by a total over every instrument; answer pace is a smoothed time
**Choice:** Stars are earned at 10, 30 and 60 right in the one-minute sprint and finish nothing:
a stage is finished by learning its notes or by a sprint of 60, so `PathPassRule` and
`ReleaseScope.pathPassRule` are removed rather than left with one case. The six boards that came
with trophies now open at 5, 12, 20, 32, 45 and 60 Path stars. The total is the sum of the stars
of every stored sprint best, on every instrument and tuning (`SprintBestStore.totalStars`), not
the stars of the instrument on screen. A board owned through its trophy before the change is
kept: `PlayerRecord.boardIDsKeptFromTrophies` is filled once, at the first launch that finds it
missing, with the boards whose old trophy is already earned, and `CollectionAccess` treats a kept
board as unlocked whatever its rule. A new player is stored with an empty set at first launch.
Every reachable stage has a "Free play" button for its own notes beside the older "All
unlocked". The day-streak badge is gone from the Path map and the drill header; the drill setup
states the run in words at the left of the Start button and shows nothing when there is no run.
Each note keeps `ItemStats.smoothedReactionTime`, an exponential average (weight 0.3) of right
answers capped at 6 s, in which a miss counts as a 4 s answer; `PaceScale` maps it to 0...1 and
`Palette.pace` to a blue, pale yellow, orange gradient that the Progress heat map draws, with the
dot also growing with pace and a jade ring marking a mastered note. Boxes still decide learned,
mastered and the Path.
**Why:** Summing over instruments keeps the last board reachable on a four-string instrument,
whose own Path may hold fewer than 60 stars, and means switching instrument never locks a board.
Reading the total from every stored best, rather than from the stages of today's Path, keeps a
star counted when the stage order is replaced later this round. A one-time kept set is the only
way to honour "nobody loses a board" while a trophy earned from now on opens none. The saved
stats do not record whether an answer was tapped or played, so one smoothed time is kept and the
scale is chosen by the input mode in use when Progress is opened: hot at 1 s and cold at 3 s for
tapping, 2 s and 4 s for the microphone. Size and the ring carry pace and mastery for a reader
who cannot tell the colours apart.
**Considered:** The best single-instrument total (a ukulele player could never reach 60). A
high-water mark in the player record (a second copy of what the stored bests already say).
Letting the old trophies keep opening boards alongside stars (then nothing has changed). A
separate pace per input mode (needs a migration and doubles the stats for a display nuance). A
streak line under the setup row (costs fretboard height on a phone). Keeping "N of M learned"
and the next-star caption on the stage card (no room beside the buttons; the map shows the count
and the title row the stars).
**Prompted by:** The owner's fourth answers in
`docs/superpowers/specs/2026-12-28-stars-speed-bar-and-neck-flip-draft.md` and the stars package
of the roots round.
**Touches:** `Domain/Models/GuidedPath.swift` (`PathStars`, `PathProgress`), `Cosmetic.swift`,
`PlayerRecord.swift`, `ItemStats.swift`, `SprintRun.swift`, `SprintProgress.swift`,
`Domain/UseCases/PaceScale.swift`, `DayStreak.swift`, `UpdateItemStatsUseCase.swift`,
`Infrastructure/Game/SprintBestStore.swift`, `PlayerRecordStore.swift`, `Presentation/Path/`,
`Presentation/Collection/`, `Presentation/Drill/` (`MasteryView`, `FretboardView`,
`SprintResultCard`, `DayRunLine`, `DrillHeader`, `DrillView`), `Presentation/Theme/PaceColour.swift`,
`DI/FrameFixture.swift`, `audio_listenUITests/Frames/FrameCatalogue+Stars.swift`.
## 2026-12-28 — Speed bar is a draining meter in the header; space mode is a Canvas behind free practice
**Choice:** `SpeedMeter` is a value type fed with each right answer's reaction time and the clock.
A fast answer adds 0.15; the bar drains 0.05 a second by touch and 0.025 a second by microphone;
it is rainbow while it is at least 0.85 full and the last eight right answers average under the
threshold (1 second by touch, 2 by microphone). The bar is 72, 56 or 40 points long depending on
the header's density, sits left of the flame, and shows whenever a drill is under way, in the
sprint, Path sessions and free practice alike. Space mode maps the combo to eleven steps
(`SpaceDepth`), and a pure `SpaceScene` says what each of the three strengths draws at each step;
`SpaceBackdrop` draws it in one Canvas between the room picture and the content. It runs in free
practice only, meaning a drill with neither a sprint nor a session goal. Bare text on the
background (title, prompt, next preview, status line) gets a paper capsule while space is showing.
The strength is the `spaceMode` setting (Off, Quiet, Medium, Full; Medium by default), with a
temporary picker in Settings.
**Why:** "Full" cannot be an exact 1.0 because the bar starts draining the moment it fills, so the
rainbow would flicker off between two answers; 0.85 holds it for three seconds. A free-practice
answer is followed by a one-second hold, and a played note may take two seconds, so at the touch
drain a microphone player gaining 0.15 every 2.6 seconds would net almost nothing; halving the
drain gives both modes about the same climb. The background turns dark in light mode, where the
title and prompt are dark ink drawn straight on it; a capsule of paper behind them keeps them
readable at every depth without recolouring the fretboard or switching the whole screen to dark.
**Considered:** Rainbow only at exactly full (flickers). One drain rate for both modes (microphone
bar never fills). Hiding the empty bar (the header would jump on the first answer). Forcing the
dark colour scheme over the drill in space (recolours panels and the fretboard, which must keep
its colour). A strength option inside the frame fixture (the `-spaceMode` launch argument already
does it, as `-notationStyle` does). Space in Path sessions too (the owner said free practice only).
**Prompted by:** The owner's fourth answers on 2026-12-28 and the roots-round package brief.
**Touches:** `Domain/UseCases/SpeedMeter.swift`, `SpaceDepth.swift`, `Presentation/Drill/`
(`SpeedBarView`, `SpaceBackdrop`, `SpacePlate`, `DrillHeader`, `DrillView`, `DrillViewModel`,
`DrillPromptView`, `DrillControlRow`, `ComboSparksBackdrop`), `SettingsView`, `GameSettingsKeys`,
`LaunchOverrides`, `FrameFixture` (`startingFastAnswers`), `FrameCatalogue+Speed.swift`,
`WalkthroughCatalogue.swift`. Drill frames outside the captured set still carry baselines without
the bar and will show as changed on a full run.

## 2026-12-28 — The neck view colours finished notes by answer speed
**Choice:** On the Path's neck view a finished stage's notes take the stars package's pace colour
(`PaceScale`, `Palette.pace`), with the `PaceLegend` in a strip under the board; notes still to
come stay dark with a pale ring, locked ones stay under fog, and a finished note never answered
stays jade.
**Why:** The owner asked for the answer-speed gradient this round, and the neck is where a
player looks for which notes are slow.
**Considered:** The legend inside the boss column (too narrow for it, and full on bass with
eight bosses); the legend over the board (hides notes).
**Prompted by:** The coordinator's instruction after the stars package merged.
**Touches:** `Presentation/Path/NeckMapView.swift`, `PathView.swift`, `ContentView.swift`.

## 2026-12-28 — Hands-free answers get a right and a wrong sound; Next keeps the combo; a locked stage names the stage before it
**Choice:** While hands-free is on, every right answer plays `answer-right.wav` (two quick high
notes) and a wrong note plays `answer-wrong.wav` (two low buzzy notes falling a tritone), both
made by `scripts/generate_combo_sounds.py` and played through `BundledAnswerCuePlayer` behind the
Domain protocol `AnswerCuePlaying`. The combo sounds are not played while hands-free is on
(`DrillViewModel.playsComboSounds`), so one answer makes one sound that always means the same
thing; every other mode sounds as before. The wrong sound takes listening away for half a second
(`AnswerCue.secondsHeldFromListening`), the way speech does, so the microphone cannot hear it as a
played note; a spoken repeat that starts meanwhile wins. `WrongNoteCueGate` decides whether a
wrong note deserves the sound: the same note heard again within a second is the same note still
ringing and stays silent, and whenever listening starts again the last note heard, the right one
included, is taken to have been ringing all along. The sounds go through `AVAudioPlayer` like
the combo sounds and never touch the audio session. Under a fixture, or with sound effects off,
the player is `SilentAnswerCuePlayer`.
- The Next button in free practice calls `start()`, which used to put the combo back to its
  starting value. It now does that only from idle, so Next moves on with the combo kept and no
  miss recorded. Skip still records a miss and clears the combo.
- A locked stage's card reads "Opens when stage N is finished." with N the stage just before it
  (`PathStageNaming.whatOpens`), not the furthest stage the player has reached.
- For the walkthrough videos a fixture can give the runs after the first their own starting combo
  (`startingComboOfLaterRuns`), so one recording shows an early space step and then the last.
- A fixture can also slow the drill's stopwatch (`clockRate`). An automated tap takes about three
  seconds, which the app counts as a slow answer that ends the combo, so the space and sprint
  recordings run the stopwatch at 0.3 and their taps count as quick answers. Only the answer
  timing is slowed; the picture moves at its real speed. No frame uses it.
- Catalogue scrolls that the new Space mode section and the trophy look lines pushed out of view
  were lengthened (`settings-tap-sound` 330 to 415 points, the kept-board shelf 200 to 240), and
  expect texts that described the old locked-stage wording were brought up to date.
- The 328 new or changed frames of the merged round were read from contact sheets by eight
  read-only reviewers and the flagged ones opened full size before being approved by name. The
  full capture needed four `--only` recaptures (two shards died while unit tests ran beside the
  capture, some frames showed the home indicator, two scrolls landed short), so the closing
  re-check compared the merged captures rather than one fresh run.
**Why:** The owner's fourth answers kept "right and wrong sounds" for hands-free but the app had
no wrong sound and no right sound below a combo of 2, so a player looking away heard nothing. A
detector that reports a held note several times a second would otherwise buzz on every report,
and the note just answered right is usually still ringing when the next prompt is listened for.
With space mode running to a combo of 2000, a button that silently zeroed the combo threw the
player back to the room.
**Considered:** Keeping the combo sounds and adding the right sound only below a combo of 2 (the
"right" sound would change from answer to answer). Buzzing at most once per prompt (a second,
different wrong note would be silent). Synthesising the sounds live in an audio engine (a second
engine next to the microphone's, for two fixed sounds). Making Skip keep the combo too (a skip
records a miss, and a miss ends a run everywhere else).
**Prompted by:** The integration pass after the four roots-round packages were merged.
**Touches:** `Domain/Models/AnswerCue.swift`, `Domain/Protocols/AnswerCuePlaying.swift`,
`Domain/UseCases/WrongNoteCueGate.swift`, `Infrastructure/Audio/BundledAnswerCuePlayer.swift`,
`SilentAnswerCuePlayer.swift`, `BundledSoundBank.swift` (moved out of `ComboSoundPlayer.swift`),
`DI/AppDependencyContainer+HandsFree.swift`, `DrillViewModel.swift`, `DrillView.swift`,
`PathStageNaming.swift`, `PathView.swift`, `FrameFixture.swift`, `LaunchOverrides.swift`,
`WalkthroughCatalogue.swift`, `Sounds/answer-*.wav`. Nobody has heard the two sounds on a device;
whether a quiet room's stray detections make the wrong sound a nuisance has to be tried on a phone.

## 2026-12-28 — Second pass on the roots round: easier stars, a still flame, feedback at the top, space that comes at the player
**Choice:** After watching the videos the owner asked for these changes on `next-roots`, before a
final review on the phone:
- Stars are 5, 10 and 15 right answers in a minute (were 10, 30, 60). A sprint finishes a stage at
  three stars, so 15 replaces 60 there as well. Fretboard colour thresholds by star total stay.
- The combo flame never moves, at any combo. It may still change its look by tier.
- The answer feedback (the check mark and Riff's reaction) moves to the top of the drill screen,
  next to the prompt, in free practice and in the sprint, so everything that changes sits in one
  place.
- Space mode is the Full strength only, drawn as travelling towards the player (stars and objects
  grow outward from a point ahead) and not drifting right to left. The three-way picker goes; one
  on/off switch stays. At very high combos parts of the screen other than the fretboard jiggle.
- Bass, ukulele, banjo and mandolin get "Why it matters" cards written from
  `docs/research/2026-12-28-other-instruments-order.md`.
**Why:** The owner's words: 60 in a minute is too many; movement should be in one spot; the
background "should be coming at the user"; "I like the biggest one". The other-instrument cards
are wanted so all instruments can be reviewed together.
**Considered:** Keeping 60 as the sprint finish while stars drop to 15 (two unrelated targets on
one screen). Keeping the strength picker (the owner chose). Jiggling the fretboard too (ruled out
by the owner).
**Prompted by:** The owner's review of the results page on 2026-12-28. Defaults chosen by the
coordinator and not yet confirmed: 15 as the sprint finish, jiggle starting at a combo of 500,
feedback placed beside the prompt, an on/off switch kept for space mode.
**Touches:** `PathStars`, sprint copy and results, `DrillHeader`, `DrillView`, `SpaceBackdrop`,
`SpaceDepth`, Settings, `PathOrders+Bass/Ukulele/Banjo/Mandolin`, the frame and walkthrough
catalogues.

## 2026-12-28 — Stars at 5, 10 and 15: the sprint target stays the one number everything reads
**Choice:** `SprintRun.target` becomes 15 and `PathStars.scores` becomes `[5, 10, SprintRun.target]`.
Every piece of copy (stage card, locked-stage test-out, sprint setup sentence, header pill, result
card) already built its numbers from those two, so no wording changed; only the numbers in it did.
Frame and walkthrough fixtures were given new scores that tell the same stories: the running
sprint goes from 2 to 9 against a best of 8 (one star before and after), the reached target is 16
against a best of 12, the board-unlock sprint scores 7 on top of bests of 15 and 5, and the Path
star fixtures are 15, 12 and 7.
**Why:** One source of truth already existed; changing it in one place keeps the star row, the
finish rule and the copy from drifting apart.
**Considered:** Deriving the target from `PathStars.scores.last` (needs an unwrap for no gain).
Migrating saved bests (not needed: only the best score per stage is stored, stars and board
unlocks are worked out from it on every read, so a stored best of 20 simply shows three stars and
finishes its stage).
**Prompted by:** The owner's second-pass request that 60 in a minute is too many.
**Touches:** `SprintRun`, `PathStars` in `GuidedPath.swift`, `PathRulesTests`, `StarBoardTests`,
`SprintRunTests`, `FrameCatalogue`, `FrameCatalogue+Path`, `FrameCatalogue+Stars`,
`WalkthroughCatalogue`. Approved frames that show a sprint score, a star row or the stage-card
finish line are stale until the integration pass recaptures them.
## 2026-12-28 — "Why it matters" cards for bass, ukulele, banjo and mandolin, held to what the tuning proves
**Choice:** Every stage of the bass, ukulele, banjo and mandolin orders now carries a `matters`
text (24, 20, 20 and 19 cards), in the guitar cards' length and wording, with note names in braces.
Each card names something playable that the stage's own notes give: a chord root, a chord shape
and the string that names it, an octave or same-pitch match, a scale. Every fret, note and chord
fingering in the cards was worked out from the tuning (bass EADG, ukulele high-G GCEA, banjo
gDGBD, mandolin GDAE) and from the stage's positions, not copied from the research table. No card
cites a teacher or a site. No `learn` line was added: the research's chord-wise lists were already
all in the files. No stage order, note, id or `now` line changed.
**Why:** The owner wants all five instruments reviewable together. The research marks the banjo
and mandolin orders, and half the ukulele one, as its own construction, so a card there can only
honestly state what follows from the tuning.
**Considered:** Quoting sources as the guitar cards do in two places (the research did not read a
source for most of these stages). Adding `learn` lines of my own for stages the research is silent
on (nothing to ground them). Leaving the last "find it everywhere" bosses without a card (the app
would then show the link on some stages and not others).
**Prompted by:** The owner's second-pass review on 2026-12-28. Nothing in the app gated the card
to guitar; the link and Riff's card appear whenever a stage has `matters` or `learn`, so the texts
alone switch them on. A new unit test holds every instrument's cards to the longest guitar card
plus ten letters, in each notation, and checks the braces resolve.
**Touches:** `PathOrders+Bass/Ukulele/Banjo/Mandolin`, `PathOrderTests`, the `path-bass`,
`path-ukulele`, `path-banjo` scenarios (a `reason` frame each, `map` expect texts) and a new
`path-mandolin` scenario. Frames are not captured or approved yet; `light|dark/path-bass-map`,
`path-ukulele-map` will differ from their approved copies because the link is new there.
## 2026-12-28 — Drill second pass: where the feedback sits, how space travels, how much the screen jiggles
**Choice:** Details settled while building the second pass on `roots2-drill`:
- Answer feedback sits at the left end of the prompt row, directly under the header: Riff (idle,
  "oops" on a wrong tap, cheering on a right answer), then on a right answer a small check sticker
  with "Correct!" over the reaction time on a paper capsule. The prompt stays centred and the
  "Next" preview keeps the right end; the three share the row as columns so they cannot overlap.
  When the answer also earns something (trophy, gift, quest, far goal, session goal) the jade pill
  stands beside the check where "Correct!" and the time would, on two lines at most and without its
  icon, because the column is about 200 points wide on an iPhone.
- The bottom row no longer changes on an answer. It keeps the tap hint (or the microphone's
  "Detected" readout, or the countdown number) at the left and Skip, End, Next at the right, also
  while the right answer is shown. The microphone readout and the countdown were left at the bottom:
  they are not answer feedback and the top row has no room for them.
- The flame badge has no animation left: no wiggle, no hue cycling on the flame or the number, no
  bouncy pop when the badge appears (it fades in) and no spring when it grows. It still grows a
  little over combos 2 to 5, shows the large flame from 15 and a rainbow number from 50, all still.
- Space mode is one switch, the last row of the Game panel in Settings, on by default. The saved
  `spaceMode` value stays a string: `off` and `on`; a saved `quiet`, `medium` or `full` reads as on,
  so nobody's choice is lost. The launch argument is `-spaceMode on|off`.
- The scene flies forward: every star, meteor and planet leaves a vanishing point at the centre of
  the screen (behind the fretboard) and moves outward, growing, with a short trail once it is fast.
  Stars added at deeper steps cross faster (14 seconds for the first star down to 2.4 for the
  300th), so deeper steps are both denser and faster without the sky ever jumping when the step
  changes. Star counts per step went up (30 to 300, were 20 to 280) because the fretboard hides the
  middle of the field. Planets take 38 to 61 seconds to pass and come back on a new heading.
- Jiggle: from a combo of 500 each right answer nudges the title, tags, prompt, "Next" preview,
  Riff and feedback, bottom status and buttons by 1.5 points for a third of a second, each part
  towards its own corner; 2.25 points from 1000, 3 points from 2000. The fretboard, the speed bar
  (it has its own shake) and the flame badge (it never moves) are left out. It applies in every
  drill mode, not only free practice.
**Why:** The left end of the prompt row was the only free place level with the prompt in landscape;
putting the feedback in the header would have pushed the speed bar and flame around. Per-star
speeds keep the picture a pure function of the clock, which is what lets a fixture show one fixed
instant and avoids a lurch when the combo crosses a step.
**Considered:** Feedback inside the header row (crowds the header, which already drops the belt
name to fit). Keeping "Correct!" next to the announcement pill (does not fit beside the prompt).
A single scene speed that rises with the step (stars would jump whenever it changed unless the
view kept a running distance). A continuous shake at high combos (makes the prompt harder to read;
a short nudge per answer was chosen). A Bool setting for space mode (a saved "medium" would have
read as off).
**Prompted by:** The owner's review of the drill videos on 2026-12-28.
**Touches:** `DrillAnswerFeedback`, `DrillPromptView`, `DrillControlRow`, `DrillView`,
`ComboBadge`, `ComboEscalation`, `DrillHeader`, `SpaceDepth`, `SpaceFlight`, `SpaceBackdrop`,
`ComboJiggle`, `ComboJiggleEffect`, `SettingsView`, the frame and walkthrough catalogues.

## 2026-12-28 — Integration of the second pass: the ringed planet starts beside the prompt, the settings walk scrolls back to the reminder
**Choice:** Two things were changed while capturing the merged second pass on `next-roots`:
- The ringed planet now starts its first flight on a heading of -2.41 at a nearness of 0.565 (was
  -2.5 and 0.62). In the still frames of the 300 and 2000 combo steps it sits in the gap between
  Riff and the prompt, under the header, and no longer half behind the "Fretboard Drill" capsule.
  In motion it still drifts outward and passes behind whatever lies on its way.
- The `settings` scenario scrolls to the end again after the `left-handed` frame. "Space mode" is
  now the last row of the Game panel, so scrolling to "Left-handed" leaves "Daily reminder" below
  the screen and the walk stopped there. The `left-handed` expect text names the new row.
- `settings-space-mode` keeps its 330-point scroll: it shows the whole Game panel in both frames.
  A try at 300 cut the "Space mode" row off and was put back.
**Why:** An earlier round had already moved the planet clear of the title on purpose; the new
flight geometry undid that in the stills. The settings walk failed outright on the first full run.
**Considered:** Leaving the planet where the flight put it (it moves anyway, but the still frame is
what gets reviewed and the title capsule cut it in half). Tapping "Daily reminder" before
"Left-handed" (changes what the `left-handed` frame shows next to it).
**Prompted by:** The full frame capture after the three second-pass branches were merged. In that
run `light/welcome--first-launch` came out black and four Progress coach frames landed short of
their scroll; a second capture of those scenarios matched the approved frames, so they were
harness flakes and nothing was approved for them. Every frame that scrolls Settings to its end
sits about 7 points higher than before, the same in all twelve frames and in both captures.
**Touches:** `SpaceBackdrop.swift`, `FrameCatalogue.swift`, `frames/approved/` (276 frames).

## 2026-12-28 — The prompt and the bottom row keep their identity through a round, so the jiggle reaches them
**Choice:** `DrillView.content` now handles the countdown, playing and success states in one
branch: one prompt view and one control row live for the whole round, and only what they are
given changes (the answer feedback, the countdown or listening status). The `space` walkthrough
lost two of its three pauses and now runs 56 seconds.
**Why:** Each state used to build its own prompt view and control row. A right answer moves the
state to success and raises the combo in the same update, so the views that carried the jiggle
were brand new at that moment and a keyframe animation does not run on a view that has just
appeared. Measured frame by frame in the recorded `space` walkthrough, only the header (title,
belt tag) moved; the prompt, Riff, the tap hint and Skip, End and Next stayed still. After the
change the hint and the three buttons move 3 to 4 pixels at 1440 wide for a third of a second
after each right answer past 2000, each towards its own corner, and the fretboard stays still.
**Considered:** Triggering the jiggle from `onAppear` in the success state (would also fire when
the drill is merely re-entered, and the bottom row would still be rebuilt). Leaving it and
reporting it (the owner asked for jiggle on different parts of the screen).
**Prompted by:** Viewing the `space` walkthrough during the second-pass integration: the jiggle
could not be seen below the header. The first recording also ran 62 seconds against the
60-second limit of `walkthroughs.py`.
**Touches:** `DrillView.swift`, `WalkthroughCatalogue.swift`. One side effect: the marker that
reveals the answer on the fretboard now uses the scale-in transition `FretboardView` already
declared for it. Twelve drill, sprint and space scenarios were captured again (66 frames) and
none changed.

## 2026-12-29 — The Path session is removed; Sprint is the Path's main button
**Choice:** The "Start session" round is gone from the app. Beside the stage card the Path now
shows a Sprint card: its title, one line ("One minute on this stage's N notes. 5, 10 and 15 right
earn the stars."), and one wide accent "Sprint" button. On a locked stage the card and button read
"Test out". Practice before a sprint is the stage card's "Free play" (that stage's notes) or the
header's "Free practice" (everything). Removed with it: the session builder that mixed new notes,
due reviews and weak spots; the "0 / 30" tag in the drill header; the "goal reached" announcement;
the "Path session goal" row in Settings; the review schedule, which nothing else used; their
tests, fixture options, frames (`path-first-session`, `path-session-goal`, `path-session-sixty`,
`space-not-in-session`) and the `path-session` walkthrough. `FocusedDrill` and
`RecordAnswerUseCase` now carry an optional `SprintProgress` instead of a `DrillSession` enum.
**Why:** The owner, on the phone with a fresh install: "I don't like this start session and
sprint", Sprint "should be the captain of the show", "I thought i would do free practice and then
the sprints", the session "looks and feels sucky". The session held the big button only because it
was built before stars became the reward.
**Considered:** Keeping the session as a small "Practice" button (my first suggestion; the owner
turned it down). Hiding the button but leaving the code and the Settings row (a setting that
changes nothing is a defect).
**Prompted by:** The owner's first look at a blank install on 2026-12-29.
**Touches:** `PathView.swift`, `PathViewModel.swift`, `FocusedDrill.swift`, `SprintRun.swift`,
`RecordAnswerUseCase.swift`, `DrillHeader.swift`, `DrillView.swift`, `DrillViewModel.swift`,
`SettingsView.swift`, `AppDependencyContainer.swift`, the fixtures, both catalogues and
`frames/approved/`. What is lost: nothing in the Path brings old notes back on a schedule any
more; "Weak spots" and "Dust-off" on the Progress screen still do. A stage still finishes by
learning its notes in any practice or by sprinting 15.

## 2026-12-29 — Only milestones chime, a focused drill shows its notes by name, open strings are asked without the string, and the Drill tab is always free practice
**Choice:** Four changes asked for by the owner on the phone, the same day as the session removal.
- A right answer no longer plays a combo sound each time. A sound plays only when the combo
  reaches 5 or one of the space steps (10, 25, 50, 100, 200, 300, 400, 500, 750, 1000, 2000):
  the small stinger up to 10, the middle one at 25 and 50, the big one from 100. The plucked note
  on a right tap is otherwise the only sound. The four `combo-hit` sounds are deleted.
- Before a sprint, a stage's free play or a coach drill starts, each of its notes is drawn on the
  fretboard as a round dot carrying the note's name, coloured by how well it is known, in place
  of a small plain dot.
- A drill whose notes are all open strings (stage 1 on guitar, bass, banjo and mandolin) asks for
  the note alone: "A", or "low E" and "high E" when two open strings share a name. No string is
  named or lit, a tap on any string counts, and a wrong tap is marked where it landed. The
  "Next" preview follows. Hands-free speech still says the string.
- Leaving the Drill tab drops the focused drill, so the Drill tab opened from the rail is always
  free practice. A sprint or stage free play is reached only from the Path or Progress.
**Why:** The owner: "there should just be the note of the guitar played unless you get to like a
milestone"; "some showing first for each sprint of what the notes are"; "about the first sprint,
the string gives away which note to play"; "The fretboard drill should stay as free practice
whenever you flip to it".
**Considered:** Asking open strings by name-the-note (touch mode has no way to answer it).
Accepting either E string for "E" (the two are different items with different stats). Clearing
the focused drill only when "Drill" is tapped in the rail (the same result, more code).
**Prompted by:** The owner's review of the blank install.
**Touches:** `ComboSoundPlayer.swift`, `ComboMilestones.swift`, `OpenStringDrill.swift`,
`DrillPromptView.swift`, `DrillViewModel.swift`, `FretboardView.swift`, `DrillView.swift`,
`ContentView.swift`, `FrameWalker.swift`, the catalogue expectations. The walker reads an
open-string prompt's string from its accessibility identifier, which VoiceOver does not speak.

## 2026-12-30 — Stages link neighbouring strings with at least three notes, sprints come in three mediums, and touch stars sit at 15, 22 and 30
**Choice:** Three changes the owner asked for after playing the blank install, checked against
research first.
- **Stage order.** Every instrument's Path is rewritten. No stage has fewer than three notes. A
  chunk on one string is followed by the matching chunk on its neighbour and then a mixed stage
  of both, instead of finishing one string before starting the next. Stage ids move to a new
  range (2001 up), so sprint bests saved under the roots-first order are left behind; learned
  notes still count.
- **Review in every sprint.** A region stage's sprint also asks at least three notes from earlier
  stages (half as many as the stage has, rounded up, when that is more), the newest earlier
  stage first and unlearned notes before learned ones. Bosses and the first stage add none.
  Stage free play still asks the stage's own notes only.
- **Three mediums.** A sprint is run as Touch (see, tap), Instrument (see, play) or Hands-free
  (hear, play). Each keeps its own best and its own three stars per stage. A player who chose
  tapping is offered Touch only; a player who chose the instrument gets a "With" menu on the
  Sprint card listing Instrument first, then Hands-free, then Touch. The chosen medium decides
  how that sprint is answered whatever Touch mode and the Hands-free switch say elsewhere. A
  stage is passed by the first star in any medium. Star scores: Touch 15, 22, 30; Instrument
  8, 11, 15; Hands-free 6, 9, 12. The star total that unlocks fretboards adds every medium, and
  the unlock counts are unchanged, so a tapping-only player can still reach all of them.
**Why:** The owner: "I want a minimum of 3 notes", "The low E string with just A and B is bad",
"link the two strings together gradually", "I've been able to hit 30 in 60 seconds", and the
recommendation "that someone does ALL 3 to best learn the notes via 3 different mediums", with
hands-free and instrument sprints "only available to the user if they have the instrument".
Research (Carvalho and Goldstone 2014; Kornell and Bjork 2008) favours mixing items that are
easy to confuse, which same-fret notes on neighbouring strings are. Binder 1996 sets a fluency
aim from competent performers and puts the pass mark near half of it, so the owner's 30 is the
top star and 15 the pass, and says rates in one medium do not predict another, hence separate
scores.
**Considered:** 30 as the minimum (an expert's rate as a beginner's floor). An anchor note such
as C on every string early (no evidence, and it puts the hardest positions before the octave
shape that explains them). A separate fret-12 stage (fret 12 and the open string are the same
drill item, so it would be stage 1 again). One shared best across mediums (hides which medium
was practised). Raising the fretboard unlock counts to match nine stars a stage (locks them
away from tapping-only players).
**Prompted by:** The owner's review on 2026-12-29 and 2026-12-30.
**Touches:** `PathOrders+*.swift`, `GuidedPath.swift`, `SprintMedium.swift`, `SprintReview.swift`,
`SprintProgress.swift`, `SprintBestStore.swift`, `PathView.swift`, `PathViewModel.swift`,
`DrillView.swift`, the container, fixtures, catalogue and tests. The Instrument and Hands-free
star scores are estimates from the pace scale (two seconds counts as fast on the instrument,
one when tapping) and the time a spoken prompt takes; the owner's own scores in each should
replace them. No one has tested whether tapping transfers to the instrument, so the app does
not say it does.

## 2026-12-30 — The voice says the note and the string's number; one chosen string is never named
**Choice:** A hands-free prompt is spoken as the note and then the bare number of the string,
"A, 6", in place of "A, sixth string". In free practice with a single string chosen, the string
is left out everywhere: the prompt shows the note alone, the "Next" preview shows the note
alone, and the voice says the note alone. On an open-strings stage the voice now says what the
screen shows, the note alone or "low E" and "high E", so it no longer gives the answer away.
Path stages and sprints keep the string even when all their notes lie on one string.
**Why:** The owner: "it should say the note and then the number. no need for string", since the
screen already writes "on string" and shows which one glows; and "the string number should not
be in the free mode if there is only one singular string selected", where it tells the player
nothing.
**Considered:** Leaving the string out of single-string Path stages too (the owner asked for
free practice only, and a stage's sprint mixes in review notes from other strings, so the
wording would change between free play and sprint of the same stage). Keeping the ordinal
("sixth") without the word "string".
**Prompted by:** The owner's review of the build on the phone on 2026-12-30.
**Touches:** `SpokenPrompt.swift`, `HandsFreeCoordinator.swift`, `DrillViewModel.swift`,
`DrillPromptView.swift`, `DrillView.swift`, `FrameWalker.swift` (reads the asked string from the
prompt's identifier, since the label no longer always carries it), catalogue and tests.

## 2026-12-31 — Sprint mediums are badges on the Path stop, not a menu; Ear mode and Find them all come next
**Choice:** The "With" dropdown on the Sprint card is removed. On the trail, the selected stop
carries the chosen medium as a small filled badge on its upper right corner, and the other two
mediums as small hazy copies of the stop's own signpost under it, either side of the stop's
stars, each with an icon badge; tapping one makes it the chosen medium. Riff stands a little
higher at that stop so he does not cover the left sign. In Neck view, which has no stop, the two
hazy signs sit in the Sprint card's title row. The card's title names the medium ("Hands-free sprint"). A player who chose tapping still
has Touch only and sees no badges. The same run adds two Drill-tab modes, Find them all and Ear
mode, one build of each, free, with their own progress. Interval finder waits for the run after;
the owner wants it to include a circle-of-fifths wheel that can be shown and hidden.
**Why:** The owner: the three modes should "appear as a little flower or whatever the sprite is
just under the main one", "available to flip to", "it shouldn't be a dropdown"; "I like ear
mode. I like find them all"; "No placement check".
Find them all asks one note on every string within the chosen fret range and keeps a best time
per note; it is answered by tapping whatever input the player chose. By ear plays a note, names
the string and hides the note until it is found, by tapping or playing; with the instrument it
listens only after the note has sounded. By ear keeps its own progress
(`audio_listen_ear_progress`), so neither mode changes note mastery, belts, quests or the day
count. A "Notes / Find all / By ear" switch sits beside Start in free practice only.
**Considered:** Round icon badges for the other mediums (built first; the owner: "the same path
sign but under and hazy for both the other modes"). A row of three badges replacing the stop's stars (needs a taller trail panel,
which moves every Path frame). Badges only in the Sprint card (not under the stop, which is what
was asked).
**Prompted by:** The owner's pick from the ideas sheet on 2026-12-31.
**Touches:** `PathMapView.swift`, `PathView.swift`, `SprintMediumBadge.swift`,
`FindThemAllRound.swift`, `FindThemAllBestStore.swift`, `Presentation/FindThemAll/`,
`Presentation/Ear/`, `DrillMode.swift`, `NoteChoiceChip.swift`, `FretboardView.swift`,
`ContentView.swift`, the container, the `path-mediums`, `find-them-all`, `ear-touch` and
`ear-mic` scenarios. By ear with a real instrument has not been heard by anyone yet.

## 2026-12-31 — By ear is answered by naming the note: twelve buttons, or saying it
**Choice:** In By ear the player no longer presses the fret or plays the note. Under the neck
sits one row of twelve note buttons and a "Say it" switch. A wrong button turns the miss colour
and the question stays; the right one reveals the letter and the spot on the neck. With "Say
it" on, the app listens for the spoken name ("F sharp", "B flat", or do-re-mi names when the
notation is solfège) and treats it as a button press; the buttons stay usable. The prompt reads
"Name the note". Speech is recognised on the device only: if the device cannot do that, the
switch says so and stays off, so the privacy promise that nothing leaves the phone still holds.
A transcript counts once it has rested 0.45 s, so "B" is not taken before "flat" arrives.
**Why:** The owner: pressing on the string "is a vestige of another era"; "there should be
buttons to choose the note, or they should say the note", "two new functions".
**Considered:** Keeping the played instrument as a third way to answer (the pitch detector and
the speech recogniser would both hold the microphone, and a spoken word reads as a wrong pitch).
Offering only the notes in the chosen scope as buttons (fewer buttons make guessing easy and the
row would change width between runs). Sending speech to Apple's servers when on-device
recognition is missing (breaks the stated privacy promise).
**Prompted by:** The owner's review of the results page on 2026-12-31.
**Touches:** `SpokenNoteName.swift`, `SpokenNoteListening.swift`, `SpeechNoteListener.swift`,
`SilentSpokenNoteListener.swift`, `SpokenAnswerStore.swift`, `EarDrillViewModel.swift`,
`EarDrillView.swift`, `NoteAnswerPad.swift`, `LaunchOverrides.swift`, `FrameFixture.swift`
(`spokenAnswersRefused`), the project's speech-recognition usage text, the `ear`, `ear-voice`
and `ear-voice-refused` scenarios (replacing `ear-touch` and `ear-mic`). Not yet done: the
"Name this note" question in the instrument drill is still answered by playing; the privacy page
under `site/` does not mention speech; nobody has spoken to the real recogniser yet.

## 2026-12-31 — The hazy signs on the Path show that mode's stars; new ideas are checked against what exists
**Choice:** Under each hazy signpost of another sprint mode sit three tiny faded stars, filled
for what the player has scored in that mode on that stage. The mode's round badge moved to the
sign's outer side to make room. When the stop behind Riff is selected, Riff stands on the far
side of his own stop so he does not cover that stop's right-hand sign. A rule in `CLAUDE.md`
now requires a proposal for a new mode to say what the app already does in that area.
**Why:** The owner: the faded stars "would prompt a user to investigate why this is the case".
The rule follows the owner's question about Find them all: choosing one note and all strings in
free practice already asks the same thing, and the last Path boss is "one note on every
string"; neither was weighed when the mode was designed from the ideas sheet.
**Considered:** Stars under the signs at the height of the stop's name (they collide with it).
Lifting Riff instead of moving him aside (he still covers the sign).
**Prompted by:** The owner's review on 2026-12-31. Still open, awaiting the owner: moving Find
them all onto the Path as note hunts after boss 21 with an octave-shape demo, and a By ear stop
after each boss with "say it" as its faded second sign.
**Touches:** `SprintMediumBadge.swift`, `PathMapView.swift`, `PathView.swift`, `CLAUDE.md`, the
`path-mediums` and `path-mediums-starred` scenarios.

## 2026-12-31 — By ear owns the audio session while it runs; a dead listener says so
**Choice:** While a By ear run is on, its question sounds even with the phone silenced
(`QuestionSoundSession`), and the session goes back to following the silent switch when the run
ends. The speech listener no longer restores the session itself; the view model re-applies the
question session whenever listening stops. A listener that is interrupted, or whose recognition
fails at once three times running, stops and reports "Listening stopped. Tap Say it to listen
again." instead of restarting for ever. One function, `PathStageSign.asset(forMediumWithStars:
onStageWith:)`, decides a hazy sign's picture for both the trail and Neck view.
**Why:** An independent review of the run found the question muted by the silent switch, a
spoken answer able to count twice, and listening able to die with the switch still on.
**Considered:** Counting every recognition error towards giving up (the recogniser also ends
with an error after ordinary silence, so voice would switch itself off while the player
thinks). Watching engine configuration changes as well as interruptions (they also fire on
ordinary route changes, which cannot be told apart without a device).
**Prompted by:** The owner's request for a dependency and logic pass on 2026-12-31.
**Touches:** `SpeechNoteListener.swift`, `EarDrillViewModel.swift`, `QuestionSoundSession.swift`,
`SystemQuestionSoundSession.swift`, `LaunchOverrides.swift`, `SprintMediumBadge.swift`,
`DrillLayoutMetrics.swift`, `FindThemAllViewModel.swift`. Unverified on a device: how the note
player's engine behaves when the session category changes between playback and record.

## 2026-12-31 — By ear and Find them all become bonus stops on the Path with their own dark-orange stars
**Choice:** Every boss is followed on the trail by a small By ear stop on that boss's notes: ten
questions, answered by tapping a note button or, as the stop's hazy second sign, by saying the
note; 6, 8 and 10 right first time earn its stars. Find them all leaves free practice and
becomes two bonus stops, the natural notes after the first boss by which every place of them
has been taught (stage 21 on guitar) and the sharps and flats after the last boss. A hunt asks
its notes one after another up to fret 12 and opens the first time on a demo that shows one
note's places and another note's as the same shape moved two frets. One star for finishing, two
with at most two wrong taps, three with none inside nine seconds a note. Bonus stops never hold
up the Path, are not counted in "N of 24 stages", and open when their boss is finished. Their
stars are a second currency, dark orange (`Palette.ember`), kept in `BonusStarStore` and not
added to the sprint stars that open Collection boards. Free practice's switch is now Notes and
By ear only.
**Why:** The owner on 2026-12-31: By ear "can happen after the boss ... as a second way of
learning and remembering the notes", as a bonus; Find them all "should be something that
appears on the path after you've learned of all the places for one note" with a demo that "the
distances are the same relative to strings"; and for the stars "maybe we make another currency.
Dark orange stars for those". Free practice already covers a one-note hunt through its note and
string choices.
**Considered:** One hunt stop per note (twelve more stops on a trail of 24). Timed By ear
rounds like the sprints (naming by ear is about being right, and the note has to sound first).
Counting bonus stars towards Collection boards (the owner chose a separate currency). Drawing
bonus stops as satellites under the boss (no room beside its stars and name; a stop on the
trail reads as "after the boss").
**Prompted by:** The owner's answers on 2026-12-31 to the three open questions.
**Touches:** `PathBonusStop.swift`, `BonusStarKeeping.swift`, `BonusStarStore.swift`,
`FindThemAllDemo.swift`, `FindThemAllViewModel.swift`, `FindThemAllView.swift`,
`EarDrillViewModel.swift`, `EarDrillView.swift`, `PathBonusFocus.swift`, `PathBonusRun.swift`,
`PathModeBadge.swift` (was `SprintMediumBadge.swift`), `PathMapView.swift`, `PathView.swift`,
`PathViewModel.swift`, `ContentView.swift`, `DrillMode.swift`; scenarios `path-bonus-ear`,
`path-bonus-ear-say`, `path-bonus-ear-say-refused`, `path-bonus-locked`,
`path-bonus-ear-starred`, `path-find-them-all` (replacing `find-them-all`). Open: the bonus
stars buy nothing yet; the star thresholds are guesses until played on a phone; on the Neck
view a bonus stop is reached from a link on its finished boss's card, so a locked one cannot
be seen there; `FindThemAllBestStore` and its per-note best times are gone.

## 2026-12-31 — Dark-orange stars open their own section of Riff's feather colours
**Choice:** Bonus stars buy eight feather colours for Riff, shown in the wardrobe as a section of
their own, "Bonus feathers", under the ordinary Feathers row: Ember at 2 stars, then Sand 6, Moss
12, Cocoa 18, Lagoon 24, Wine 32, Plum 40 and Ink 48. They are a dark, earthy set so they read as
one family beside the bright gift colours. They sit in the existing feathers slot, so Riff still
wears one colour at a time. A round that crosses a threshold says "New in Collection: Ember
feathers" on its result card and puts the usual dot on the Collection icon. The stars are counted
across every instrument, as sprint stars are for boards.
**Why:** The owner on 2026-12-31, asked what the stars should unlock: "a special section of
[Riff's] clothing, maybe his colors". Feather colours already exist as a wardrobe row earned
from gifts and far goals, so a separate section keeps the two sources apart without a second way
of dressing him. The first colour comes after one decent round (two stars) so the currency pays
out the first time it is earned.
**Considered:** A new wardrobe slot such as capes or tail feathers (needs drawn art for every
piece; colours only need a recolour). Mixing the new colours into the Feathers row (the owner
asked for a special section, and the row would hold nineteen tiles). Five colours (leaves one
tile alone on a second row of four). Generating the sprites with the paid image generator in
`scripts/generate_art.py` (the existing colours are flat palette swaps of one sprite, so the new
ones were made the same way locally, at no cost).
**Prompted by:** The open point left by the bonus-stop entry above: the stars bought nothing.
**Touches:** `Cosmetic.swift` (`UnlockRule.bonusStars`, `CollectionAccess.bonusStars`),
`CosmeticTile.swift`, `WardrobeView.swift`, `CollectionView.swift`, `UnlockNotices.swift`,
`PathBonusFocus.swift`, `EarDrillViewModel.swift`, `FindThemAllViewModel.swift`, eight
`companion-body-*` image sets; scenario `collection-bonus-feathers`. Open: guitar offers 54 bonus
stars, so Ink at 48 needs nearly all of them; the thresholds are guesses.

## 2026-12-31 — Skip is removed; fast depends on how a note is answered; five audit fixes
**Choice:** After a read-only audit of the code and rules, the owner picked what to change.
- Skip is gone from the drill, By ear and Find them all. Free practice already has Next, which
  moves on without a miss; a sprint, a By ear round and a hunt are left with End.
- "Fast" is 3 s by touch, 4 s on the instrument and 5 s hands-free
  (`SprintMedium.fastAnswerSeconds`), so a player at the three-star pace of their medium is
  always fast. A test holds the two rules together.
- In Touch a wrong tap resets the combo, and the right answer after it does not raise the
  note's box, count as fast or score in a sprint. It still counts towards the day. The Touch
  sprint text says "right first time".
- A prompt for an open string is also answered at fret 12 of the same string.
- The two Find them all stops have their own ids (`.find.naturals`, `.find.sharps`); in DADGAD,
  D standard, Open G, Open D and banjo Double C both follow the last boss and the shared id
  trapped when the Path was built.
- A stored day start is read as the nearest local day (`Calendar.localDay(ofStoredDayStart:)`),
  so flying west no longer splits a day and a clock change at midnight no longer cuts a streak.
- By ear and Find them all show no belt, today count or quest strip, since nothing done there
  moves them.
**Why:** The owner on 2026-12-31: "No skipping? No need to include this feature. It's useless",
and "yes let's try that approach" to a per-medium fast time. Skip was the only thing that lowered
a note's box, so without it a stage finished by learning can no longer come undone, and the
store of finished stages the owner first agreed to is not needed and was not built.
**Considered:** Remembering finished stages in a store (unneeded once nothing demotes). Scoring a
sprint point after a wrong tap but breaking the combo (leaves a sweep along the string worth a
point). Deriving every fast time from 60 s over the top star score (would make Touch 2 s, a
change nobody asked for). A passed sprint teaching its notes (one good minute would stand in for
repeated fast answers).
**Prompted by:** The audit of 2026-12-31 and the owner's answers to it.
**Touches:** `DrillControlRow.swift`, `DrillViewModel.swift`, `EarDrillViewModel.swift`,
`FindThemAllViewModel.swift`, `RecordAnswerUseCase.swift`, `UpdateItemStatsUseCase.swift`,
`ValidateNoteUseCase.swift`, `SprintMedium.swift`, `PathBonusStop.swift`, `DayStreak.swift`,
`PlayerRecord.swift`, `Calendar+LocalDay.swift`, `DrillHeader.swift`, `DrillSetupRow.swift`;
scenario `path-dadgad-finished`. Open: a sprint or hands-free prompt the microphone never hears
can only be left with End; star farming through custom tunings is left for later; the top bonus
feathers stay out of reach without Say it, as reach goals; the rest of the audit list is
unfixed (placeholder paywall links, privacy page, Say it dead end, microphone left on after End,
stray pitch readings, settings captions).

## 2026-12-31 — By ear stops ask a small pool of notes that grows from the open strings
**Choice:** A By ear stop no longer draws from its boss's whole set. Each stop has a pool of
note names (`EarNotePool`): the two lowest open strings at the first stop (E and A on guitar),
then the other open strings, then the remaining naturals, then the sharps, reaching all twelve
at the last stop (2, 3, 4, 6, 7, 9, 10, 12 on guitar's eight stops). A note is asked at any
place the Path has taught up to that boss, so octaves of the same name arrive as the Path
goes on. The answer row shows only the pool's names. An "Open E" button (the lowest open
string) plays a reference on demand, in the stops and in free practice, at no cost.
**Why:** The owner found the stops too wide and asked for research. It found that adults
rarely learn to name notes cold; what is supported is one or two remembered anchor pitches
plus relative hearing, a small set that grows (the best-evidenced protocol went from 3 to 12
pitches), semitone neighbours last, and a reference that can be replayed. Guitar teachers use
the open strings as the anchors. The E-then-A order itself is inferred from teacher practice,
not tested by any source found.
**Considered:** Keeping the boss's notes and only capping how many are asked (no anchor, no
order). A cadence before each question as functional ear trainers do (needs a key, which the
app has no notion of). Playing the reference automatically before every question (slows a
ten-question round; on demand is the common convention). Adding a note only once a score is
reached (the stops are already gated by their bosses; a second gate was not asked for).
**Prompted by:** The owner on 2026-12-31: "is it possible to curb the number of notes on a
string? or maybe choose all the Es… Go searching with a research agent, then come back with
an edit plan and work it into the game."
**Touches:** `EarNotePool.swift` (new), `PathBonusStop.swift`, `EarDrillViewModel.swift`,
`EarDrillView.swift`, `PathViewModel.swift`, `AppDependencyContainer+DrillModes.swift`;
scenarios `ear`, `path-bonus-ear`, `path-bonus-ear-say`, `path-bonus-locked`. Open: with two
answer buttons a guess is right half the time, so 6 of 10 for the first star is easy at the
first stops; in a tuning whose Path has not yet taught a planned name the stop asks fewer;
never heard on a phone.

## 2027-01-01 — Frame scrolls are measured; unreadable saves are set aside; the star award has one home
**Choice:** Three passes prompted by Martin Fowler's fragments of 2026-12-21 (harness built for the
problem, spot checks of key logic, sweeps for duplicate logic).
- The walker's `scrollDown(points:)` and `scrollToEnd()` read every labelled element's position
  before and after each drag and work out how far the page moved. `scrollDown` takes only multiples
  of 20 points, repeats a drag that fell short and fails the scenario if the page is not where it
  was sent. `scrollToEnd` stops when two drags in a row move nothing. Catalogue distances 330, 370
  and 1645 became 340, 380 and 1640; the three Collection scrolls named `shelfEndPoints` (720, on a
  page about 700 long) became `scrollToEnd()`.
- `path-flip--remembered` waits for Settings to show before going back. Its expectation now says
  what the app does: the neck view is remembered, the stage looked at is not.
- `StoredJSON` reads and writes the drill progress, the daily history and the player record. Data
  that cannot be decoded is logged and copied once to `<key>.unreadable` before anything can
  overwrite it.
- `BonusStarAward` and `BonusStarKeeping.award` replace the best, new-best and unlocked-feathers
  sums written out in both bonus view models and carried as four fields through two result types.
- By ear: a right pick after a wrong one no longer moves the note up a box; `next()` does nothing
  while the question is open. `RecordAnswerUseCase` reads today's count through the player record.
**Why:** A probe of 25 drag lengths showed a simulated drag moves a page in 20-point steps (90
asked gives 100, 30 gives 40, 5 gives 0, 240 gives 240). The flaky Settings frames scrolled 330,
which is 240 plus a 90 that sits on a step boundary and tips to 80 or 100 under load. The
measured scroll then found two things nobody had seen: three scrolls that relied on the page
ending early, and a frame whose approved picture came from tapping back before the screen had
changed.
**Considered:** A slower drag (repeatable at 60 points a second, still quantised). Correcting an
overshoot with a small drag back (a 20-point drag down moves nothing). Scrolling from inside the
app under a fixture (exact, but a test-only channel into every page). Making the progress
protocol throw (every caller would need an error screen; setting the data aside loses nothing
and needs none). Remembering the selected Path stage across tabs (not asked for; left as an open
product choice).
**Prompted by:** The owner on 2027-01-01: "Go through some fix passes with the useful stuff".
**Touches:** `FrameWalker.swift`, `FrameCatalogue*.swift`, `CLAUDE.md`, `StoredJSON.swift` (new),
`UserDefaultsDrillProgressRepository.swift`, `DailyHistoryStore.swift`, `PlayerRecordStore.swift`,
`BonusStarAward.swift` (new), `EarDrillViewModel.swift`, `FindThemAllViewModel.swift`,
`PathBonusFocus.swift`, `RecordAnswerUseCase.swift`, `DrillScopeCopy.swift` (new). Open: nothing
migrates a save whose shape changed, it is only kept; a drag that starts on some content may
still behave differently from the probe.

## 2027-01-01 — The drill view model hands off three jobs; files are grouped by topic
**Choice:** A layout pass with no change in behaviour.
- `DrillViewModel` keeps its initialiser and its published state, and hands three jobs to new
  classes in `Presentation/Drill/Engine` and `Sprint`: `DrillInputListener` (starting the input
  and hearing its notes), `SprintClock` (beginning, ticking and ending a sprint) and
  `HandsFreeTurns` (speaking a prompt, repeating an unanswered one, the right and wrong cues and
  the gate on a ringing wrong note).
- `PathView` is one file per card: `PathView.swift`, `+StageCard`, `+SprintCard`, `+BonusCards`.
  Its members lost `private` because an extension in another file cannot see it.
- Folders by topic: `Domain/Models` and `Domain/UseCases` into `Music`, `Drill`, `Path` and
  `Player`; `Infrastructure/Game` into `Progress` and `Settings`; `Presentation/Drill` gains
  `Engine`, `Effects`, `Sprint` and `Fretboard`.
- `SelectNextPromptUseCase.next` lost its unused `now` argument.
**Why:** The owner asked on 2027-01-01 for "a full pass to not only consolidate but also improve
the code layout" before the Interval finder. The view model was the class every drill feature
threads through; the flat folders held 69, 41 and 28 files.
**Considered:** Turning the three input modes into strategy objects (a rewrite of the most
delicate class with no feature asking for it). Real subviews for the Path cards with explicit
inputs (cleaner than extensions; each card reads a dozen values of the page, so it is a larger
job than this pass). A version number on saves (nothing migrates yet, so it would be a stamp
with no reader; unreadable saves are already set aside). One ledger for star totals (it decides
whether custom tunings count, which the owner left for later on 2026-12-31).
**Prompted by:** The owner's request above and the architecture review given the same day.
**Touches:** `DrillViewModel.swift`, `DrillInputListener.swift`, `SprintClock.swift`,
`HandsFreeTurns.swift`, `PathView*.swift`, `SelectNextPromptUseCase.swift` and the moved files.

## 2027-01-01 — Interval finder is a bonus stop on the Path, with a wheel the player can show
**Choice:** A third kind of bonus stop, answered by tapping. A note is shown on the neck and the
player taps the asked interval above it ("Find the fifth above C"); any place of that exact pitch
on frets 0 to 12 is right. Ten questions, dark-orange stars at 6, 8 and 10 right first time, the
same scoring as By ear.
- Three stops per instrument, after the bosses a third, two thirds and all of the way along
  (guitar: stages 7, 15 and 24). They add intervals in the order octave and fifth, then fourth
  and major third, then minor third. Roots come only from notes the Path has taught by that boss.
- A "Wheel" button beside the prompt shows or hides a circle of fifths next to the fretboard:
  the root lit, and the asked interval as a way round ("fifth: 1 step clockwise"). Hidden until
  asked for, remembered, and free to use: it costs no star.
- The first round opens on a demo, "A distance is a shape", with one fifth and all its places.
- `RightFirstTimeResult`, `BonusStars.quizQuestionCount` and `stars(forRightFirstTime:)` lost
  their "ear" names because two drills now share them.
**Why:** The owner picked the mode on 2026-12-30 ("I think that's really good") and asked for
"a wheel that shows and hides info for the interval thing ... so that one can think of the
circle of fifths". A Path stop rather than a setup-row choice follows the earlier ruling on
Find them all: free practice already covers note and string choice, and a bonus stop pays in
its own currency without touching stage stars.
**Considered:** Naming the answer note instead of tapping it (that is By ear's job, and the
fretboard shape is the point). Accepting only the nearest place (punishes a right answer an
octave shape away). Intervals below the root and sixths and sevenths (left out until the five
are played on a phone). A wheel that is always shown (the owner asked for show and hide). One
stop per boss as By ear has (eight more stops would crowd the trail).
**Prompted by:** The owner on 2027-01-01: "Then from there do the interval finder".
**Touches:** `Interval.swift`, `IntervalPool.swift`, `PathBonusStop.swift`, `Presentation/Intervals/`,
`PathViewModel.swift`, `ContentView.swift`, `AppDependencyContainer+DrillModes.swift`,
`FrameWalker.swift`, `FrameCatalogue+Path.swift`. Open: nine more bonus stars exist per
instrument, so the feather prices (a guess already) are easier to reach; nobody has played it
on a phone.

## 2027-01-01 — The Path keeps what was looked at; the wheel's left side is spelt in flats
**Choice:** The stage or bonus stop the player selected stays selected when the Path is opened
again, from another tab or after a round. It is let go when the current stage changes or the
instrument does, and it lives only while the app runs (`PathLookedAtMemory`, held by the
container). The circle of fifths spells its five left-hand names as flats (D♭, A♭, E♭, B♭, F)
and keeps F# at the bottom; the prompt and the fretboard still use sharps.
**Why:** The owner answered "Yes" on 2027-01-01 to both questions put after the Interval finder.
The Path view model is rebuilt on every tab switch, so the selection had nowhere to live.
**Considered:** Saving the selection to disk (a stale selection after days away is a surprise).
Keeping the view model alive across tabs (touches how every tab is built). Flats everywhere in
Interval finder (the rest of the app names sharps, and the fretboard markers would disagree
with the drill). Both names on a chip (does not fit at 26 points).
**Prompted by:** `path-flip--remembered` showing the selection was lost, found in the fix pass.
**Touches:** `PathLookedAtMemory.swift`, `PathViewModel.swift`, `AppDependencyContainer.swift`,
`Interval.swift`, `NotationStyle.swift`, `CircleOfFifthsWheel.swift`. Open: a C# question lights
D♭ on the wheel, which a beginner may not connect.

## 2027-01-01 — Interval stops are open from the start and follow how intervals are taught
**Choice:**
- The three Interval finder stops no longer wait for their boss (`PathBonusStop.opensFromTheStart`).
  By ear and Find them all still do.
- The stops add intervals in the order fifth and octave, then major and minor third, then fourth.
- A right answer is followed by its shape from the root and what the interval is for ("From C#:
  next string, 2 frets up. Root plus fifth is a power chord."). The shape is read from the place
  tapped, so the one-fret shift at the B string appears without a special case.
- Each stop opens once on a demo of its own first new interval, with the nearest shape.
- The root sounds when a question appears, if tap sounds are on.
- The answer rule is unchanged: any place of the exact pitch, frets 0 to 12.
**Why:** The owner asked on 2027-01-01 to "unlock these", then to "explain why fourth fifth and
whatever is important and do research on how and why people learn it ... and then implement
that", and said of the exact-pitch rule "no need to change". The research (web lessons from
StringKick, FaChords, TrueFire, Hub Guitar, Blues Guitar Institute, Musical U, bass courses)
agrees that intervals are taught as movable shapes from a root, chord tones first, ascending
first, a few at a time, playing root then interval and saying interval and note name. No source
found puts the fourth ahead of the thirds.
**Considered:** Descending intervals (bass teaching calls the note a fourth below "the fifth
below", a naming trap). Sevenths and sixths (second wave in every ordering found). Restricting
the first stop's roots to the two lowest strings (the Path's first seven stages already are
mostly those). Singing (no way to check it).
**Prompted by:** The owner's questions after playing the first build on the phone.
**Touches:** `IntervalPool.swift`, `IntervalCopy.swift`, `IntervalFinderViewModel.swift`,
`IntervalFinderView.swift`, `PathBonusStop.swift`, `PathMapView.swift`, `PathViewModel.swift`.
Open: the frames of `path-intervals` and `path-intervals-open` were not captured or opened after
this change (the owner needed the laptop), so their approved copies and `expect` texts are stale
and the next capture will report them; the research is teacher consensus, not trials.
