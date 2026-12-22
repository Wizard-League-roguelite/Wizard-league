// ===== cutscene.js =====
// Opening cinematic, played on the first run of a new save.
// The Mirewood → the doorway → the reflection → the fall → the Veil → the staff → title → the road ahead.
// Captions only say what the player can see. What it means is left for them to work out.
// Player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const HERO = 'Water'; // blue robes, as on the lobby map before an element is chosen

  const NIGHT  = { id: 'night',  shade: [16, 18, 48], k: 0.42, rim: [176, 188, 255], side: 1 };
  const PORTAL = { id: 'portal', shade: [26, 10, 58], k: 0.5,  rim: [220, 150, 255], side: 1 };
  const FALL   = { id: 'fall',   shade: [60, 20, 120], k: 0.35, rim: [255, 224, 255], side: 1 };
  const VEIL   = { id: 'veil',   shade: [24, 12, 58], k: 0.34, rim: [226, 160, 255], side: -1 };

  // One line of pines, painted once and then moved as a layer
  function pines(key, base, h, count, col, lit, seed) {
    const n = Math.max(6, Math.round(count * csW / 1280 / csK));
    const x0 = -csW * 0.25, w = csW * 1.95;
    csArt(key, x0, base - h * 1.25, w, h * 1.25 + csH * 0.5, (g, aw, ah) => {
      for (let i = 0; i < n; i++) {
        const ph = h * (0.68 + csHash(seed + i) * 0.5);
        csPine(g, (i + csHash(seed + i + 60) * 0.7) / n * aw, h * 1.25 + ph * 0.1, ph, csMix(col, [0, 0, 0], csHash(seed + i + 30) * 0.18), lit);
      }
      g.fillStyle = csRgb(col, 1);
      g.fillRect(0, h * 1.25, aw, csH * 0.5);
    });
  }
  function forestFloor(key, base, path) {
    csArt(key, -csW * 0.3, base - 14, csW * 2.1, csH * 0.6, (g, w, h) => {
      const grd = g.createLinearGradient(0, 0, 0, h * 0.6);
      grd.addColorStop(0, '#222a55'); grd.addColorStop(1, '#0a0c20');
      g.fillStyle = grd; g.fillRect(0, 14, w, h);
      if (path) {
        g.fillStyle = 'rgba(126,116,150,0.22)'; g.fillRect(0, 24, w, 34);
        for (let i = 0; i < 130; i++) {
          g.fillStyle = csRgb([150, 142, 186], 0.08 + csHash(i) * 0.14);
          g.fillRect(csHash(i + 4) * w, 26 + csHash(i + 8) * 28, 8 + csHash(i + 2) * 16, 4);
        }
      }
      for (let i = 0; i < 240; i++) {
        const gx = csHash(i + 20) * w, gh = 8 + csHash(i + 31) * 14, gy = i % 3 ? 16 : 74 + csHash(i + 77) * 30;
        g.fillStyle = csRgb(csMix([38, 58, 92], [20, 26, 58], csHash(i + 5)), 1);
        g.beginPath(); g.moveTo(gx - 3, gy + 2); g.lineTo(gx + (csHash(i) - 0.5) * 12, gy - gh); g.lineTo(gx + 3, gy + 2); g.closePath(); g.fill();
      }
    });
  }
  function nearTrunks(key, seed, n, xs) {
    csArt(key, -csW * 0.4, -csH * 0.9, csW * 2.6, csH * 2.1, (g, w, h) => {
      g.fillStyle = '#05060f';
      for (let i = 0; i < n; i++) {
        const x = xs ? (xs[i] + 0.4) / 2.6 * w : (i + 0.2 + csHash(seed + i) * 0.5) / n * w, tw = 26 + csHash(seed + i + 9) * 24;
        g.beginPath(); g.moveTo(x - tw * 0.4, 0); g.lineTo(x + tw * 0.4, 0); g.lineTo(x + tw * 0.55, h * 0.72); g.lineTo(x + tw * 1.3, h); g.lineTo(x - tw * 1.3, h); g.lineTo(x - tw * 0.55, h * 0.72); g.closePath(); g.fill();
        for (let b = 0; b < 4; b++) {
          const by = h * (0.4 + b * 0.08), sd = b % 2 ? 1 : -1;
          g.beginPath(); g.moveTo(x, by); g.lineTo(x + sd * tw * 3, by - 40 + csHash(b + i) * 70); g.lineTo(x, by + 16); g.closePath(); g.fill();
        }
      }
    });
  }

  // ── 1. The Mirewood ─────────────────────────────────────────────────────────
  function drawWoods(t, s) {
    const gy = csH * (csTall ? 0.62 : 0.71), px = 5.2 * csK;
    const tilt = csInOut(csRange(s, 0.5, 5)), go = csRange(s, 1.5, 12.4);
    const camX = go * csW * 0.62;
    csCam(camX, -csH * 0.42 * (1 - tilt), 1 + 0.1 * tilt, 0, 0);

    csFill([[0, '#0b1238'], [0.45, '#26306e'], [0.72, '#5a5296'], [1, '#2a2458']]);
    csDepth(0.12);
    csStars(110, csH * 0.75, 0.9);
    csMoon(csW * 0.72, csH * 0.02, 58 * csK);
    for (let i = 0; i < 4; i++) csCloud(csFrac(csHash(i + 3) + csSec * 0.004) * csW * 1.4 - csW * 0.1, csH * (0.02 + i * 0.12), 420, [120, 126, 200], 0.1);

    csDepth(0.2);  pines('p1', gy - 70, 190 * csK, 30, [72, 74, 140], null, 1);
    csHaze(gy - 210, 230, [130, 130, 210], 0.34);
    csDepth(0.38); pines('p2', gy - 44, 270 * csK, 22, [48, 52, 110], [130, 140, 220], 2);
    csHaze(gy - 160, 190, [104, 104, 190], 0.32);
    csDepth(0.62); pines('p3', gy - 16, 340 * csK, 15, [28, 32, 76], [104, 116, 200], 3);
    csFlat();
    for (let i = 0; i < 4; i++) {
      csShaft(csW * (0.95 - i * 0.13), 0, 24, 150, csH * 0.8, -csW * 0.24, [176, 186, 255], (0.1 + 0.03 * Math.sin(csSec * 0.6 + i * 2)) * tilt);
    }
    csDepth(1);
    forestFloor('floor', gy, true);
    csHaze(gy - 60, 120, [96, 96, 180], 0.22);
    // The wizard and his lantern
    const walking = s < 12.4, x = csW * 0.3 + camX + go * csW * 0.12, y = gy + 32;
    csGlow(x + 60 * csK, y - 58 * csK, 210 * csK, [255, 176, 84], 0.5 + 0.05 * Math.sin(csSec * 9));
    csShadow(x, y, 58 * csK, 0.4);
    csFig('young', HERO, NIGHT, x, y + csBob(2.6, px, walking), px, { bare: true, step: csStep(5.2, walking) });
    // His old staff, snapped in two: a stump in one hand, the rest hanging by a splinter
    const bx = x - px * 9, by = y - px * 13 + csBob(2.6, px, walking), hang = 2.5 + (walking ? Math.sin(csSec * 5.2 * Math.PI) * 0.14 : 0);
    csCtx.fillStyle = '#7a5230'; csCtx.fillRect(bx - px / 2, by - px * 5, px, px * 14);
    csCtx.save(); csCtx.translate(bx, by - px * 5); csCtx.rotate(hang);
    csCtx.fillStyle = '#7a5230'; csCtx.fillRect(-px / 2, -px * 11, px, px * 11);
    csCtx.fillStyle = '#4a4460'; csCtx.fillRect(-px, -px * 13, px * 2, px * 2); csCtx.restore();
    csCtx.fillStyle = '#e0b27a'; csCtx.fillRect(bx - px / 2, by - px * 6, px * 0.5, px); csCtx.fillRect(bx, by - px * 5.4, px * 0.5, px * 0.5);
    const lx = x + 58 * csK, ly = y - 62 * csK + Math.sin(csSec * 5) * 3;
    csCtx.fillStyle = '#3a2a1c'; csCtx.fillRect(lx - 9, ly - 16, 18, 5); csCtx.fillRect(lx - 9, ly + 11, 18, 5);
    csCtx.fillStyle = '#ffd98c'; csCtx.fillRect(lx - 7, ly - 11, 14, 22);
    csDrift(30, 5, camX - 40, gy - 230, csW + 80, 260, 9, -14, [255, 226, 140], 4, 0.9);
    csDepth(1.5);
    nearTrunks('near', 4, csTall ? 3 : 4);
  }

  // ── 2. The doorway ──────────────────────────────────────────────────────────
  function clearing(gy) {
    csFill([[0, '#080c2a'], [0.5, '#1c1e54'], [0.8, '#3a2f72'], [1, '#181338']]);
    csDepth(0.1); csStars(80, csH * 0.6, 0.8);
    csDepth(0.3); pines('c1', gy - 40, 250 * csK, 22, [44, 42, 100], null, 21);
    csHaze(gy - 170, 200, [96, 70, 190], 0.3);
    csDepth(0.6); pines('c2', gy - 14, 330 * csK, 14, [24, 24, 64], [120, 70, 200], 22);
    csDepth(1);
    forestFloor('cfloor', gy, false);
  }
  function drawDoorway(t, s) {
    const gy = csH * (csTall ? 0.6 : 0.71), px = 5.2 * csK;
    const power = csInOut(csRange(s, 1.6, 7.5));
    const doorH = csTall ? 470 : 440, doorX = csW * (csTall ? 0.6 : 0.62);
    csCam(csLerp(-60, csTall ? 24 : 50, csInOut(t)), csLerp(20, -10, t), csLerp(1, 1.2, csInOut(t)), 0, power * 1.2);
    clearing(gy);
    // Light spilling onto the clearing
    csCtx.save(); csCtx.translate(doorX, gy + 26); csCtx.scale(1, 0.24);
    csGlow(0, 0, 460, [170, 90, 255], 0.75 * power); csCtx.restore();
    csPortal(doorX, gy + 18, doorH, power, true);
    // Someone's staff, standing in the light
    const show = csInOut(csRange(s, 5.2, 7.2));
    if (show > 0) {
      csCtx.save(); csCtx.globalAlpha = show;
      csStaff(doorX, gy - 34 + Math.sin(csSec * 1.3) * 5, doorH * 0.52, 0, 0.75 * show);
      csCtx.restore();
    }
    // Motes pulled into the opening
    for (let i = 0; i < 46; i++) {
      const k = csFrac(csHash(i) + csSec * 0.16), a = csHash(i + 70) * Math.PI * 2, r = (1 - k) * 430 + 14;
      csCtx.fillStyle = csRgb([228, 180, 255], power * Math.sin(k * Math.PI));
      csCtx.fillRect(doorX + Math.cos(a + k * 2) * r, gy - doorH * 0.42 + Math.sin(a + k * 2) * r * 0.62, 4, 4);
    }
    const walk = csRange(s, 0.3, 3.2), moving = s < 3.2;
    const x = csLerp(-60, csW * (csTall ? 0.2 : 0.3), walk), y = gy + 40;
    csShadow(x, y, 58 * csK, 0.45);
    csFig('young', HERO, PORTAL, x, y + csBob(2.6, px, moving), px, { bare: true, step: csStep(5.2, moving) });
    csHaze(gy - 20, 120, [120, 70, 210], 0.24 + power * 0.14);
    csDepth(1.45); nearTrunks('dnear', 13, 2, csTall ? [-0.02, 1.12] : [0.05, 1.06]);
  }

  // ── 3. The reflection ───────────────────────────────────────────────────────
  function drawReflection(t, s) {
    const cx = csW / 2, cy = csH * 0.46, other = csInOut(csRange(s, 3.3, 4.6));
    csCam(0, 0, 1 + 0.12 * csInOut(t), 0, other * 2);
    csFill([[0, '#1a0640'], [0.5, '#5a1fae'], [1, '#160434']]);
    csDepth(0.5);
    csGlow(cx, cy, csH * 0.75, [210, 130, 255], 0.6);
    // Ripples across the surface
    for (let i = 0; i < 7; i++) {
      const k = csFrac(i / 7 + csSec * 0.1);
      csRing(cx, cy, 60 + k * csW * 0.6, 0.8, [240, 206, 255], 0.34 * Math.sin(k * Math.PI), 3);
    }
    // Someone stands behind the reflection, with nothing in his hands
    if (other > 0) {
      const hp = csTall ? 19 : 22, hx = cx - (csTall ? 120 : 210);
      csGlow(hx, cy - 60, 460, [8, 0, 24], 0.9 * other);
      csFig('dark', '', { id: 'behind', shade: [30, 10, 66], k: 0.6, rim: [214, 170, 255], side: 1 }, hx, cy + hp * 21 + (1 - other) * 40, hp, { a: other * 0.92 });
    }
    csDepth(1);
    const px = csTall ? 13 : 15, wob = Math.sin(csSec * 1.7) * 3;
    csFig('young', HERO, { id: 'mirror', shade: [44, 14, 96], k: 0.3, rim: [244, 206, 255], side: -1 },
      cx + wob, cy + px * 20, px, { flip: true, a: 0.96 });
    csGlow(cx + wob + px * 9, cy - px * 10, 190, [226, 160, 255], 0.55 + 0.35 * other);
    csDepth(1.3);
    CS_RUNES.slice(0, 10).forEach((r, i) => {
      const a = csSec * 0.22 + i * Math.PI / 5, rr = Math.min(csW * 0.44, csH * 0.46);
      csCtx.font = '40px serif'; csCtx.textAlign = 'center'; csCtx.textBaseline = 'middle';
      csCtx.fillStyle = csRgb([240, 206, 255], 0.55 * csRange(s, 0.6, 1.8));
      csCtx.fillText(r, cx + Math.cos(a) * rr, cy + Math.sin(a) * rr * 0.86);
    });
    csFlat();
    csDrift(26, 77, 0, 0, csW, csH, 6, -30, [255, 220, 255], 4, 0.7);
  }

  // ── 4. The fall ─────────────────────────────────────────────────────────────
  function drawFall(t, s) {
    const cx = csW / 2, cy = csH * 0.48, R = Math.hypot(csW, csH) * 0.6;
    csCam(0, 0, 1, Math.sin(csSec * 0.9) * 0.08, 5 * (1 - t));
    csFill([[0, '#12032e'], [0.5, '#2c0a66'], [1, '#12032e']]);
    csDepth(1);
    csGlow(cx, cy, R * 0.9, [150, 70, 255], 0.7);
    // Tunnel rings rushing past
    for (let i = 0; i < 12; i++) {
      const k = csFrac(i / 12 + s * 0.42), r = Math.pow(k, 2.4) * R * 1.3 + 8;
      csRing(cx + Math.sin(i + s) * 26 * (1 - k), cy + Math.cos(i * 2 + s) * 20 * (1 - k), r, 0.86, i % 2 ? [226, 160, 255] : [120, 80, 255], 0.85 * Math.sin(k * Math.PI), 2 + k * 16);
    }
    // Streaks in the colours of the eight elements
    for (let i = 0; i < 64; i++) {
      const k = csFrac(csHash(i) + s * (0.6 + csHash(i + 9) * 0.6)), a = csHash(i + 40) * Math.PI * 2 + s * 0.5;
      const r0 = Math.pow(k, 2) * R + 30, r1 = r0 + 16 + k * 190;
      csCtx.strokeStyle = csRgb(CS_ELEMENTS[i % 8].c, 0.8 * Math.sin(k * Math.PI));
      csCtx.lineWidth = 1.5 + k * 4;
      csCtx.beginPath(); csCtx.moveTo(cx + Math.cos(a) * r0, cy + Math.sin(a) * r0); csCtx.lineTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1); csCtx.stroke();
    }
    csCtx.textAlign = 'center'; csCtx.textBaseline = 'middle';
    for (let i = 0; i < 16; i++) {
      const k = csFrac(i / 16 + s * 0.3), a = i * 2.4 + s * 0.9, r = Math.pow(k, 1.8) * R + 40;
      csCtx.font = `${Math.round(16 + k * 70)}px serif`;
      csCtx.fillStyle = csRgb([255, 236, 255], 0.8 * Math.sin(k * Math.PI));
      csCtx.fillText(CS_RUNES[i], cx + Math.cos(a) * r, cy + Math.sin(a) * r);
    }
    csGlow(cx, cy, 190, [255, 236, 255], 0.75);
    const px = csLerp(12, 2.6, csInOut(t)) * csK;
    csFig('young', HERO, FALL, cx + Math.sin(s * 2.1) * 34, cy + px * 14 + Math.cos(s * 1.7) * 20, px, { bare: true, rot: s * 2.3 });
    // The new staff tumbles just out of reach
    csStaff(cx + Math.cos(s * 1.4) * px * 24, cy + px * 14 + Math.sin(s * 1.4) * px * 12, px * 29, s * 2.9, 0.8);
    csFlat();
    csCtx.fillStyle = csRgb([246, 226, 255], Math.pow(csRange(t, 0.82, 1), 2));
    csCtx.fillRect(0, 0, csW, csH);
  }

  // ── The Veil: sky, dial, castle and meadow, shared by scenes 5, 6 and 8 ──────
  function drawVeil(gy, castleS, dialA) {
    csFill([[0, '#0c0530'], [0.4, '#2b0f62'], [0.68, '#74338f'], [0.8, '#a84a7c'], [1, '#1c0c3c']]);
    csDepth(0.08); csStars(120, csH * 0.6, 1);
    // Aurora in the eight element colours
    CS_ELEMENTS.forEach((e, i) => {
      const x = csW * (i + 0.5) / 8 + Math.sin(csSec * 0.35 + i) * 26;
      const lean = Math.sin(csSec * 0.25 + i * 1.3) * 60, a = 0.075 + 0.025 * Math.sin(csSec * 0.7 + i * 1.7);
      [0.35, 0.7, 1.05, 1.4].forEach(k => csShaft(x, -csH * 0.35, csW * 0.12 * k, csW * 0.26 * k, csH * 1.02, lean, e.c, a));
    });
    const dr = Math.min(csW * 0.42, csH * 0.33);
    csDial(csW / 2, gy - csH * 0.36, dr, [236, 200, 255], dialA, csSec * 0.09);
    csDepth(0.3);
    csArt('hills', -csW * 0.25, gy - 150, csW * 1.5, csH * 0.8, (g, w, h) => {
      [[0, '#3c1c64', 70, 0.011], [30, '#29144e', 52, 0.017]].forEach((l, n) => {
        g.fillStyle = l[1]; g.beginPath(); g.moveTo(0, h);
        for (let x = 0; x <= w; x += 12) g.lineTo(x, 80 + l[0] - Math.sin(x * l[3] + n * 2) * l[2] * 0.5 - Math.sin(x * l[3] * 2.3 + n) * l[2] * 0.4);
        g.lineTo(w, h); g.closePath(); g.fill();
      });
    });
    csDepth(0.5);
    csCtx.fillStyle = '#1b1440'; csCtx.fillRect(-csW * 0.5, gy + 2, csW * 2, csH);
    csCastle(csW / 2, gy + 6, castleS, 0);
    csHaze(gy - 90, 150, [200, 100, 190], 0.3);
    csDepth(1);
    csArt('meadow', -csW * 0.4, gy - 24, csW * 1.8, csH * 0.8, (g, w, h) => {
      const m = g.createLinearGradient(0, 0, 0, h * 0.7);
      m.addColorStop(0, '#2c3a5e'); m.addColorStop(0.4, '#1c2446'); m.addColorStop(1, '#0c0c24');
      g.fillStyle = m; g.beginPath(); g.moveTo(0, h);
      for (let x = 0; x <= w; x += 16) g.lineTo(x, 24 + Math.sin(x * 0.007) * 9);
      g.lineTo(w, h); g.closePath(); g.fill();
      // The road to the castle, narrowing into the distance
      g.fillStyle = '#54486e'; g.beginPath(); g.moveTo(w / 2 - 16, 26); g.lineTo(w / 2 + 16, 26); g.lineTo(w / 2 + 230, h); g.lineTo(w / 2 - 230, h); g.closePath(); g.fill();
      for (let r = 0; r < 26; r++) {
        const y = 28 + Math.pow(r / 26, 1.8) * h, hw = 16 + (y - 26) / h * 214, sz = 2 + r * 0.7;
        for (let i = 0; i < 9; i++) {
          g.fillStyle = csRgb(csMix([124, 108, 156], [44, 36, 66], csHash(r * 9 + i)), 0.8);
          g.fillRect(w / 2 - hw + (i + csHash(r + i * 3) * 0.6) / 9 * hw * 2, y, hw / 6, sz);
        }
      }
      for (let i = 0; i < 420; i++) {
        const gy2 = 30 + Math.pow(csHash(i + 6), 1.5) * h * 0.7, gx = csHash(i) * w, k = (gy2 - 20) / h;
        if (Math.abs(gx - w / 2) < 20 + k * 230) continue;
        const gh = 6 + k * 30;
        g.fillStyle = csRgb(csMix([84, 108, 150], [26, 34, 70], csHash(i + 3)), 1);
        g.beginPath(); g.moveTo(gx - 1 - k * 4, gy2); g.lineTo(gx + (csHash(i + 1) - 0.5) * gh, gy2 - gh); g.lineTo(gx + 1 + k * 4, gy2); g.closePath(); g.fill();
      }
    });
  }

  // ── 5. Waking in The Veil ───────────────────────────────────────────────────
  function drawArrival(t, s) {
    const gy = csH * (csTall ? 0.54 : 0.62), px = 5 * csK, hit = 2.3;
    const fall = csRange(s, 0.5, hit), after = s - hit;
    const up = 1 - csInOut(csRange(s, 0.6, 2.2));
    csCam(0, -csH * 0.24 * up, 1 + 0.1 * csInOut(csRange(s, 3, 12)), 0, after > 0 ? 16 * Math.exp(-after * 4) : 0);
    drawVeil(gy, csTall ? 0.62 : 0.7, 0.16 + 0.34 * csRange(s, 5, 8));
    const x = csW / 2, y = gy + csH * (csTall ? 0.11 : 0.15);
    if (fall < 1) {
      const fy = csLerp(-csH * 0.5, y, fall * fall);
      csGlow(x, fy - 60, 170, [206, 130, 255], 0.8);
      csShaft(x, fy - 520, 6, 74, 470, 0, [214, 150, 255], 0.05);
      csCtx.fillStyle = 'rgba(224,170,255,0.5)';
      for (let i = 0; i < 7; i++) csCtx.fillRect(x - 50 + i * 16, fy - 210 - csHash(i) * 170, 4, 130);
      csFig('young', HERO, VEIL, x, fy, px, { bare: true, rot: 2.6 + fall * 4 });
    } else {
      csRing(x, y, 40 + csOut(after / 1.3) * 430, 0.24, [226, 170, 255], 0.8 * (1 - csRange(after, 0, 1.3)), 7);
      csDust(x, y, after, 260 * csK, [160, 130, 200]);
      csBurst(x, y - 10, after, 34, 200, 560, 160, 1.5, [230, 184, 255], 6);
      const rise = csInOut(csRange(after, 1.6, 3));
      csShadow(x, y, 60 * csK, 0.45);
      csFig('young', HERO, VEIL, x, y + (1 - rise) * px * 9, px, { bare: true, rot: 1.5 * (1 - rise), flip: s > 7.4 && s < 9.4 });
    }
    csDrift(34, 31, 0, gy - 260, csW, 520, 5, -16, [236, 190, 255], 4, 0.75);
  }

  // ── 6. The staff ────────────────────────────────────────────────────────────
  function drawStaff(t, s) {
    const gy = csH * (csTall ? 0.54 : 0.62), px = 5 * csK, take = 4.6;
    const got = s >= take, after = s - take;
    const x = csW / 2, y = gy + csH * (csTall ? 0.11 : 0.15);
    csCam(0, csTall ? 60 : 72, csLerp(1.1, csTall ? 1.35 : 1.6, csInOut(csRange(s, 0, 5))), 0, got ? 9 * Math.exp(-after * 3.5) : 0);
    drawVeil(gy, csTall ? 0.62 : 0.7, 0.4);
    csShadow(x, y, 60 * csK, 0.45);
    const handX = x - px * 9, len = px * 29;
    if (!got) {
      // Lying in the grass, then rising to his hand
      const lift = csInOut(csRange(s, 2.8, take));
      const sx = csLerp(x - (csTall ? 110 : 150), handX, lift), sy = csLerp(y + 12, y - len / 2, lift), an = csLerp(1.42, 0, lift);
      csGlow(sx, sy, 130 + 30 * Math.sin(csSec * 4), [206, 130, 255], 0.35 + 0.5 * csRange(s, 0.8, 3));
      csCtx.save(); csCtx.translate(sx, sy); csCtx.rotate(an);
      csCtx.fillStyle = '#8a5a2c'; csCtx.fillRect(-px / 2, -len / 2, px, len);
      csCtx.fillStyle = '#c98e4e'; csCtx.fillRect(-px / 2, -len / 2, px * 0.35, len);
      csCtx.fillStyle = '#f2ccff'; csCtx.fillRect(-px, -len / 2 - px * 2, px * 2, px * 2);
      csCtx.restore();
      csFig('young', HERO, VEIL, x, y, px, { bare: true });
    } else {
      const top = y - px * 30;
      for (let i = 0; i < 12; i++) {
        const a = i / 12 * Math.PI * 2 + csSec * 0.14, l = 560 * csOut(after / 0.8);
        csCtx.fillStyle = csRgb([232, 186, 255], 0.17 * (1 - csRange(after, 1.4, 3.4)));
        csCtx.beginPath(); csCtx.moveTo(handX, top); csCtx.lineTo(handX + Math.cos(a) * l, top + Math.sin(a) * l); csCtx.lineTo(handX + Math.cos(a + 0.16) * l, top + Math.sin(a + 0.16) * l); csCtx.closePath(); csCtx.fill();
      }
      csRing(handX, top, 20 + csOut(after / 1.1) * 620, 1, [246, 214, 255], 0.9 * (1 - csRange(after, 0, 1.1)), 8);
      csBurst(handX, top, after, 40, 300, 520, 120, 1.6, [246, 206, 255], 6);
      csFig('young', HERO, VEIL, x, y, px, {});
      csGlow(handX, top, 150, [220, 150, 255], 0.85);
      csCtx.fillStyle = '#fff4ff'; csCtx.fillRect(handX - px * 0.9, top - px, px * 1.8, px * 1.8);
    }
    csDrift(28, 31, 0, gy - 260, csW, 520, 5, -16, [236, 190, 255], 4, 0.75);
  }

  // ── 7. Title ────────────────────────────────────────────────────────────────
  function drawTitle(t, s) {
    const cx = csW / 2, cy = csH * 0.42, R = Math.min(csW * 0.43, csH * 0.36);
    csCam(0, 0, 1 + 0.05 * t, 0, 7 * Math.exp(-Math.max(0, s - 0.55) * 5) * (s > 0.55 ? 1 : 0));
    csFill([[0, '#07031a'], [0.45, '#260d56'], [1, '#07031a']]);
    csDepth(0.3); csStars(110, csH, 0.8);
    csDepth(1);
    csGlow(cx, cy, R * 1.8, [130, 60, 240], 0.5);
    csDial(cx, cy, R, [190, 140, 255], 0.3 * csRange(s, 0, 1.5), csSec * 0.14);
    CS_ELEMENTS.forEach((e, i) => {
      const on = csOut(csRange(s, 1.2 + i * 0.16, 1.9 + i * 0.16)), a = -Math.PI / 2 + i * Math.PI / 4 + csSec * 0.1;
      const x = cx + Math.cos(a) * R * 1.02, y = cy + Math.sin(a) * R * 1.02;
      csGlow(x, y, 74 * on, e.c, 0.85 * on);
      csCtx.fillStyle = csRgb(csMix(e.c, [255, 255, 255], 0.5), on);
      csCtx.beginPath(); csCtx.arc(x, y, 9 * on, 0, Math.PI * 2); csCtx.fill();
    });
    const slam = csOut(csRange(s, 0.15, 0.6)), big = csLerp(1.6, 1, slam);
    csCtx.save(); csCtx.translate(cx, cy); csCtx.scale(big, big); csCtx.translate(-cx, -cy);
    const lines = csTall ? ["WIZARD'S", 'LEAGUE'] : ["WIZARD'S LEAGUE"];
    lines.forEach((l, i) => {
      const y = cy + (i - (lines.length - 1) / 2) * 96;
      csTitle(l, y + 5, 104, 0.84, '#3c1a10', 'rgba(0,0,0,0)', slam, 0);
      csTitle(l, y, 104, 0.84, '#ffd981', '#ffb347', slam, 26);
    });
    csCtx.restore();
    csBurst(cx, cy, s - 0.55, 60, 400, 900, 60, 1.8, [255, 214, 130], 6);
    const sub = cy + (csTall ? 128 : 82), k = csInOut(csRange(s, 1.2, 2.2));
    csCtx.fillStyle = csRgb([214, 176, 255], 0.6 * k);
    csCtx.fillRect(cx - 150 * k, sub - 24, 300 * k, 2);
    csTitle('T H E   V E I L', sub + 8, 30, 0.7, '#d9b8ff', '#8a40ff', k, 12);
  }

  // ── 8. The road ahead ───────────────────────────────────────────────────────
  function drawRoad(t, s) {
    const gy = csH * (csTall ? 0.54 : 0.6), go = csInOut(csRange(s, 1.2, 7.4));
    csCam(0, csLerp(-csH * 0.2, 0, csInOut(csRange(s, 0, 3))), csLerp(1, 1.22, csInOut(t)), 0, 0);
    drawVeil(gy, csTall ? 0.86 : 1, 0.34);
    const y = csLerp(csH * (csTall ? 0.74 : 0.84), gy + 60, go), px = csLerp(6.4, 2.5, go) * csK, moving = s > 1.2 && s < 7.4;
    // Everyone else is already walking
    const walkers = [];
    for (let i = 0; i < 12; i++) {
      const k = csFrac(i / 12 + s * 0.045), sd = i % 2 ? 1 : -1;
      walkers.push({ y: csLerp(csH * (csTall ? 0.8 : 0.96), gy + 14, k), x: csW / 2 + sd * csLerp(csW * 0.38, 15, Math.pow(k, 0.7)), px: csLerp(5.4, 1.3, k) * csK, el: CS_ELEMENTS[(i * 3) % 8].el, k: k });
    }
    walkers.sort((a, b) => a.y - b.y);
    walkers.forEach(w => {
      csShadow(w.x, w.y, w.px * 10, 0.35);
      csFig('crowd', w.el, VEIL, w.x, w.y + csBob(2.6, w.px, true), w.px, { step: csStep(5.2, true), flip: w.x > csW / 2, a: csRange(w.k, 0, 0.08) * csRange(1 - w.k, 0, 0.1) });
    });
    csShadow(csW / 2, y, px * 11, 0.4);
    csFig('young', HERO, VEIL, csW / 2, y + csBob(2.6, px, moving), px, { step: csStep(5.2, moving) });
    csGlow(csW / 2 - px * 9, y - px * 30, px * 22, [220, 150, 255], 0.75);
    csDrift(34, 31, 0, gy - 260, csW, 520, 5, -16, [236, 190, 255], 4, 0.75);
  }

  const SCENES = [
    { d: 13.5, draw: drawWoods, snd: 'opening_1', fadeIn: 1.4, caps: [
      [0.05, 0.37, 'Your staff had snapped that morning.'],
      [0.41, 0.7, 'You had tried glue.  You had tried string.'],
      [0.74, 0.97, 'A wizard without a staff is just someone in a hat.'] ] },
    { d: 10.5, draw: drawDoorway, snd: 'opening_2', caps: [
      [0.06, 0.44, 'You had walked this path a hundred times.'],
      [0.5, 0.96, 'There had never been a door.'] ] },
    { d: 7, draw: drawReflection, snd: 'opening_3', fadeOut: 0.35, fadeCol: [246, 226, 255], caps: [
      [0.08, 0.42, 'It was perfect.'],
      [0.52, 0.94, 'It looked like it had been waiting.'] ] },
    { d: 4.2, draw: drawFall, snd: 'opening_4', fadeIn: 0.4, fadeOut: 0.05, fadeCol: [246, 226, 255], caps: [
      [0.16, 0.8, 'You reached for it.'] ] },
    { d: 13, draw: drawArrival, snd: 'opening_5', fadeIn: 0.8, fadeOut: 0.5, caps: [
      [0.24, 0.52, 'Somewhere, a bell was ringing.'],
      [0.57, 0.96, 'The door was gone.  So was the forest.'] ] },
    { d: 9.5, draw: drawStaff, snd: 'opening_6', fadeIn: 0.5, caps: [
      [0.04, 0.44, 'The staff had come through with you.'],
      [0.53, 0.97, 'It was warm, as if someone had only just let go.'] ] },
    { d: 5.5, draw: drawTitle, snd: 'opening_7', fadeIn: 0.3, caps: [] },
    { d: 8.5, draw: drawRoad, snd: 'opening_8', fadeOut: 1, caps: [
      [0.08, 0.44, 'Everyone was walking to the castle.'],
      [0.5, 0.94, 'No one could tell you how long they had been walking.'] ] },
  ];

  window.playCutscene = function (onComplete) {
    csPlay(SCENES, onComplete);
  };
})();
