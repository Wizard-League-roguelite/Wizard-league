// ===== dark_one_intro.js =====
// Short intro before the Dark One fight: the torches die → he rises → his eyes.
// Player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const RISEN = { id: 'risen', shade: [16, 3, 12], k: 0.15, rim: [255, 66, 44], side: 1 };

  function drawName(t, s) {
    const cx = csW / 2, cy = csH * 0.42, slam = csOut(csRange(s, 0.9, 1.25)), after = s - 1.2;
    csCam(0, 0, 1 + 0.06 * t, 0, after > 0 ? 17 * Math.exp(-after * 4) : 0);
    csFill([[0, '#050106'], [0.45, '#2a040c'], [1, '#050106']]);
    csDepth(1);
    csGlow(cx, cy, csW * 0.55, [190, 14, 20], 0.3 + 0.4 * slam);
    csDial(cx, cy, Math.min(csW * 0.45, csH * 0.36), [255, 60, 44], 0.32 * csRange(s, 0, 1), -csSec * 0.4);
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
    (csTall ? ['THE', 'DARK ONE'] : ['THE DARK ONE']).forEach((l, i) => {
      const y = cy + (csTall ? (i - 0.6) * 92 : 0), size = csTall && i === 0 ? 52 : 108;
      csTitle(l, y + 6, size, 0.86, '#1c0206', 'rgba(0,0,0,0)', slam, 0);
      csTitle(l, y, size, 0.86, '#ff4a34', '#ff1a10', slam, 34);
    });
    csCtx.restore();
    csBurst(cx, cy, after, 60, 500, 900, 80, 1.6, [255, 96, 50], 7);
    csDrift(40, 21, 0, csH * 0.2, csW, csH * 0.8, 6, -70, [255, 84, 40], 4, 0.9);
  }

  function drawRising(t, s) {
    const cx = csW / 2, foot = csH * (csTall ? 0.68 : 0.82), up = csInOut(csRange(s, 0.3, 2)), px = csTall ? 13 : 12.5;
    csCam(0, 0, csLerp(1, 1.14, csInOut(t)), 0, 3 + 4 * up);
    csFill([[0, '#0a0208'], [0.55, '#3a0612'], [1, '#090106']]);
    csDepth(0.6);
    csGlow(cx, foot - 220, csH * 0.7, [220, 20, 26], 0.65 * up);
    csDial(cx, foot - 250, Math.min(csW * 0.47, csH * 0.4), [255, 74, 54], 0.6 * up, -csSec * 0.5);
    csDepth(1);
    // Shadow tendrils
    csCtx.lineCap = 'round';
    for (let i = 0; i < 12; i++) {
      const a = Math.PI + (i + 0.5) / 12 * Math.PI, l = csH * 0.62 * up * (0.7 + csHash(i) * 0.4), w = Math.sin(csSec * 1.6 + i * 2) * 70;
      const ex = cx + Math.cos(a) * l, ey = foot - 90 + Math.sin(a) * l;
      [[30, [14, 2, 10], 0.85], [4, [255, 50, 40], 0.4]].forEach(p => {
        csCtx.strokeStyle = csRgb(p[1], p[2] * up); csCtx.lineWidth = p[0] * (0.5 + csHash(i + 5) * 0.6);
        csCtx.beginPath(); csCtx.moveTo(cx, foot - 90); csCtx.quadraticCurveTo(cx + Math.cos(a) * l * 0.5 + w, foot - 90 + Math.sin(a) * l * 0.5 - w, ex, ey); csCtx.stroke();
      });
    }
    csCtx.lineCap = 'butt';
    csFig('dark', '', RISEN, cx, foot + (1 - up) * px * 14, px, { a: csRange(s, 0.2, 1.2) });
    const f = up * (0.85 + 0.15 * Math.sin(csSec * 9)), ey = foot + (1 - up) * px * 14 - 22.5 * px;
    [-1, 1].forEach(sd => csGlow(cx + sd * 3.4 * px, ey, 64, [255, 66, 20], f * 0.6));
    // Darkness pooling at his feet hides the lower edge
    const g = csCtx.createLinearGradient(0, foot - 60, 0, foot + 60);
    g.addColorStop(0, 'rgba(6,1,5,0)'); g.addColorStop(1, 'rgba(6,1,5,1)');
    csCtx.fillStyle = g; csCtx.fillRect(-csW, foot - 60, csW * 3, 121);
    csCtx.fillStyle = '#060105'; csCtx.fillRect(-csW, foot + 60, csW * 3, csH);
    csDrift(50, 41, 0, csH * 0.1, csW, csH * 0.8, 8, -90, [255, 90, 44], 5, 1);
  }

  function drawEyes(t, s) {
    const cx = csW / 2, cy = csH * 0.42, open = csOut(csRange(s, 0.35, 0.75)), sep = Math.min(csW * 0.21, 210), w = sep * 0.66;
    csCam(0, 0, 1 + 0.16 * csInOut(t), 0, 2 + 5 * csRange(s, 1.4, 2.4));
    csFill([[0, '#030103'], [0.45, '#160308'], [1, '#030103']]);
    csDepth(1);
    [-1, 1].forEach(sd => {
      const x = cx + sd * sep;
      csGlow(x, cy, sep * 1.7, [255, 34, 14], 0.8 * open);
      [[1, [255, 58, 20]], [0.72, [255, 156, 60]], [0.4, [255, 240, 190]]].forEach(l => {
        const q = w * l[0], h = w * 0.42 * l[0] * open;
        csCtx.fillStyle = csRgb(l[1], open);
        csCtx.beginPath(); csCtx.moveTo(x - sd * q, cy + h * 0.55);
        csCtx.quadraticCurveTo(x + sd * q * 0.2, cy - h * 0.35, x + sd * q, cy - h * 1.05);
        csCtx.quadraticCurveTo(x + sd * q * 0.5, cy + h * 0.9, x - sd * q, cy + h * 0.55); csCtx.closePath(); csCtx.fill();
      });
      csCtx.fillStyle = '#1c0204';
      csCtx.beginPath(); csCtx.ellipse(x, cy + 2, w * 0.07, w * 0.25 * open, 0, 0, Math.PI * 2); csCtx.fill();
    });
    csDrift(44, 51, 0, csH * 0.1, csW, csH * 0.85, 6, -80, [255, 76, 36], 4, 0.9);
  }

  const SCENES = [
    { d: 3, draw: drawName, snd: 'dark_1', fadeIn: 0.3, fadeOut: 0.25, caps: [
      [0.42, 0.97, 'The architect of the time loop.'] ] },
    { d: 3.4, draw: drawRising, snd: 'dark_2', fadeIn: 0.3, fadeOut: 0.2, caps: [
      [0.36, 0.97, 'The source of all suffering.'] ] },
    { d: 2.8, draw: drawEyes, snd: 'dark_3', fadeIn: 0.05, fadeOut: 0.35, caps: [
      [0.24, 0.86, 'He has been waiting.'] ] },
  ];

  window.playDarkOneIntro = function (onComplete) {
    csPlay(SCENES, onComplete);
  };
})();
