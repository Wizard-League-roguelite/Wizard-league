// ===== castle_cutscene.js =====
// Throne room intro, played the first time a wizard enters the castle.
// The gates → the great hall → the throne → the eight gatekeepers → dismissed → thrown out.
// Player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const OUTSIDE = { id: 'outside', shade: [24, 14, 48], k: 0.42, rim: [255, 176, 110], side: 1 };
  const CROWD   = { id: 'crowd',   shade: [20, 12, 36], k: 0.5,  rim: [255, 160, 90],  side: 1 };
  const CROWD_L = { id: 'crowdL',  shade: [20, 12, 36], k: 0.5,  rim: [255, 160, 90],  side: -1 };
  const FRONT   = { id: 'front',   shade: [10, 5, 20],  k: 0.82, rim: [255, 70, 60],   side: 1 };
  const DARK    = { id: 'dark',    shade: [18, 4, 14],  k: 0.18, rim: [255, 72, 52],   side: 1 };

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
  // cold: 0 = warm torchlight, 1 = the torches have turned red. The far wall is at depth 0.75.
  function drawHall(gy, cold) {
    const flame = csMix([255, 156, 62], [255, 46, 34], cold);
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
    csGlow(csW / 2, gy - 250, 300, csMix([190, 50, 110], [255, 40, 40], cold), 0.35);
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
    drawHall(gy, wake);
    const x = csW / 2, y = gy - 44;
    csDial(x, y - 120, 190, [255, 96, 84], 0.8 * loop, -csSec * 0.3);
    csGlow(x, y - 90, 380, [220, 24, 34], 0.5 * wake + 0.1 * Math.sin(csSec * 2.4) * wake);
    drawThrone(x, y, 1.15);
    // Smoke curling off him
    for (let i = 0; i < 12; i++) {
      const k = csFrac(i / 12 + csSec * 0.13), a = i * 2.1;
      csGlow(x + Math.sin(a + csSec * 0.7) * (40 + k * 70), y - 20 - k * 210, 30 + k * 50, [26, 4, 26], 0.6 * Math.sin(k * Math.PI) * wake);
    }
    csFig('dark', '', DARK, x, y + 2, 5.2, { a: 0.35 + 0.65 * wake });
    const f = wake * (0.85 + 0.15 * Math.sin(csSec * 5));
    [-1, 1].forEach(sd => csGlow(x + sd * 3.5 * 5.2, y + 2 - 22.5 * 5.2, 26, [255, 70, 24], f * 0.55));
    csDrift(24, 14, x - 230, y - 300, 460, 340, 0, -34, [255, 80, 50], 3, 0.9 * wake);
    // Heads of the crowd in front
    csDepth(1.25);
    const fp = csTall ? 5 : 5.6;
    for (let i = -4; i <= 4; i++) {
      if (!i) continue;
      csFig('crowd', CS_ELEMENTS[(i + 8) % 8].el, FRONT, csW / 2 + i * fp * 25, csH * (csTall ? 0.86 : 1.06) + Math.abs(i) * 5, fp, {});
    }
  }

  // ── 4. The eight gatekeepers ────────────────────────────────────────────────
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
    // Badge row fills in as each gatekeeper is shown
    csFlat();
    CS_ELEMENTS.forEach((e, i) => {
      const x = csW / 2 + (i - 3.5) * 34, y = csH * 0.09, on = i <= near && pos > i - 0.4;
      if (on) csGlow(x, y, 26, e.c, 0.7);
      csCtx.fillStyle = on ? csRgb(e.c, 1) : 'rgba(120,104,150,0.4)';
      csCtx.beginPath(); csCtx.moveTo(x, y - 9); csCtx.lineTo(x + 9, y); csCtx.lineTo(x, y + 9); csCtx.lineTo(x - 9, y); csCtx.closePath(); csCtx.fill();
    });
  }

  // ── 5. Dismissed ────────────────────────────────────────────────────────────
  function drawDismissal(t, s) {
    const gy = csH * (csTall ? 0.52 : 0.6), hit = 2.4, after = s - hit;
    const part = csInOut(csRange(s, hit + 0.3, 8.6));
    csCam(0, -20, csLerp(1.14, 1, csInOut(csRange(s, 1.8, 4))), 0, after > 0 ? 13 * Math.exp(-after * 2.6) : 0);
    drawHall(gy, 1);
    const x = csW / 2, y = gy - 44, lift = csInOut(csRange(s, 1, hit)) * (1 - csInOut(csRange(s, 6.5, 8)));
    csGlow(x, y - 90, 380, [220, 24, 34], 0.5);
    drawThrone(x, y, 1);
    csFig('dark', '', DARK, x, y + 2, 4.6, {});
    [-1, 1].forEach(sd => csGlow(x + sd * 15.6, y + 2 - 22.5 * 4.6, 22, [255, 70, 24], 0.55));
    // Raised arm
    const p = 4.6, hx = x + 9 * p + lift * 34, hy = y - 13 * p - lift * 46;
    for (let i = 0; i <= 8; i++) {
      csCtx.fillStyle = i > 6 ? '#8d7f8c' : (i % 2 ? '#1c1024' : '#39203f');
      csCtx.fillRect(csLerp(x + 8 * p, hx, i / 8) - p * 1.4, csLerp(y - 14 * p, hy, i / 8) - p * 1.4, p * 2.8, p * 2.8);
    }
    csGlow(hx, hy, 80 * lift, [255, 50, 40], 0.95 * lift);
    drawCrowd(gy, part, s > hit + 0.3);
    if (after > 0) {
      csRing(x, gy - 10, 30 + csOut(after / 1.5) * 760, 0.3, [255, 90, 70], 0.9 * (1 - csRange(after, 0, 1.5)), 12);
      csRing(x, gy - 10, 10 + csOut(after / 1.9) * 560, 0.3, [255, 190, 130], 0.6 * (1 - csRange(after, 0, 1.9)), 5);
      csBurst(hx, hy, after, 36, 700, 560, 90, 1.7, [255, 110, 70], 6);
    }
    const hpx = csTall ? 5.2 : 5;
    csShadow(x, gy + (csTall ? 150 : 158), hpx * 11, 0.45);
    csFig('hero', heroEl(), CROWD, x, gy + (csTall ? 150 : 158), hpx, {});
    // Three badges to earn
    csFlat();
    for (let i = 0; i < 3; i++) {
      const on = csOut(csRange(s, 5.2 + i * 0.35, 5.7 + i * 0.35)), bx = csW / 2 + (i - 1) * 104, by = csH * (csTall ? 0.16 : 0.17), z = 32 * csLerp(2.2, 1, on);
      if (on <= 0) continue;
      csGlow(bx, by, 86, [255, 196, 90], 0.55 * on);
      csCtx.fillStyle = csRgb([232, 176, 72], on);
      csCtx.beginPath(); csCtx.moveTo(bx - z, by - z); csCtx.lineTo(bx + z, by - z); csCtx.lineTo(bx + z, by + z * 0.3); csCtx.lineTo(bx, by + z * 1.25); csCtx.lineTo(bx - z, by + z * 0.3); csCtx.closePath(); csCtx.fill();
      const q = z * 0.78;
      csCtx.fillStyle = csRgb([54, 24, 48], on);
      csCtx.beginPath(); csCtx.moveTo(bx - q, by - q); csCtx.lineTo(bx + q, by - q); csCtx.lineTo(bx + q, by + q * 0.28); csCtx.lineTo(bx, by + q * 1.2); csCtx.lineTo(bx - q, by + q * 0.28); csCtx.closePath(); csCtx.fill();
      csCtx.font = `bold ${Math.round(z)}px serif`; csCtx.textAlign = 'center'; csCtx.textBaseline = 'middle';
      csCtx.fillStyle = csRgb([255, 222, 140], on); csCtx.fillText(CS_RUNES[i * 3 + 1], bx, by);
    }
  }

  // ── 6. Thrown out ───────────────────────────────────────────────────────────
  function drawThrownOut(t, s) {
    const gy = csH * (csTall ? 0.56 : 0.66), cs = csTall ? 0.95 : 1.12;
    const out = 0.9, hit = 1.9, stop = 2.6, slam = 3.7;
    const open = csOut(csRange(s, 0.5, 0.8)) * (1 - Math.pow(csRange(s, slam - 0.25, slam), 3));
    const jolt = (s > hit ? 11 * Math.exp(-(s - hit) * 5) : 0) + (s > slam ? 13 * Math.exp(-(s - slam) * 5) : 0);
    csCam(0, 0, csLerp(1.24, 1.06, csInOut(csRange(s, 0.6, 3))) + 0.1 * csInOut(csRange(s, 6, 10)), 0, jolt);
    nightGround(gy);
    csCastle(csW / 2, gy + 4, cs, open);
    csCtx.save(); csCtx.translate(csW / 2, gy + 34); csCtx.scale(1, 0.26);
    csGlow(0, 0, 420, [255, 150, 70], 0.7 * open); csCtx.restore();
    csDust(csW / 2, gy + 10, s - slam, 150, [150, 120, 160]);
    const x1 = csW * (csTall ? 0.36 : 0.36), y1 = gy + csH * (csTall ? 0.1 : 0.17), px = csLerp(2.4, 5 * csK, csRange(s, out, hit));
    if (s > out) {
      const k = csRange(s, out, hit), sl = csOut(csRange(s, hit, stop));
      const x = csLerp(csW / 2, x1 + 50, k) - 50 * sl, y = csLerp(gy, y1, k) - Math.sin(k * Math.PI) * 180;
      const rise = csInOut(csRange(s, 5, 6)), look = s > 6.6;
      const rot = k < 1 ? -k * 8.0 : -1.55 * (1 - rise);
      csShadow(x, y1, px * 11, 0.4);
      csFig('hero', heroEl(), OUTSIDE, x, k < 1 ? y : y1 + (1 - rise) * px * 9, px, { rot: rot, flip: !look, bare: s < 7.6 });
      csDust(x1 + 40, y1, s - hit, 190, [150, 124, 170]);
      csBurst(x1 + 40, y1, s - hit, 16, 820, 300, 200, 1, [190, 160, 200], 6);
      // The staff follows him out a moment later
      const sk = csRange(s, 2.9, 3.6), lie = s < 7.6;
      if (sk > 0 && lie) {
        const sx = csLerp(csW / 2, x1 + 150, sk), sy = csLerp(gy, y1 + 12, sk) - Math.sin(sk * Math.PI) * 130;
        csCtx.save(); csCtx.translate(sx, sy); csCtx.rotate(1.5 + (1 - sk) * 9);
        csCtx.fillStyle = '#8a5a2c'; csCtx.fillRect(-px * 0.5, -px * 14, px, px * 28);
        csCtx.fillStyle = '#f2ccff'; csCtx.fillRect(-px, -px * 16, px * 2, px * 2);
        csCtx.restore();
      }
      if (!lie) csBurst(x, y1 - px * 18, s - 7.6, 26, 860, 330, 60, 1.2, csHex(getElemPal(heroEl())[2]), 5);
      if (!lie) csGlow(x, y1 - px * 18, 210, csHex(getElemPal(heroEl())[0]), 0.4);
    }
    csDrift(24, 9, 0, gy - 240, csW, 420, 6, -20, [255, 190, 110], 4, 0.7);
  }

  const SCENES = [
    { d: 11.5, draw: drawGates, snd: 'throne_1', fadeIn: 1.2, caps: [
      [0.06, 0.48, 'He followed the crowd through the gates of the great castle at the heart of The Veil.'],
      [0.53, 0.96, 'Everyone here was a competitor.  Not one of them remembered choosing to arrive.'] ] },
    { d: 11, draw: drawHallScene, snd: 'throne_2', caps: [
      [0.06, 0.47, 'Inside, the hall stretched into darkness.  Stone walls.  Cold torchlight.  Silence.'],
      [0.52, 0.96, 'Row upon row of wizards, every element represented.  All of them waiting for the same thing.'] ] },
    { d: 13.5, draw: drawThroneScene, snd: 'throne_3', caps: [
      [0.05, 0.35, 'At the far end, on a throne carved from shadow, sat the one who owned this world.'],
      [0.39, 0.62, 'He had the look of a man who had never lost.  That was not luck.'],
      [0.66, 0.96, 'He built the loop.  He ran the tournament.  He kept both going by design.'] ] },
    { d: 14, draw: drawGatekeepers, snd: 'throne_4', caps: [
      [0.05, 0.48, 'Eight elements.  Eight gatekeepers.  Eight chances to prove you belonged here.'],
      [0.56, 0.95, 'They were not obstacles.  They were the whole point.'] ] },
    { d: 9.5, draw: drawDismissal, snd: 'throne_5', caps: [
      [0.05, 0.46, 'The rules were announced once, without ceremony, without mercy.'],
      [0.52, 0.96, 'Return with three badges.  Only then may you stand before the throne.'] ] },
    { d: 10.5, draw: drawThrownOut, snd: 'throne_6', fadeOut: 1, caps: [
      [0.10, 0.48, 'Our wizard had barely gotten a look at the place before he was removed.'],
      [0.54, 0.93, 'He had not yet earned his right to enter.  That was about to change.'] ] },
  ];

  window.playThroneRoomCutscene = function (onComplete) {
    csPlay(SCENES, onComplete);
  };
})();
