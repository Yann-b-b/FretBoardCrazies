# Learning order, stars, speed and space (draft)

Status: draft, second pass on 2026-12-28 after the owner's answers. Not approved. The
learning-order section waits on a research report that is still being gathered; everything else
is decided unless marked "proposed".

Previous round: `2026-12-26-path-unlock-and-toolbox-design.md`. Comparison page:
https://claude.ai/artifact/BdhSVxUg1HMqMjWEzLKD3e

## What this round is about

The Path must teach the notes in an order that has a reason, one that sets the player up for
chords and whatever follows. The flip between trail and neck is only worth building if the
segments on the neck mean something. So the variants of this round differ in the learning
order they put forward, not in layout.

- Research: `docs/research/2026-12-28-fretboard-learning-order.md`. No study compares orders
  and there is no consensus on one complete order, but a clear majority agrees on the parts:
  naturals first, the two lowest strings first because they hold chord roots, octaves to
  spread them across the neck, then one-note-everywhere drilling. Three candidate orders came
  out of it: A roots first then octaves, B one note everywhere, C zones and landmarks.
  Recommended: one build on A with B's drill as its closing stages. The owner has not chosen.
- If the research shows a consensus, one build is made and this spec says why. If it shows
  competing schools, up to three variants are built, one per school.
- Each order is a different list of `PathStage`s. `PathProgress`, the pass rule, stars, bosses
  and lessons are shared, so a variant is mostly data plus its lesson text.

## Decided, same in every variant

### Stars: 10, 30, 60 in one minute, as a bonus

- `PathStars.scores` becomes `[10, 30, 60]` (today 20, 40, 60).
- A star is not required. A stage is finished by learning its notes or by a sprint, the
  `.either` rule; stars sit on top. The owner dropped the requirement on 2026-12-28 because it
  would have turned returning players' learned stages back to unfinished.
- Stars are drawn on every stage, bosses included.
- Free play per segment: every reachable segment offers an untimed drill on its own notes.
- Proposed use for stars: the total star count unlocks appearance items through a new
  `Cosmetic.UnlockRule.stars(Int)`. Today stars unlock nothing; cosmetics unlock by trophy,
  belt, gift, far goal or Pro. Nothing free today becomes paid, and no existing item changes
  its rule; star items are new ones.

### Speed bar: small, beside the flame, driven by fast answers

- Shown in the sprint and in free practice.
- A fast answer raises it; it drains slowly; it goes rainbow when the recent average is fast;
  it shakes at that point.
- Fast means under 1 second in touch mode and under 2 seconds in microphone mode.
- Proposed numbers, to tune on the phone: +0.15 per fast answer, drain 0.05 a second, rainbow
  when full and the last eight answers average under the threshold. Shake follows
  `ambientMotionEnabled` and Reduce Motion.
- `SpeedMeter` becomes a value type fed with answer times and the clock.

### Space mode behind the drill

As a fast run goes on, the background leaves the room and drifts into space: first a few stars,
then more, then meteors, then planets. It fades back when the run breaks.

- Driven by the combo, not the speed bar: a long run of answers each under 3 seconds deepens
  it, and it falls back when the combo breaks. The speed bar stays the measure of sub-second
  answers.
- Three strengths are built so the owner can compare: quiet (a star field only), medium (stars
  and the odd meteor), full (stars, meteors, planets, colour shift). If there are three
  learning-order variants each carries one strength; if there is one build, strength is a
  setting for the review.
- The fretboard and prompt stay fully readable at every depth. Follows `ambientMotionEnabled`
  and Reduce Motion; under a fixture a depth is set directly so each stage has a frame.

### Trail with a flip to the neck

The trail is the map. One control flips it to the neck, which shows the segments done and the
ones coming. Same stage card under both. `NeckMapView` comes from `next-neck`, the trail with
stars from `next-trail`. The neck regions follow whatever learning order the variant uses.

### Boss

The boss look and behaviour of variant A (`next-trail`) is the one kept.

### Touch mode plays the note

A right tap sounds the note at that string and fret under the current tuning. A wrong tap is
silent. Single-note player behind a Domain protocol, follows `soundEffectsEnabled`. The audio
session must return to play-and-record when microphone mode starts.

### Hands-free and play by ear

The ear toggle stays where it is in free practice. Passed stages on the Path offer "Play it by
ear", as `next-neck` does. The voice speaks only the target; it no longer says "Right" or
"That was D". Whether the string is still spoken is an open question.

### Tools

All four tools are open from day one. `ToolboxUnlock` from `next-neck` is not carried over.

### Day streak

The owner finds the day streak hard to see. Proposed: move it out of the small tag above the
mascot into the Path header as a flame with the day count and the seven day-dots from
`next-daily`. To be shown as a frame before it is settled.

## Open

1. One build on order A with B's closing drill, or three variants A, B and C.
2. Hands-free: is the string still spoken with the note.
3. Whether stars unlock appearance items, and which.
4. Day streak placement.
5. Order for bass, ukulele and banjo: adapted now or guitar first.
6. The owner's remaining notes.

## Not in this draft

Anything pushed or merged. A task plan follows once the research is in and the owner has
chosen.

## Owner's third answers, 2026-12-28

These override anything above that disagrees.

- One build, not three. Order A, roots first then octaves, with the one-note-everywhere drill
  as its closing stages.
- The order differs by instrument: each one starts on the strings that hold its chord roots.
- Hands-free speaks the note and the string, and nothing after the answer.
- Stars unlock fretboard colours.
- Day streak: not the Path-header flame. It goes on the opening screen, small. Design open.
- With one build, the three space-mode strengths become a choice for the owner to make on the
  phone rather than three branches.

## Owner's fourth answers, 2026-12-28

These override anything above that disagrees.

- Path covers frets 0 to 12. Accidentals follow what teachers recommend. Mixed stages are bosses.
- Each stage says why it comes now and why it matters; wording comes from a second research
  report. No links from stages into tools this round.
- The results page carries a "what to do next" section, including when to start which chords.
  Walkthrough videos are delivered at double speed.
- Fretboard colours unlock by star total instead of by trophy. Trophies stay on the shelf only.
  No new star colours. A board a player already owns stays owned. Midnight stays Pro.
- Space mode: free practice only, background only, eleven steps at combos of 10, 25, 50, 100,
  200, 300, 400, 500, 750, 1000 and 2000. Three strengths, each shown in a video.
- Trail opens first; the last view chosen is remembered.
- Tap sound has its own switch, on by default, with one plucked sound per instrument.
- Hands-free: right and wrong keep their sounds, no voice; an unanswered prompt is repeated
  once after 6 seconds.
- Day streak: no badge or dots. The drill setup screen, where touch or microphone is chosen,
  states the number of days in words.
- Orders for bass, ukulele and banjo come from a third research report.
- Everything in this round is free.
- Open: whether per-note progress should become a gradient by answer speed. Today a note has
  five boxes, 0 to 4; a right answer within 3 seconds moves it up one, a miss moves it down
  one, box 2 counts as learned on the Path and box 4 as mastered.

## Owner's fifth answers and go-ahead, 2026-12-28

- Answer-speed gradient is in this round: each note keeps a smoothed recent answer time and the
  Progress heat map and the Path's neck view colour by it. Boxes still decide learned and
  mastered.
- Star totals for fretboard colours: Maple 5, Walnut 12, Cherry 20, Ebony 32, Ocean 45,
  Forest 60. Only fretboard colours move to stars; other items keep their trophy rules.
- The setup screen says "Day N in a row"; the streak tag above the mascot goes.
- The owner approved the build and asked for it to run without check-ins. Branch `next-roots`,
  cut from `next-trail`, with packages `roots-pkg-speed`, `roots-pkg-audio`, `roots-pkg-stars`
  and the Path order to follow once its two research reports are in.
