const SIZE = 1024;
const TAU = Math.PI * 2;

const PAL = {
  outline: '#6B3A1E',
  orange: '#FF8A3D',
  orangeDeep: '#F0760F',
  amber: '#FFB23E',
  gold: '#FFC83D',
  goldDeep: '#F2A51C',
  cream: '#FFF6EC',
  teal: '#2DD4BF',
  jade: '#45C99A',
  jadeDeep: '#2FAE82',
  red: '#E8552B',
  redDeep: '#C73E18',
  rose: '#FF8FA3',
  sky: '#6CC4F5',
  skyDeep: '#3FA3E0',
  violet: '#A98BE8',
  violetDeep: '#8366CF',
  silver: '#D9DEE6',
  silverDeep: '#AEB6C4',
  bronze: '#D98C4F',
  bronzeDeep: '#B96D34',
  wood: '#9A5B33',
  woodDeep: '#7A4424',
  ink: '#3B2414',
  blueFlame: '#4DAEF0',
  blueFlameDeep: '#2C86CC',
  blueFlameCore: '#A6E3FF',
  roseFlame: '#F56C92',
  roseFlameDeep: '#D4476F',
  roseFlameCore: '#FFC0CC',
  goldFlameCore: '#FFF3BF',
  jadeFlameCore: '#C9F5DF',
  violetFlameCore: '#E3D6FF',
  grille: '#F3DFC0',
  grilleDeep: '#DEC29A',
  vinyl: '#F7B32B',
  tealDeep: '#1FB3A0',
  roseDeep: '#F0708A',
  platinum: '#C9D6F2',
  platinumDeep: '#98A9D6',
  mint: '#9BE7C4',
  mintDeep: '#6FCFA6',
  berry: '#D9567F',
  berryDeep: '#B93C64',
  emerald: '#1FA36B',
  emeraldDeep: '#14804F',
  indigo: '#4656B0',
  indigoDeep: '#303C87',
  snow: '#FDFBF5',
  snowDeep: '#DAD3C6',
  sand: '#EBCB93',
  sandDeep: '#D0A868',
  stone: '#C9CFD8',
  stoneDeep: '#9EA7B5',
  blush: 'rgba(107, 58, 30, 0.3)',
  lens: 'rgba(255, 250, 235, 0.35)',
};

const lerp = (a, b, k) => a + (b - a) * k;
const clamp = (v, lo = 0, hi = 1) => Math.min(hi, Math.max(lo, v));
const seg = (t, a, b) => clamp((t - a) / (b - a));
const ease = k => k * k * (3 - 2 * k);
const backOut = k => 1 + 2.70158 * Math.pow(k - 1, 3) + 1.70158 * Math.pow(k - 1, 2);
const elasticOut = k => (k === 0 || k === 1 ? k : Math.pow(2, -10 * k) * Math.sin((k * 10 - 0.75) * (TAU / 3)) + 1);
const wob = (t, freq = 1, phase = 0) => Math.sin(TAU * (t * freq + phase));

const SPRITES = {};
const sprite = (name, paint, options = {}) => { SPRITES[name] = { paint, options }; };

function makeKit(ctx) {
  const k = { ctx, PAL, SIZE, TAU, lerp, clamp, seg, ease, backOut, elasticOut, wob };

  k.blob = (points, tension = 0.5) => {
    const path = new Path2D();
    const n = points.length;
    path.moveTo(points[0][0], points[0][1]);
    for (let i = 0; i < n; i++) {
      const p0 = points[(i - 1 + n) % n], p1 = points[i], p2 = points[(i + 1) % n], p3 = points[(i + 2) % n];
      const c1 = [p1[0] + (p2[0] - p0[0]) * tension / 3, p1[1] + (p2[1] - p0[1]) * tension / 3];
      const c2 = [p2[0] - (p3[0] - p1[0]) * tension / 3, p2[1] - (p3[1] - p1[1]) * tension / 3];
      path.bezierCurveTo(c1[0], c1[1], c2[0], c2[1], p2[0], p2[1]);
    }
    path.closePath();
    return path;
  };

  k.polygon = points => {
    const path = new Path2D();
    points.forEach(([x, y], i) => (i ? path.lineTo(x, y) : path.moveTo(x, y)));
    path.closePath();
    return path;
  };

  k.ellipse = (cx, cy, rx, ry = rx, rot = 0) => {
    const path = new Path2D();
    path.ellipse(cx, cy, rx, ry, rot, 0, TAU);
    return path;
  };

  k.roundRect = (x, y, w, h, r) => {
    const path = new Path2D();
    path.roundRect(x, y, w, h, r);
    return path;
  };

  k.starPoints = (cx, cy, outer, inner, n = 5, rot = -Math.PI / 2) =>
    Array.from({ length: n * 2 }, (_, i) => {
      const r = i % 2 ? inner : outer, a = rot + (i * Math.PI) / n;
      return [cx + Math.cos(a) * r, cy + Math.sin(a) * r];
    });

  k.star = (cx, cy, outer, inner = outer * 0.55, n = 5, rot = -Math.PI / 2) => k.polygon(k.starPoints(cx, cy, outer, inner, n, rot));

  k.shape = (path, { fill, shade = null, shadeDx = 0, shadeDy = 0, light = null, lightDx = 0, lightDy = 0, outline = PAL.outline, lw = 30 } = {}) => {
    ctx.save();
    ctx.lineJoin = 'round';
    ctx.lineCap = 'round';
    if (outline) {
      ctx.strokeStyle = outline;
      ctx.lineWidth = lw * 2;
      ctx.stroke(path);
    }
    ctx.fillStyle = shade ?? fill;
    ctx.fill(path);
    if (shade || light) {
      ctx.clip(path);
      if (shade) {
        ctx.translate(shadeDx, shadeDy);
        ctx.fillStyle = fill;
        ctx.fill(path);
        ctx.translate(-shadeDx, -shadeDy);
      }
      if (light) {
        ctx.translate(lightDx, lightDy);
        ctx.fillStyle = light;
        ctx.fill(path);
      }
    }
    ctx.restore();
  };

  k.line = (points, { color = PAL.outline, lw = 30 } = {}) => {
    ctx.save();
    ctx.lineJoin = 'round';
    ctx.lineCap = 'round';
    ctx.strokeStyle = color;
    ctx.lineWidth = lw;
    ctx.beginPath();
    points.forEach(([x, y], i) => (i ? ctx.lineTo(x, y) : ctx.moveTo(x, y)));
    ctx.stroke();
    ctx.restore();
  };

  k.gloss = (cx, cy, w, h, rot = -0.6, color = 'rgba(255, 250, 225, 0.85)') => {
    ctx.save();
    ctx.fillStyle = color;
    ctx.fill(k.ellipse(cx, cy, w / 2, h / 2, rot));
    ctx.restore();
  };

  k.sparkle = (cx, cy, r, color = PAL.gold, rot = 0) => {
    ctx.save();
    ctx.fillStyle = color;
    ctx.fill(k.blob(k.starPoints(cx, cy, r, r * 0.32, 4, rot - Math.PI / 2), 0.2));
    ctx.restore();
  };

  k.face = (cx, cy, s, { eyes = 'normal', mouth = 'smile', blush = true, lookX = 0, lookY = 0, blushColor = 'rgba(240, 118, 15, 0.55)' } = {}) => {
    const eyeDx = 0.62 * s, eyeRx = 0.2 * s, eyeRy = 0.3 * s;
    ctx.save();
    ctx.lineCap = 'round';
    ctx.lineJoin = 'round';
    ctx.strokeStyle = PAL.outline;
    ctx.fillStyle = PAL.outline;
    ctx.lineWidth = 0.13 * s;
    for (const side of [-1, 1]) {
      const ex = cx + side * eyeDx + lookX * 0.06 * s, ey = cy + lookY * 0.06 * s;
      const closedHere = eyes === 'closed' || eyes === 'happy' || (eyes === 'wink' && side === 1);
      if (closedHere) {
        ctx.beginPath();
        if (eyes === 'closed') ctx.arc(ex, ey - 0.1 * s, 0.22 * s, 0.15 * Math.PI, 0.85 * Math.PI);
        else ctx.arc(ex, ey + 0.12 * s, 0.22 * s, 1.15 * Math.PI, 1.85 * Math.PI);
        ctx.stroke();
      } else if (eyes === 'star') {
        ctx.fill(k.star(ex, ey, 0.34 * s, 0.16 * s));
      } else {
        const grow = eyes === 'wide' ? 1.25 : 1;
        ctx.fill(k.ellipse(ex, ey, eyeRx * grow, eyeRy * grow));
        ctx.fillStyle = 'rgba(255, 214, 150, 0.95)';
        ctx.fill(k.ellipse(ex + 0.06 * s, ey - 0.12 * s, 0.07 * s * grow, 0.09 * s * grow));
        ctx.fillStyle = PAL.outline;
      }
    }
    const my = cy + 0.42 * s;
    ctx.beginPath();
    if (mouth === 'smile') {
      ctx.arc(cx, my - 0.12 * s, 0.24 * s, 0.15 * Math.PI, 0.85 * Math.PI);
      ctx.stroke();
    } else if (mouth === 'grin') {
      ctx.arc(cx, my - 0.1 * s, 0.3 * s, 0, Math.PI);
      ctx.closePath();
      ctx.fill();
      ctx.fillStyle = PAL.rose;
      ctx.fill(k.ellipse(cx, my + 0.12 * s, 0.14 * s, 0.07 * s));
    } else if (mouth === 'o') {
      ctx.fill(k.ellipse(cx, my, 0.12 * s, 0.15 * s));
    } else if (mouth !== 'none') {
      ctx.moveTo(cx - 0.18 * s, my);
      ctx.lineTo(cx + 0.18 * s, my);
      ctx.stroke();
    }
    if (blush) {
      ctx.fillStyle = blushColor;
      for (const side of [-1, 1]) ctx.fill(k.ellipse(cx + side * 0.98 * s, cy + 0.36 * s, 0.2 * s, 0.13 * s));
    }
    ctx.restore();
  };

  k.at = (x, y, { scale = 1, rot = 0, sx = 1, sy = 1 } = {}, draw) => {
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(rot);
    ctx.scale(scale * sx, scale * sy);
    draw();
    ctx.restore();
  };

  return k;
}

function paintSprite(name, t = 0, variant = {}, layer = 'sticker') {
  const entry = SPRITES[name];
  if (!entry) throw new Error(`No sprite named ${name}`);
  const art = new OffscreenCanvas(SIZE, SIZE);
  const artContext = art.getContext('2d');
  entry.paint(makeKit(artContext), t, variant);
  if (layer === 'art' || entry.options.dieCut === false) return art;

  const border = entry.options.border ?? 26;
  const silhouette = new OffscreenCanvas(SIZE, SIZE);
  const silhouetteContext = silhouette.getContext('2d');
  silhouetteContext.drawImage(art, 0, 0);
  silhouetteContext.globalCompositeOperation = 'source-in';
  silhouetteContext.fillStyle = PAL.cream;
  silhouetteContext.fillRect(0, 0, SIZE, SIZE);

  const sticker = new OffscreenCanvas(SIZE, SIZE);
  const stickerContext = sticker.getContext('2d');
  stickerContext.save();
  stickerContext.shadowColor = layer === 'edge' ? 'transparent' : 'rgba(59, 36, 20, 0.28)';
  stickerContext.shadowBlur = 18;
  stickerContext.shadowOffsetY = 14;
  for (let i = 0; i < 28; i++) {
    const a = (i / 28) * TAU;
    stickerContext.drawImage(silhouette, Math.cos(a) * border, Math.sin(a) * border);
    stickerContext.shadowColor = 'transparent';
  }
  stickerContext.restore();
  if (layer !== 'edge') stickerContext.drawImage(art, 0, 0);
  return sticker;
}
