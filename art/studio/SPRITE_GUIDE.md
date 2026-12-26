# Sprite guide (read this before painting a sprite)

New sprites are painted by code so they match the stickers the app already ships
(`art/flame-small.png`, `art/correct-sticker.png`, the belts). Open two of those with the Read
tool before you start; they are the reference, not this text.

## The look

- Flat vector sticker. Chunky rounded shapes, one clear silhouette, readable at 44 pt.
- Thick dark-brown outline (`PAL.outline`) on every solid shape. Never black.
- Two-tone shading: a base colour plus one deeper tone on the lower or far side. No gradients,
  no texture, no noise.
- One or two soft cream gloss marks on the upper left of anything shiny.
- Characters have the house face: tall oval eyes with a small warm highlight, a small smile,
  orange blush. Use `k.face`.
- Every sprite is die-cut: `paintSprite` adds the cream border and soft drop shadow for you.
  Pass `{ dieCut: false }` to `sprite()` only for effects such as bursts.
- Warm palette: orange and amber lead, teal and jade accent. Use `PAL`; add a colour to `PAL`
  instead of inlining a hex value.

## How a sprite works

A sprite is one function in `sprites/<group>.js`, registered with `sprite(name, paint, options)`.
It is called as `paint(k, t, variant)` and draws on a 1024 × 1024 transparent canvas, y down.

- Keep the subject inside x and y 130…890 so the die-cut border and shadow are not clipped.
- `t` runs 0…1 and is the sprite's entrance. `t = 1` is the resting pose and is what gets
  installed in the app. A sprite must be a pure function of `t`: no state, no `Math.random()`.
- Parameterise instead of copying. One `paintTrophy` with a colour and a mood gives gold, silver
  and bronze; do the same for locked and earned states.
- Asset names are kebab-case and become the image-set name: `sprite('trophy-gold', …)` is
  `Image("trophy-gold")` in SwiftUI.

## Kit (kit.js)

- Paths: `k.blob(points, tension)` smooth closed shape, `k.polygon(points)`, `k.ellipse`,
  `k.roundRect`, `k.star(cx, cy, outer, inner, n, rot)`.
- `k.shape(path, { fill, shade, shadeDx, shadeDy, light, lightDx, lightDy, outline, lw })`
  outlines and fills. With `shade`, the path is filled in the shade colour and `fill` is laid
  over it offset by (`shadeDx`, `shadeDy`), which leaves a crescent of shade on the far side.
- `k.line(points, { color, lw })`. For an outlined tube, draw it twice: wide in `PAL.outline`,
  then narrower in colour.
- `k.gloss(cx, cy, w, h, rot)`, `k.sparkle(cx, cy, r, color, rot)`.
- `k.face(cx, cy, s, { eyes, mouth, blush, lookX, lookY })`. eyes: normal, happy, closed, wink,
  star, wide. mouth: smile, grin, o, flat.
- `k.at(x, y, { scale, rot, sx, sy }, draw)` draws in a local frame; use it for squash and
  stretch and for entrances.
- Timing: `k.seg(t, a, b)`, `k.ease`, `k.backOut` (overshoot), `k.elasticOut`, `k.wob`.

## Checking your work

Run from `art/studio` (`npm install` once per checkout):

```
node render.mjs --sheet --names=trophy-gold,trophy-silver --t=0.3,1 --out=out/check.png
node render.mjs --install --names=trophy-gold        # writes the image set into Assets.xcassets
```

A sheet shows each sprite on the light and the dark app background. Open it with the Read tool
and compare it with the reference stickers. Check that the silhouette reads at thumbnail size,
that nothing is clipped at the edges, that it works on dark, and that it looks like it belongs
next to the flame. Iterate until it does. Motion in the app (pop-in, wobble, shine) is done in
SwiftUI on the installed still, using `Motion` from `Presentation/Theme/Theme.swift`.

## Layered sprites

A character the app dresses at run time (see `sprites/companion.js`) is drawn as separate
pieces on one shared canvas, so every piece lines up when the app stacks them.

- A sprite's `options.layers` says what `--install` writes: `['art']` is the painting with no
  die-cut ring, `['edge']` is only the cream ring (installed as `<name>-edge`), and
  `['art', 'edge']` writes both.
- The app stacks every piece's edge beneath every piece's art, then casts one shadow. A ring
  therefore never cuts across the piece under it.
- `options.installSize` sets the pixel size of the installed image; all layers of one
  character use the same size.
- Add a `-preview-` sprite that composes the pieces for the contact sheet, and leave it out of
  `--install`.
