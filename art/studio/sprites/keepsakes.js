function paintPick(k, t) {
  const { PAL } = k;
  const drop = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 520, { scale: drop, rot: -0.06 + 0.05 * k.wob(t, 1.5) }, () => {
    const pick = k.blob([[-225, -270], [0, -335], [225, -270], [262, -80], [0, 345], [-262, -80]], 0.62);
    k.shape(pick, { fill: PAL.jade, shade: PAL.jadeDeep, shadeDx: -30, shadeDy: -26 });
    k.gloss(-150, -190, 50, 130, 0.5);
    k.gloss(-80, -262, 34, 56, 1.0);
    k.face(0, -70, 112, { eyes: 'happy' });
  });
  k.sparkle(810, 250, 48 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
}

function paintMetronome(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 860, { scale: appear }, () => {
    k.shape(k.roundRect(-250, -90, 500, 100, 34), { fill: PAL.wood, shade: PAL.woodDeep, shadeDy: -24 });
    k.shape(k.polygon([[-95, -690], [95, -690], [205, -80], [-205, -80]]), { fill: PAL.sky, shade: PAL.skyDeep, shadeDx: -34 });
    k.shape(k.polygon([[-62, -600], [62, -600], [112, -300], [-112, -300]]), { fill: PAL.cream, lw: 16 });
    const swing = 0.3 + 0.08 * k.wob(t, 1.5);
    k.at(0, -300, { rot: swing }, () => {
      k.line([[0, 0], [0, -330]], { lw: 44 });
      k.line([[0, 0], [0, -330]], { lw: 16, color: PAL.silver });
      k.shape(k.roundRect(-40, -250, 80, 70, 16), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -12, lw: 14 });
    });
    k.gloss(-120, -470, 30, 150, 0.16);
    k.face(0, -200, 70, { eyes: 'normal' });
  });
}

function paintMedal(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 520, { scale: appear, rot: 0.04 * k.wob(t, 1.5) }, () => {
    k.shape(k.polygon([[150, -385], [20, -385], [-70, -60], [70, -20]]), { fill: PAL.redDeep });
    k.shape(k.polygon([[-150, -385], [-20, -385], [70, -60], [-70, -20]]), { fill: PAL.red });
    k.shape(k.ellipse(0, 110, 250), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -34, shadeDy: -22 });
    k.shape(k.ellipse(0, 110, 180), { fill: PAL.gold, outline: PAL.goldDeep, lw: 9 });
    k.gloss(-150, -10, 44, 120, 0.6);
    k.face(0, 100, 104, { eyes: 'star', mouth: 'grin', blushColor: 'rgba(214, 120, 20, 0.5)' });
  });
  k.sparkle(820, 330, 46 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
}

function paintAmp(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 850, { scale: appear, sy: 1 + 0.03 * k.wob(t, 2) }, () => {
    k.line([[-120, -610], [-120, -680], [120, -680], [120, -610]], { lw: 70 });
    k.line([[-120, -610], [-120, -680], [120, -680], [120, -610]], { lw: 24, color: PAL.wood });
    for (const side of [-1, 1]) k.shape(k.roundRect(side * 210 - 45, -40, 90, 60, 20), { fill: PAL.woodDeep, lw: 18 });
    k.shape(k.roundRect(-320, -620, 640, 590, 60), { fill: PAL.violet, shade: PAL.violetDeep, shadeDx: -34, shadeDy: -22 });
    k.shape(k.roundRect(-255, -470, 510, 380, 40), { fill: PAL.grille, shade: PAL.grilleDeep, shadeDy: -22, lw: 16 });
    for (const x of [-190, -95, 0]) k.shape(k.ellipse(x, -545, 26), { fill: PAL.cream, lw: 12 });
    k.shape(k.ellipse(200, -545, 18), { fill: PAL.red, lw: 10 });
    k.gloss(-270, -560, 26, 70, 0.3);
    k.face(0, -300, 112, { eyes: 'wide', mouth: 'grin' });
  });
}

function paintRecord(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 512, { scale: appear, rot: 0.3 * (1 - k.ease(k.seg(t, 0, 0.8))) }, () => {
    k.shape(k.ellipse(0, 0, 355), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -40, shadeDy: -26 });
    for (const radius of [300, 250, 200]) k.shape(k.ellipse(0, 0, radius), { fill: 'rgba(0, 0, 0, 0)', outline: PAL.goldDeep, lw: 7 });
    k.gloss(-215, -200, 50, 170, 0.8);
    k.gloss(-120, -285, 34, 60, 1.1);
    k.shape(k.ellipse(0, 0, 150), { fill: PAL.cream, shade: PAL.grille, shadeDx: -16, shadeDy: -12, lw: 16 });
    k.face(0, -14, 70, { eyes: 'star', mouth: 'grin' });
  });
  k.sparkle(840, 200, 54 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
  k.sparkle(190, 820, 40 * k.backOut(k.seg(t, 0.6, 1)), PAL.gold, -0.2);
}

sprite('keepsake-pick', paintPick);
sprite('keepsake-metronome', paintMetronome);
sprite('keepsake-medal', paintMedal);
sprite('keepsake-amp', paintAmp);
sprite('keepsake-record', paintRecord);

function paintCalendar(k, t, { band, bandDeep }) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 530, { scale: appear, rot: -0.05 + 0.03 * k.wob(t, 1.5) }, () => {
    k.shape(k.roundRect(-270, -250, 540, 520, 70), { fill: PAL.cream, shade: PAL.grilleDeep, shadeDx: -26, shadeDy: -20 });
    k.shape(k.roundRect(-270, -250, 540, 170, 70), { fill: band, shade: bandDeep, shadeDx: -26 });
    k.shape(k.roundRect(-270, -140, 540, 60, 0), { fill: band, outline: null });
    k.line([[-270, -82], [270, -82]], { lw: 26 });
    for (const side of [-1, 1]) {
      k.line([[side * 130, -310], [side * 130, -200]], { lw: 78 });
      k.line([[side * 130, -310], [side * 130, -200]], { lw: 28, color: PAL.silver });
    }
    k.gloss(-200, -195, 28, 70, 0.4);
    k.face(0, 80, 108, { eyes: 'happy' });
  });
  k.sparkle(840, 260, 46 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
}

function paintStar(k, t, { fill, deep }) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 535, { scale: appear, rot: 0.05 * k.wob(t, 1.5) }, () => {
    k.shape(k.blob(k.starPoints(0, 0, 350, 195, 5), 0.3), { fill, shade: deep, shadeDx: -34, shadeDy: -24 });
    k.gloss(-120, -150, 40, 100, 0.5);
    k.face(0, 20, 108, { eyes: 'wink', mouth: 'grin' });
  });
  k.sparkle(820, 210, 44 * k.backOut(k.seg(t, 0.5, 1)), PAL.cream, 0.2);
}

function paintSun(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 512, { scale: appear, rot: 0.25 * (1 - k.ease(k.seg(t, 0, 0.8))) }, () => {
    k.shape(k.blob(k.starPoints(0, 0, 360, 262, 10), 0.35), { fill: PAL.amber, shade: PAL.orange, shadeDx: -22, shadeDy: -18 });
    k.shape(k.ellipse(0, 0, 225), { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -28, shadeDy: -20 });
    k.gloss(-130, -120, 40, 100, 0.7);
    k.face(0, -5, 108, { eyes: 'happy', mouth: 'grin', blushColor: 'rgba(214, 120, 20, 0.5)' });
  });
}

function paintRosette(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 450, { scale: appear, rot: 0.04 * k.wob(t, 1.5) }, () => {
    k.shape(k.polygon([[-150, 120], [-40, 120], [-70, 430], [-150, 360], [-235, 400]]), { fill: PAL.skyDeep });
    k.shape(k.polygon([[150, 120], [40, 120], [70, 430], [150, 360], [235, 400]]), { fill: PAL.sky });
    k.shape(k.blob(k.starPoints(0, 0, 300, 255, 12), 0.4), { fill: PAL.sky, shade: PAL.skyDeep, shadeDx: -30, shadeDy: -22 });
    k.shape(k.ellipse(0, 0, 195), { fill: PAL.cream, shade: PAL.grille, shadeDx: -18, shadeDy: -14, lw: 18 });
    k.gloss(-205, -150, 30, 70, 0.7);
    k.face(0, -5, 96, { eyes: 'star', mouth: 'grin' });
  });
}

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

sprite('keepsake-calendar-sky', (k, t) => paintCalendar(k, t, { band: PAL.sky, bandDeep: PAL.skyDeep }));
sprite('keepsake-calendar-violet', (k, t) => paintCalendar(k, t, { band: PAL.violet, bandDeep: PAL.violetDeep }));
sprite('keepsake-calendar-gold', (k, t) => paintCalendar(k, t, { band: PAL.gold, bandDeep: PAL.goldDeep }));
sprite('keepsake-star-jade', (k, t) => paintStar(k, t, { fill: PAL.jade, deep: PAL.jadeDeep }));
sprite('keepsake-star-gold', (k, t) => paintStar(k, t, { fill: PAL.gold, deep: PAL.goldDeep }));
sprite('keepsake-sun', paintSun);
sprite('keepsake-rosette', paintRosette);
sprite('gift-box', paintGift);
