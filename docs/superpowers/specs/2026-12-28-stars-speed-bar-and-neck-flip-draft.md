# Stars, speed bar, neck flip and tap sound (draft)

Status: draft, started 2026-12-28 from the owner's first notes on the three variants
(`next-trail`, `next-neck`, `next-daily`). The owner has more notes to come and has not yet
tried hands-free mode. Nothing here is approved; open questions are at the end.

Previous round: `2026-12-26-path-unlock-and-toolbox-design.md`. Comparison page:
https://claude.ai/artifact/BdhSVxUg1HMqMjWEzLKD3e

## What the owner asked for

### 1. Stars from one minute: 10, 30, 60

Every stage of the Path gives stars from its one-minute sprint: one star at 10 right answers,
two at 30, three at 60. This is the star rule for every Path, not one variant's.

- Today: `PathStars.scores` is 20, 40, 60 and only `next-trail` draws stars.
- Change: `PathStars.scores` becomes `[10, 30, 60]`. Stars are drawn on every stage wherever
  the Path is shown, including bosses.
- Free play per segment: any segment the player can reach offers an untimed drill on its notes,
  for as long as they like. Today "Practise these notes" appears only on finished stages and
  covers all unlocked notes at once; this adds a per-segment version on unfinished stages too.

### 2. Speed bar: small, beside the flame, driven by sub-second answers

The bar shrinks and sits next to the combo flame in the drill header instead of taking its own
row. It reacts to real speed.

- Today: `SpeedMeter` is the combo divided by 12; an answer keeps the combo if it lands within
  three seconds. The bar is full at a 12 combo, whatever the pace.
- Change, as described by the owner:
  - An answer in under one second pushes the bar up.
  - The bar drains slowly on its own.
  - When the recent average is well under one second, the bar goes rainbow.
  - When the player is very fast the bar shakes.
- Proposed numbers, to be tuned on the phone: each sub-second answer adds 0.15; the bar drains
  0.05 a second; rainbow when the bar is full and the last eight answers average under one
  second; shake at rainbow only. Shake checks `ambientMotionEnabled` and the system's Reduce
  Motion setting.
- `SpeedMeter` becomes a small value type fed with answer times and the clock, tested without
  sleeping. The sparks stay as they are.

### 3. Trail and neck in one Path, with a flip

The Path keeps the trail as its map and gains a flip to the neck view: the fretboard showing
the segments already done and the ones coming. One control switches between the two; the stage
card and its actions stay the same underneath.

- `NeckMapView` exists on `next-neck`, already left-handed, for all five instruments and for
  retunings. `PathMapView` with stars exists on `next-trail`.
- The owner's note on this stops mid-sentence ("The only way that works is if you are able to
  keep"). See the first open question.

### 4. Touch mode plays the note

Tapping a fret in touch mode sounds the note at that fret, as the instrument would.

- Today touch mode is silent apart from the combo sounds. `SynthChordPlayer` already synthesises
  pitches for the Toolbox.
- Change: a single-note player behind a Domain protocol, played on every tap, right or wrong,
  at the pitch of the tapped string and fret under the current tuning. It follows
  `soundEffectsEnabled`, so frame capture stays silent.
- Risk already known: `SynthChordPlayer.prepare()` sets the audio session to playback. Touch
  mode does not use the microphone, so the risk is only when switching modes; the session must
  go back to play-and-record when microphone mode starts.

## Proposed base

Start from `next-trail` (stars and Toolbox tab already there), bring `NeckMapView` across from
`next-neck`, and keep the pass rule that lets a stage be finished by learning or by a sprint.
`next-daily`'s plan rows are not part of this draft unless the owner asks for them.

## Open questions for the owner

1. The neck-flip note was cut off: "The only way that works is if you are able to keep…". Keep
   what? (Guesses: keep the same stage selected across the flip; keep the trail as the default;
   keep the neck readable at phone size.)
2. Does a stage need a star to count as finished, or do stars stay a bonus on top of learning
   the notes? With one star at 10, requiring a star would be a light gate.
3. Speed bar in free practice as well as in the sprint, or sprint only?
4. Microphone mode rarely gets under one second because of detection time. Same one-second
   threshold there, or a looser one?
5. Should a wrong tap sound the tapped note too, or only a right one?
6. Tools: Toolbox tab open from day one (trail) or unlocking along the Path (neck)?
7. Still to come from the owner: more notes, and a first try of hands-free on the phone.

## Not in this draft

Hands-free changes, Today plan rows, anything pushed or merged. A plan with tasks follows once
the owner has finished their notes and answered the questions above.
