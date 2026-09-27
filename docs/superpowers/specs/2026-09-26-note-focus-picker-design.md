# Note-focus picker on the drill screen

**Date:** 2026-09-26
**Decision log entry:** `docs/decisions.md` — "Put the target-note picker on the drill screen, not a new screen"

## Problem

The drill always randomizes across all twelve note names; a player who wants to
cement one note ("play E, wherever I highlight strings") cannot narrow the
drill to it. The machinery for exactly this already exists and is dormant:
`SelectNextPromptUseCase.candidates()` filters every (string, note) pair by an
`allowedNoteNames: Set<NoteName>`, the DI container feeds the view model a
live-reading closure over `UserDefaultsAllowedNoteNamesProvider`, and
`GameAllowedNoteNamesStore` persists the set — but **nothing in the app ever
writes the store**, so it silently defaults to all twelve names.

Combining note focus with the existing string picker gives a practice grid
(note × strings) — strictly more useful for incremental learning than a
standalone "one note on all six strings" mode would be.

## Change

### 1. Note picker in `DrillView.idleSetup`

A second menu picker beside the existing "Strings" picker:

- Options: **"All notes"** (default) followed by the twelve notes, labeled
  with `NoteName.displayName` (same as the chord pickers).
- Backed by a computed `Binding` mirroring `stringChoiceSelection`
  (`DrillView.swift:26-35`): the getter reads a `@State` set loaded from
  `GameAllowedNoteNamesStore` (singleton set → that note; anything else →
  "All notes"); the setter saves either `Set([note])` or
  `Set(NoteName.allCases)` to the store and updates the `@State`.
- `onAppear` reloads from the store, like `allowedStrings` does
  (`DrillView.swift:63`).
- The setup hint text becomes "Pick strings and a note, then press Space to
  start".

No changes to `DrillViewModel`, DI, or the engine for the filtering itself —
the container already passes `{ names.allowedNoteNames }`, so the next
`start()` after a picker change uses the new set.

### 2. Suppress name-the-note prompts under single-note focus

In `SelectNextPromptUseCase.next()`: when `allowedNoteNames.count == 1`, the
direction is always `.findPosition`, never `.nameNote`. With one allowed note
the "name this note" prompt has exactly one possible answer the player chose
themselves — a giveaway rep. One line where `direction` is computed
(`SelectNextPromptUseCase.swift:64`).

## Behavior

- Pick **E** → every prompt targets E; only the string varies, chosen by the
  existing mastery-weighted randomizer over the allowed strings (it favors
  the least-mastered string — deliberately kept over uniform random).
- Pick **All notes** → today's behavior, unchanged, including the 25%
  name-the-note chance in mic mode.
- The choice persists across launches (UserDefaults), like the string choice.
- Store semantics are single-note-or-all through this UI; the store itself
  still holds any `Set<NoteName>`, so a future multi-select needs no
  migration.

## Edge cases

- **Focused note unreachable on some allowed string:** impossible today —
  the fret window is either 0–11 (`GameTargetFretBounds.limitedMaxFretInclusive`)
  or the full neck, and 0–11 spans all twelve semitones, so every note name
  exists on every string. If a future change ever shrinks the window,
  `candidates()` silently skips strings lacking the note, and if no string
  has it `next()` returns nil, which `DrillViewModel.start()` already surfaces
  as "Select at least one string and note to practice." No new code.
- **Stored set with 2–11 notes** (unreachable via this UI, possible via old
  data or future features): picker displays "All notes"; the drill honors the
  stored subset until the user touches the picker, which then overwrites it.
  Acceptable: the picker never lies about a single-note focus.

## Testing

New unit tests in `audio_listenTests` against `SelectNextPromptUseCase`:

1. Single-note `allowedNoteNames` → every generated prompt's
   `targetNote.name` is that note, across multiple `randomUnit` sequences and
   allowed strings.
2. Single-note `allowedNoteNames` → `direction` is `.findPosition` even when
   `randomUnit` rolls below `nameNoteProbability`.
3. Multi-note set → `.nameNote` still occurs when the roll is below
   `nameNoteProbability` (guards against over-suppressing).

The `DrillView` binding stays untested, consistent with its strings sibling.

## Verification beyond tests

On device or simulator: focus E, run several touch-mode rounds — prompts all
ask for E on varying highlighted strings; switch back to "All notes" — note
variety returns; relaunch the app — the focused note survives.
