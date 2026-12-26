sprite('path-stage-done', (k, t) => {
  const drop = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 512, { scale: drop, rot: 0.06 * k.wob(t, 1.5) * (1 - k.seg(t, 0.6, 1)) }, () => {
    k.shape(k.star(0, 0, 370, 310, 12), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -30, shadeDy: -24 });
    k.shape(k.ellipse(0, 0, 240), { fill: PAL.goldDeep, outline: null });
    k.shape(k.ellipse(8, 8, 226), { fill: PAL.amber, outline: null });
    k.shape(k.star(0, 6, 170, 80), { fill: PAL.cream, shade: PAL.grilleDeep, shadeDx: -10, shadeDy: -10, lw: 18 });
    k.gloss(-215, -180, 50, 130, 0.75);
    k.gloss(-130, -262, 32, 56, 1.1);
  });
});

const paintSignpost = (board, boardDeep) => (k, t) => {
  const rise = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 850, { scale: rise }, () => {
    k.shape(k.roundRect(-45, -660, 90, 660, 30), { fill: PAL.wood, shade: PAL.woodDeep, shadeDx: -24 });
    const sign = k.polygon([[-300, -610], [190, -610], [330, -480], [190, -350], [-300, -350]]);
    k.shape(sign, { fill: board, shade: boardDeep, shadeDy: -28 });
    k.gloss(-225, -560, 110, 30, 0);
    k.shape(k.star(-60, -478, 84, 40), { fill: PAL.cream, outline: null });
    k.shape(k.blob([[-250, 20], [-180, -80], [-110, -20], [-40, -100], [40, -20], [120, -90], [190, -10], [250, 20], [0, 50]], 0.5), { fill: PAL.jade, shade: PAL.jadeDeep, shadeDy: -18 });
  });
};

sprite('path-stage-current', paintSignpost(PAL.orange, PAL.orangeDeep));
sprite('path-stage-open', paintSignpost(PAL.sky, PAL.skyDeep));

sprite('path-stage-locked', (k, t) => {
  const settle = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 540, { scale: settle }, () => {
    const stone = k.blob([[-320, 80], [-270, -170], [-60, -280], [180, -250], [330, -50], [290, 200], [0, 260], [-250, 220]], 0.6);
    k.shape(stone, { fill: PAL.stone, shade: PAL.stoneDeep, shadeDx: -36, shadeDy: -30 });
    k.gloss(-170, -140, 120, 44, -0.5);
    k.line([[-62, 0], [-62, -70], [0, -128], [62, -70], [62, 0]], { lw: 64 });
    k.line([[-62, 0], [-62, -70], [0, -128], [62, -70], [62, 0]], { lw: 22, color: PAL.silver });
    k.shape(k.roundRect(-112, -20, 224, 180, 40), { fill: PAL.cream, shade: PAL.grilleDeep, shadeDy: -18, lw: 20 });
    k.shape(k.ellipse(0, 50, 24), { fill: PAL.outline, outline: null });
    k.line([[0, 55], [0, 105]], { lw: 20 });
  });
});
