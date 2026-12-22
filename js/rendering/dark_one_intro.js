// ===== dark_one_intro.js =====
// Short intro before the Game Master fight: the torches die → he stands → under the hood.
// Player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const RISEN = { id: 'risen', shade: [12, 8, 34], k: 0.12, rim: [255, 210, 140], side: 1 };

  function drawName(t, s) {
    const cx = csW / 2, cy = csH * 0.42, slam = csOut(csRange(s, 0.9, 1.25)), after = s - 1.2;
    csCam(0, 0, 1 + 0.06 * t, 0, after > 0 ? 17 * Math.exp(-after * 4) : 0);
    csFill([[0, '#050106'], [0.45, '#1b1040'], [1, '#050106']]);
    csDepth(1);
    csGlow(cx, cy, csW * 0.55, [110, 70, 240], 0.3 + 0.4 * slam);
    csDial(cx, cy, Math.min(csW * 0.45, csH * 0.36), [255, 206, 130], 0.32 * csRange(s, 0, 1), -csSec * 0.4);
    // The torches go out from the edges inward
    [-1, 1].forEach(sd => [0.44, 0.33, 0.22].forEach((f, i) => {
      const live = 1 - csRange(s, 0.2 + i * 0.22, 0.34 + i * 0.22), x = cx + sd * csW * f, y = csH * 0.66;
      csGlow(x, y, 120, [255, 140, 50], 0.8 * live);
      csCtx.fillStyle = csRgb([255, 214, 130], live);
      csCtx.beginPath(); csCtx.ellipse(x, y, 7, 17 + Math.sin(csSec * 20 + i) * 3, 0, 0, Math.PI * 2); csCtx.fill();
      csDrift(live < 1 ? 5 : 0, i * 7, x - 10, y - 130, 20, 130, 0, -50, [120, 96, 110], 5, 0.5);
    }));
    csCtx.save();
    const z = csLerp(2.4, 1, slam);
    csCtx.translate(cx, cy); csCtx.scale(z, z); csCtx.translate(-cx, -cy);
    (csTall ? ['THE GAME', 'MASTER'] : ['THE GAME MASTER']).forEach((l, i) => {
      const y = cy + (csTall ? (i - 0.5) * 96 : 0), size = 100;
      csTitle(l, y + 6, size, 0.86, '#1a1030', 'rgba(0,0,0,0)', slam, 0);
      csTitle(l, y, size, 0.86, '#ffd98c', '#9a5cff', slam, 34);
    });
    csCtx.restore();
    csBurst(cx, cy, after, 60, 500, 900, 80, 1.6, [255, 214, 140], 7);
    csDrift(40, 21, 0, csH * 0.2, csW, csH * 0.8, 6, -70, [206, 160, 255], 4, 0.9);
  }

  function drawRising(t, s) {
    const cx = csW / 2, foot = csH * (csTall ? 0.68 : 0.82), up = csInOut(csRange(s, 0.3, 2)), px = csTall ? 13 : 12.5;
    csCam(0, 0, csLerp(1, 1.14, csInOut(t)), 0, 3 + 4 * up);
    csFill([[0, '#0a0208'], [0.55, '#21134e'], [1, '#090106']]);
    csDepth(0.6);
    csGlow(cx, foot - 220, csH * 0.7, [120, 80, 255], 0.6 * up);
    csDial(cx, foot - 250, Math.min(csW * 0.47, csH * 0.4), [255, 206, 130], 0.55 * up, -csSec * 0.5);
    csDepth(1);
    // The lights of all eight elements circle him
    CS_ELEMENTS.forEach((e, i) => {
      const a = i / 8 * Math.PI * 2 + csSec * 0.7, r = Math.min(csW * 0.4, csH * 0.36) * up;
      const x = cx + Math.cos(a) * r, y = foot - 250 + Math.sin(a) * r;
      csGlow(x, y, 80, e.c, 0.85 * up);
      csCtx.fillStyle = csRgb(csMix(e.c, [255, 255, 255], 0.55), up);
      csCtx.beginPath(); csCtx.arc(x, y, 9, 0, Math.PI * 2); csCtx.fill();
    });
    csFig('dark', '', RISEN, cx, foot + (1 - up) * px * 14, px, { a: csRange(s, 0.2, 1.2) });
    // Darkness pooling at his feet hides the lower edge
    const g = csCtx.createLinearGradient(0, foot - 60, 0, foot + 60);
    g.addColorStop(0, 'rgba(6,1,5,0)'); g.addColorStop(1, 'rgba(6,1,5,1)');
    csCtx.fillStyle = g; csCtx.fillRect(-csW, foot - 60, csW * 3, 121);
    csCtx.fillStyle = '#060105'; csCtx.fillRect(-csW, foot + 60, csW * 3, csH);
    csDrift(50, 41, 0, csH * 0.1, csW, csH * 0.8, 8, -90, [214, 170, 255], 5, 1);
  }

  function drawHood(t, s) {
    // Close on the hood. There is no face in it, only the glow of the staff you are holding.
    const cx = csW / 2, cy = csH * 0.44, px = csTall ? 34 : 38, lit = csInOut(csRange(s, 0.5, 1.8));
    csCam(0, 0, 1 + 0.22 * csInOut(t), 0, 1 + 2 * lit);
    csFill([[0, '#05030f'], [0.45, '#1d1244'], [1, '#05030f']]);
    csDepth(0.6);
    csDial(cx, cy, Math.min(csW * 0.6, csH * 0.52), [196, 160, 255], 0.3, -csSec * 0.5);
    csDepth(1);
    csFig('dark', '', { id: 'close', shade: [12, 8, 34], k: 0.28, rim: [255, 210, 140], side: 1 }, cx, cy + px * 21.5, px, {});
    const pulse = lit * (0.8 + 0.2 * Math.sin(csSec * 4));
    csGlow(cx, cy + px * 1.4, px * 5, [206, 140, 255], 0.5 * pulse);
    csGlow(cx, cy + px * 1.4, px * 1.2, [255, 240, 255], 0.9 * pulse);
    csDrift(34, 51, 0, csH * 0.1, csW, csH * 0.85, 4, -40, [214, 170, 255], 4, 0.8);
  }

  const SCENES = [
    { d: 4, draw: drawName, snd: 'dark_1', fadeIn: 0.3, fadeOut: 0.25, caps: [
      [0.312, 0.988, 'He never carries a staff.'] ] },
    { d: 3.4, draw: drawRising, snd: 'dark_2', fadeIn: 0.3, fadeOut: 0.2, caps: [
      [0.309, 0.985, 'You know why now.'] ] },
    { d: 6, draw: drawHood, snd: 'dark_3', fadeIn: 0.05, fadeOut: 0.35, caps: [
      [0.092, 0.965, '“I threw that staff away so I would never have to meet you.”'] ] },
  ];

  window.playDarkOneIntro = function (onComplete) {
    csPlay(SCENES, onComplete);
  };
})();
