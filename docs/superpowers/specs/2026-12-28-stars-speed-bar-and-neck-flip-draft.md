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

- Research first: how people memorise the fretboard, the competing methods and the reasons
  given for each, and what learning science says. Report to be linked here.
- If the research shows a consensus, one build is made and this spec says why. If it shows
  competing schools, up to three variants are built, one per school.
- Each order is a different list of `PathStage`s. `PathProgress`, the pass rule, stars, bosses
  and lessons are shared, so a variant is mostly data plus its lesson text.

## Decided, same in every variant

### Stars: 10, 30, 60 in one minute, and a star finishes the stage

- `PathStars.scores` becomes `[10, 30, 60]` (today 20, 40, 60).
- A stage is finished when it has at least one star. Learning the notes without a sprint no
  longer finishes it. The pass rule becomes sprint-only with the bar at 10; the `.either` and
  `.learnThenStars` rules go.
- Returning players: a stage whose notes are already learned shows as ready to sprint, not
  finished. Proposed: nothing already unlocked is locked again.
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

- Driven by the same meter: depth rises while the bar stays in rainbow and falls when it drains.
- Three strengths are built so the owner can compare: quiet (a star field only), medium (stars
  and the odd meteor), full (stars, meteors, planets, colour shift). If there are three
  learning-order variants each carries one strength; if there is one build, strength is a
  setting for the review.
- The fretboard and prompt stay fully readable at every depth. Follows `ambientMotionEnabled`
  and Reduce Motion; under a fixture a depth is set directly so each stage has a frame.
- Open: the owner wrote "crazy heights of scores under 3". Read here as a long run of fast
  answers. To confirm.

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
ear", as `next-neck` does. No other hands-free change until the owner has heard it on the
phone.

### Day streak

The owner finds the day streak hard to see. Proposed: move it out of the small tag above the
mascot into the Path header as a flame with the day count and the seven day-dots from
`next-daily`. To be shown as a frame before it is settled.

## Open

1. The learning order, pending research.
2. What "under 3" means for space mode.
3. Which appearance items stars unlock, and at what counts.
4. Tools: open from day one or unlocking along the Path. The owner asked what the tools are;
   answered in conversation, decision still to come.
5. The owner's remaining notes.

## Not in this draft

Anything pushed or merged. A task plan follows once the research is in and the owner has
chosen.
