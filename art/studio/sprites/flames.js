const FLAME_SHAPES = {
  small: {
    outer: path => {
      path.moveTo(470, 135);
      path.quadraticCurveTo(610, 210, 628, 350);
      path.quadraticCurveTo(630, 300, 668, 258);
      path.quadraticCurveTo(760, 380, 790, 560);
      path.bezierCurveTo(800, 720, 660, 815, 512, 815);
      path.bezierCurveTo(360, 815, 225, 720, 232, 560);
      path.quadraticCurveTo(250, 380, 385, 245);
      path.quadraticCurveTo(405, 280, 400, 330);
      path.quadraticCurveTo(470, 250, 470, 135);
    },
    core: path => {
      path.moveTo(505, 245);
      path.bezierCurveTo(560, 330, 720, 470, 715, 610);
      path.bezierCurveTo(712, 720, 620, 790, 512, 790);
      path.bezierCurveTo(400, 790, 310, 720, 310, 610);
      path.bezierCurveTo(308, 470, 470, 400, 505, 245);
    },
    face: [512, 590, 105],
    gloss: [[330, 390, 44, 74, 0.7], [478, 365, 50, 92, 0.7]],
    sparkles: [[250, 230, 46], [800, 330, 38], [760, 170, 28]],
  },
  large: {
    outer: path => {
      path.moveTo(415, 100);
      path.quadraticCurveTo(560, 160, 585, 268);
      path.quadraticCurveTo(590, 215, 625, 155);
      path.quadraticCurveTo(715, 250, 712, 385);
      path.quadraticCurveTo(735, 360, 778, 312);
      path.quadraticCurveTo(850, 420, 865, 600);
      path.bezierCurveTo(870, 770, 700, 890, 512, 890);
      path.bezierCurveTo(320, 890, 140, 770, 140, 600);
      path.quadraticCurveTo(140, 480, 190, 410);
      path.quadraticCurveTo(215, 455, 245, 460);
      path.quadraticCurveTo(235, 330, 295, 215);
      path.quadraticCurveTo(310, 280, 352, 300);
      path.quadraticCurveTo(420, 220, 415, 100);
    },
    core: path => {
      path.moveTo(478, 230);
      path.bezierCurveTo(540, 360, 790, 470, 790, 640);
      path.bezierCurveTo(790, 780, 660, 860, 512, 860);
      path.bezierCurveTo(370, 860, 245, 780, 245, 640);
      path.bezierCurveTo(245, 480, 440, 420, 478, 230);
    },
    face: [520, 610, 118],
    gloss: [[345, 455, 30, 44, 0.6], [310, 525, 40, 64, 0.6]],
    sparkles: [[170, 250, 50], [880, 250, 42], [800, 130, 30]],
  },
};

function paintFlame(k, t, { size, outer, outerDeep, core, sparkle = null, eyes = 'normal' }) {
  const shape = FLAME_SHAPES[size];
  const outerPath = new Path2D();
  shape.outer(outerPath);
  outerPath.closePath();
  const corePath = new Path2D();
  shape.core(corePath);
  corePath.closePath();
  const rise = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 860, { scale: rise, sy: 1 + 0.03 * k.wob(t, 2) }, () => {
    k.ctx.translate(-512, -860);
    k.shape(outerPath, { fill: outer, shade: outerDeep, shadeDy: -44 });
    k.shape(corePath, { fill: core, outline: null });
    for (const [x, y, w, h, rot] of shape.gloss) k.gloss(x, y, w, h, rot);
    const [faceX, faceY, faceSize] = shape.face;
    k.face(faceX, faceY, faceSize, { eyes, blushColor: 'rgba(240, 118, 15, 0.45)' });
  });
  if (sparkle) {
    shape.sparkles.forEach(([x, y, r], i) => k.sparkle(x, y, r * k.backOut(k.seg(t, 0.4 + i * 0.1, 1)), sparkle, i * 0.3));
  }
}

const FLAME_STYLES = {
  blue: { outer: PAL.blueFlame, outerDeep: PAL.blueFlameDeep, core: PAL.blueFlameCore },
  rose: { outer: PAL.roseFlame, outerDeep: PAL.roseFlameDeep, core: PAL.roseFlameCore },
  jade: { outer: PAL.jade, outerDeep: PAL.jadeDeep, core: PAL.jadeFlameCore },
  violet: { outer: PAL.violet, outerDeep: PAL.violetDeep, core: PAL.violetFlameCore },
  gold: { outer: PAL.gold, outerDeep: PAL.goldDeep, core: PAL.goldFlameCore, sparkle: PAL.gold, eyes: 'happy' },
};

for (const [style, colours] of Object.entries(FLAME_STYLES)) {
  for (const size of Object.keys(FLAME_SHAPES)) {
    sprite(`flame-${style}-${size}`, (k, t) => paintFlame(k, t, { size, ...colours }));
  }
}
