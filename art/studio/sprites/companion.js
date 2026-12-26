const COMPANION_LAYER_SIZE = 512;

const FEATHERS = {
  orange: { body: PAL.orange, deep: PAL.orangeDeep },
  teal: { body: PAL.teal, deep: PAL.tealDeep },
  rose: { body: PAL.rose, deep: PAL.roseDeep },
  sky: { body: PAL.sky, deep: PAL.skyDeep },
  violet: { body: PAL.violet, deep: PAL.violetDeep },
  gold: { body: PAL.gold, deep: PAL.goldDeep },
  mint: { body: PAL.mint, deep: PAL.mintDeep },
  berry: { body: PAL.berry, deep: PAL.berryDeep },
  emerald: { body: PAL.emerald, deep: PAL.emeraldDeep },
  starry: { body: PAL.indigo, deep: PAL.indigoDeep, speckle: PAL.gold },
  snowy: { body: PAL.snow, deep: PAL.snowDeep },
};

const STARRY_SPECKLES = [[-190, -120], [-120, -205], [150, -190], [215, -70], [-215, 20], [205, 60], [-150, 110], [60, -235]];

const EXPRESSIONS = {
  idle: { eyes: 'normal', beak: 'closed' },
  cheer: { eyes: 'happy', beak: 'open' },
  oops: { eyes: 'wide', beak: 'round', worried: true },
  wink: { eyes: 'wink', beak: 'closed' },
};

const inCompanionFrame = (k, draw) => k.at(512, 600, {}, draw);

function paintCompanionBody(k, { body, deep, speckle = null }) {
  const { PAL, ctx } = k;
  k.shape(k.blob([[170, 120], [325, 85], [345, 190], [250, 240]], 0.5), { fill: body, shade: deep, shadeDx: -14, shadeDy: -12 });
  for (const side of [-1, 1]) {
    k.shape(k.roundRect(side * 88 - 50, 222, 100, 58, 27), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -14, lw: 22 });
  }
  k.shape(k.blob([[-25, -250], [-70, -350], [5, -335], [30, -250]], 0.6), { fill: body, shade: deep, shadeDx: -10, lw: 24 });
  k.shape(k.blob([[5, -250], [60, -375], [105, -335], [60, -245]], 0.6), { fill: body, shade: deep, shadeDx: -10, lw: 24 });
  for (const side of [-1, 1]) {
    k.shape(k.blob([[side * 215, -50], [side * 318, 30], [side * 290, 160], [side * 205, 120]], 0.6), { fill: deep });
  }
  const bodyPath = k.blob([[0, -275], [195, -225], [275, -40], [245, 165], [0, 250], [-245, 165], [-275, -40], [-195, -225]], 0.55);
  k.shape(bodyPath, { fill: body, shade: deep, shadeDx: -34, shadeDy: -22 });
  ctx.save();
  ctx.clip(bodyPath);
  if (speckle) {
    STARRY_SPECKLES.forEach(([x, y], index) => k.shape(k.star(x, y, index % 2 ? 20 : 28, index % 2 ? 9 : 12, 4), { fill: speckle, outline: null }));
  }
  k.shape(k.ellipse(0, 165, 170, 140), { fill: PAL.cream, outline: null });
  ctx.restore();
  k.line([[14, 170], [14, 88], [52, 108]], { color: deep, lw: 20 });
  k.shape(k.ellipse(-12, 172, 30, 23, -0.35), { fill: deep, outline: null });
  k.gloss(-165, -150, 46, 120, 0.5);
  k.gloss(-105, -218, 30, 50, 0.9);
}

function paintBeak(k, beak) {
  const { PAL } = k;
  if (beak === 'open') {
    k.shape(k.blob([[-42, -20], [0, -30], [42, -20], [0, 56]], 0.45), { fill: PAL.red, lw: 18 });
    k.shape(k.blob([[-44, -22], [0, -34], [44, -22], [0, 8]], 0.45), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -8, lw: 18 });
  } else if (beak === 'round') {
    k.shape(k.ellipse(0, 2, 28, 32), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -8, lw: 18 });
    k.shape(k.ellipse(0, 6, 11, 14), { fill: PAL.outline, outline: null });
  } else {
    k.shape(k.blob([[-40, -22], [0, -30], [40, -22], [0, 34]], 0.45), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -10, lw: 18 });
  }
}

function paintWorry(k) {
  const { PAL } = k;
  for (const side of [-1, 1]) k.line([[side * 150, -190], [side * 62, -218]], { lw: 22 });
  k.shape(k.blob([[196, -205], [232, -150], [196, -112], [160, -150]], 0.6), { fill: PAL.sky, shade: PAL.skyDeep, shadeDx: -8, lw: 16 });
}

function paintCompanionFace(k, { eyes, beak, worried = false }) {
  k.face(0, -78, 138, { eyes, mouth: 'none', blushColor: k.PAL.blush });
  k.at(0, 16, {}, () => paintBeak(k, beak));
  if (worried) paintWorry(k);
}

const paintBeanie = (k, wool, woolDeep) => {
    const { PAL } = k;
    k.shape(k.ellipse(0, -400, 46), { fill: PAL.cream, shade: PAL.grilleDeep, shadeDx: -10, shadeDy: -8, lw: 22 });
    k.shape(k.blob([[-190, -215], [-160, -330], [0, -390], [160, -330], [190, -215]], 0.5), { fill: wool, shade: woolDeep, shadeDx: -26, shadeDy: -14 });
    k.shape(k.blob([[-215, -215], [-200, -262], [0, -300], [200, -262], [215, -215], [195, -185], [0, -222], [-195, -185]], 0.5), { fill: PAL.cream, shade: PAL.grilleDeep, shadeDy: -16, lw: 26 });
    k.gloss(-105, -335, 30, 56, 0.7);
};

const ringPoints = (cx, cy, rx, ry, steps = 40) =>
  Array.from({ length: steps + 1 }, (_, step) => [cx + Math.cos((step / steps) * Math.PI * 2) * rx, cy + Math.sin((step / steps) * Math.PI * 2) * ry]);

const HATS = {
  beanie: k => paintBeanie(k, k.PAL.jade, k.PAL.jadeDeep),
  rosebeanie: k => paintBeanie(k, k.PAL.rose, k.PAL.roseDeep),
  explorer: k => {
    const { PAL } = k;
    k.shape(k.ellipse(0, -212, 292, 54), { fill: PAL.sand, shade: PAL.sandDeep, shadeDy: -16 });
    k.shape(k.blob([[-172, -228], [-150, -345], [0, -402], [150, -345], [172, -228], [0, -205]], 0.5), { fill: PAL.sand, shade: PAL.sandDeep, shadeDx: -26, shadeDy: -12 });
    k.line([[-160, -250], [0, -232], [160, -250]], { color: PAL.wood, lw: 30 });
    k.gloss(-98, -338, 28, 54, 0.7);
  },
  graduation: k => {
    const { PAL } = k;
    k.shape(k.blob([[-160, -212], [-150, -296], [0, -322], [150, -296], [160, -212], [0, -186]], 0.5), { fill: PAL.indigo, shade: PAL.indigoDeep, shadeDx: -22, shadeDy: -10 });
    k.shape(k.polygon([[-262, -322], [0, -404], [262, -322], [0, -242]]), { fill: PAL.indigo, shade: PAL.indigoDeep, shadeDy: -18 });
    k.line([[0, -322], [176, -300], [196, -196]], { lw: 30 });
    k.line([[0, -322], [176, -300], [196, -196]], { lw: 10, color: PAL.gold });
    k.shape(k.blob([[176, -196], [216, -196], [226, -120], [166, -120]], 0.3), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -8, lw: 16 });
    k.shape(k.ellipse(0, -322, 20), { fill: PAL.gold, lw: 12 });
  },
  laurel: k => {
    const { PAL } = k;
    for (const side of [-1, 1]) {
      for (let leaf = 0; leaf < 5; leaf++) {
        const angle = Math.PI * (1.08 + leaf * 0.085);
        const x = side * Math.cos(angle) * -268;
        const y = -95 + Math.sin(angle) * 235;
        k.shape(k.ellipse(x, y, 60, 27, side * (0.95 - leaf * 0.28)), { fill: leaf % 2 ? PAL.jade : PAL.emerald, shade: leaf % 2 ? PAL.jadeDeep : PAL.emeraldDeep, shadeDy: -8, lw: 18 });
      }
    }
    k.shape(k.ellipse(0, -318, 22), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -6, lw: 14 });
  },
  wizard: k => {
    const { PAL, ctx } = k;
    const cone = k.blob([[-158, -222], [-70, -360], [70, -452], [80, -360], [158, -222], [0, -200]], 0.4);
    k.shape(cone, { fill: PAL.indigo, shade: PAL.indigoDeep, shadeDx: -26 });
    ctx.save();
    ctx.clip(cone);
    k.shape(k.star(-40, -290, 38, 17), { fill: PAL.gold, outline: null });
    k.shape(k.star(62, -372, 24, 11), { fill: PAL.gold, outline: null });
    k.shape(k.star(84, -262, 20, 9, 4), { fill: PAL.cream, outline: null });
    ctx.restore();
    k.shape(k.ellipse(0, -218, 250, 44), { fill: PAL.indigo, shade: PAL.indigoDeep, shadeDy: -14 });
    k.line([[-150, -246], [0, -232], [150, -246]], { color: PAL.gold, lw: 22 });
  },
  halo: k => {
    const { PAL } = k;
    const ring = ringPoints(0, -372, 150, 36);
    k.line(ring, { lw: 62 });
    k.line(ring, { lw: 28, color: PAL.gold });
  },
  headphones: k => {
    const { PAL } = k;
    const band = Array.from({ length: 25 }, (_, step) => {
      const angle = Math.PI * (1 + step / 24);
      return [Math.cos(angle) * 272, -80 + Math.sin(angle) * 262];
    });
    k.line(band, { lw: 86 });
    k.line(band, { lw: 30, color: PAL.violet });
    for (const side of [-1, 1]) {
      k.shape(k.roundRect(side * 278 - 52, -150, 104, 170, 46), { fill: PAL.violet, shade: PAL.violetDeep, shadeDx: -16, shadeDy: -12 });
      k.shape(k.roundRect(side * 278 - 22, -115, 44, 100, 20), { fill: PAL.silver, lw: 12 });
    }
  },
  tophat: k => {
    const { PAL } = k;
    k.shape(k.roundRect(-125, -425, 250, 215, 26), { fill: PAL.woodDeep, shade: PAL.ink, shadeDx: -26 });
    k.shape(k.roundRect(-125, -295, 250, 52, 4), { fill: PAL.red, outline: null });
    k.shape(k.ellipse(0, -222, 215, 40), { fill: PAL.woodDeep, shade: PAL.ink, shadeDy: -14 });
    k.gloss(-80, -370, 26, 80, 0.1);
  },
  headband: k => {
    const { PAL } = k;
    k.shape(k.blob([[185, -205], [300, -260], [330, -215], [235, -165]], 0.5), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -12, lw: 22 });
    k.shape(k.blob([[190, -185], [310, -150], [300, -100], [215, -140]], 0.5), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -12, lw: 22 });
    k.shape(k.blob([[-228, -165], [-190, -238], [0, -282], [190, -238], [228, -165], [205, -150], [0, -205], [-205, -150]], 0.5), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -16, lw: 24 });
    k.shape(k.ellipse(0, -243, 26), { fill: PAL.cream, outline: null });
    k.shape(k.ellipse(215, -180, 34), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -10, lw: 22 });
  },
  daisy: k => {
    const { PAL } = k;
    for (let petal = 0; petal < 7; petal++) {
      const angle = (petal / 7) * k.TAU;
      k.shape(k.ellipse(-130 + Math.cos(angle) * 62, -265 + Math.sin(angle) * 62, 44, 30, angle), { fill: PAL.cream, lw: 20 });
    }
    for (let petal = 0; petal < 7; petal++) {
      const angle = (petal / 7) * k.TAU;
      k.shape(k.ellipse(-130 + Math.cos(angle) * 62, -265 + Math.sin(angle) * 62, 44, 30, angle), { fill: PAL.cream, outline: null });
    }
    k.shape(k.ellipse(-130, -265, 40), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -8, shadeDy: -8, lw: 18 });
  },
  party: k => {
    const { PAL, ctx } = k;
    k.at(40, -215, { rot: 0.16 }, () => {
      const cone = k.blob([[-115, 0], [0, -225], [115, 0]], 0.12);
      k.shape(cone, { fill: PAL.sky, shade: PAL.skyDeep, shadeDx: -22 });
      ctx.save();
      ctx.clip(cone);
      for (const y of [-40, -110, -180]) k.line([[-140, y + 30], [140, y - 30]], { color: PAL.rose, lw: 30 });
      ctx.restore();
      k.shape(k.ellipse(0, -225, 40), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -8, shadeDy: -8, lw: 20 });
    });
  },
  crown: k => {
    const { PAL } = k;
    k.shape(k.polygon([[-165, -205], [-190, -365], [-90, -290], [0, -410], [90, -290], [190, -365], [165, -205]]), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -24, shadeDy: -10 });
    k.shape(k.roundRect(-172, -250, 344, 56, 20), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -14, lw: 22 });
    k.shape(k.ellipse(0, -222, 20), { fill: PAL.red, lw: 10 });
    for (const side of [-1, 1]) k.shape(k.ellipse(side * 100, -222, 16), { fill: PAL.teal, lw: 10 });
    k.gloss(-120, -300, 22, 50, 0.3);
  },
};

const GLASSES = {
  round: k => {
    const { PAL } = k;
    k.line([[-28, -84], [28, -84]], { lw: 30 });
    for (const side of [-1, 1]) {
      k.shape(k.ellipse(side * 92, -78, 70), { fill: PAL.lens, lw: 22 });
      k.shape(k.ellipse(side * 92, -78, 70), { fill: 'rgba(0, 0, 0, 0)', outline: PAL.gold, lw: 7 });
    }
  },
  shades: k => {
    const { PAL } = k;
    k.line([[-165, -100], [165, -100]], { lw: 34 });
    for (const side of [-1, 1]) {
      k.shape(k.roundRect(side * 92 - 68, -128, 136, 104, 38), { fill: PAL.ink, lw: 18 });
      k.gloss(side * 92 - 28, -96, 18, 42, 0.7, 'rgba(255, 250, 225, 0.5)');
    }
  },
  monocle: k => {
    const { PAL } = k;
    const chain = [[150, -30], [196, 40], [206, 120], [180, 196]];
    k.line(chain, { lw: 24 });
    k.line(chain, { lw: 8, color: PAL.gold });
    k.shape(k.ellipse(92, -78, 76), { fill: PAL.lens, lw: 24 });
    k.shape(k.ellipse(92, -78, 76), { fill: 'rgba(0, 0, 0, 0)', outline: PAL.gold, lw: 9 });
    k.gloss(64, -104, 16, 36, 0.7);
  },
  stars: k => {
    const { PAL } = k;
    k.line([[-40, -84], [40, -84]], { lw: 30 });
    for (const side of [-1, 1]) {
      k.shape(k.blob(k.starPoints(side * 94, -84, 84, 46, 5), 0.25), { fill: PAL.rose, shade: PAL.roseFlameDeep, shadeDx: -10, shadeDy: -10, lw: 18 });
      k.gloss(side * 94 - 22, -104, 16, 34, 0.7);
    }
  },
};

const paintScarf = (k, wool, woolDeep, stripe) => {
  k.shape(k.blob([[95, 100], [175, 100], [195, 235], [110, 245]], 0.4), { fill: wool, shade: woolDeep, shadeDx: -14, lw: 22 });
  k.shape(k.blob([[-262, 72], [0, 100], [262, 72], [255, 150], [0, 185], [-255, 150]], 0.45), { fill: wool, shade: woolDeep, shadeDy: -22 });
  for (const x of [-150, -50, 50]) k.line([[x - 14, 104], [x + 14, 166]], { color: stripe, lw: 18 });
};

const paintBandana = (k, cloth, clothDeep) => {
  const { PAL, ctx } = k;
  const triangle = k.blob([[-258, 70], [0, 100], [258, 70], [0, 262]], 0.3);
  k.shape(triangle, { fill: cloth, shade: clothDeep, shadeDy: -22 });
  ctx.save();
  ctx.clip(triangle);
  for (const [x, y] of [[-130, 115], [-40, 145], [60, 125], [150, 112], [10, 205], [-80, 195], [90, 185]]) {
    k.shape(k.ellipse(x, y, 13), { fill: PAL.cream, outline: null });
  }
  ctx.restore();
};

const NECKWEAR = {
  scarf: k => paintScarf(k, k.PAL.sky, k.PAL.skyDeep, k.PAL.cream),
  sensei: k => paintScarf(k, k.PAL.woodDeep, k.PAL.ink, k.PAL.gold),
  medal: k => {
    const { PAL } = k;
    for (const side of [-1, 1]) {
      k.line([[side * 170, 84], [0, 196]], { lw: 52 });
      k.line([[side * 170, 84], [0, 196]], { lw: 24, color: side < 0 ? PAL.red : PAL.sky });
    }
    k.shape(k.ellipse(0, 214, 60), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -10, shadeDy: -10, lw: 20 });
    k.shape(k.star(0, 216, 32, 15), { fill: PAL.cream, outline: null });
  },
  bandana: k => paintBandana(k, k.PAL.violet, k.PAL.violetDeep),
  tealbandana: k => paintBandana(k, k.PAL.teal, k.PAL.tealDeep),
  bowtie: k => {
    const { PAL } = k;
    for (const side of [-1, 1]) {
      k.shape(k.blob([[side * 20, 130], [side * 130, 75], [side * 130, 185]], 0.3), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -14, lw: 22 });
    }
    k.shape(k.roundRect(-30, 101, 60, 58, 20), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -10, lw: 20 });
  },
};

const layerOptions = layers => ({ layers, installSize: COMPANION_LAYER_SIZE });

sprite('companion-body', k => inCompanionFrame(k, () => paintCompanionBody(k, FEATHERS.orange)), layerOptions(['edge']));
for (const [name, colours] of Object.entries(FEATHERS)) {
  sprite(`companion-body-${name}`, k => inCompanionFrame(k, () => paintCompanionBody(k, colours)), layerOptions(['art']));
}
for (const [name, expression] of Object.entries(EXPRESSIONS)) {
  sprite(`companion-face-${name}`, k => inCompanionFrame(k, () => paintCompanionFace(k, expression)), layerOptions(['art']));
}
const WARDROBE = { hat: HATS, glasses: GLASSES, neck: NECKWEAR };
for (const [slot, pieces] of Object.entries(WARDROBE)) {
  for (const [name, paint] of Object.entries(pieces)) {
    sprite(`companion-${slot}-${name}`, k => inCompanionFrame(k, () => paint(k)), layerOptions(['art', 'edge']));
  }
}

const PREVIEWS = {
  plain: { feathers: 'orange', expression: 'idle' },
  cheer: { feathers: 'teal', expression: 'cheer', hat: 'beanie', neck: 'scarf' },
  oops: { feathers: 'rose', expression: 'oops', hat: 'daisy', glasses: 'round' },
  wink: { feathers: 'sky', expression: 'wink', hat: 'headphones', neck: 'bowtie' },
  dapper: { feathers: 'violet', expression: 'idle', hat: 'tophat', glasses: 'shades', neck: 'bandana' },
  sensei: { feathers: 'orange', expression: 'cheer', hat: 'headband' },
  party: { feathers: 'sky', expression: 'cheer', hat: 'party', glasses: 'stars' },
  royal: { feathers: 'gold', expression: 'wink', hat: 'crown', glasses: 'stars', neck: 'bowtie' },
  explorer: { feathers: 'mint', expression: 'cheer', hat: 'explorer', neck: 'tealbandana' },
  graduate: { feathers: 'berry', expression: 'idle', hat: 'graduation', glasses: 'monocle' },
  laureate: { feathers: 'emerald', expression: 'wink', hat: 'laurel', neck: 'medal' },
  wizard: { feathers: 'starry', expression: 'idle', hat: 'wizard', neck: 'sensei' },
  angel: { feathers: 'snowy', expression: 'cheer', hat: 'halo' },
  cosy: { feathers: 'orange', expression: 'oops', hat: 'rosebeanie' },
};
for (const [name, outfit] of Object.entries(PREVIEWS)) {
  sprite(`companion-preview-${name}`, k => inCompanionFrame(k, () => {
    paintCompanionBody(k, FEATHERS[outfit.feathers]);
    paintCompanionFace(k, EXPRESSIONS[outfit.expression]);
    if (outfit.glasses) GLASSES[outfit.glasses](k);
    if (outfit.neck) NECKWEAR[outfit.neck](k);
    if (outfit.hat) HATS[outfit.hat](k);
  }));
}
