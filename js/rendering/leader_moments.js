// ===== leader_moments.js =====
// A short scene after a gym leader is beaten, before the rewards. Nobody in The Veil knows that the
// day repeats, but each leader has half noticed something. Every leader has three, each shown once:
//   1  the first win over them
//   2  the next win, in a later run: they nearly remember you
//   3  the first win after the staff has been planted (new game plus), when they do remember
// Each scene has one cut inside it, from the leader to the thing they are talking about.
// Player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const NIGHT = { id: 'lmnight', shade: [20, 12, 48], k: 0.3, rim: [214, 180, 255], side: 1 };
  const DAY   = { id: 'lmday',   shade: [70, 40, 70], k: 0.1, rim: [255, 236, 186], side: 1 };
  const FORGE = { id: 'lmforge', shade: [44, 12, 18], k: 0.26, rim: [255, 170, 80], side: 1 };

  function heroEl() { return playerElement || 'Water'; }
  function floorY() { return csH * (csTall ? 0.62 : 0.7); }
  function size() { return csTall ? 6 : 6.6; }
  function apart() { return csTall ? 128 : 190; }

  // Moves the camera to (x, y), a little above the middle so the caption has room
  function lookAt(x, y, zoom, shake) { csCam(x - csW / 2, y - csH / 2 + csH * 0.08 / zoom, zoom, 0, shake); }

  // Two figures after the fight. The leader gets up during the first half second.
  function leader(el, look, x, y, px, s) {
    const up = csOut(csRange(s, 0.1, 0.9));
    csShadow(x, y, px * 11, 0.45);
    csFig('guard', el, look, x, y + (1 - up) * px * 2, px, { rot: (1 - up) * 0.16 });
    csDust(x, y, s + 0.25, 120, [150, 130, 160]);
  }
  function hero(look, x, y, px) {
    csShadow(x, y, px * 11, 0.45);
    csFig('hero', heroEl(), look, x, y, px, {});
    csGlow(x - px * 9, y - px * 30, 90, [226, 160, 255], 0.6);
  }
  function ground(key, gy, top, low, seed) {
    csArt(key, -csW * 0.3, gy - 10, csW * 1.6, csH * 0.7, (g, w, h) => {
      const m = g.createLinearGradient(0, 0, 0, h * 0.7);
      m.addColorStop(0, csRgb(top, 1)); m.addColorStop(1, csRgb(low, 1));
      g.fillStyle = m; g.fillRect(0, 0, w, h);
      for (let i = 0; i < 150; i++) {
        const v = Math.pow(csHash(i + seed), 1.5), sz = 3 + v * 16;
        g.fillStyle = csRgb(csMix(top, low, csHash(i + seed + 40)), 0.7);
        g.fillRect(csHash(i + seed + 80) * w, 4 + v * h * 0.8, sz * 3, sz * 0.5);
      }
    });
  }

  // ── Fire: the wall of tally marks ───────────────────────────────────────────
  // Marks are counted from the top left, in fives. Returns where mark number i is.
  function markAt(i, gy) {
    const group = Math.floor(i / 5), row = Math.floor(group / 11);
    return { x: csW / 2 - 330 + (group % 11) * 60 + (i % 5) * 9, y: gy - 400 + row * 44 };
  }
  function mark(g, x, y, i, k, a) {
    g.strokeStyle = csRgb([236, 226, 214], a); g.lineWidth = 3; g.lineCap = 'round';
    g.beginPath();
    if (i % 5 === 4) { g.moveTo(x - 42, y + 22); g.lineTo(csLerp(x - 42, x + 1, k), csLerp(y + 22, y + 4, k)); }
    else { const lean = (csHash(i) - 0.5) * 5; g.moveTo(x, y); g.lineTo(csLerp(x, x + lean, k), csLerp(y, y + 27, k)); }
    g.stroke(); g.lineCap = 'butt';
  }
  function forge(gy, marks) {
    csFill([[0, '#12060c'], [0.6, '#3a1218'], [1, '#0c0408']]);
    csDepth(1);
    csArt('lmwall', csW / 2 - 700, gy - 620, 1400, 622, (g, w, h) => {
      csBricks(g, 0, 0, w, h, 26, [92, 52, 54], 21);
      const m = g.createLinearGradient(0, 0, 0, h);
      m.addColorStop(0, 'rgba(12,3,8,0.85)'); m.addColorStop(0.4, 'rgba(12,3,8,0.2)'); m.addColorStop(1, 'rgba(12,3,8,0.45)');
      g.fillStyle = m; g.fillRect(0, 0, w, h);
      if (!marks) {   // wiped clean, not very well
        for (let i = 0; i < 26; i++) { g.fillStyle = 'rgba(226,214,204,0.045)'; g.fillRect(w / 2 - 350 + csHash(i) * 480, h - 410 + csHash(i + 50) * 250, 120 + csHash(i + 9) * 120, 22); }
      }
    });
    for (let i = 0; i < marks; i++) { const p = markAt(i, gy); mark(csCtx, p.x, p.y, i, 1, 0.5 + 0.35 * csHash(i + 3)); }
    ground('lmforge', gy, [96, 48, 44], [20, 8, 14], 5);
    [-1, 1].forEach(sd => {
      const x = csW / 2 + sd * Math.min(csW * 0.44, 470), f = 0.85 + 0.15 * Math.sin(csSec * 9 + sd);
      csGlow(x, gy - 90, 380, [255, 120, 40], 0.55 * f);
      csCtx.fillStyle = '#241016'; csCtx.fillRect(x - 7, gy - 74, 14, 78); csCtx.fillRect(x - 34, gy - 84, 68, 16);
      [[26, 74, [255, 110, 36]], [17, 50, [255, 180, 70]], [8, 28, [255, 244, 200]]].forEach((q, n) => {
        csCtx.fillStyle = csRgb(q[2], 0.95);
        csCtx.beginPath(); csCtx.moveTo(x - q[0], gy - 84); csCtx.quadraticCurveTo(x - q[0], gy - 84 - q[1] * 0.6, x + Math.sin(csSec * 7 + n) * 6, gy - 84 - q[1] * f);
        csCtx.quadraticCurveTo(x + q[0], gy - 84 - q[1] * 0.6, x + q[0], gy - 84); csCtx.closePath(); csCtx.fill();
      });
    });
  }
  function embers() { csDrift(34, 12, 0, csH * 0.05, csW, csH * 0.8, 6, -60, [255, 170, 80], 4, 0.9); }
  // An arm reaching from the leader's sleeve to (hx, hy), with a piece of chalk
  function chalkArm(x, y, px, hx, hy) {
    const sx = x - px * 6, sy = y - px * 13;
    for (let i = 0; i <= 8; i++) {
      csCtx.fillStyle = i > 6 ? '#e0b48e' : (i % 2 ? '#8e2a1c' : '#b43c22');
      csCtx.fillRect(csLerp(sx, hx, i / 8) - px * 1.1, csLerp(sy, hy, i / 8) - px * 1.1, px * 2.2, px * 2.2);
    }
    csCtx.fillStyle = '#f6efe6'; csCtx.fillRect(hx - px * 1.6, hy - px * 2.2, px * 0.9, px * 2);
  }

  // What Ignis stands on to reach
  function ladder(x, y, gy) {
    const foot = gy + 26;
    [-1, 1].forEach(sd => { csCtx.fillStyle = sd < 0 ? '#7a4e2c' : '#96643a'; csCtx.fillRect(x + sd * 34 - 5, y - 10, 10, foot - y + 10); });
    for (let ry = y; ry < foot - 10; ry += 30) { csCtx.fillStyle = '#a8744a'; csCtx.fillRect(x - 38, ry, 76, 8); csCtx.fillStyle = 'rgba(40,14,8,0.4)'; csCtx.fillRect(x - 38, ry + 8, 76, 4); }
  }

  const LOSSES = 263;
  function drawFire1(t, s) {
    const gy = floorY(), px = size(), cut = 3.7, y = gy + 40;
    if (s < cut) csCam(0, 0, csLerp(1.04, 1.1, s / cut), 0, 9 * Math.exp(-s * 4));
    // Along the marks, then back until they fill the wall
    else { const k = csInOut(csRange(s, cut, 9)); lookAt(csLerp(csW / 2 - 210, csW / 2, k), csLerp(gy - 340, gy - 262, k), csLerp(2.2, csTall ? 0.98 : 1.3, k), 0); }
    forge(gy, LOSSES);
    if (s < cut) { hero(FORGE, csW / 2 - apart(), y + 34, px); leader('Fire', FORGE, csW / 2 + apart(), y, px, s); }
    embers();
  }
  function drawFire2(t, s) {
    const gy = floorY(), px = size(), cut = 4.75, y = gy + 40, p = markAt(LOSSES, gy);
    if (s < cut) csCam(0, 0, csLerp(1.04, 1.12, s / cut), 0, 9 * Math.exp(-s * 4));
    else lookAt(p.x + 30, p.y + 50, csLerp(1.9, 2.15, csInOut(csRange(s, cut, 10))), 0);
    forge(gy, LOSSES);
    if (s < cut) { hero(FORGE, csW / 2 - apart(), y + 34, px); leader('Fire', FORGE, csW / 2 + apart(), y, px, s); }
    else {
      // Up at the wall. The chalk stops above the empty place.
      const lx = p.x + 104, ly = p.y + 170, reach = csInOut(csRange(s, cut + 0.3, cut + 1.7)), draw = csRange(s, 8.7, 9.1);
      ladder(lx, ly, gy);
      csFig('guard', 'Fire', FORGE, lx, ly, 5.2, {});
      if (draw > 0) mark(csCtx, p.x, p.y, LOSSES, draw, 0.95);
      chalkArm(lx, ly, 5.2, csLerp(p.x + 66, p.x + 7, reach), csLerp(p.y + 118, p.y + 10 + 27 * draw, reach));
    }
    embers();
  }
  function drawFire3(t, s) {
    const gy = floorY(), px = size(), cut = 3.7, y = gy + 40, mx = csW / 2, my = gy - 290;
    if (s < cut) csCam(0, 0, csLerp(1.04, 1.1, s / cut), 0, 9 * Math.exp(-s * 4));
    else { const k = csInOut(csRange(s, 7.9, 10.6)); lookAt(csLerp(mx + 34, mx, k), csLerp(my + 50, my + 110, k), csLerp(2, csTall ? 1.05 : 1.3, k), 0); }
    forge(gy, 0);
    if (s < cut) { hero(FORGE, csW / 2 - apart(), y + 34, px); leader('Fire', FORGE, csW / 2 + apart(), y, px, s); }
    else {
      const draw = csRange(s, 6.4, 7.1), back = csInOut(csRange(s, 7.5, 8.3)), lx = mx + 112, ly = my + 176;
      if (draw > 0) { csGlow(mx, my + 14, 90, [255, 220, 170], 0.45 * draw); mark(csCtx, mx, my, 0, draw, 1); }
      ladder(lx, ly, gy);
      csFig('guard', 'Fire', FORGE, lx, ly, 5.2, {});
      chalkArm(lx, ly, 5.2, csLerp(mx + 7, mx + 74, back), csLerp(my + 10 + 27 * draw, my + 140, back));
    }
    embers();
  }

  // ── Lightning: the bell tower ───────────────────────────────────────────────
  function tower(gy, day, swing) {
    const sky = [[[8, 8, 40], [92, 140, 214]], [[36, 24, 92], [170, 196, 232]], [[92, 60, 130], [255, 214, 160]], [[24, 14, 50], [190, 140, 130]]];
    csFill([0, 0.4, 0.72, 1].map((at, i) => [at, csRgb(csMix(sky[i][0], sky[i][1], day), 1)]));
    csDepth(0.15);
    if (day < 1) { csStars(90, csH * 0.5, 0.8); csDial(csW / 2, gy - 270, Math.min(csW * 0.44, 290), [226, 200, 255], 0.3, csSec * 0.1); }
    else {
      csGlow(csW * (csTall ? 0.14 : 0.32), gy - 130, csH * 0.75, [255, 232, 160], 0.95);
      csCtx.fillStyle = '#fff6d6'; csCtx.beginPath(); csCtx.arc(csW * (csTall ? 0.14 : 0.32), gy - 120, csTall ? 40 : 54, 0, Math.PI * 2); csCtx.fill();
    }
    csDepth(0.4);
    for (let i = 0; i < 7; i++) csCloud(csFrac(csHash(i + 3) + csSec * 0.012) * csW * 1.5 - csW * 0.25, gy - 60 + (i % 3) * 34, 460, day ? [255, 236, 214] : [74, 62, 128], 0.42);
    csDepth(1);
    if (!day) {
      // A flash every few seconds, and the bolt that made it
      const f = csFrac(csSec / 2.7), n = Math.floor(csSec / 2.7), a = f < 0.09 ? 1 - f / 0.09 : 0;
      if (a > 0) bolt(csW * (0.12 + 0.76 * csHash(n + 4)), -20, gy - 40, n * 9, a * 0.8);
    }
    // The bell in its stone arch
    const bx = csW / 2, bh = 330, stone = day ? [150, 130, 132] : [84, 76, 118];
    csArt('lmarch' + day, bx - 160, gy - bh - 60, 320, bh + 62, (g, w, h) => {
      [-1, 1].forEach(sd => { csBricks(g, w / 2 + sd * 112 - 24, 90, 48, h - 90, 20, stone, 31 + sd); });
      csBricks(g, w / 2 - 150, 52, 300, 44, 22, stone, 35);
      g.fillStyle = csRgb(csMix(stone, [30, 10, 40], 0.5), 1); g.beginPath(); g.moveTo(w / 2 - 160, 54); g.lineTo(w / 2, 0); g.lineTo(w / 2 + 160, 54); g.closePath(); g.fill();
      g.fillStyle = '#4a3424'; g.fillRect(w / 2 - 92, 104, 184, 12);
    });
    const ctx = csCtx;
    ctx.save(); ctx.translate(bx, gy - bh + 50); ctx.rotate(swing);
    const m = ctx.createLinearGradient(-62, 0, 62, 0);
    m.addColorStop(0, '#5c3a1c'); m.addColorStop(0.35, '#f2c468'); m.addColorStop(1, '#6a4420');
    ctx.fillStyle = '#4a3424'; ctx.fillRect(-7, -4, 14, 26);
    ctx.fillStyle = '#3a2412'; ctx.beginPath(); ctx.arc(-swing * 90, 132, 12, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = m; ctx.beginPath(); ctx.moveTo(-24, 20); ctx.quadraticCurveTo(-40, 90, -64, 126); ctx.lineTo(64, 126); ctx.quadraticCurveTo(40, 90, 24, 20); ctx.closePath(); ctx.fill();
    ctx.fillStyle = 'rgba(60,30,10,0.45)'; ctx.fillRect(-56, 106, 112, 5); ctx.fillRect(-32, 44, 64, 4);
    ctx.restore();
    ground('lmtower' + day, gy, day ? [176, 150, 140] : [84, 76, 116], day ? [84, 64, 78] : [16, 12, 36], 15);
  }
  function bolt(x, y0, y1, seed, a) {
    [[9, 0.35], [3, 1]].forEach(l => {
      csCtx.strokeStyle = csRgb(l[0] > 5 ? [255, 222, 90] : [255, 252, 226], a * l[1]); csCtx.lineWidth = l[0];
      csCtx.beginPath(); csCtx.moveTo(x + (csHash(seed) - 0.5) * 120, y0);
      for (let i = 1; i <= 8; i++) csCtx.lineTo(x + (i === 8 ? 0 : (csHash(seed + i) - 0.5) * 60), csLerp(y0, y1, i / 8));
      csCtx.stroke();
    });
    csGlow(x, y1, 170, [255, 232, 140], 0.7 * a);
  }
  function drawLightning1(t, s) {
    const gy = floorY(), px = size(), cut = 5.8, y = gy + 40;
    if (s < cut) csCam(0, 0, csLerp(1.02, 1.1, s / cut), 0, 9 * Math.exp(-s * 4));
    else lookAt(csW / 2, gy - 215, csLerp(1.75, 2, csInOut(csRange(s, cut, 10.4))), 0);
    tower(gy, 0, s < cut ? 0 : 0.2 * Math.sin((s - cut) * 3));
    if (s < cut) { hero(NIGHT, csW / 2 - apart(), y + 34, px); leader('Lightning', NIGHT, csW / 2 + apart(), y, px, s); }
  }
  function drawLightning2(t, s) {
    const gy = floorY(), px = size(), cut = 6.1, hit = 6.9, y = gy + 40, hx = csW / 2 - apart() + 60;
    if (s < cut) csCam(0, 0, csLerp(1.02, 1.1, s / cut), 0, 9 * Math.exp(-s * 4));
    else lookAt(hx - 20, gy - 40, 1.6, s > hit ? 12 * Math.exp(-(s - hit) * 4) : 0);
    tower(gy, 0, 0);
    if (s < cut) { hero(NIGHT, hx - 60, y + 34, px); leader('Lightning', NIGHT, csW / 2 + apart(), y, px, s); return; }
    // The same step, and the bolt that would have landed
    const k = csOut(csRange(s, hit - 0.45, hit - 0.1)), foot = y + 34;
    if (s > hit) {
      csCtx.fillStyle = 'rgba(14,8,20,0.75)'; csCtx.beginPath(); csCtx.ellipse(hx + 40, foot, 56, 11, 0, 0, Math.PI * 2); csCtx.fill();
      csGlow(hx + 40, foot, 100, [255, 200, 90], 0.7 * Math.exp(-(s - hit) * 1.2));
      csBurst(hx + 40, foot - 8, s - hit, 30, 77, 380, 420, 1.1, [255, 236, 150], 5);
      csDrift(8, 71, hx + 10, foot - 130, 60, 130, 0, -40, [190, 180, 210], 5, 0.6);
    }
    hero(NIGHT, csLerp(hx + 40, hx - 80, k), foot - Math.sin(k * Math.PI) * 26, px);
    if (s > hit && s < hit + 0.3) bolt(hx + 40, gy - 520, foot, 5, 1 - (s - hit) / 0.3);
  }
  function drawLightning3(t, s) {
    const gy = floorY(), px = size(), cut = 3.5, y = gy + 40;
    if (s < cut) csCam(0, 0, csLerp(1.02, 1.08, s / cut), 0, 9 * Math.exp(-s * 4));
    else csCam(csTall ? -30 : -90, -40, csLerp(1.35, 1.2, csInOut(csRange(s, cut, 8))), 0, 0);
    tower(gy, 1, 0);
    if (s < cut) { hero(DAY, csW / 2 - apart(), y + 34, px); leader('Lightning', DAY, csW / 2 + apart(), y, px, s); }
    else {
      // Waiting for the sun on a bench, with room for one more
      const x = csW / 2 + 10, f = y + 16;
      csShadow(x + 40, f, 130, 0.35);
      csCtx.fillStyle = '#6e4a2e'; csCtx.fillRect(x - 62, f - 92, 9, 92); csCtx.fillRect(x + 134, f - 92, 9, 92);
      csCtx.fillStyle = '#9a6a42'; csCtx.fillRect(x - 72, f - 92, 224, 15); csCtx.fillRect(x - 72, f - 68, 224, 15);
      csFig('guard', 'Lightning', DAY, x - 6, f - 24 + Math.sin(csSec * 1.6) * 2, px, {});
      csCtx.fillStyle = '#b98352'; csCtx.fillRect(x - 78, f - 34, 236, 14);
      csCtx.fillStyle = '#7c5434'; csCtx.fillRect(x - 78, f - 20, 236, 5); csCtx.fillRect(x - 66, f - 16, 11, 22); csCtx.fillRect(x + 134, f - 16, 11, 22);
    }
    for (let i = 0; i < 5; i++) {   // birds
      const bx = csFrac(csHash(i + 60) + csSec * 0.03) * csW * 1.3 - csW * 0.15, by = csH * (0.14 + csHash(i + 70) * 0.16), w = 9 * Math.sin(csSec * 7 + i);
      csCtx.strokeStyle = 'rgba(70,50,80,0.8)'; csCtx.lineWidth = 3;
      csCtx.beginPath(); csCtx.moveTo(bx - 13, by - w); csCtx.lineTo(bx, by); csCtx.lineTo(bx + 13, by - w); csCtx.stroke();
    }
  }

  // ── Nature: the seedling ────────────────────────────────────────────────────
  function grove(gy, day) {
    if (day) csFill([[0, '#7fb4dc'], [0.5, '#d8e6c4'], [0.75, '#ffe7ae'], [1, '#3e6a44']]);
    else csFill([[0, '#070c28'], [0.5, '#15324c'], [0.75, '#1f5550'], [1, '#06141a']]);
    csDepth(0.1);
    if (!day) csStars(80, csH * 0.4, 0.8);
    csGlow(csW / 2, gy - 150, csH * 0.6, day ? [255, 240, 180] : [90, 220, 170], day ? 0.7 : 0.35);
    [[0.35, 26, 330, 0.5], [0.65, 17, 440, 0.2]].forEach((l, n) => {
      csDepth(l[0]);
      csArt('lmpines' + n + day, -csW * 0.25, gy - 520, csW * 1.5, 560, (g, w, h) => {
        for (let i = 0; i < l[1]; i++) {
          const x = (i + csHash(i + n * 40)) / l[1] * w;
          // The nearer row leaves a clearing in the middle
          if (n === 1 && Math.abs(x - w / 2) < Math.min(csW * 0.3, 270)) continue;
          csPine(g, x, h, l[2] * (0.75 + csHash(i + 8) * 0.45), csMix(day ? [54, 112, 76] : [14, 44, 48], day ? [170, 200, 160] : [36, 92, 92], l[3]), day ? [220, 230, 140] : [80, 170, 140]);
        }
      });
    });
    csDepth(1);
    csHaze(gy - 80, 120, day ? [255, 246, 210] : [90, 190, 170], 0.25);
    ground('lmgrove' + day, gy, day ? [110, 158, 88] : [34, 78, 66], day ? [38, 84, 56] : [6, 22, 28], 25);
    csArt('lmtufts' + day, -csW * 0.3, gy - 20, csW * 1.6, 260, (g, w, h) => {
      for (let i = 0; i < 260; i++) {
        const v = csHash(i + 2), x = csHash(i + 400) * w, y = 18 + v * (h - 30), z = 9 + v * 20;
        g.fillStyle = csRgb(csMix(day ? [150, 196, 100] : [66, 140, 104], day ? [70, 126, 72] : [20, 60, 56], csHash(i + 9)), 1);
        g.beginPath(); g.moveTo(x - 3, y); g.lineTo(x + (csHash(i + 1) - 0.5) * 14, y - z); g.lineTo(x + 3, y); g.closePath(); g.fill();
      }
    });
    csDrift(26, 14, 0, gy - 260, csW, 420, 7, -10, day ? [255, 250, 200] : [170, 255, 190], 4, 0.85);
  }
  function leaf(x, y, an, z, col) {
    csCtx.save(); csCtx.translate(x, y); csCtx.rotate(an);
    csCtx.fillStyle = csRgb(col, 1); csCtx.beginPath(); csCtx.moveTo(0, 0); csCtx.quadraticCurveTo(z * 0.5, -z * 0.42, z, 0); csCtx.quadraticCurveTo(z * 0.5, z * 0.34, 0, 0); csCtx.fill();
    csCtx.fillStyle = csRgb(csMix(col, [255, 255, 220], 0.55), 0.8); csCtx.fillRect(z * 0.12, -1, z * 0.66, 1.6);
    csCtx.restore();
  }
  // The pot stands on a stump. lean bends the stem to the right; second: 0..1 the new leaf
  function pot(x, y, lean, second, day) {
    const col = day ? [128, 204, 84] : [110, 214, 130];
    csShadow(x, y + 2, 66, 0.4);
    csArt('lmpot', x - 60, y - 118, 120, 122, (g, w, h) => {
      g.fillStyle = '#5a4030'; g.fillRect(8, 76, 104, 44); g.fillStyle = '#8a6a48'; g.fillRect(4, 68, 112, 14);
      g.fillStyle = 'rgba(0,0,0,0.25)'; for (let i = 0; i < 7; i++) g.fillRect(14 + i * 14, 84, 3, 34);
      const m = g.createLinearGradient(28, 0, 92, 0); m.addColorStop(0, '#8a4a34'); m.addColorStop(0.35, '#d08a5e'); m.addColorStop(1, '#6e3828');
      g.fillStyle = m; g.beginPath(); g.moveTo(30, 18); g.lineTo(90, 18); g.lineTo(80, 70); g.lineTo(40, 70); g.closePath(); g.fill(); g.fillRect(25, 10, 70, 13);
      // Cracks, and moss that has had a long time to grow
      g.strokeStyle = '#43201a'; g.lineWidth = 2; g.beginPath(); g.moveTo(70, 23); g.lineTo(65, 36); g.lineTo(73, 46); g.lineTo(66, 60); g.moveTo(65, 36); g.lineTo(56, 42); g.stroke();
      for (let i = 0; i < 46; i++) { g.fillStyle = csRgb(csMix([74, 122, 66], [130, 164, 84], csHash(i)), 1); const k = csHash(i + 20), z = 3 + csHash(i + 60) * 4; g.fillRect(28 + k * 22 - csHash(i + 40) * 4, 14 + csHash(i + 30) * 52, z, z); }
      g.fillStyle = '#2c1a14'; g.fillRect(31, 10, 58, 5);
    });
    const tx = x + lean * 26, ty = y - 142 + lean * 8;
    csGlow(tx, ty, 80, col, 0.4);
    csCtx.strokeStyle = csRgb(csMix(col, [30, 80, 40], 0.4), 1); csCtx.lineWidth = 4;
    csCtx.beginPath(); csCtx.moveTo(x, y - 107); csCtx.quadraticCurveTo(x, y - 128, tx, ty); csCtx.stroke();
    leaf(tx, ty, -2.5 + lean * 1.5 + Math.sin(csSec * 1.4) * 0.05, 25, col);
    if (second > 0) leaf(tx, ty, -0.6 + Math.sin(csSec * 1.4 + 1) * 0.05, 25 * second, csMix(col, [255, 255, 160], 0.25));
  }
  function drawNature1(t, s) {
    const gy = floorY(), px = size(), cut = 4.45, y = gy + 40, x = csW / 2;
    if (s < cut) csCam(0, 0, csLerp(1.03, 1.1, s / cut), 0, 9 * Math.exp(-s * 4));
    else lookAt(x, y - 60, csLerp(2.1, 2.5, csInOut(csRange(s, cut, 10))), 0);
    grove(gy, 0);
    leader('Nature', NIGHT, x - apart(), y, px, s);
    pot(x, y + 14, 0, 0, 0);
    hero(NIGHT, x + apart() + 20, y + 34, px);
  }
  function drawNature2(t, s) {
    const gy = floorY(), px = size(), cut = 4.15, y = gy + 40, x = csW / 2;
    if (s < cut) csCam(0, 0, csLerp(1.03, 1.1, s / cut), 0, 9 * Math.exp(-s * 4));
    else lookAt(x + 44, y - 112, csLerp(1.9, 2.1, csInOut(csRange(s, cut, 8.8))), 0);
    grove(gy, 0);
    leader('Nature', NIGHT, x - apart(), y, px, s);
    pot(x, y + 14, csInOut(csRange(s, cut + 0.4, 6.8)), 0, 0);
    hero(NIGHT, x + apart() + 20, y + 34, px);
    if (s > cut) csDrift(12, 91, x + 10, y - 190, 100, 90, -14, -6, [236, 190, 255], 3, 0.9);
  }
  function drawNature3(t, s) {
    const gy = floorY(), px = size(), cut = 2.9, y = gy + 40, x = csW / 2;
    if (s < cut) csCam(0, 0, csLerp(1.03, 1.1, s / cut), 0, 9 * Math.exp(-s * 4));
    else { const k = csInOut(csRange(s, 5.2, 8.6)); lookAt(x, csLerp(y - 96, y - 80, k), csLerp(2.7, csTall ? 1.2 : 1.35, k), 0); }
    grove(gy, 1);
    leader('Nature', DAY, x - apart(), y - Math.abs(Math.sin(csSec * 7)) * 12 * csRange(s, 0.9, 1.1), px, s);
    pot(x, y + 14, 0, 0.82 + 0.18 * csOut(csRange(s, cut, cut + 1.4)), 1);
    hero(DAY, x + apart() + 20, y + 34, px);
    if (s > cut) csBurst(x, y - 128, s - cut, 16, 33, 150, 30, 2, [255, 250, 190], 3);
  }

  // ── Air: the edge of the world ──────────────────────────────────────────────
  function edge(gy, day) {
    const sky = [[[10, 10, 52], [84, 140, 220]], [[48, 34, 112], [160, 202, 240]], [[124, 84, 160], [255, 226, 190]], [[60, 40, 96], [214, 220, 236]]];
    csFill([0, 0.4, 0.7, 1].map((at, i) => [at, csRgb(csMix(sky[i][0], sky[i][1], day), 1)]));
    csDepth(0.08);
    if (!day) { csStars(120, csH * 0.6, 1); csDial(csW * 0.5, gy - 250, Math.min(csW * 0.46, 300), [226, 206, 255], 0.34, csSec * 0.1); }
    else csGlow(csW * 0.6, gy - 30, csH * 0.8, [255, 238, 190], 0.9);
    csDepth(0.3);
    for (let i = 0; i < 9; i++) csCloud(csFrac(csHash(i + 23) + csSec * 0.01) * csW * 1.5 - csW * 0.25, gy - 30 + (i % 3) * 40, 520, day ? [255, 250, 244] : [150, 130, 200], 0.4);
    csDepth(0.6);
    for (let i = 0; i < 8; i++) csCloud(csFrac(csHash(i + 43) + csSec * 0.018) * csW * 1.6 - csW * 0.3, gy + 70 + (i % 3) * 60, 640, day ? [255, 255, 255] : [188, 170, 228], 0.45);
    csDepth(1);
    // A tongue of rock with nothing under it
    csArt('lmrock' + day, csW / 2 - 400, gy - 14, 800, csH - gy + 160, (g, w, h) => {
      const top = day ? [150, 160, 150] : [104, 96, 146], low = day ? [74, 74, 96] : [28, 20, 58];
      const m = g.createLinearGradient(0, 0, 0, h); m.addColorStop(0, csRgb(top, 1)); m.addColorStop(0.5, csRgb(low, 1)); m.addColorStop(1, csRgb(csMix(low, [0, 0, 0], 0.4), 1));
      g.fillStyle = m; g.beginPath(); g.moveTo(0, 14);
      for (let i = 0; i <= 20; i++) g.lineTo(w * i / 20, 8 + csHash(i + 7) * 7);
      for (let i = 0; i <= 14; i++) g.lineTo(w * (1 - i / 14 * 0.5) - csHash(i) * 26, 40 + (h - 40) * i / 14);
      for (let i = 14; i >= 0; i--) g.lineTo(w * i / 14 * 0.42 + csHash(i + 30) * 26, 40 + (h - 40) * (0.2 + 0.8 * i / 14));
      g.closePath(); g.fill();
      for (let i = 0; i < 90; i++) { g.fillStyle = csRgb(csMix(top, i % 2 ? [255, 255, 255] : low, 0.3), 0.6); g.fillRect(50 + csHash(i + 3) * (w - 100), 16 + csHash(i + 90) * 100, 10 + csHash(i) * 26, 4); }
    });
  }
  function gusts(day) {
    for (let i = 0; i < 9; i++) {
      const k = csFrac(csSec * (0.16 + csHash(i) * 0.12) + csHash(i + 20)), x = csLerp(-csW * 0.3, csW * 1.2, k), y = csH * (0.12 + csHash(i + 5) * 0.62);
      csCtx.strokeStyle = csRgb([240, 250, 255], (day ? 0.55 : 0.32) * Math.sin(k * Math.PI)); csCtx.lineWidth = 2.5;
      csCtx.beginPath(); csCtx.moveTo(x, y); csCtx.quadraticCurveTo(x + 80, y - 16, x + 170, y + Math.sin(csSec + i) * 8); csCtx.stroke();
    }
  }
  // A signpost whose arms all point the same way: back. The words can only be read from near by.
  function signpost(x, y, near) {
    csShadow(x, y, 40, 0.4);
    csCtx.fillStyle = '#5c4230'; csCtx.fillRect(x - 7, y - 190, 14, 192);
    csCtx.fillStyle = '#8e6a48'; csCtx.fillRect(x - 7, y - 190, 4, 192);
    ['BACK', 'BACK', 'ALSO BACK'].forEach((word, i) => {
      const cy = y - 168 + i * 42, l = 118 - (i % 2) * 14;
      csCtx.save(); csCtx.translate(x, cy); csCtx.rotate([-0.05, 0.04, -0.02][i]);
      csCtx.fillStyle = '#b08a5e'; csCtx.beginPath(); csCtx.moveTo(-l, 0); csCtx.lineTo(-l + 20, -16); csCtx.lineTo(24, -16); csCtx.lineTo(24, 16); csCtx.lineTo(-l + 20, 16); csCtx.closePath(); csCtx.fill();
      csCtx.fillStyle = 'rgba(60,34,20,0.35)'; csCtx.fillRect(-l + 20, 12, l + 4, 4);
      csCtx.font = "bold 15px 'Cinzel', serif"; csCtx.textAlign = 'center'; csCtx.textBaseline = 'middle'; csCtx.fillStyle = '#3a2216';
      if (near) csCtx.fillText(word, -l / 2 + 18, 0);
      csCtx.restore();
    });
  }
  function drawAir1(t, s) {
    const gy = floorY(), px = size(), cut = 7.6, y = gy + 40, x = csW / 2;
    if (s < cut) csCam(0, 0, csLerp(1.02, 1.12, s / cut), 0, 9 * Math.exp(-s * 4));
    else lookAt(x - 44, y - 100, csLerp(2.1, 2.3, csInOut(csRange(s, cut, 11.4))), 0);
    edge(gy, 0);
    signpost(x, y - 14, s > cut);
    hero(NIGHT, x - apart() - 10, y + 34, px); leader('Air', NIGHT, x + apart(), y, px, s);
    gusts(0);
  }
  // The castle from here, close enough to see one window
  function window2(gy, s, shut) {
    const cs = csTall ? 1.5 : 1.7, base = gy + 210, wy = base - 262 * cs, x = csW / 2;
    csFill([[0, '#0a0a34'], [0.5, '#30225e'], [1, '#6a3a70']]);
    csDepth(0.1); csStars(110, csH * 0.8, 0.9);
    csDepth(1);
    csCastle(x, base, cs, 0);
    const lit = 1 - shut;
    csGlow(x, wy - 16 * cs, 110 * cs, [150, 110, 255], 0.7 * lit);
    csCtx.fillStyle = csRgb(csMix([20, 12, 34], [206, 180, 255], lit), 1);
    csArchPath(csCtx, x, wy + 8 * cs, 36 * cs, 68 * cs); csCtx.fill();
    csFig('dark', '', { id: 'window', shade: [14, 8, 34], k: 0.72, rim: [150, 120, 220], side: 1 }, x, wy + 12 * cs, 1.45 * cs, {});
    // Two shutters
    csCtx.fillStyle = '#3c2818';
    [-1, 1].forEach(sd => { const w = 19 * cs * shut; csCtx.fillRect(sd < 0 ? x - 19 * cs : x + 19 * cs - w, wy - 60 * cs, w, 69 * cs); });
    csCtx.fillStyle = '#2a2440'; csCtx.fillRect(x - 24 * cs, wy + 7 * cs, 48 * cs, 14 * cs);
    if (shut > 0.98) { csCtx.fillStyle = 'rgba(190,150,255,0.7)'; csCtx.fillRect(x - 1, wy - 58 * cs, 2, 65 * cs); }
  }
  function drawAir2(t, s) {
    const gy = floorY(), px = size(), cut = 4.55, y = gy + 40, x = csW / 2;
    // The castle is painted under the first picture too, so its art is ready at the cut
    if (s > cut || s < 0.3) {
      const cs = csTall ? 1.5 : 1.7;
      lookAt(x, gy + 210 - 280 * cs, csLerp(1.15, 1.7, csInOut(csRange(s, cut, 9.4))), 0);
      window2(gy, s, csOut(csRange(s, 6.7, 6.95)));
      if (s > cut) return;
    }
    csCam(0, 0, csLerp(1.02, 1.12, s / cut), 0, 9 * Math.exp(-s * 4));
    edge(gy, 0);
    hero(NIGHT, x - apart() - 10, y + 34, px); leader('Air', NIGHT, x + apart(), y, px, s);
    gusts(0);
  }
  function drawAir3(t, s) {
    const gy = floorY(), px = size(), cut = 7.2, y = gy + 40, x = csW / 2;
    if (s < cut) csCam(0, 0, csLerp(1.02, 1.12, s / cut), 0, 9 * Math.exp(-s * 4));
    else csCam(csTall ? 0 : 30, -40, csLerp(1.02, 1.12, csInOut(csRange(s, cut, 11.4))), 0, 0);
    edge(gy, 1);
    hero(DAY, x - apart() - 10, y + 34, px);
    if (s < cut) leader('Air', DAY, x + apart(), y, px, s);
    else {
      // Already a long way out over the clouds
      const k = csOut(csRange(s, cut - 1.2, 11.4)), z = csLerp(4.4, 0.8, k), fx = csLerp(x + 40, x + (csTall ? 150 : 330), k), fy = csLerp(gy - 30, gy - 330, k) + Math.sin(csSec * 3) * 8 * (1 - k);
      for (let i = 1; i < 16; i++) { const b = Math.max(0, k - i * 0.022); csGlow(csLerp(x + 40, x + (csTall ? 150 : 330), b), csLerp(gy - 30, gy - 330, b) - z * 12, 22 * (1 - i / 18), [255, 255, 255], 0.5 * (1 - i / 16)); }
      csFig('guard', 'Air', DAY, fx, fy, z, { rot: 0.35 });
      csDust(x + apart(), y, s - cut + 0.1, 160, [230, 236, 240]);
    }
    gusts(1);
  }

  const MOMENTS = {
    Fire: [
      { d: 12.8, draw: drawFire1, snd: 'fire_1', caps: [
        [0.051, 0.289, '“Well.  That has never happened before.”'],
        [0.293, 0.703, 'Behind Ignis was a wall of tally marks, one for every loss.'],
        [0.707, 0.991, 'It was all the same handwriting.'] ] },
      { d: 10, draw: drawFire2, snd: 'fire_2', caps: [
        [0.055, 0.240, '“You again.”'],
        [0.245, 0.480, '“Why did I say again?”'],
        [0.485, 0.995, 'Ignis reached for the chalk, and found it already in hand.'] ] },
      { d: 12.4, draw: drawFire3, snd: 'fire_3', caps: [
        [0.044, 0.298, '“You have beaten me before.  I remember it!”'],
        [0.302, 0.645, 'Ignis had wiped the wall clean, and drew a single mark.'],
        [0.649, 0.986, 'Nobody had ever been so proud of losing.'] ] },
    ],
    Lightning: [
      { d: 10.4, draw: drawLightning1, snd: 'lightning_1', caps: [
        [0.053, 0.250, '“You want to ask about the bell.”'],
        [0.255, 0.558, 'You had been about to ask about the bell.'],
        [0.562, 0.981, '“It rings for morning.  I have never actually seen one.”'] ] },
      { d: 9.6, draw: drawLightning2, snd: 'lightning_2', caps: [
        [0.057, 0.281, '“You always step to the left.”'],
        [0.286, 0.646, 'As far as Volta knew, you had never met.'],
        [0.651, 0.977, 'You had stepped to the left.'] ] },
      { d: 8, draw: drawLightning3, snd: 'lightning_3', caps: [
        [0.069, 0.438, '“So that is morning.  It is very bright.”'],
        [0.444, 0.994, 'Volta had been early for every one since.'] ] },
    ],
    Nature: [
      { d: 10, draw: drawNature1, snd: 'nature_1', caps: [
        [0.055, 0.460, '“I planted this the day I came here.  Any day now.”'],
        [0.465, 0.995, 'It was a very small seedling.  It was a very old pot.'] ] },
      { d: 8.8, draw: drawNature2, snd: 'nature_2', caps: [
        [0.062, 0.489, '“I dreamed that it grew.  You were there, holding that.”'],
        [0.494, 0.980, 'The seedling was leaning towards your staff.'] ] },
      { d: 8.8, draw: drawNature3, snd: 'nature_3', caps: [
        [0.062, 0.352, '“Look!  A second leaf!”'],
        [0.358, 0.986, 'It was the best news anyone in the Veil had heard in years.'] ] },
    ],
    Air: [
      { d: 11.4, draw: drawAir1, snd: 'air_1', caps: [
        [0.048, 0.430, '“I flew to the edge of the world once, to see what was past it.'],
        [0.434, 0.675, 'I landed right here.”'],
        [0.680, 0.996, 'You had been hoping for directions.'] ] },
      { d: 9.4, draw: drawAir2, snd: 'air_2', caps: [
        [0.059, 0.500, '“The wind keeps saying your name.  I never told it.”'],
        [0.505, 0.983, 'High in the castle, someone closed a window.'] ] },
      { d: 11.4, draw: drawAir3, snd: 'air_3', caps: [
        [0.048, 0.412, '“I went past the edge yesterday.  It keeps going!”'],
        [0.417, 0.632, 'You asked what was out there.'],
        [0.636, 0.956, 'Zephyr had already left to look.'] ] },
    ],
  };

  // Which of a leader's scenes comes next: 0, 1 or 2, or -1 when there is nothing new to see
  function nextMoment(el) {
    if (!MOMENTS[el]) return -1;
    const seen = (getMeta().leaderMoments || {})[el] || 0;
    if (isNewGamePlus()) return seen < 3 ? 2 : -1;
    return seen < 2 ? seen : -1;
  }

  // Shows the next scene of the leader who was just beaten, then calls onDone. Without one, calls it at once.
  window.playLeaderMoment = function (el, onDone) {
    const i = sandboxMode ? -1 : nextMoment(el);
    if (i < 0) { onDone(); return; }
    const meta = getMeta();
    if (!meta.leaderMoments) meta.leaderMoments = {};
    meta.leaderMoments[el] = i + 1;
    saveMeta();
    // The loot screen has no music of its own, so bring the battle's back
    const music = _smartCurrentKey;
    csPlay([MOMENTS[el][i]], () => {
      onDone();
      if (music && !_smartCurrentKey) musicPlaySmart(music);
    });
  };
  // For looking at one scene on its own
  window.playLeaderScene = function (el, i, onDone) { csPlay([MOMENTS[el][i]], onDone); };
})();
