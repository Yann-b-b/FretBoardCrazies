const COMPANION_LAYER_SIZE = 512;

const FEATHERS = {
  orange: { body: PAL.orange, deep: PAL.orangeDeep },
  teal: { body: PAL.teal, deep: PAL.tealDeep },
  rose: { body: PAL.rose, deep: PAL.roseDeep },
  sky: { body: PAL.sky, deep: PAL.skyDeep },
  violet: { body: PAL.violet, deep: PAL.violetDeep },
  gold: { body: PAL.gold, deep: PAL.goldDeep },
};

const EXPRESSIONS = {
  idle: { eyes: 'normal', beak: 'closed' },
  cheer: { eyes: 'happy', beak: 'open' },
  oops: { eyes: 'wide', beak: 'round' },
  wink: { eyes: 'wink', beak: 'closed' },
};

const inCompanionFrame = (k, draw) => k.at(512, 600, {}, draw);

function paintCompanionBody(k, { body, deep }) {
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

function paintCompanionFace(k, { eyes, beak }) {
  k.face(0, -78, 138, { eyes, mouth: 'none', blushColor: k.PAL.blush });
  k.at(0, 16, {}, () => paintBeak(k, beak));
}

const HATS = {
  beanie: k => {
    const { PAL } = k;
    k.shape(k.ellipse(0, -400, 46), { fill: PAL.cream, shade: PAL.grilleDeep, shadeDx: -10, shadeDy: -8, lw: 22 });
    k.shape(k.blob([[-190, -215], [-160, -330], [0, -390], [160, -330], [190, -215]], 0.5), { fill: PAL.jade, shade: PAL.jadeDeep, shadeDx: -26, shadeDy: -14 });
    k.shape(k.blob([[-215, -215], [-200, -262], [0, -300], [200, -262], [215, -215], [195, -185], [0, -222], [-195, -185]], 0.5), { fill: PAL.cream, shade: PAL.grilleDeep, shadeDy: -16, lw: 26 });
    k.gloss(-105, -335, 30, 56, 0.7);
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
  stars: k => {
    const { PAL } = k;
    k.line([[-40, -84], [40, -84]], { lw: 30 });
    for (const side of [-1, 1]) {
      k.shape(k.blob(k.starPoints(side * 94, -84, 84, 46, 5), 0.25), { fill: PAL.rose, shade: PAL.roseFlameDeep, shadeDx: -10, shadeDy: -10, lw: 18 });
      k.gloss(side * 94 - 22, -104, 16, 34, 0.7);
    }
  },
};

const NECKWEAR = {
  scarf: k => {
    const { PAL } = k;
    k.shape(k.blob([[95, 100], [175, 100], [195, 235], [110, 245]], 0.4), { fill: PAL.sky, shade: PAL.skyDeep, shadeDx: -14, lw: 22 });
    k.shape(k.blob([[-262, 72], [0, 100], [262, 72], [255, 150], [0, 185], [-255, 150]], 0.45), { fill: PAL.sky, shade: PAL.skyDeep, shadeDy: -22 });
    for (const x of [-150, -50, 50]) k.line([[x - 14, 104], [x + 14, 166]], { color: PAL.cream, lw: 18 });
  },
  bowtie: k => {
    const { PAL } = k;
    for (const side of [-1, 1]) {
      k.shape(k.blob([[side * 20, 130], [side * 130, 75], [side * 130, 185]], 0.3), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -14, lw: 22 });
    }
    k.shape(k.roundRect(-30, 101, 60, 58, 20), { fill: PAL.red, shade: PAL.redDeep, shadeDy: -10, lw: 20 });
  },
  bandana: k => {
    const { PAL, ctx } = k;
    const cloth = k.blob([[-258, 70], [0, 100], [258, 70], [0, 262]], 0.3);
    k.shape(cloth, { fill: PAL.violet, shade: PAL.violetDeep, shadeDy: -22 });
    ctx.save();
    ctx.clip(cloth);
    for (const [x, y] of [[-130, 115], [-40, 145], [60, 125], [150, 112], [10, 205], [-80, 195], [90, 185]]) {
      k.shape(k.ellipse(x, y, 13), { fill: PAL.cream, outline: null });
    }
    ctx.restore();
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
