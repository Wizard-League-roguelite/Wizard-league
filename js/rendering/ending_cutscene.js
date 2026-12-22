// ===== ending_cutscene.js =====
// The ending where the player plants the staff: the empty throne → the planting → the tree grows and
// morning comes → wizards take their staffs → the last one.
// Plays after the Game Master is beaten, until there is a choice between this and taking the throne.
// Places are in cutsceneSets.js; the player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const HALL  = { id: 'endhall', shade: [18, 12, 44], k: 0.46, rim: [196, 170, 255], side: 1 };
  const NIGHT = { id: 'endnight', shade: [24, 12, 58], k: 0.34, rim: [226, 160, 255], side: -1 };
  const DAWN  = { id: 'enddawn', shade: [70, 40, 70], k: 0.14, rim: [255, 232, 176], side: 1 };

  const SLAM = 4.6;     // second of scene 2 at which the staff goes into the ground
  const GOLD = [255, 214, 120];

  function heroEl() { return playerElement || 'Water'; }

  // ── 1. The empty throne ─────────────────────────────────────────────────────
  function drawThroneLeft(t, s) {
    const gy = csH * (csTall ? 0.52 : 0.6), x = csW / 2, y = gy - 44, away = csInOut(csRange(s, 9.4, 12));
    csCam(0, csLerp(-60, -gy * 0.1, csInOut(csRange(s, 0, 6))), csLerp(1.02, 1.2, csInOut(csRange(s, 0, 9))), 0, 0);
    csHall(gy, 1);
    csDial(x, y - 120, 170, [214, 190, 255], 0.3 + 0.1 * Math.sin(csSec * 1.7), -csSec * 0.12);
    csShaft(x, y - 420, 50, 230, 430, 0, [226, 210, 255], 0.34);
    csThrone(x, y, 1.1);
    // His robe, left over the seat
    [[-30, -92, 14, 10, 1], [-36, -84, 58, 20, 0], [-42, -66, 78, 40, 1], [-30, -66, 14, 40, 0], [8, -62, 12, 38, 0], [-46, -28, 88, 28, 0], [-50, -6, 46, 14, 1], [14, -4, 50, 20, 1]].forEach(r => {
      csCtx.fillStyle = r[4] ? '#33295c' : '#4c3f80'; csCtx.fillRect(x + r[0], y + r[1], r[2], r[3]);
    });
    csCtx.fillStyle = '#c2923e';
    [[-46, -4, 40, 4], [14, 14, 50, 4], [-36, -68, 58, 4]].forEach(r => csCtx.fillRect(x + r[0], y + r[1], r[2], r[3]));
    // The player, looking at it, then turning and walking out past the camera
    const px = csLerp(csTall ? 5 : 4.8, 11, away), fy = csLerp(gy + 108, csH * 1.32, away), hx = x + away * csW * 0.1;
    csShadow(hx, fy, px * 11, 0.45);
    csFig('hero', heroEl(), HALL, hx, fy + csBob(2.6, px, away > 0), px, { step: csStep(5.2, away > 0) });
    csGlow(hx - px * 9, fy - px * 30, 130, [226, 160, 255], 0.8);
    csDrift(26, 61, 0, csH * 0.1, csW, csH * 0.7, 4, 9, [206, 190, 255], 3, 0.5);
    csFlat();
    csCtx.fillStyle = csRgb([8, 4, 26], 0.2); csCtx.fillRect(0, 0, csW, csH);
    csWipe(csRange(s, 11.5, 12), 'pillar');
  }

  // Scenes 2 to 5 are one long shot in the meadow. The dial and the tree stay where they are.
  function root() { return { x: csW / 2, y: csVeilGy() + csH * (csTall ? 0.09 : 0.13), px: (csTall ? 4.6 : 4.4) }; }
  function handOff(px, flip) { return (flip ? 9 : -9) * px; }

  // ── 2. The planting ─────────────────────────────────────────────────────────
  function drawPlanting(t, s) {
    const r = root(), px = r.px * 1.15, len = px * 29, after = s - SLAM;
    const near = csInOut(csRange(s, 0, 4.4)) * (1 - csInOut(csRange(s, 6.2, 9.6)));
    csCam(0, (csTall ? 50 : 60) * near, 1 + (csTall ? 0.25 : 0.5) * near, 0, after > 0 ? 13 * Math.exp(-after * 3.4) : 0);
    // The dial turns until the staff goes in, then stops
    csVeil(0.5, 1 + Math.min(s, SLAM) * 0.09);
    const walk = csRange(s, 0, 2.6), moving = s < 2.6, hx = csLerp(r.x - csW * 0.42, r.x, walk) - handOff(px, false);
    const raise = csInOut(csRange(s, 3.1, 4)) * (s < SLAM - 0.16 ? 1 : 1 - csRange(s, SLAM - 0.16, SLAM));
    if (after > 0) {
      // Light runs out through the ground
      csCtx.save(); csCtx.translate(r.x, r.y + 6); csCtx.scale(1, 0.24);
      csGlow(0, 0, 120 + 330 * csOut(after / 2), [220, 160, 255], 0.7); csCtx.restore();
      for (let i = 0; i < 9; i++) {
        const a = i / 9 * Math.PI * 2 + 0.3, l = csOut(after / 2.4) * (130 + csHash(i) * 150);
        csCtx.strokeStyle = csRgb([244, 214, 255], 0.75 - 0.3 * Math.sin(csSec * 3 + i)); csCtx.lineWidth = 3;
        csCtx.beginPath(); csCtx.moveTo(r.x, r.y + 6);
        for (let k = 1; k <= 5; k++) csCtx.lineTo(r.x + Math.cos(a + (csHash(i * 7 + k) - 0.5) * 0.5) * l * k / 5, r.y + 6 + Math.sin(a + (csHash(i * 7 + k) - 0.5) * 0.5) * l * k / 5 * 0.24);
        csCtx.stroke();
      }
      csRing(r.x, r.y, 20 + csOut(after / 1.4) * 520, 0.24, [240, 206, 255], 0.9 * (1 - csRange(after, 0, 1.4)), 8);
      csDust(r.x, r.y, after, 200, [170, 140, 210]);
      csBurst(r.x, r.y - 8, after, 36, 260, 520, 170, 1.5, [240, 206, 255], 6);
    }
    csShadow(hx, r.y, px * 11, 0.45);
    csFig('hero', heroEl(), NIGHT, hx, r.y + csBob(2.6, px, moving), px, { bare: true, step: csStep(5.2, moving) });
    csStaff(r.x + (walk < 1 ? hx + handOff(px, false) - r.x : 0), r.y - raise * 52 + (after > 0 ? 10 : 0) + csBob(2.6, px, moving), len, 0, 0.75 + 0.25 * csRange(after, 0, 0.3));
    csDrift(34, 31, 0, csVeilGy() - 260, csW, 520, after > 0 ? 0.5 : 5, after > 0 ? -34 : -16, [236, 190, 255], 4, 0.75);
  }

  // ── 3. The tree ─────────────────────────────────────────────────────────────
  function field(day, brk) { csVeil(0.5, 1 + SLAM * 0.09, { day: day, brk: brk }); }
  function drawGrowing(t, s) {
    const r = root(), h = csTreeH(), day = csInOut(csRange(s, 6.4, 11.5)), g = csRange(s, 0.8, 10.5);
    csCam(0, csLerp(0, csTall ? -30 : -40, csInOut(csRange(s, 1, 9))), csLerp(1, 0.94, csInOut(csRange(s, 2, 10))), 0, 5 * csRange(s, 0.8, 2) * (1 - csRange(s, 7, 9.5)));
    field(day, Math.max(0, s - 4));
    csCtx.save(); csCtx.translate(r.x, r.y + 6); csCtx.scale(1, 0.24);
    csGlow(0, 0, 450, [220, 160, 255], 0.7 * (1 - day)); csCtx.restore();
    csShadow(r.x, r.y + 6, h * 0.34 * csRange(g, 0.2, 0.9), 0.3);
    csTree(r.x, r.y + 10, h, g, day);
    // The staff goes up with the top of the tree until the leaves close over it
    const px = r.px * 1.15, len = px * 29, lift = csLerp(0, h * 0.68, csOut(csRange(g, 0.08, 0.75)));
    const show = 1 - csRange(g, 0.6, 0.8);
    if (show > 0) { csCtx.save(); csCtx.globalAlpha = show; csStaff(r.x, r.y + 10 - lift * 0.8, len, 0, show); csCtx.restore(); }
    csGlow(r.x, r.y - len - lift * 0.8, 90 + 60 * Math.sin(csSec * 2), [240, 200, 255], 0.5 * (1 - day));
    [0.8, 4, 6.6].forEach((at, i) => csRing(r.x, r.y - h * 0.4, 30 + csOut((s - at) / 1.6) * 640, 0.9, i === 1 ? [255, 240, 214] : [230, 190, 255], s > at ? 0.6 * (1 - csRange(s, at, at + 1.6)) : 0, 6));
    // The player steps back to watch
    const back = csRange(s, 0.7, 2.6), moving = back > 0 && back < 1, hx = r.x - handOff(px, false) + back * (csTall ? 110 : 190);
    csShadow(hx, r.y + back * 26, px * 11, 0.4);
    csFig('hero', heroEl(), day > 0.5 ? DAWN : NIGHT, hx, r.y + back * 26 + csBob(2.6, px, moving), px, { bare: true, step: csStep(5.2, moving), flip: true });
    csDrift(44, 71, r.x - h * 0.7, r.y - h, h * 1.4, h, 6, 22, csMix([240, 200, 255], [255, 230, 170], day), 5, 0.9 * csRange(s, 5, 8));
    // Staffs grow like fruit
    for (let i = 0; i < CS_HOOKS.length; i++) hanging(i, csOut(csRange(s, 9.4 + i * 0.35, 10.4 + i * 0.35)));
  }

  // ── The staffs on the tree. Number 3 is the player's. ────────────────────────
  const TAKERS = ['Fire', 'Nature', 'Lightning', '', 'Water', 'Air'];
  const TAKE = [3, 7.4, 5.2, 0, 4.1, 6.3];   // second of scene 4 at which each one is taken
  function takerEl(i) { return TAKERS[i] === heroEl() ? 'Plasma' : TAKERS[i]; } // nobody looks like the player
  function fruit(i) { return i === 3 ? GOLD : CS_ELEMENTS.find(e => e.el === takerEl(i)).c; }
  function hanging(i, k) {
    if (k <= 0) return;
    const r = root(), h = csTreeH(), p = csHook(i, r.x, r.y + 10, h), len = r.px * 29 * k, sway = Math.sin(csSec * 1.2 + i * 1.7) * 0.035;
    csCtx.strokeStyle = '#5a7a44'; csCtx.lineWidth = 3;
    csCtx.beginPath(); csCtx.moveTo(p.x, p.y - 26); csCtx.lineTo(p.x, p.y); csCtx.stroke();
    csStaff(p.x, p.y + len, len, sway, 0.6 * k + 0.12 * Math.sin(csSec * 2.4 + i), fruit(i));
  }
  // A staff on its way from the branch to a hand; k: 0..1
  function falling(i, k, handX, footY) {
    const r = root(), h = csTreeH(), p = csHook(i, r.x, r.y + 10, h), len = r.px * 29, e = csInOut(k);
    csStaff(csLerp(p.x, handX, e), csLerp(p.y + len, footY, e), len, Math.sin(k * Math.PI) * 0.18, 0.75, fruit(i));
  }

  // One wizard: walks in, stops under a staff, it comes down to them, and they walk off with it
  function taker(i, s) {
    const r = root(), h = csTreeH(), px = r.px, at = TAKE[i], sd = CS_HOOKS[i][0] < 0 ? -1 : 1, hook = csHook(i, r.x, 0, h).x;
    const flipIn = sd > 0, stand = hook - handOff(px, flipIn), y = r.y + 34 + (i % 3) * 13;
    const come = csRange(s, at - 3.4, at - 0.7), go = csRange(s, at + 1.6, at + 6.4);
    if (go >= 1) return null;
    const x = go > 0 ? stand + sd * go * csW * 0.75 : csLerp(stand + sd * csW * 0.6, stand, come);
    return { i: i, x: x, y: y + go * 60, px: px * (1 + go * 0.25), moving: go > 0 || (come > 0 && come < 1), flip: go > 0 ? sd < 0 : flipIn, got: s >= at + 0.6, k: csRange(s, at, at + 0.6), since: s - at - 0.6 };
  }
  function drawTaker(w, s) {
    const hop = w.k > 0 && w.k < 1 ? Math.sin(w.k * Math.PI) * 12 : 0;
    csShadow(w.x, w.y, w.px * 10, 0.3);
    csFig('crowd', takerEl(w.i), DAWN, w.x, w.y - hop + csBob(2.6, w.px, w.moving), w.px, { bare: !w.got, step: csStep(5.2, w.moving), flip: w.flip });
    const hx = w.x + handOff(w.px, w.flip), top = w.y - w.px * 30;
    if (w.k > 0 && !w.got) falling(w.i, w.k, hx, w.y);
    if (w.got) {
      csGlow(hx, top, 80, fruit(w.i), 0.7);
      csRing(hx, top, 8 + csOut(w.since / 0.9) * 150, 1, fruit(w.i), 0.9 * (1 - csRange(w.since, 0, 0.9)), 5);
      csBurst(hx, top, w.since, 18, 500 + w.i * 40, 260, 90, 1.1, csMix(fruit(w.i), [255, 255, 255], 0.4), 5);
    }
  }
  function morning() {
    const r = root(), h = csTreeH();
    field(1, 99);
    csShadow(r.x, r.y + 6, h * 0.34, 0.3);
    csTree(r.x, r.y + 10, h, 1, 1);
    csDrift(44, 71, r.x - h * 0.7, r.y - h, h * 1.4, h, 6, 22, [255, 230, 170], 5, 0.9);
  }
  // Where the player waits while the others choose
  function waitX() { return root().x - handOff(root().px * 1.15, false) + (csTall ? 110 : 190); }

  // ── 4. Everyone takes a staff ───────────────────────────────────────────────
  function drawTaking(t, s) {
    const r = root();
    csCam(0, csLerp(csTall ? -30 : -40, 0, csInOut(csRange(s, 0, 3))), csLerp(0.94, csTall ? 1.02 : 1.14, csInOut(csRange(s, 0, 5))), 0, 0);
    morning();
    // More of them on their way, far off by the castle
    for (let i = 0; i < 10; i++) {
      const k = csFrac(i / 10 + s * 0.03), sd = i % 2 ? 1 : -1, px = csLerp(1.2, 2.5, k), x = csW / 2 + sd * csLerp(20, csW * 0.4, k), y = csVeilGy() + csLerp(12, 40, k);
      csFig('crowd', CS_ELEMENTS[(i * 3) % 8].el, DAWN, x, y + csBob(2.6, px, true), px, { bare: true, step: csStep(5.2, true), flip: sd < 0, a: csRange(k, 0, 0.1) * csRange(1 - k, 0, 0.1) });
    }
    for (let i = 0; i < CS_HOOKS.length; i++) if (i === 3 || s < TAKE[i]) hanging(i, 1);
    const px = r.px * 1.15, list = [];
    [0, 1, 2, 4, 5].forEach(i => { const w = taker(i, s); if (w) list.push(w); });
    list.sort((a, b) => a.y - b.y);
    csShadow(waitX(), r.y + 26, px * 11, 0.35);
    csFig('hero', heroEl(), DAWN, waitX(), r.y + 26, px, { bare: true, flip: true });
    list.forEach(w => drawTaker(w, s));
  }

  // ── 5. The last one ─────────────────────────────────────────────────────────
  function drawLast(t, s) {
    const r = root(), h = csTreeH(), px = r.px * 1.15, take = 4.4, z0 = csTall ? 1.02 : 1.14, rise = csInOut(csRange(s, 7.4, 13));
    const near = csInOut(csRange(s, 0, 4)) * (1 - rise);
    const hook = csHook(3, r.x, 0, h).x, stand = hook - handOff(px, false), walk = csRange(s, 0.6, 2.6), moving = walk > 0 && walk < 1;
    csCam((hook - csW / 2) * 0.6 * near, csLerp((csTall ? 40 : 50) * near, -csH * 0.3, rise), csLerp(csLerp(z0, csTall ? 1.4 : 1.7, near), 1, rise), 0, 0);
    morning();
    const x = csLerp(waitX(), stand, walk), y = r.y + 26, k = csRange(s, take, take + 0.8), got = k >= 1, since = s - take - 0.8;
    const hx = x + handOff(px, false), top = y - px * 30;
    if (k <= 0) hanging(3, 1);
    csShadow(x, y, px * 11, 0.35);
    csFig('hero', heroEl(), DAWN, x, y + csBob(2.6, px, moving), px, { bare: !got, step: csStep(5.2, moving), flip: walk < 1 && stand < waitX() });
    if (k > 0 && !got) falling(3, k, hx, y);
    if (got) {
      for (let i = 0; i < 12; i++) {
        const a = i / 12 * Math.PI * 2 + csSec * 0.14, l = 520 * csOut(since / 0.8);
        csCtx.fillStyle = csRgb([255, 236, 176], 0.24 * (1 - csRange(since, 1.2, 3)));
        csCtx.beginPath(); csCtx.moveTo(hx, top); csCtx.lineTo(hx + Math.cos(a) * l, top + Math.sin(a) * l); csCtx.lineTo(hx + Math.cos(a + 0.16) * l, top + Math.sin(a + 0.16) * l); csCtx.closePath(); csCtx.fill();
      }
      csRing(hx, top, 14 + csOut(since / 1.1) * 520, 1, GOLD, 0.9 * (1 - csRange(since, 0, 1.1)), 7);
      csBurst(hx, top, since, 36, 800, 460, 110, 1.6, [255, 236, 170], 6);
      csGlow(hx, top, 130, GOLD, 0.9);
      csCtx.fillStyle = '#fffbe8'; csCtx.fillRect(hx - px, top - px, px * 2, px * 2);
    }
  }

  // One shot from the meadow on, so there is no cut to black until the very end
  const SCENES = [
    { d: 12, draw: drawThroneLeft, snd: 'ending_1', fadeIn: 1.4, fadeOut: 0, caps: [
      [0.062, 0.492, 'The throne was empty.  It was yours, if you wanted it.'],
      [0.496, 0.900, 'You thought about it for longer than you would like to admit.'] ] },
    { d: 10.5, draw: function (t, s) { drawPlanting(t, s); csWipe(1 + csRange(s, 0, 0.5), 'pillar'); }, snd: 'ending_2', fadeIn: 0, fadeOut: 0, caps: [
      [0.071, 0.568, 'Then you walked outside, and planted your staff in the ground.'],
      [0.700, 0.995, 'The bell did not ring.'] ] },
    { d: 13, draw: drawGrowing, snd: 'ending_3', keep: true, fadeIn: 0, fadeOut: 0, caps: [
      [0.058, 0.403, 'It had been a tree once.  It remembered how.'],
      [0.565, 0.935, 'And in the morning, for the first time, it was tomorrow.'] ] },
    { d: 13, draw: drawTaking, snd: 'ending_4', keep: true, fadeIn: 0, fadeOut: 0, caps: [
      [0.058, 0.324, 'They came from all over the Veil.'],
      [0.458, 0.757, 'There was a staff for every one of them.'] ] },
    { d: 14, draw: drawLast, snd: 'ending_5', keep: true, fadeIn: 0, fadeOut: 1.6, caps: [
      [0.054, 0.387, 'There was one left for you.  It was not like the last one.'],
      [0.511, 0.893, 'Nobody knew what would happen next.  That was the best part.'] ] },
  ];

  window.playEndingCutscene = function (onComplete) {
    csPlay(SCENES, onComplete);
  };
})();
