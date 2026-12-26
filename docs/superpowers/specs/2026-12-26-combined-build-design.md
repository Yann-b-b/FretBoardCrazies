# The combined build

Decisions: see the four entries dated 2026-12-26 in `docs/decisions.md` (the combined build,
Riff's goals, the Path, walkthrough videos). This is the long form.

## What the player meets

1. **Welcome.** Riff and the two mode buttons. The choice is kept.
2. **Path** (first tab, where a first launch lands). A trail of stages for the chosen
   instrument: natural notes on frets 0–5 string by string from the lowest, then natural notes
   up the neck, then sharps. A stage is done when three quarters of its notes are learned
   (Leitner box 2 or higher). The header has Free practice; the session card has Start session.
3. **Drill.** Free practice, or a focused drill: a Path session or a Coach drill. A focused
   drill shows its title, a sentence about its notes, Free practice and a way back.
4. **Progress.** Belt, heatmap and legend, the Coach (Pro), and the trend.
5. **Collection.** Shelf (belts and trophies), Riff (wardrobe, gifts, far goals), Looks.
6. **Tuner** and **Settings** (instrument, note names, frets, Path session goal, game, Pro).

After the first launch the app opens on the tab that was open last.

## What unlocks what

| Earned by | Unlocks | Count |
|---|---|---|
| Trophies (streaks, notes played, days practised, mastery) | One drill look each | 18 trophies, 18 looks |
| Always | Rosewood board, Orange markers, Classic flame, Orange feathers | 4 |
| Belts, best on any instrument | An outfit piece for Riff from yellow upward | 7 |
| Gifts 1 to 12 (three daily quests each) | A named outfit for Riff | 12 |
| Gifts 13 and later | A golden feather for the nest | without end |
| Far goals | An outfit for Riff | 11 |
| Pro | Midnight board, Golden flame, golden feathers, crown, star shades | 5 |

## Far goals

| Track | Goal | Outfit |
|---|---|---|
| Notes played | 10,000 | Emerald feathers |
| | 25,000 | Wizard hat |
| | 50,000 | Starry feathers |
| | 100,000 | Halo |
| Days practised | 200 | Grad cap |
| | 365 | Laurels |
| Black belts | 2 instruments | Sensei scarf |
| | 3 instruments | Monocle |
| The Path | Finished on one instrument | Explorer hat |
| Golden feathers | 50 | Medal |
| | 200 | Snowy feathers |

Riff's page shows the nearest one (the largest share reached among the next goal of each
track) under Riff, and all eleven at the end of the page.

## Free and Pro

Free: everything on `dev` (including the whole trend history, which `dev` never capped), the Path, quests, gifts, far goals, trophies, 18 earned looks, and
every outfit that is not one of the three Pro ones.

Pro (shown as quietly locked cards on Progress, presented by Riff, never a pop-up during
practice): the weak-spots drill, the dust-off drill (notes not played for seven days), mastery
by string with a by-note switch, the weekly report with a pace line (when every note will be
mastered at the current rate), the
Midnight board, the Golden flame and Riff's three Pro outfits. Coach drills only ask notes the
player has met.

Prices, Terms and Privacy on the paywall are placeholders. Debug builds simulate the purchase
and Settings has "Debug: cancel simulated Pro".

## Sessions

`SessionProgress` is a reference object created when a session starts and held by
`ContentView` inside the `FocusedDrill`. The drill's view model is rebuilt when the Drill tab is
shown again, and reads its count from that object, so the count survives tab changes and End.
`SessionTally.recordCorrect()` reports reaching the goal exactly once.

## Players coming from the dev build

`PlayerRecordStore.bringUpToDate` runs at launch. With no stored record it rebuilds one from
every instrument's daily history (total notes, best day, days practised, today's count) and the
best streak stored by the old achievements. It then folds in each instrument's standing: belt,
mastered notes and strings, black belt, Path finished. Trophies, belt outfits and far goals are
derived from the record, so they appear at once. Path progress is derived from per-note
progress, which is untouched.
