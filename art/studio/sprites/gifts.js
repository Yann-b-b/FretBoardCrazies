
function paintGift(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 850, { scale: appear, sy: 1 + 0.03 * k.wob(t, 2) }, () => {
    for (const side of [-1, 1]) {
      k.shape(k.blob([[side * 10, -505], [side * 150, -650], [side * 235, -560], [side * 120, -470]], 0.6), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -14, lw: 24 });
    }
    k.shape(k.roundRect(-250, -400, 500, 400, 50), { fill: PAL.jade, shade: PAL.jadeDeep, shadeDx: -30, shadeDy: -20 });
    k.shape(k.roundRect(-45, -400, 90, 400, 0), { fill: PAL.gold, outline: null });
    k.shape(k.roundRect(-290, -500, 580, 130, 44), { fill: PAL.jade, shade: PAL.jadeDeep, shadeDx: -30 });
    k.shape(k.roundRect(-45, -490, 90, 110, 0), { fill: PAL.gold, outline: null });
    k.shape(k.ellipse(0, -505, 44), { fill: PAL.gold, shade: PAL.goldDeep, shadeDy: -10, lw: 22 });
    k.gloss(-225, -450, 26, 60, 0.5);
    k.face(0, -200, 96, { eyes: 'happy' });
  });
  k.sparkle(850, 300, 46 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
}

sprite('gift-box', paintGift);

sprite('keepsake-feather', (k, t) => {
  const { PAL, ctx } = k;
  const settle = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 512, { scale: settle, rot: 0.55 + 0.05 * k.wob(t, 1.5) * (1 - k.seg(t, 0.6, 1)) }, () => {
    k.line([[0, 150], [0, 370]], { lw: 46 });
    const vane = k.blob([[0, -372], [150, -215], [176, 30], [70, 232], [0, 250], [-70, 232], [-176, 30], [-150, -215]], 0.5);
    k.shape(vane, { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -36, shadeDy: -10 });
    ctx.save();
    ctx.clip(vane);
    for (const y of [-190, -90, 10, 110, 200]) {
      for (const side of [-1, 1]) k.line([[0, y + 40], [side * 190, y - 60]], { color: PAL.goldDeep, lw: 12 });
    }
    ctx.restore();
    k.line([[0, 240], [0, 370]], { lw: 46 });
    k.line([[0, -300], [0, 370]], { lw: 16, color: PAL.cream });
    k.gloss(-96, -190, 26, 70, 0.3);
  });
  k.sparkle(800, 250, 44 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
});
