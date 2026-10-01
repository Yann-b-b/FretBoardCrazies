# Note-Focus Picker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A "Note" picker on the drill setup screen focuses the drill on one note (e.g. E) while the string still randomizes; name-the-note prompts are suppressed under single-note focus.

**Architecture:** The selection engine already filters by `allowedNoteNames` and the DI container already feeds the view model a live-reading closure over the persisted store — the store just has no writer. Task 1 adds the one-line direction suppression in the engine (TDD, new test file). Task 2 adds the picker UI in `DrillView`, mirroring the existing strings-picker binding pattern, plus the one-argument change at the single `DrillView` call site.

**Tech Stack:** Swift, SwiftUI, Swift Testing (`import Testing`, `@Test`, `#expect`).

**Spec:** `docs/superpowers/specs/2026-09-26-note-focus-picker-design.md`

## Global Constraints

- New test files in `audio_listenTests/` are auto-included (Xcode 16 `PBXFileSystemSynchronizedRootGroup`) — do NOT edit `project.pbxproj`.
- No changes to `AppDependencyContainer`, `DrillViewModel`, `GameAllowedNoteNamesStore`, or `UserDefaultsAllowedNoteNamesProvider`.
- Picker semantics: "All notes" saves `Set(NoteName.allCases)`; a note saves `Set([note])`. Never save an empty set.
- Project code style: no comments; self-documenting names.
- Test/build commands (run from repo root; they take minutes — use generous timeouts):
  - macOS suite: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test -project audio_listen.xcodeproj -scheme audio_listen -only-testing:audio_listenTests -destination platform=macOS`
  - iOS build: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild build -project audio_listen.xcodeproj -scheme audio_listen -destination 'generic/platform=iOS Simulator'`

---

### Task 1: Suppress `.nameNote` under single-note focus (engine + tests)

**Files:**
- Modify: `audio_listen/Domain/UseCases/SelectNextPromptUseCase.swift:64`
- Test (create): `audio_listenTests/SelectNextPromptUseCaseTests.swift`

**Interfaces:**
- Consumes: `SelectNextPromptUseCase.next(allowedStrings:allowedNoteNames:maxFretInclusive:stats:now:randomUnit:) -> DrillPrompt?` — signature unchanged.
- Produces: behavioral guarantee Task 2's UI relies on — `allowedNoteNames.count == 1` ⇒ `prompt.direction == .findPosition`.

- [ ] **Step 1: Write the failing tests**

Create `audio_listenTests/SelectNextPromptUseCaseTests.swift`:

```swift
import Foundation
import Testing
@testable import audio_listen

struct SelectNextPromptUseCaseTests {
    private let useCase = SelectNextPromptUseCase()

    private func makeRolls(_ values: [Double]) -> () -> Double {
        var remaining = values
        return {
            guard !remaining.isEmpty else { return 0.99 }
            return remaining.removeFirst()
        }
    }

    @Test func singleNoteFocusAlwaysTargetsThatNote() {
        for step in 0..<20 {
            let roll = Double(step) / 20.0
            let prompt = useCase.next(
                allowedStrings: [0, 1, 2, 3, 4, 5],
                allowedNoteNames: [.e],
                maxFretInclusive: 11,
                stats: [:],
                now: Date(timeIntervalSince1970: 0),
                randomUnit: makeRolls([roll, roll])
            )
            #expect(prompt?.targetNote.name == .e)
        }
    }

    @Test func singleNoteFocusNeverAsksToNameTheNote() {
        let prompt = useCase.next(
            allowedStrings: [0, 1, 2, 3, 4, 5],
            allowedNoteNames: [.e],
            maxFretInclusive: 11,
            stats: [:],
            now: Date(timeIntervalSince1970: 0),
            randomUnit: makeRolls([0.0, 0.5])
        )
        #expect(prompt?.direction == .findPosition)
    }

    @Test func multipleNotesStillAskToNameTheNote() {
        let prompt = useCase.next(
            allowedStrings: [0, 1, 2, 3, 4, 5],
            allowedNoteNames: Set(NoteName.allCases),
            maxFretInclusive: 11,
            stats: [:],
            now: Date(timeIntervalSince1970: 0),
            randomUnit: makeRolls([0.0, 0.5])
        )
        #expect(prompt?.direction == .nameNote)
    }
}
```

(`randomUnit` is called twice per `next()`: first the direction roll, then the weighted pick — `makeRolls` feeds them in that order and returns 0.99 if exhausted.)

- [ ] **Step 2: Run the new tests, verify the suppression test fails**

Run (fast, scoped):
```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test -project audio_listen.xcodeproj -scheme audio_listen -only-testing:audio_listenTests/SelectNextPromptUseCaseTests -destination platform=macOS
```
Expected: `singleNoteFocusNeverAsksToNameTheNote` FAILS (direction comes back `.nameNote` on a 0.0 roll); the other two PASS.

- [ ] **Step 3: Implement the one-line change**

In `audio_listen/Domain/UseCases/SelectNextPromptUseCase.swift`, replace line 64:

```swift
        let direction: DrillDirection = directionRoll < nameNoteProbability ? .nameNote : .findPosition
```

with:

```swift
        let direction: DrillDirection = allowedNoteNames.count > 1 && directionRoll < nameNoteProbability ? .nameNote : .findPosition
```

- [ ] **Step 4: Run the full macOS suite, verify green**

Run the macOS suite command from Global Constraints.
Expected: `** TEST SUCCEEDED **` — new tests pass, `DrillViewModelTests` and the rest unaffected.

- [ ] **Step 5: Commit**

```bash
git add audio_listen/Domain/UseCases/SelectNextPromptUseCase.swift audio_listenTests/SelectNextPromptUseCaseTests.swift
git commit -m "feat: keep find-position prompts when drilling a single note"
```

---

### Task 2: Note picker in `DrillView.idleSetup`

**Files:**
- Modify: `audio_listen/Presentation/Drill/DrillView.swift` (state + init ~lines 4-42, binding after `stringChoiceSelection` ~line 35, `onAppear` line 63, `idleSetup` lines 178-196)
- Modify: `audio_listen/ContentView.swift:39-43` (the only `DrillView` construction site)

**Interfaces:**
- Consumes: `GameAllowedNoteNamesStore.load() -> Set<NoteName>` / `save(_: Set<NoteName>)`; `AppDependencyContainer.allowedNoteNamesStore` (already public at `AppDependencyContainer.swift:15`); Task 1's guarantee that single-note focus never yields `.nameNote`.
- Produces: `DrillView.init(viewModel:allowedStringsStore:allowedNoteNamesStore:instrument:)` — note the new third parameter.

- [ ] **Step 1: Add store, state, and binding to `DrillView`**

Add alongside the existing `allowedStringsStore` property and `allowedStrings` state (lines 5-8):

```swift
    private let allowedNoteNamesStore: GameAllowedNoteNamesStore
    @State private var allowedNoteNames: Set<NoteName> = []
```

Replace the init (lines 37-42) with:

```swift
    init(viewModel: DrillViewModel, allowedStringsStore: GameAllowedStringsStore, allowedNoteNamesStore: GameAllowedNoteNamesStore, instrument: Instrument = Instruments.guitar) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.allowedStringsStore = allowedStringsStore
        self.allowedNoteNamesStore = allowedNoteNamesStore
        self.instrument = instrument
        _allowedStrings = State(initialValue: allowedStringsStore.load(for: instrument))
        _allowedNoteNames = State(initialValue: allowedNoteNamesStore.load())
    }
```

Add after `stringChoiceSelection` (line 35):

```swift
    private var noteChoiceSelection: Binding<Int> {
        Binding(
            get: {
                guard allowedNoteNames.count == 1, let focused = allowedNoteNames.first else { return -1 }
                return focused.rawValue
            },
            set: { raw in
                let names = NoteName(rawValue: raw).map { Set([$0]) } ?? Set(NoteName.allCases)
                allowedNoteNames = names
                allowedNoteNamesStore.save(names)
            }
        )
    }
```

- [ ] **Step 2: Reload in `onAppear` and render the picker**

Change line 63 from:

```swift
        .onAppear { allowedStrings = allowedStringsStore.load(for: instrument) }
```

to:

```swift
        .onAppear {
            allowedStrings = allowedStringsStore.load(for: instrument)
            allowedNoteNames = allowedNoteNamesStore.load()
        }
```

In `idleSetup` (lines 178-196), change the hint text and add the picker directly below the existing "Strings" picker's `.pickerStyle(.menu)` line:

```swift
            Text("Pick strings and a note, then press Space to start").foregroundStyle(.secondary)
```

```swift
            Picker("Note", selection: noteChoiceSelection) {
                Text("All notes").tag(-1)
                ForEach(NoteName.allCases, id: \.self) { note in
                    Text(note.displayName).tag(note.rawValue)
                }
            }
            .pickerStyle(.menu)
```

- [ ] **Step 3: Pass the store at the call site**

In `audio_listen/ContentView.swift` (lines 39-43), add the argument:

```swift
            DrillView(
                viewModel: container.makeDrillViewModel(),
                allowedStringsStore: container.allowedStringsStore,
                allowedNoteNamesStore: container.allowedNoteNamesStore,
                instrument: container.currentInstrument
            )
```

- [ ] **Step 4: Run the macOS suite and the iOS build**

Run both commands from Global Constraints.
Expected: `** TEST SUCCEEDED **` and `** BUILD SUCCEEDED **`.

- [ ] **Step 5: Commit**

```bash
git add audio_listen/Presentation/Drill/DrillView.swift audio_listen/ContentView.swift
git commit -m "feat: note-focus picker on the drill setup screen"
```

- [ ] **Step 6: Manual verification on the physical test device (user-run)**

1. Drill tab → pick "Note: E" → start touch-mode rounds — every prompt asks for E; the string varies across the highlighted set.
2. Switch back to "All notes" — note variety returns.
3. Relaunch the app — the focused note survives.
4. Mic mode with a single note focused — no "name the note" prompts appear; with "All notes" they still do.
