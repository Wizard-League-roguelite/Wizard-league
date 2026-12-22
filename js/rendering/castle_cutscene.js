// ===== castle_cutscene.js =====
// Throne room intro, played the first time a wizard enters the castle.
// The gates → the great hall → the Game Master → the eight leaders → the pause → the League begins.
// Player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const OUTSIDE = { id: 'outside', shade: [24, 14, 48], k: 0.42, rim: [255, 176, 110], side: 1 };
  const CROWD   = { id: 'crowd',   shade: [20, 12, 36], k: 0.5,  rim: [255, 160, 90],  side: 1 };
  const CROWD_L = { id: 'crowdL',  shade: [20, 12, 36], k: 0.5,  rim: [255, 160, 90],  side: -1 };
  const FRONT   = { id: 'front',   shade: [10, 5, 20],  k: 0.82, rim: [255, 70, 60],   side: 1 };
  const DARK    = { id: 'dark',    shade: [18, 4, 14],  k: 0.18, rim: [255, 206, 130], side: 1 };

  // The player's own element once chosen
  function heroEl() { return playerElement || 'Water'; }

  function nightGround(gy) {
    csFill([[0, '#0a0a2c'], [0.45, '#231a56'], [0.75, '#5a2a63'], [1, '#140a28']]);
    csDepth(0.08); csStars(110, csH * 0.6, 0.9);
    csMoon(csW * (csTall ? 0.78 : 0.84), csH * 0.17, 40 * csK);
    for (let i = 0; i < 4; i++) csCloud(csFrac(csHash(i + 13) + csSec * 0.005) * csW * 1.4 - csW * 0.1, csH * (0.14 + i * 0.09), 460, [110, 80, 160], 0.13);
    csDepth(1);
    csArt('yard', -csW * 0.3, gy - 6, csW * 1.6, csH * 0.7, (g, w, h) => {
      const m = g.createLinearGradient(0, 0, 0, h * 0.7);
      m.addColorStop(0, '#2c2348'); m.addColorStop(1, '#0a0718');
      g.fillStyle = m; g.fillRect(0, 6, w, h);
      for (let r = 0; r < 20; r++) {
        const y = 8 + Math.pow(r / 20, 1.7) * h * 0.9, hw = 46 + (y / h) * 460, sz = 3 + r * 1.2;
        for (let i = 0; i < 12; i++) {
          g.fillStyle = csRgb(csMix([104, 86, 132], [36, 26, 56], csHash(r * 13 + i)), 0.75);
          g.fillRect(w / 2 - hw + (i + csHash(r + i * 5) * 0.4) / 12 * hw * 2, y, hw / 7.4, sz);
        }
      }
    });
  }

  // ── 1. The gates ────────────────────────────────────────────────────────────
  function drawGates(t, s) {
    const gy = csH * (csTall ? 0.56 : 0.66), cs = csTall ? 0.95 : 1.12;
    csCam(0, csLerp(-csH * 0.14, 0, csInOut(csRange(s, 0, 4))), csLerp(1, 1.18, csInOut(t)), 0, 0);
    nightGround(gy);
    csCastle(csW / 2, gy + 4, cs, 1);
    csCtx.save(); csCtx.translate(csW / 2, gy + 30); csCtx.scale(1, 0.22);
    csGlow(0, 0, 430, [255, 150, 70], 0.55); csCtx.restore();
    // Competitors stream in from both sides; the hero walks up the middle
    const walkers = [];
    for (let i = 0; i < 12; i++) {
      const k = csFrac(i / 12 + s * 0.055), sd = i % 2 ? 1 : -1;
      walkers.push({ y: csLerp(csH * (csTall ? 0.72 : 0.84), gy + 14, k), x: csW / 2 + sd * csLerp(csW * 0.56, 12, Math.pow(k, 0.8)), px: csLerp(4.6, 1.9, k) * csK, el: CS_ELEMENTS[(i * 3) % 8].el, k: k, id: 'crowd' });
    }
    const hk = csRange(s, 1, 11);
    walkers.push({ y: csLerp(csH * (csTall ? 0.72 : 0.88), gy + 34, hk), x: csW / 2, px: csLerp(5.6, 2.6, hk) * csK, el: heroEl(), k: 0.5, id: 'hero' });
    walkers.sort((a, b) => a.y - b.y);
    walkers.forEach((w, i) => {
      csShadow(w.x, w.y, w.px * 11, 0.4);
      csFig(w.id, w.el, OUTSIDE, w.x, w.y + csBob(2.6, w.px, true), w.px, { step: csStep(5.2, true), flip: w.x > csW / 2, a: w.id === 'hero' ? 1 : csRange(1 - w.k, 0, 0.08) * csRange(w.k, 0, 0.06) });
    });
    csDrift(26, 9, 0, gy - 240, csW, 420, 6, -20, [255, 190, 110], 4, 0.8);
  }

  // ── The great hall, shared by scenes 2, 3 and 5 ─────────────────────────────
  // cold: 0 = warm torchlight, 1 = the torches have turned violet. The far wall is at depth 0.75.
  function drawHall(gy, cold) {
    const flame = csMix([255, 156, 62], [132, 96, 255], cold);
    csFill([[0, '#0c0718'], [0.5, '#1f1432'], [1, '#0a0614']]);
    csDepth(0.75);
    const ww = Math.min(csW * 1.1, 980), top = gy - csH * 0.78;
    csArt('hallback', csW / 2 - ww / 2, top, ww, gy - top, (g, w, h) => {
      csBricks(g, 0, 0, w, h, 24, [52, 40, 74], 7);
      const m = g.createLinearGradient(0, 0, 0, h);
      m.addColorStop(0, 'rgba(6,3,14,0.9)'); m.addColorStop(0.6, 'rgba(6,3,14,0.25)'); m.addColorStop(1, 'rgba(6,3,14,0.5)');
      g.fillStyle = m; g.fillRect(0, 0, w, h);
      // Tall window behind the throne
      g.fillStyle = '#1a0f24'; csArchPath(g, w / 2, h * 0.78, 250, h * 0.66); g.fill();
      const wg = g.createLinearGradient(0, h * 0.1, 0, h * 0.78);
      wg.addColorStop(0, '#7a1c44'); wg.addColorStop(1, '#2c0c2c');
      g.fillStyle = wg; csArchPath(g, w / 2, h * 0.77, 222, h * 0.63); g.fill();
      g.fillStyle = '#1a0f24';
      [-56, 0, 56].forEach(o => g.fillRect(w / 2 + o - 4, h * 0.14, 8, h * 0.64));
      [0.34, 0.54].forEach(o => g.fillRect(w / 2 - 111, h * o, 222, 8));
    });
    csGlow(csW / 2, gy - 250, 300, csMix([190, 50, 110], [120, 80, 255], cold), 0.35);
    csDepth(1);
    // Floor, carpet and steps
    csArt('hallfloor', -csW * 0.2, gy - 4, csW * 1.4, csH * 0.6, (g, w, h) => {
      const m = g.createLinearGradient(0, 0, 0, h);
      m.addColorStop(0, '#3a2c50'); m.addColorStop(0.5, '#1c1430'); m.addColorStop(1, '#0a0614');
      g.fillStyle = m; g.fillRect(0, 0, w, h);
      g.strokeStyle = 'rgba(8,4,18,0.65)'; g.lineWidth = 2;
      for (let i = -14; i <= 14; i++) { g.beginPath(); g.moveTo(w / 2 + i * 34, 0); g.lineTo(w / 2 + i * 150, h); g.stroke(); }
      for (let i = 1; i < 9; i++) { const y = Math.pow(i / 9, 1.8) * h; g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke(); }
      const c = g.createLinearGradient(0, 0, 0, h);
      c.addColorStop(0, '#8a1630'); c.addColorStop(1, '#3c0a1c');
      g.fillStyle = '#b8863a'; g.beginPath(); g.moveTo(w / 2 - 62, 0); g.lineTo(w / 2 + 62, 0); g.lineTo(w / 2 + 226, h); g.lineTo(w / 2 - 226, h); g.closePath(); g.fill();
      g.fillStyle = c; g.beginPath(); g.moveTo(w / 2 - 56, 0); g.lineTo(w / 2 + 56, 0); g.lineTo(w / 2 + 206, h); g.lineTo(w / 2 - 206, h); g.closePath(); g.fill();
    });
    csArt('dais', csW / 2 - 200, gy - 46, 400, 60, (g, w, h) => {
      [[70, 0, '#5d4a78'], [36, 18, '#4d3c66'], [0, 36, '#3e3054']].forEach(d => {
        g.fillStyle = d[2]; g.fillRect(d[0], d[1], 400 - d[0] * 2, 20);
        g.fillStyle = 'rgba(255,220,255,0.14)'; g.fillRect(d[0], d[1], 400 - d[0] * 2, 3);
      });
      g.fillStyle = '#8a1630'; g.fillRect(146, 0, 108, 60);
      g.fillStyle = 'rgba(0,0,0,0.3)'; g.fillRect(146, 17, 108, 3); g.fillRect(146, 35, 108, 3);
    });
    // Pillars, banners and torches, nearer pairs further out
    [[190, 0.62], [300, 0.85], [450, 1.2], [650, 1.6]].forEach((p, i) => {
      const w = 54 * p[1], foot = gy + (p[1] - 0.62) * 150, h = csH * 1.2;
      if (p[0] - w > csW * 0.62) return;
      csArt('pillar' + i, csW / 2 - p[0] - w, foot - h, w * 2, h + 20 * p[1], (g, aw, ah) => {
        csBricks(g, w * 0.5, 0, w, ah - 20 * p[1], 26 * p[1], [82, 66, 108], 50 + i);
        const e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0);
        e.addColorStop(0, 'rgba(0,0,0,0.6)'); e.addColorStop(0.6, 'rgba(0,0,0,0.05)'); e.addColorStop(1, 'rgba(0,0,0,0.4)');
        g.fillStyle = e; g.fillRect(w * 0.5, 0, w, ah);
        g.fillStyle = '#4a3a62'; g.fillRect(w * 0.3, ah - 34 * p[1], w * 1.4, 34 * p[1]);
      });
      csArt('pillarR' + i, csW / 2 + p[0] - w, foot - h, w * 2, h + 20 * p[1], (g, aw, ah) => {
        csBricks(g, w * 0.5, 0, w, ah - 20 * p[1], 26 * p[1], [82, 66, 108], 60 + i);
        const e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0);
        e.addColorStop(0, 'rgba(0,0,0,0.4)'); e.addColorStop(0.4, 'rgba(0,0,0,0.05)'); e.addColorStop(1, 'rgba(0,0,0,0.6)');
        g.fillStyle = e; g.fillRect(w * 0.5, 0, w, ah);
        g.fillStyle = '#4a3a62'; g.fillRect(w * 0.3, ah - 34 * p[1], w * 1.4, 34 * p[1]);
      });
      [-1, 1].forEach(sd => {
        const x = csW / 2 + sd * p[0], e = CS_ELEMENTS[i * 2 + (sd > 0 ? 1 : 0)], bw = w * 0.5, by = foot - 330 * p[1], sway = Math.sin(csSec * 1.1 + i + sd) * 3;
        csCtx.fillStyle = csRgb(csMix(e.c, [30, 10, 30], 0.45), 1);
        csCtx.beginPath(); csCtx.moveTo(x - bw / 2, by); csCtx.lineTo(x + bw / 2, by); csCtx.lineTo(x + bw / 2 + sway, by + 116 * p[1]); csCtx.lineTo(x + sway, by + 98 * p[1]); csCtx.lineTo(x - bw / 2 + sway, by + 116 * p[1]); csCtx.closePath(); csCtx.fill();
        csCtx.fillStyle = csRgb(e.c, 1);
        csCtx.beginPath(); csCtx.arc(x + sway * 0.4, by + 44 * p[1], bw * 0.2, 0, Math.PI * 2); csCtx.fill();
        // Torch
        const ty = foot - 158 * p[1], f = 0.82 + 0.18 * Math.sin(csSec * 9 + i * 2 + sd), z = p[1];
        csGlow(x, ty - 12 * z, 170 * z, flame, 0.6 * f);
        csCtx.fillStyle = '#2a1a16'; csCtx.fillRect(x - 5 * z, ty, 10 * z, 30 * z); csCtx.fillRect(x - 11 * z, ty - 4 * z, 22 * z, 7 * z);
        [[9, 34, flame], [6, 23, csMix(flame, [255, 230, 150], 0.6)], [3, 12, [255, 250, 226]]].forEach((q, n) => {
          csCtx.fillStyle = csRgb(q[2], 0.95);
          csCtx.beginPath(); csCtx.moveTo(x - q[0] * z, ty - 4 * z); csCtx.quadraticCurveTo(x - q[0] * z, ty - q[1] * z * 0.6, x + Math.sin(csSec * 7 + i + n) * 4 * z, ty - (4 + q[1] * f) * z);
          csCtx.quadraticCurveTo(x + q[0] * z, ty - q[1] * z * 0.6, x + q[0] * z, ty - 4 * z); csCtx.closePath(); csCtx.fill();
        });
        csDrift(5, i * 9 + sd * 3, x - 14 * z, ty - 130 * z, 28 * z, 120 * z, 0, -46, flame, 3 * z, 0.9);
      });
    });
  }
  function drawThrone(x, y, s) {
    csArt('throne' + s, x - 90 * s, y - 214 * s, 180 * s, 216 * s, (g, w, h) => {
      g.scale(s, s);
      g.fillStyle = '#170c1f';
      [[-52, 0.3], [-28, 0.7], [0, 1], [28, 0.7], [52, 0.3]].forEach(p => {
        g.beginPath(); g.moveTo(90 + p[0] - 16, 90); g.lineTo(90 + p[0], 70 - p[1] * 68); g.lineTo(90 + p[0] + 16, 90); g.closePath(); g.fill();
      });
      csBricks(g, 24, 74, 132, 140, 20, [46, 28, 56], 90);
      g.fillStyle = '#5c1024'; g.fillRect(46, 92, 88, 110);
      g.fillStyle = 'rgba(255,90,90,0.16)'; g.fillRect(46, 92, 88, 4);
      csBricks(g, 6, 140, 30, 74, 18, [66, 44, 76], 91); csBricks(g, 144, 140, 30, 74, 18, [66, 44, 76], 92);
      g.fillStyle = '#b8863a'; g.fillRect(4, 134, 34, 7); g.fillRect(142, 134, 34, 7); g.fillRect(24, 72, 132, 4);
    });
  }
  // Two rows of wizards along the carpet
  function drawCrowd(gy, part, moving) {
    for (let r = 0; r < 4; r++) {
      const px = csLerp(2.5, csTall ? 4 : 4.8, r / 3), y = gy + 34 + r * r * (csTall ? 13 : 15) + r * 10;
      [-1, 1].forEach(sd => {
        for (let i = 0; i < 3; i++) {
          const x = csW / 2 + sd * (112 + r * (csTall ? 22 : 38) + i * px * 23 + part * (260 + i * 60 + r * 50));
          if (x < -90 || x > csW + 90) continue;
          csShadow(x, y, px * 10, 0.4);
          csFig('crowd', CS_ELEMENTS[(r * 3 + i * 2 + (sd > 0 ? 4 : 0)) % 8].el, sd < 0 ? CROWD : CROWD_L, x, y + csBob(2.6, px, moving), px, { flip: moving ? sd < 0 : sd > 0, step: moving ? csStep(5.2 + i * 0.3, true) : 0 });
        }
      });
    }
  }

  // ── 2. The great hall ───────────────────────────────────────────────────────
  function drawHallScene(t, s) {
    const gy = csH * (csTall ? 0.48 : 0.53), k = csInOut(csRange(s, 0.6, 9.5));
    csCam(0, csLerp(-90, 10, csInOut(csRange(s, 0, 4))), csLerp(1, 1.16, csInOut(t)), 0, 0);
    drawHall(gy, 0);
    drawThrone(csW / 2, gy - 44, 1);
    csGlow(csW / 2, gy - 130, 130, [10, 2, 16], 0.9);
    drawCrowd(gy, 0, false);
    const moving = s > 0.6 && s < 9.5, px = csLerp(csTall ? 6.4 : 6, 3.4, k), y = csLerp(csH * (csTall ? 0.7 : 0.86), gy + 62, k);
    csShadow(csW / 2, y, px * 11, 0.45);
    csFig('hero', heroEl(), CROWD, csW / 2, y + csBob(2.4, px, moving), px, { step: csStep(4.8, moving) });
    csDrift(30, 61, 0, csH * 0.1, csW, csH * 0.7, 4, 9, [255, 206, 150], 3, 0.5);
  }

  // ── 3. The throne ───────────────────────────────────────────────────────────
  function drawThroneScene(t, s) {
    const gy = csH * (csTall ? 0.56 : 0.66), wake = csInOut(csRange(s, 1.2, 3.4)), loop = csInOut(csRange(s, 8.6, 10.6));
    csCam(0, csLerp(-20, csTall ? -40 : -70, csInOut(t)), csLerp(1.05, csTall ? 1.4 : 1.5, csInOut(csRange(s, 0, 12))), 0, 1.6 * wake);
    drawHall(gy, 0);
    const x = csW / 2, y = gy - 44;
    csDial(x, y - 120, 190, [255, 206, 130], 0.55 * loop, -csSec * 0.3);
    csGlow(x, y - 90, 380, [255, 170, 80], 0.42 * wake);
    drawThrone(x, y, 1.15);
    // He leans out of the shadow, then bows to his guests
    const bow = csInOut(csRange(s, 5, 5.8)) * (1 - csInOut(csRange(s, 6.6, 7.6)));
    csShaft(x, y - 420, 60, 250, 430, 0, [255, 214, 150], 0.3 * wake);
    csFig('dark', '', DARK, x, y + 2 + bow * 12, 5.2, { a: 0.3 + 0.7 * wake, rot: bow * 0.07 });
    csDrift(24, 14, x - 230, y - 300, 460, 340, 0, -20, [255, 214, 140], 3, 0.8 * wake);
    // Heads of the crowd in front
    csDepth(1.25);
    const fp = csTall ? 5 : 5.6;
    for (let i = -4; i <= 4; i++) {
      if (!i) continue;
      csFig('crowd', CS_ELEMENTS[(i + 8) % 8].el, FRONT, csW / 2 + i * fp * 25, csH * (csTall ? 0.86 : 1.06) + Math.abs(i) * 5, fp, {});
    }
  }

  // ── 4. The eight leaders ────────────────────────────────────────────────
  // Each one's element, moving around them
  function elementFx(e, i, x, y, s) {
    const c = e.c, ctx = csCtx;
    if (e.el === 'Fire') {
      csDrift(22, 100, x - 90, y - 240, 180, 240, 0, -90, [255, 130, 40], 6, 1);
      csDrift(10, 130, x - 70, y - 200, 140, 200, 0, -120, [255, 226, 130], 4, 1);
    } else if (e.el === 'Ice') {
      csDrift(26, 140, x - 110, y - 280, 220, 280, 12, 42, [226, 246, 255], 5, 1);
      ctx.fillStyle = 'rgba(178,232,255,0.75)';
      for (let k = 0; k < 6; k++) { const sx = x - 100 + k * 40, h = 26 + csHash(k) * 44; ctx.beginPath(); ctx.moveTo(sx - 9, y + 6); ctx.lineTo(sx + (csHash(k + 4) - 0.5) * 12, y - h); ctx.lineTo(sx + 9, y + 6); ctx.closePath(); ctx.fill(); }
    } else if (e.el === 'Lightning') {
      const n = Math.floor(csSec * 7);
      [-1, 1].forEach(sd => {
        if (csHash(n + sd * 3) < 0.35) return;
        ctx.strokeStyle = 'rgba(255,248,190,0.95)'; ctx.lineWidth = 4;
        ctx.beginPath(); ctx.moveTo(x + sd * 96, y - 270);
        for (let k = 1; k <= 6; k++) ctx.lineTo(x + sd * (74 + csHash(n + k * 5 + sd) * 48), y - 270 + k * 45);
        ctx.stroke();
        csGlow(x + sd * 96, y - 130, 120, c, 0.4);
      });
    } else if (e.el === 'Earth') {
      for (let k = 0; k < 7; k++) {
        const a = k / 7 * Math.PI * 2 + csSec * 0.7, z = 16 + csHash(k) * 18;
        ctx.fillStyle = csRgb(csMix([150, 112, 62], [70, 48, 28], csHash(k + 2)), 1);
        ctx.fillRect(x + Math.cos(a) * 108 - z / 2, y - 110 + Math.sin(a) * 50 + Math.sin(csSec * 2 + k) * 7, z, z * 0.8);
      }
    } else if (e.el === 'Water') {
      for (let k = 0; k < 3; k++) {
        const a = csSec * 1.7 + k * 2.1; ctx.lineCap = 'round';
        ctx.strokeStyle = csRgb(k ? [110, 184, 255] : [206, 232, 255], 0.75); ctx.lineWidth = 9 - k * 2;
        ctx.beginPath(); ctx.ellipse(x, y - 60 - k * 46, 106 - k * 9, 25, 0, a, a + 3.3); ctx.stroke(); ctx.lineCap = 'butt';
      }
    } else if (e.el === 'Nature') {
      for (let k = 0; k < 14; k++) {
        const v = csFrac(csHash(k) + csSec * 0.13), a = k * 1.9 + csSec * 1.1;
        ctx.save(); ctx.translate(x + Math.cos(a) * 98, y - 250 + v * 250); ctx.rotate(a);
        ctx.fillStyle = csRgb(k % 2 ? [130, 226, 110] : [70, 168, 80], Math.sin(v * Math.PI));
        ctx.beginPath(); ctx.ellipse(0, 0, 11, 5, 0, 0, Math.PI * 2); ctx.fill(); ctx.restore();
      }
    } else if (e.el === 'Plasma') {
      for (let k = 0; k < 4; k++) {
        const a = csSec * 2.1 + k * Math.PI / 2, ox = x + Math.cos(a) * 104, oy = y - 110 + Math.sin(a) * 74;
        csGlow(ox, oy, 52, c, 0.95); ctx.fillStyle = '#ffe9ff'; ctx.beginPath(); ctx.arc(ox, oy, 8, 0, Math.PI * 2); ctx.fill();
      }
      csRing(x, y - 110, 104, 0.71, c, 0.4, 2);
    } else {
      for (let k = 0; k < 6; k++) {
        const a = csSec * (2.2 + k * 0.18) + k * 1.4; ctx.lineCap = 'round';
        ctx.strokeStyle = csRgb([222, 244, 250], 0.6); ctx.lineWidth = 3;
        ctx.beginPath(); ctx.ellipse(x, y - 16 - k * 40, 46 + k * 15, 11 + k * 2, 0, a, a + 2.6); ctx.stroke(); ctx.lineCap = 'butt';
      }
    }
  }
  function drawGatekeepers(t, s) {
    const gap = csTall ? 430 : 440, gy = csH * (csTall ? 0.62 : 0.76), px = csTall ? 7.6 : 6.6;
    const pos = csLerp(-0.35, 7.35, csRange(s, 0.2, 13.4));
    // The camera lingers on each one in turn
    const base = Math.floor(pos), eased = base + csInOut(csInOut(pos - base));
    const camX = csTall ? eased * gap : csLerp(0.9, 6.1, csRange(pos, 0, 7)) * gap;
    const near = csClamp(Math.round(pos), 0, 7);
    csCam(camX, 0, 1, 0, 0);
    csFill([[0, '#0b0718'], [0.6, '#22163a'], [1, '#0a0614']]);
    csDepth(0.4);
    csArt('pwall', -40, 0, csW + gap * 7 * 0.4 + 80, gy + 10, (g, w, h) => {
      csBricks(g, 0, 0, w, h, 34, [44, 34, 64], 33);
      const m = g.createLinearGradient(0, 0, 0, h);
      m.addColorStop(0, 'rgba(6,3,14,0.92)'); m.addColorStop(1, 'rgba(6,3,14,0.35)');
      g.fillStyle = m; g.fillRect(0, 0, w, h);
    });
    csDepth(1);
    const f = csCtx.createLinearGradient(0, gy - 10, 0, csH);
    f.addColorStop(0, '#382a50'); f.addColorStop(1, '#0a0614');
    csCtx.fillStyle = f; csCtx.fillRect(camX - 60, gy - 10, csW + 120, csH);
    CS_ELEMENTS.forEach((e, i) => {
      const x = csW / 2 + i * gap;
      if (Math.abs(x - camX - csW / 2) > csW / 2 + 260) return;
      const on = csInOut(csRange(pos, i - 0.75, i - 0.2)), rgb = e.c, y = gy + 26, top = gy - px * 30 - 146;
      csCtx.fillStyle = csRgb(csMix(rgb, [24, 12, 34], 0.62), 1);
      csCtx.beginPath(); csCtx.moveTo(x - 58, 0); csCtx.lineTo(x + 58, 0); csCtx.lineTo(x + 58, top); csCtx.lineTo(x, top + 44); csCtx.lineTo(x - 58, top); csCtx.closePath(); csCtx.fill();
      csShaft(x, -20, 90, 330, gy + 50, 0, csMix(rgb, [255, 255, 255], 0.35), 0.4 * on);
      csGlow(x, y - 100, 240, rgb, 0.12 + 0.42 * on);
      csCtx.save(); csCtx.translate(x, y); csCtx.scale(1, 0.2); csGlow(0, 0, 220, rgb, 0.7 * on); csCtx.restore();
      csShadow(x, y, 74, 0.5);
      csFig('guard', e.el, { id: 'g' + e.el + (on > 0.5 ? 1 : 0), shade: [12, 8, 26], k: on > 0.5 ? 0.1 : 0.72, rim: csMix(rgb, [255, 255, 255], 0.45), side: 1 }, x, y, px, {});
      if (on > 0.5) elementFx(e, i, x, y, s);
      csCtx.globalAlpha = on;
      csCtx.font = "bold 32px 'Cinzel', serif"; csCtx.textAlign = 'center'; csCtx.textBaseline = 'middle';
      csCtx.fillStyle = csRgb(csMix(rgb, [255, 255, 255], 0.35), 1);
      csCtx.fillText(e.el.toUpperCase(), x, gy - px * 30 - 74 + 46 * (1 - on) * 0.3);
      csCtx.globalAlpha = 1;
    });
    // Badge row fills in as each leader is shown
    csFlat();
    CS_ELEMENTS.forEach((e, i) => {
      const x = csW / 2 + (i - 3.5) * 34, y = csH * 0.09, on = i <= near && pos > i - 0.4;
      if (on) csGlow(x, y, 26, e.c, 0.7);
      csCtx.fillStyle = on ? csRgb(e.c, 1) : 'rgba(120,104,150,0.4)';
      csCtx.beginPath(); csCtx.moveTo(x, y - 9); csCtx.lineTo(x + 9, y); csCtx.lineTo(x, y + 9); csCtx.lineTo(x - 9, y); csCtx.closePath(); csCtx.fill();
    });
  }

  // ── 5. The pause ────────────────────────────────────────────────────────────
  // He raises a hand to start the League, then notices the player's staff
  function drawPause(t, s) {
    const gy = csH * (csTall ? 0.52 : 0.6), see = 2.4, after = s - see;
    const cold = csInOut(csRange(s, see, see + 0.7)), push = csInOut(csRange(s, see + 0.3, 8.4));
    csCam(0, csLerp(-20, -gy * 0.2, push), csLerp(1.02, csTall ? 1.42 : 1.55, push), 0, after > 0 ? 5 * Math.exp(-after * 3) : 0);
    drawHall(gy, cold);
    const x = csW / 2, y = gy - 44, p = 4.6;
    csGlow(x, y - 90, 380, csMix([255, 170, 80], [120, 84, 255], cold), 0.45);
    drawThrone(x, y, 1);
    csFig('dark', '', DARK, x, y + 2, p, {});
    // His arm goes up, stops, and slowly comes down again. The hand is empty.
    const lift = csInOut(csRange(s, 0.9, 1.9)) * (1 - 0.75 * csInOut(csRange(s, 4.4, 7)));
    const hx = x + 9 * p + lift * 46, hy = y - 13 * p - lift * 84;
    for (let i = 0; i <= 8; i++) {
      csCtx.fillStyle = i > 6 ? '#d8b498' : (i % 2 ? '#33295c' : '#4c3f80');
      csCtx.fillRect(csLerp(x + 8 * p, hx, i / 8) - p * 1.4, csLerp(y - 14 * p, hy, i / 8) - p * 1.4, p * 2.8, p * 2.8);
    }
    drawCrowd(gy, 0, false);
    // The player at the front, whose staff has started to glow
    const hpx = csTall ? 5.2 : 5, fy = gy + (csTall ? 118 : 112), ox = x - hpx * 9, oy = fy - hpx * 30;
    const lit = csInOut(csRange(s, see - 0.5, see + 0.2)) * (0.75 + 0.25 * Math.sin(csSec * 3));
    csShadow(x, fy, hpx * 11, 0.45);
    csFig('hero', heroEl(), CROWD, x, fy, hpx, {});
    csGlow(ox, oy, 120, [226, 160, 255], 0.95 * lit);
    csCtx.fillStyle = csRgb([255, 244, 255], lit); csCtx.fillRect(ox - hpx, oy - hpx, hpx * 2, hpx * 2);
    if (after > 0) csRing(ox, oy, 12 + csOut(after / 1.6) * 420, 1, [236, 200, 255], 0.7 * (1 - csRange(after, 0, 1.6)), 5);
    csDrift(20, 33, ox - 70, oy - 60, 140, 200, 0, -34, [236, 200, 255], 3, 0.9 * lit);
    csFlat();
    csCtx.fillStyle = csRgb([8, 4, 26], 0.34 * cold); csCtx.fillRect(0, 0, csW, csH);
  }

  // ── 6. The League begins ────────────────────────────────────────────────────
  function drawBegin(t, s) {
    const gy = csH * (csTall ? 0.56 : 0.66), cs = csTall ? 0.95 : 1.12, bell = 0.6, stop = 6;
    const open = csOut(csRange(s, bell, bell + 0.45));
    csCam(0, csLerp(0, -csH * 0.12, csInOut(csRange(s, stop, 9.4))), csLerp(1.16, 1.06, csInOut(csRange(s, 0, 3))) + 0.34 * csInOut(csRange(s, stop, 9.8)), 0, s > bell ? 10 * Math.exp(-(s - bell) * 3) : 0);
    nightGround(gy);
    csCastle(csW / 2, gy + 4, cs, open);
    csCtx.save(); csCtx.translate(csW / 2, gy + 34); csCtx.scale(1, 0.26);
    csGlow(0, 0, 460, [255, 150, 70], 0.75 * open); csCtx.restore();
    // One lit window high in the middle tower, with a hood in it
    const wy = gy + 4 - 262 * cs, seen = csInOut(csRange(s, stop - 0.6, stop + 1));
    csGlow(csW / 2, wy - 16 * cs, 120 * cs, [150, 110, 255], 0.75 * seen);
    csCtx.fillStyle = csRgb([206, 180, 255], seen);
    csArchPath(csCtx, csW / 2, wy + 8 * cs, 34 * cs, 56 * cs); csCtx.fill();
    csFig('dark', '', { id: 'window', shade: [14, 8, 34], k: 0.72, rim: [150, 120, 220], side: 1 }, csW / 2, wy + 12 * cs, 1.45 * cs, { a: seen });
    csCtx.fillStyle = csRgb([42, 36, 58], seen); csCtx.fillRect(csW / 2 - 22 * cs, wy + 7 * cs, 44 * cs, 9 * cs);
    // Everyone runs for the road at once
    const run = [];
    for (let i = 0; i < 26; i++) {
      const k = (s - bell - 0.15 - i * 0.13) / (2.5 + csHash(i) * 0.7);
      if (k <= 0 || k >= 1) continue;
      const sd = i % 2 ? 1 : -1, e = Math.pow(k, 1.5);
      run.push({ x: csW / 2 + sd * e * csW * (0.34 + csHash(i + 9) * 0.45), y: csLerp(gy + 10, csH * (csTall ? 0.86 : 1.12), e), px: csLerp(1.9, 7, e) * csK, el: CS_ELEMENTS[(i * 3) % 8].el, id: 'crowd', flip: sd < 0, move: true });
    }
    const hk = csRange(s, bell + 1.7, 4.6), moving = hk > 0 && hk < 1;
    if (hk > 0) run.push({ x: csLerp(csW / 2, csW * (csTall ? 0.36 : 0.38), hk), y: csLerp(gy + 10, gy + csH * (csTall ? 0.13 : 0.2), hk), px: csLerp(1.9, 4.6 * csK, hk), el: heroEl(), id: 'hero', flip: moving, move: moving });
    run.sort((a, b) => a.y - b.y);
    run.forEach(r => {
      csShadow(r.x, r.y, r.px * 11, 0.4);
      csFig(r.id, r.el, OUTSIDE, r.x, r.y + csBob(4, r.px, r.move), r.px, { step: csStep(8, r.move), flip: r.flip });
      if (r.id === 'hero') csGlow(r.x + r.px * (r.flip ? 9 : -9), r.y - r.px * 30, 90, [226, 160, 255], 0.7);
    });
    csDust(csW / 2, gy + 20, s - bell - 0.2, 420, [150, 120, 160]);
    csDust(csW / 2, gy + 70, s - bell - 1.1, 560, [150, 120, 160]);
    csDrift(24, 9, 0, gy - 240, csW, 420, 6, -20, [255, 190, 110], 4, 0.7);
  }

  const SCENES = [
    { d: 11.5, draw: drawGates, snd: 'throne_1', fadeIn: 1.2, caps: [
      [0.06, 0.44, 'They were all cheering.  You asked what for.'],
      [0.52, 0.92, 'Nobody was quite sure.'] ] },
    { d: 11, draw: drawHallScene, snd: 'throne_2', caps: [
      [0.06, 0.47, 'There were hundreds of them.  Some of them had the same face.'],
      [0.54, 0.92, 'You decided not to stare.'] ] },
    { d: 13.5, draw: drawThroneScene, snd: 'throne_3', caps: [
      [0.05, 0.33, 'At the far end sat the Game Master.  Nobody had ever seen under the hood.'],
      [0.38, 0.62, '“Welcome, all of you...'],
      [0.66, 0.96, '...to the first day of the League!”'] ] },
    { d: 14, draw: drawGatekeepers, snd: 'throne_4', caps: [
      [0.05, 0.44, '“Each leader holds a badge.  Go and win yours.'],
      [0.54, 0.95, 'Then come and beat me, and all of this is yours.”'] ] },
    { d: 9.5, draw: drawPause, snd: 'throne_5', caps: [
      [0.03, 0.2, '“Now, let us...”'],
      [0.56, 0.95, '“Where did you get that?”'] ] },
    { d: 10.5, draw: drawBegin, snd: 'throne_6', fadeOut: 1, caps: [
      [0.08, 0.42, 'The bell rang.  Everyone ran.'],
      [0.6, 0.94, 'He was still looking at you.'] ] },
  ];

  window.playThroneRoomCutscene = function (onComplete) {
    csPlay(SCENES, onComplete);
  };
})();
