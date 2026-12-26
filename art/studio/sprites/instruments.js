const joined = (...paths) => {
  const whole = new Path2D();
  paths.forEach(path => whole.addPath(path));
  return whole;
};

function paintInstrument(k, t, { body, wood, woodDeep, neckLength, neckWidth = 70, headLength = 120, stringCount, soundHoleY = null, faceY, faceSize = 62, scale = 0.86, decorate = () => {} }) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(470, 560, { rot: 0.6, scale: scale * appear }, () => {
    const neckTop = -neckLength;
    k.shape(k.roundRect(-neckWidth / 2 - 22, neckTop - headLength, neckWidth + 44, headLength + 30, 34), { fill: wood, shade: woodDeep, shadeDx: -18 });
    k.shape(k.roundRect(-neckWidth / 2, neckTop, neckWidth, neckLength + 60, 16), { fill: PAL.wood, shade: PAL.woodDeep, shadeDx: -14 });
    k.shape(body(k), { fill: wood, shade: woodDeep, shadeDx: -30, shadeDy: -20 });
    decorate(k);
    if (soundHoleY !== null) k.shape(k.ellipse(0, soundHoleY, 46), { fill: PAL.ink, lw: 12 });
    for (let string = 0; string < stringCount; string++) {
      const x = (string - (stringCount - 1) / 2) * (neckWidth - 26) / Math.max(stringCount - 1, 1);
      k.line([[x, neckTop - headLength + 40], [x, soundHoleY ?? faceY - faceSize * 1.4]], { lw: 7, color: PAL.cream });
    }
    k.at(0, faceY, { rot: -0.6 }, () => k.face(0, 0, faceSize, { eyes: 'happy', mouth: 'smile', blushColor: 'rgba(107, 58, 30, 0.32)' }));
  });
  k.sparkle(790, 700, 52 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
}

sprite('instrument-guitar', (k, t) => paintInstrument(k, t, {
  body: kit => joined(kit.ellipse(0, 90, 175, 150), kit.ellipse(0, 290, 235, 195)),
  wood: PAL.orange, woodDeep: PAL.orangeDeep, neckLength: 330, stringCount: 6, soundHoleY: 110, faceY: 310, faceSize: 78,
  decorate: kit => kit.gloss(-150, 230, 34, 100, 0.2),
}));

sprite('instrument-bass', (k, t) => paintInstrument(k, t, {
  body: kit => kit.blob([[-70, 20], [-190, -90], [-230, 60], [-200, 330], [-80, 470], [90, 470], [210, 330], [220, 120], [170, -30], [70, 20]], 0.5),
  wood: PAL.red, woodDeep: PAL.redDeep, neckLength: 420, neckWidth: 62, headLength: 140, stringCount: 4, faceY: 300, faceSize: 76, scale: 0.8,
  decorate: kit => {
    kit.shape(kit.roundRect(-70, 110, 140, 44, 14), { fill: PAL.cream, shade: PAL.silver, shadeDy: -12, lw: 12 });
    kit.gloss(-165, 200, 32, 100, 0.1);
  },
}));

sprite('instrument-ukulele', (k, t) => paintInstrument(k, t, {
  body: kit => joined(kit.ellipse(0, 110, 165, 145), kit.ellipse(0, 290, 215, 180)),
  wood: PAL.gold, woodDeep: PAL.goldDeep, neckLength: 230, neckWidth: 66, headLength: 100, stringCount: 4, soundHoleY: 120, faceY: 310, faceSize: 74, scale: 0.92,
  decorate: kit => kit.gloss(-135, 240, 32, 90, 0.2),
}));

sprite('instrument-banjo', (k, t) => paintInstrument(k, t, {
  body: kit => kit.ellipse(0, 250, 245),
  wood: PAL.silver, woodDeep: PAL.silverDeep, neckLength: 400, neckWidth: 60, headLength: 120, stringCount: 5, faceY: 280, faceSize: 82, scale: 0.78,
  decorate: kit => {
    kit.shape(kit.ellipse(0, 250, 190), { fill: PAL.cream, shade: '#F1E2CC', shadeDx: -18, shadeDy: -14, lw: 12 });
    kit.gloss(-120, 150, 34, 90, 0.7);
  },
}));

sprite('instrument-mandolin', (k, t) => paintInstrument(k, t, {
  body: kit => kit.blob([[0, 10], [150, 90], [225, 270], [150, 430], [0, 480], [-150, 430], [-225, 270], [-150, 90]], 0.55),
  wood: PAL.bronze, woodDeep: PAL.bronzeDeep, neckLength: 250, neckWidth: 60, headLength: 130, stringCount: 4, soundHoleY: 150, faceY: 320, faceSize: 76, scale: 0.84,
  decorate: kit => kit.gloss(-140, 260, 32, 90, 0.2),
}));
