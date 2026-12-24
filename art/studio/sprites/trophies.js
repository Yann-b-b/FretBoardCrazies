function paintTrophy(k, t, { cup, cupDeep, eyes = 'happy', mouth = 'smile' }) {
  const { PAL } = k;
  const appear = k.backOut(k.seg(t, 0, 0.6));
  k.at(512, 560, { scale: appear, sy: 1 + 0.04 * k.wob(t, 1.5) }, () => {
    k.shape(k.roundRect(-150, 250, 300, 90, 30), { fill: PAL.wood, shade: PAL.woodDeep, shadeDy: -22 });
    k.shape(k.roundRect(-55, 150, 110, 120, 24), { fill: cup, shade: cupDeep, shadeDx: -26 });
    for (const side of [-1, 1]) {
      k.line([[side * 215, -190], [side * 320, -170], [side * 330, -60], [side * 240, 30], [side * 175, 40]], { lw: 100 });
      k.line([[side * 215, -190], [side * 320, -170], [side * 330, -60], [side * 240, 30], [side * 175, 40]], { lw: 40, color: cupDeep });
    }
    const bowl = k.blob([[-250, -290], [0, -310], [250, -290], [235, -60], [150, 110], [0, 170], [-150, 110], [-235, -60]], 0.55);
    k.shape(bowl, { fill: cup, shade: cupDeep, shadeDx: -40, shadeDy: -18 });
    k.gloss(-150, -180, 46, 150, 0.12);
    k.gloss(-95, -235, 34, 60, 0.3);
    k.face(10, -110, 120, { eyes, mouth, blushColor: 'rgba(214, 120, 20, 0.5)' });
  });
  const twinkle = k.seg(t, 0.5, 1);
  k.sparkle(215, 190, 58 * k.backOut(twinkle), PAL.cream, 0.2);
  k.sparkle(840, 250, 44 * k.backOut(k.seg(t, 0.6, 1)), PAL.gold, -0.2);
}

sprite('trophy-gold', (k, t) => paintTrophy(k, t, { cup: PAL.gold, cupDeep: PAL.goldDeep, eyes: 'star', mouth: 'grin' }));
sprite('trophy-silver', (k, t) => paintTrophy(k, t, { cup: PAL.silver, cupDeep: PAL.silverDeep }));
sprite('trophy-bronze', (k, t) => paintTrophy(k, t, { cup: PAL.bronze, cupDeep: PAL.bronzeDeep, eyes: 'normal' }));
