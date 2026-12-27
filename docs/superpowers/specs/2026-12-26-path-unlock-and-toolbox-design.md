# The unlocking Path, the daily habit and the Toolbox: design

Date: 2026-12-26. Status: approved by the owner on 2026-12-27.

Source: the owner's notes on the competitor inspection
(https://claude.ai/artifact/14AmAVHFeE6xiivbJBHwFd) and the `combined` build.

## Goal

Take what the owner liked in Fretonomy and Fret Pro and add it to the `combined` build, in three
variants the owner can compare by walkthrough video and by screenshots, as was done for the
`route-*` and `mix-*` rounds.

## Starting point

Everything is built on the `combined` branch (commit `97ff027`), not on `dev`. It already has:

- The Path: a free first tab, 3 chapters (natural notes on frets 0–5, natural notes up the neck,
  sharps), one stage per string, sessions that run in the ordinary drill with a goal of 30 or 60.
- Riff, his wardrobe, daily quests and gifts; the trophy shelf and looks; the Coach as Pro.
- A walkthrough recorder (`scripts/walkthroughs.py`) that makes the videos.
- Hidden, unfinished tabs `Chords` and `Suggest` with a chord and progression engine
  (`Progression`, `Voicing`, `Key`, `ChordQuality`). They are not in `ReleaseScope.shippingTabs`.

## What the owner decided

| Topic | Decision |
|---|---|
| Path | The fretboard unlocks over time, fret by fret and string by string. The free drill stays fully unlocked. The Path points the player to the drill for what they have learned so far. |
| Boss levels | A few small stages, then a larger one that combines them. |
| Timed sprints | Each stage can be played as a one-minute run: as many right notes as possible, with a target such as 60. The player can come back to beat it. |
| Speed feedback | A bar that fills and turns rainbow with sparks as the player goes fast. A lighter version in free practice (sparks or stars in the background). |
| Daily habit | Add it. One push notification a day, which the player can turn on or off. |
| Left-handed | Very important. |
| Tunings | Add, under advanced settings. Standard tuning unless the player changes it. |
| Hands-free | Add. Loved in Fret Pro. |
| Explanations | Taught inside the Path as the player goes, not on separate help pages. |
| Note names | English and solfège only. |
| Chord chart explorer, scale explorer | Must have. |
| Backing track, chord progression | Wanted. |
| Chords as a drill | Reach goal; shape not yet known. |
| Ear training, circle of fifths | Interesting, not committed. |
| Totals (time, right, wrong, success rate, average time) | Pro. |
| Picking exact notes to drill | No. Too complex. |
| Video lessons | No. |

## Answers to the owner's questions

**Intervals and chords.** This is not "find E on every string"; the app has that. An interval is
the distance between two notes. An interval drill shows a root and asks for the note a fifth or a
third above it, so the player learns a shape that works from any root. A chord is three or more
of those notes together. Both are a step past single notes, and chords build on intervals.

**Session shape.** Fret Pro's rounds are not timed. A round is a fixed number of prompts (short:
3 to 5 notes, each asked twice), then a summary. Fretonomy's timer mode is a countdown. Both give
practice an end and a result to beat, which an open-ended drill lacks. The one-minute sprint in
this design does the same job.

**Fretonomy's timed challenges.** 108 short tests on a fixed set of notes (open strings, first
fret, frets 1–3, one string, and so on). Each runs against a countdown of about a minute.
Answers are graded by speed (perfect, good, okay, not counted) and the result earns up to three
stars. Three are free. The exact star thresholds were not captured.

## Features

"All" means every variant gets it, built once and shared. "Varies" means each variant does it
its own way (see Variants).

### Tier 1: the learning loop (all three variants, complete)

1. **Unlocking Path.** Stages unlock a region of the neck (a fret span on one or more strings).
   Passing a stage unlocks the next. Built on `GuidedPath`; stage order is rewritten so a
   chapter is two or three small stages followed by a boss. Presentation: varies.
2. **Boss stages.** A boss covers every note of the small stages before it. Passing it closes
   the chapter and opens the next. A final boss covers the whole neck.
3. **One-minute sprint.** A new kind of session beside the 30/60-note session: 60 seconds, count
   of right answers, best score kept per stage, target of 60 shown. Works in tap and microphone modes.
   How sprints relate to passing a stage: varies.
4. **Speed bar.** In a sprint, a bar fills with consecutive fast answers, shifts through the
   rainbow and throws sparks at the top. In free practice, the same streak drives sparks or
   stars in the backdrop. Uses the existing combo count; respects `ambientMotionEnabled`.
5. **Path points to the drill.** Each passed stage has "Practise these notes", which opens free
   practice focused on everything unlocked so far. Free practice itself is never locked.
6. **Lessons inside the Path.** Each new idea (how to read a prompt, what a sharp is, what a
   sprint is, what hands-free is) is taught by Riff in a short card at the stage that first
   needs it. No separate help section.
7. **Daily habit.** A day streak for the player (days with at least one finished session),
   shown where the day's count is shown. One local notification a day at a time the player
   picks, off until the player turns it on; iOS asks permission at that moment. No notification
   on a day already practised.
8. **Left-handed mode.** One switch in Settings mirrors every fretboard in the app.
9. **Tunings.** Settings, Advanced: a list of common tunings per instrument and a custom
   tuning editor (note and octave per string). Standard is the default.
10. **Hands-free mode.** The app speaks the prompt ("A, sixth string"), listens through the
    microphone, says right or names the miss, and moves on. No need to look at the screen.
    Speed of speech is adjustable. Where it lives: varies.
11. **Pro totals.** Time practised, right, wrong, success rate and average answer time, on the
    Progress page as a Pro card beside the Coach cards. The free trend stays as it is.

### Tier 2: the Toolbox (all three variants)

12. **Chord chart explorer.** Pick a root and a chord type; see its shapes on the neck and hear
    it. Reuses `Voicings` and `ChordFretboardView`.
13. **Scale explorer.** Pick a root and a scale; see it across the neck with the root marked and
    the scale's notes named; optional single-position box view.
14. **Chord progression.** Pick a key, add chords to a timeline or generate one, play it back
    and follow along. Finishes the hidden `Chords` tab.
15. **Backing track.** Plays a progression in a loop at a chosen tempo with a simple
    accompaniment, with the matching scale shown on the neck. Built on item 14.

Where the Toolbox sits and whether tools unlock along the Path: varies.

### Tier 3: reach (one variant each, as a first sketch)

16. **Chord drill.** Name a chord, tap every note of its shape (Fret Pro's model, tap only).
17. **Ear training.** Hear a note, find it on the neck.
18. **Interval drill.** A root is shown; tap the note a named interval above it.

Circle of fifths is left out of this round: nobody has said what the player should be able to
do after learning it.

### Not in this round

Note pickers, video lessons, staff and tablature reading, a song editor, more than two note-name
systems, cloud sync, accounts.

## Three rules that hold in every variant

**Tunings and progress.** Each tuning is tracked like its own instrument: its own note mastery,
belt and Path. Switching tuning resets nothing and switching back restores everything. Counts
that belong to the player (notes played, days practised, trophies, quests, Riff's goals) keep
counting in any tuning. This avoids having to decide which achievements a tuning should reset.
The custom-tuning editor and non-standard tunings are free.

**Free and Pro.** Nothing free today becomes paid. The Path, sprints, bosses, daily habit,
left-handed mode, tunings, hands-free and the two explorers are free. Pro gains the totals card.
Backing track and chord progression: free to open; saving more than one progression is Pro.
This split is a proposal, not something the owner stated.

**Frames.** Every new screen and state gets a catalogue entry and approved frames in light and
dark. Under a fixture no speech plays, no notification is scheduled and the sprint clock is
held. Left-handed gets its own fixture option and frames of the drill, the Path and one
explorer.

## Variants

All three share Tier 1 and Tier 2. They differ in how the Path looks and unlocks, what a sprint
is for, where the Toolbox lives, where hands-free lives, and which reach feature is sketched.

| | A. `next-trail` | B. `next-neck` | C. `next-daily` |
|---|---|---|---|
| Idea | A journey on a map | The neck itself is the map | Today's plan |
| The Path looks like | The current winding trail with Riff, stage stops and larger boss stops | One long fretboard, fogged; unlocked regions are lit and tappable; bosses are brackets over several regions | A short list for today (one new stage, one review, one extra) above a compact ladder of chapters |
| How a stage is passed | Learn its notes (as today), then the sprint is a bonus for stars | Beat the sprint target; no separate learning session | Either: finish the 30-note session or beat the sprint |
| Sprint result | One to three stars per stage by score | The region glows brighter with a higher best score | Counts toward the day's plan; best score listed |
| Boss | A sprint over the whole chapter | Clears the fog from a whole block of the neck at once | Appears in the plan when a chapter's stages are done |
| Toolbox | A new Toolbox tab with four tools | Tools are stops on the Path, each unlocked at the stage that makes it useful, then kept in a Toolbox tab | Inside the existing tabs: explorers under Drill, progression and backing track under a renamed Chords tab |
| Hands-free | A switch on the drill's setup row | A session type offered on each unlocked region ("Play it by ear") | The third block of today's plan, and a button in the drill |
| Daily streak shown | Flame beside Riff on the Path | Flame in the drill header beside the day's count | The plan itself: seven day-dots across the top |
| Reach sketch | Chord drill | Interval drill | Ear training |

## How it gets built

1. **Foundation**, once, on `next-core` from `combined`: left-handed geometry, tunings and
   per-tuning progress, the notification scheduler, speech for hands-free, the sprint session
   and its best scores, the speed bar, the day streak, the totals card, scale data, and the
   four tools as plain screens not yet placed in the navigation. Unit tests for each; frames
   for each screen. Agents work in parallel on parts that do not touch the same files.
2. **Three variant branches** from `next-core`, one agent each, in separate worktrees with their
   own simulator prefix: the Path presentation and rules, the placement of Toolbox and
   hands-free, the streak display, and the reach sketch.
3. **Check each variant**: unit tests, `scripts/test_architecture.py`, a full frame run with
   every new or changed frame opened and compared with its `expect` text.
4. **Record walkthroughs** per variant with `scripts/walkthroughs.py`: first launch to first
   unlocked stage; a sprint with the speed bar; a boss; hands-free; left-handed and a tuning
   change; the two explorers; progression and backing track; turning the reminder on.
5. **Comparison page**: a private page in the same layout as the earlier rounds, three columns,
   with the videos and the frames, plus a list of what each variant does not do.

Nothing is merged into `dev` and nothing is pushed. The owner picks parts after watching.

## Risks

- **Size.** Tier 1 and Tier 2 together are about fifteen features. If the foundation runs long,
  Tier 3 is dropped first, then backing track, and the page says so.
- **Hands-free in a noisy room** depends on the existing pitch detector; it will mishear at
  times. The app's own speech must finish before listening starts.
- **Backing-track sound.** A first version uses synthesised chords and a click, not recorded
  instruments.
- **Tunings and the microphone.** Very low custom tunings may sit below what the detector hears
  reliably; the editor limits the range to what it can detect.
- **The `combined` branch is still moving** in another session. `next-core` is cut from
  `97ff027`; later fixes there are brought over before the variants are recorded.

## Settled with the owner on 2026-12-27

1. The free/Pro split above stands.
2. A locked Path stage can be played early: beating its sprint target passes it ("test out").
3. The sprint target is 60 right answers for every stage, bosses included.
