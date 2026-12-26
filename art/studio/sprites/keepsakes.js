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

function paintRecord(k, t, { disc, discDeep, sparkle }) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 512, { scale: appear, rot: 0.3 * (1 - k.ease(k.seg(t, 0, 0.8))) }, () => {
    k.shape(k.ellipse(0, 0, 355), { fill: disc, shade: discDeep, shadeDx: -40, shadeDy: -26 });
    for (const radius of [300, 250, 200]) k.shape(k.ellipse(0, 0, radius), { fill: 'rgba(0, 0, 0, 0)', outline: discDeep, lw: 7 });
    k.gloss(-215, -200, 50, 170, 0.8);
    k.gloss(-120, -285, 34, 60, 1.1);
    k.shape(k.ellipse(0, 0, 150), { fill: PAL.cream, shade: PAL.grille, shadeDx: -16, shadeDy: -12, lw: 16 });
    k.face(0, -14, 70, { eyes: 'star', mouth: 'grin' });
  });
  k.sparkle(840, 200, 54 * k.backOut(k.seg(t, 0.5, 1)), sparkle, 0.2);
  k.sparkle(190, 820, 40 * k.backOut(k.seg(t, 0.6, 1)), sparkle, -0.2);
}

function paintNote(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 540, { scale: appear, rot: 0.05 * k.wob(t, 1.5) }, () => {
    k.line([[90, 190], [90, -330], [300, -250]], { lw: 120 });
    k.line([[90, 190], [90, -330], [300, -250]], { lw: 60, color: PAL.skyDeep });
    k.shape(k.ellipse(-70, 200, 235, 185, -0.3), { fill: PAL.sky, shade: PAL.skyDeep, shadeDx: -34, shadeDy: -22 });
    k.gloss(-200, 110, 44, 96, 0.5);
    k.face(-70, 185, 96, { eyes: 'happy' });
  });
  k.sparkle(250, 250, 46 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
}

function paintStar(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 540, { scale: appear, rot: 0.06 * k.wob(t, 1.5) }, () => {
    const star = k.blob(k.starPoints(0, 0, 370, 205), 0.28);
    k.shape(star, { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -30, shadeDy: -26 });
    k.gloss(-120, -150, 40, 90, 0.6);
    k.face(0, 20, 100, { eyes: 'wide', mouth: 'grin', blushColor: 'rgba(214, 120, 20, 0.5)' });
  });
  k.sparkle(835, 235, 44 * k.backOut(k.seg(t, 0.5, 1)), PAL.cream, 0.2);
}

function paintGem(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 530, { scale: appear, sy: 1 + 0.03 * k.wob(t, 2) }, () => {
    const gem = k.polygon([[-190, -280], [190, -280], [340, -90], [0, 330], [-340, -90]]);
    k.shape(gem, { fill: PAL.violet, shade: PAL.violetDeep, shadeDx: -40, shadeDy: -24 });
    k.line([[-340, -90], [340, -90]], { lw: 12, color: PAL.violetDeep });
    k.line([[-190, -280], [-110, -90], [0, 330]], { lw: 12, color: PAL.violetDeep });
    k.line([[190, -280], [110, -90], [0, 330]], { lw: 12, color: PAL.violetDeep });
    k.gloss(-200, -190, 40, 90, 0.7);
    k.face(0, 20, 92, { eyes: 'star', blushColor: 'rgba(255, 190, 220, 0.6)' });
  });
  k.sparkle(840, 240, 52 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
  k.sparkle(200, 760, 38 * k.backOut(k.seg(t, 0.6, 1)), PAL.gold, -0.2);
}

function paintCalendar(k, t, { band, bandDeep, eyes, sparkle = null }) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 540, { scale: appear, rot: -0.04 + 0.03 * k.wob(t, 1.5) }, () => {
    k.shape(k.roundRect(-290, -250, 580, 560, 70), { fill: PAL.cream, shade: PAL.grille, shadeDx: -30, shadeDy: -22 });
    const top = new Path2D();
    top.roundRect(-290, -250, 580, 190, [70, 70, 0, 0]);
    k.shape(top, { fill: band, shade: bandDeep, shadeDy: -30 });
    for (const x of [-150, 150]) {
      k.line([[x, -320], [x, -200]], { lw: 84 });
      k.line([[x, -320], [x, -200]], { lw: 32, color: PAL.silver });
    }
    k.gloss(-225, -185, 36, 80, 0.4);
    k.face(0, 95, 104, { eyes });
  });
  if (sparkle) {
    k.sparkle(850, 250, 50 * k.backOut(k.seg(t, 0.5, 1)), sparkle, 0.2);
    k.sparkle(175, 800, 36 * k.backOut(k.seg(t, 0.6, 1)), sparkle, -0.2);
  }
}

function paintRosette(k, t, { ribbon, ribbonDeep, eyes, mouth = 'smile' }) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 440, { scale: appear, rot: 0.04 * k.wob(t, 1.5) }, () => {
    for (const side of [-1, 1]) {
      const tail = k.polygon([[side * 30, 120], [side * 210, 120], [side * 250, 450], [side * 150, 380], [side * 60, 450]]);
      k.shape(tail, { fill: ribbon, shade: ribbonDeep, shadeDx: side * -30 });
    }
    const frill = k.blob(k.starPoints(0, 0, 315, 262, 12), 0.5);
    k.shape(frill, { fill: ribbon, shade: ribbonDeep, shadeDx: -34, shadeDy: -24 });
    k.shape(k.ellipse(0, 0, 200), { fill: PAL.cream, shade: PAL.grille, shadeDx: -18, shadeDy: -14, lw: 18 });
    k.gloss(-225, -150, 40, 90, 0.7);
    k.face(0, -10, 88, { eyes, mouth });
  });
  k.sparkle(835, 200, 46 * k.backOut(k.seg(t, 0.5, 1)), PAL.gold, 0.2);
}

function paintCrown(k, t) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 560, { scale: appear, sy: 1 + 0.04 * k.wob(t, 1.5) }, () => {
    const crown = k.polygon([[-310, 230], [-350, -200], [-170, -40], [0, -300], [170, -40], [350, -200], [310, 230]]);
    k.shape(crown, { fill: PAL.gold, shade: PAL.goldDeep, shadeDx: -40, shadeDy: -20 });
    k.shape(k.roundRect(-330, 170, 660, 110, 40), { fill: PAL.orange, shade: PAL.orangeDeep, shadeDy: -26 });
    for (const [x, y] of [[-350, -200], [0, -300], [350, -200]]) k.shape(k.ellipse(x, y, 52), { fill: PAL.red, shade: PAL.redDeep, shadeDx: -14, shadeDy: -10, lw: 20 });
    for (const x of [-190, 0, 190]) k.shape(k.ellipse(x, 225, 26), { fill: PAL.cream, lw: 12 });
    k.gloss(-255, -40, 36, 110, 0.2);
    k.face(0, 40, 108, { eyes: 'star', mouth: 'grin', blushColor: 'rgba(214, 120, 20, 0.5)' });
  });
  k.sparkle(200, 200, 54 * k.backOut(k.seg(t, 0.5, 1)), PAL.cream, 0.2);
  k.sparkle(850, 330, 44 * k.backOut(k.seg(t, 0.6, 1)), PAL.gold, -0.2);
}

sprite('keepsake-metronome', paintMetronome);
sprite('keepsake-medal', paintMedal);
sprite('keepsake-amp', paintAmp);
sprite('keepsake-record', (k, t) => paintRecord(k, t, { disc: PAL.gold, discDeep: PAL.goldDeep, sparkle: PAL.gold }));
sprite('keepsake-record-platinum', (k, t) => paintRecord(k, t, { disc: PAL.platinum, discDeep: PAL.platinumDeep, sparkle: PAL.cream }));
sprite('keepsake-note', paintNote);
sprite('keepsake-star', paintStar);
sprite('keepsake-gem', paintGem);
sprite('keepsake-calendar-week', (k, t) => paintCalendar(k, t, { band: PAL.sky, bandDeep: PAL.skyDeep, eyes: 'normal' }));
sprite('keepsake-calendar-month', (k, t) => paintCalendar(k, t, { band: PAL.jade, bandDeep: PAL.jadeDeep, eyes: 'happy' }));
sprite('keepsake-calendar-hundred', (k, t) => paintCalendar(k, t, { band: PAL.gold, bandDeep: PAL.goldDeep, eyes: 'star', sparkle: PAL.gold }));
sprite('keepsake-rosette-blue', (k, t) => paintRosette(k, t, { ribbon: PAL.sky, ribbonDeep: PAL.skyDeep, eyes: 'normal' }));
sprite('keepsake-rosette-red', (k, t) => paintRosette(k, t, { ribbon: PAL.red, ribbonDeep: PAL.redDeep, eyes: 'happy' }));
sprite('keepsake-rosette-gold', (k, t) => paintRosette(k, t, { ribbon: PAL.gold, ribbonDeep: PAL.goldDeep, eyes: 'star', mouth: 'grin' }));
sprite('trophy-crown', paintCrown);
