// ===== ending_cutscene.js =====
// After the Game Master is beaten: he offers the player the throne (playThroneOffer), the player
// chooses (showEndingChoice), and if they plant the staff the rest plays (playEndingCutscene):
// the planting → the tree grows and morning comes → wizards take their staffs, and the door is
// open → the last one.
// Places are in cutsceneSets.js; the player, camera and drawing helpers are in cutsceneKit.js.

(function () {
  'use strict';

  const HALL  = { id: 'endhall', shade: [18, 12, 44], k: 0.46, rim: [196, 170, 255], side: 1 };
  const NIGHT = { id: 'endnight', shade: [24, 12, 58], k: 0.34, rim: [226, 160, 255], side: -1 };
  const DAWN  = { id: 'enddawn', shade: [70, 40, 70], k: 0.14, rim: [255, 232, 176], side: 1 };

  const TAKING = 14.6;  // length of scene 4
  const SLAM = 4.6;     // second of scene 2 at which the staff goes into the ground
  const GOLD = [255, 214, 120];

  function heroEl() { return playerElement || 'Water'; }

  // ── 1. The empty throne ─────────────────────────────────────────────────────
  function drawThroneLeft(t, s) {
    const gy = csH * (csTall ? 0.52 : 0.6), x = csW / 2, y = gy - 44;
    csCam(0, csLerp(-60, -gy * 0.1, csInOut(csRange(s, 0, 6))), csLerp(1.02, 1.2, csInOut(csRange(s, 0, 9))), 0, 0);
    csHall(gy, 1);
    csDial(x, y - 120, 170, [214, 190, 255], 0.3 + 0.1 * Math.sin(csSec * 1.7), -csSec * 0.12);
    csShaft(x, y - 420, 50, 230, 430, 0, [226, 210, 255], 0.34);
    csThrone(x, y, 1.1);
    // He has stood up from it, with his hood down, and holds out a hand to the empty seat
    const gp = 4.6, gx = x + (csTall ? 128 : 150), gy2 = gy + 22, off = csInOut(csRange(s, 0.6, 1.8));
    csShadow(gx, gy2, gp * 12, 0.4);
    csFig('host', '', { id: 'host', shade: [18, 12, 44], k: 0.2, rim: [226, 210, 255], side: -1 }, gx, gy2, gp, {});
    for (let i = 0; i <= 7; i++) {
      csCtx.fillStyle = i > 5 ? '#d8b498' : (i % 2 ? '#33295c' : '#4c3f80');
      csCtx.fillRect(gx - 8 * gp - i * 6 * off - gp * 1.3, gy2 - 14 * gp + i * (6 - 8 * off) - gp * 1.3, gp * 2.6, gp * 2.6);
    }
    // The player, looking at it
    const px = csTall ? 5 : 4.8, fy = gy + 108, hx = x;
    csShadow(hx, fy, px * 11, 0.45);
    csFig('hero', heroEl(), HALL, hx, fy + csBob(2.6, px, false), px, { step: csStep(5.2, false) });
    csGlow(hx - px * 9, fy - px * 30, 130, [226, 160, 255], 0.8);
    csDrift(26, 61, 0, csH * 0.1, csW, csH * 0.7, 4, 9, [206, 190, 255], 3, 0.5);
    csFlat();
    csCtx.fillStyle = csRgb([8, 4, 26], 0.2); csCtx.fillRect(0, 0, csW, csH);
  }

  // Scenes 2 to 5 are one long shot in the meadow. The dial and the tree stay where they are.
  function root() { return { x: csW / 2, y: csVeilGy() + csH * (csTall ? 0.09 : 0.13), px: (csTall ? 4.6 : 4.4) }; }
  function handOff(px, flip) { return (flip ? 9 : -9) * px; }

  // Cracks of light in the ground around the staff
  function veins(r, after, show) {
    if (show <= 0) return;
    for (let i = 0; i < 9; i++) {
      const a = i / 9 * Math.PI * 2 + 0.3, l = csOut(after / 2.4) * (130 + csHash(i) * 150);
      csCtx.strokeStyle = csRgb([244, 214, 255], (0.75 - 0.3 * Math.sin(csSec * 3 + i)) * show); csCtx.lineWidth = 3;
      csCtx.beginPath(); csCtx.moveTo(r.x, r.y + 6);
      for (let k = 1; k <= 5; k++) csCtx.lineTo(r.x + Math.cos(a + (csHash(i * 7 + k) - 0.5) * 0.5) * l * k / 5, r.y + 6 + Math.sin(a + (csHash(i * 7 + k) - 0.5) * 0.5) * l * k / 5 * 0.24);
      csCtx.stroke();
    }
  }

  // ── 2. The planting ─────────────────────────────────────────────────────────
  function drawPlanting(t, s) {
    const r = root(), px = r.px * 1.15, len = px * 29, after = s - SLAM;
    const near = csInOut(csRange(s, 0, 4.4)) * (1 - csInOut(csRange(s, 5.6, 8)));
    csCam(0, (csTall ? 50 : 60) * near, 1 + (csTall ? 0.25 : 0.5) * near, 0, after > 0 ? 13 * Math.exp(-after * 3.4) : 0);
    // The dial turns until the staff goes in, then stops
    csVeil(0.5, 1 + Math.min(s, SLAM) * 0.09);
    const walk = csRange(s, 0, 2.6), moving = s < 2.6, hx = csLerp(r.x - csW * 0.42, r.x, walk) - handOff(px, false);
    const raise = csInOut(csRange(s, 3.1, 4)) * (s < SLAM - 0.16 ? 1 : 1 - csRange(s, SLAM - 0.16, SLAM));
    if (after > 0) {
      // Light runs out through the ground
      csCtx.save(); csCtx.translate(r.x, r.y + 6); csCtx.scale(1, 0.24);
      csGlow(0, 0, 120 + 330 * csOut(after / 2), [220, 160, 255], 0.7); csCtx.restore();
      veins(r, after, 1);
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
    veins(r, 9, 1 - csRange(s, 1, 4));
    csShadow(r.x, r.y + 6, h * 0.34 * csRange(g, 0.2, 0.9), 0.3);
    drawDoor(csInOut(csRange(s, 10, 12.6)));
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

  // ── The door he came in by, back again now that a day has ended ──────────────
  function door() { return { x: csW / 2 - csW * (csTall ? 0.33 : 0.36), y: csVeilGy() + (csTall ? 34 : 30), h: csTall ? 170 : 200 }; }
  function drawDoor(power) {
    if (power <= 0) return;
    const d = door();
    csCtx.save(); csCtx.globalAlpha = csRange(power, 0, 0.3);
    csCtx.save(); csCtx.translate(d.x, d.y + 4); csCtx.scale(1, 0.22); csGlow(0, 0, 170, [190, 120, 255], 0.6 * power); csCtx.restore();
    csPortal(d.x, d.y, d.h, power, true);
    csCtx.restore();
  }

  // ── The staffs on the tree. Number 3 is the player's. ────────────────────────
  const TAKERS = ['Fire', 'Nature', 'Lightning', '', 'Water', 'host']; // the last is the old Game Master
  const TAKE = [3, 7.4, 5.2, 0, 4.1, 10.6];   // second of scene 4 at which each one is taken
  function takerEl(i) { return TAKERS[i] === heroEl() ? 'Plasma' : TAKERS[i]; } // nobody looks like the player
  function fruit(i) { return i === 3 ? GOLD : i === 5 ? [220, 150, 255] : CS_ELEMENTS.find(e => e.el === takerEl(i)).c; }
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
    const come = csRange(s, at - 3.4, at - 0.7);
    // Three of them go home through the door, and so does he. The other two stay.
    const home = i !== 4, go = i === 5 ? csRange(s, at + 2.4, at + 8.4) : csRange(s, at + 1.6, at + 6.2);
    if (go >= 1) return null;
    const x0 = csLerp(stand + sd * csW * 0.6, stand, come), d = door(), left = home || sd < 0;
    return {
      i: i, x: home ? csLerp(x0, d.x, go) : x0 + go * csW * 0.75, y: home ? csLerp(y, d.y + 4, go) : y + go * 60, px: px * (home ? csLerp(1, 0.62, go) : 1 + go * 0.25),
      a: home ? 1 - csRange(go, 0.93, 1) : 1, moving: go > 0 || (come > 0 && come < 1), flip: go > 0 ? left : flipIn, got: s >= at + 0.6, k: csRange(s, at, at + 0.6), since: s - at - 0.6,
    };
  }
  function drawTaker(w, s) {
    const hop = w.k > 0 && w.k < 1 ? Math.sin(w.k * Math.PI) * 12 : 0;
    csShadow(w.x, w.y, w.px * 10, 0.3);
    const y = w.y - hop + csBob(2.6, w.px, w.moving), o = { bare: !w.got, step: csStep(5.2, w.moving), flip: w.flip, a: w.a };
    if (w.i === 5) {
      csFig('host', '', { id: 'freed', shade: [70, 40, 70], k: 0.1, rim: [255, 232, 176], side: 1 }, w.x, y, w.px, { flip: w.flip, a: w.a });
      if (w.got && w.a > 0.5) csStaff(w.x + handOff(w.px, w.flip) * 1.25, y, w.px * 29, 0, 0.5);
    } else csFig('crowd', takerEl(w.i), DAWN, w.x, y, w.px, o);
    const hx = w.x + handOff(w.px, w.flip), top = w.y - w.px * 30;
    if (w.k > 0 && !w.got) falling(w.i, w.k, hx, w.y);
    if (w.got) {
      csGlow(hx, top, 80, fruit(w.i), 0.7 * w.a);
      csRing(hx, top, 8 + csOut(w.since / 0.9) * 150, 1, fruit(w.i), 0.9 * (1 - csRange(w.since, 0, 0.9)), 5);
      csBurst(hx, top, w.since, 18, 500 + w.i * 40, 260, 90, 1.1, csMix(fruit(w.i), [255, 255, 255], 0.4), 5);
    }
  }
  function morning() {
    const r = root(), h = csTreeH();
    field(1, 99);
    drawDoor(1);
    csShadow(r.x, r.y + 6, h * 0.34, 0.3);
    csTree(r.x, r.y + 10, h, 1, 1);
    csDrift(44, 71, r.x - h * 0.7, r.y - h, h * 1.4, h, 6, 22, [255, 230, 170], 5, 0.9);
  }
  // More of them on their way, far off by the castle
  function farCrowd(s) {
    for (let i = 0; i < 10; i++) {
      const k = csFrac(i / 10 + s * 0.03), sd = i % 2 ? 1 : -1, px = csLerp(1.2, 2.5, k), x = csW / 2 + sd * csLerp(20, csW * 0.4, k), y = csVeilGy() + csLerp(12, 40, k);
      csFig('crowd', CS_ELEMENTS[(i * 3) % 8].el, DAWN, x, y + csBob(2.6, px, true), px, { bare: true, step: csStep(5.2, true), flip: sd < 0, a: csRange(k, 0, 0.1) * csRange(1 - k, 0, 0.1) });
    }
  }
  // Where the player waits while the others choose
  function waitX() { return root().x - handOff(root().px * 1.15, false) + (csTall ? 110 : 190); }

  // and where they step to, so the old Game Master has room
  function asideX() { return root().x - handOff(root().px * 1.15, false) + (csTall ? 0 : 30); }

  // ── 4. Everyone takes a staff ───────────────────────────────────────────────
  function drawTaking(t, s) {
    const r = root();
    csCam(0, csLerp(csTall ? -30 : -40, 0, csInOut(csRange(s, 0, 3))), csLerp(0.94, csTall ? 1.02 : 1.14, csInOut(csRange(s, 0, 5))), 0, 0);
    morning();
    farCrowd(s);
    for (let i = 0; i < CS_HOOKS.length; i++) if (i === 3 || s < TAKE[i]) hanging(i, 1);
    const px = r.px * 1.15, list = [];
    [0, 1, 2, 4, 5].forEach(i => { const w = taker(i, s); if (w) list.push(w); });
    list.sort((a, b) => a.y - b.y);
    const step = csRange(s, 7.9, 9.2), moving = step > 0 && step < 1, hx = csLerp(waitX(), asideX(), step);
    csShadow(hx, r.y + 26, px * 11, 0.35);
    csFig('hero', heroEl(), DAWN, hx, r.y + 26 + csBob(2.6, px, moving), px, { bare: true, flip: step < 1 || s > 12.6, step: csStep(5.2, moving) });
    list.forEach(w => drawTaker(w, s));
  }

  // ── 5. The last one ─────────────────────────────────────────────────────────
  function drawLast(t, s) {
    const r = root(), h = csTreeH(), px = r.px * 1.15, take = 7.4, z0 = csTall ? 1.02 : 1.14, rise = csInOut(csRange(s, 10.4, 15.6));
    const look = csInOut(csRange(s, 0, 1.6)) * (1 - csInOut(csRange(s, 4.4, 6.6))), near = csInOut(csRange(s, 4.4, 7)) * (1 - rise);
    const hook = csHook(3, r.x, 0, h).x, stand = hook - handOff(px, false), walk = csRange(s, 5, 6.8), moving = walk > 0 && walk < 1;
    // First to the door, where the old Game Master is leaving, then to the last staff
    csCam((hook - csW / 2) * 0.6 * near - csW * (csTall ? 0.16 : 0.12) * look, csLerp((csTall ? 40 : 50) * near + 14 * look, -csH * 0.3, rise), csLerp(csLerp(z0, csTall ? 1.4 : 1.7, near), 1, rise) + 0.2 * look, 0, 0);
    morning();
    farCrowd(s + TAKING);
    const old = taker(5, s + TAKING);
    if (old) drawTaker(old, s);
    const x = csLerp(asideX(), stand, walk), y = r.y + 26, k = csRange(s, take, take + 0.8), got = k >= 1, since = s - take - 0.8;
    const hx = x + handOff(px, false), top = y - px * 30;
    if (k <= 0) hanging(3, 1);
    csShadow(x, y, px * 11, 0.35);
    csFig('hero', heroEl(), DAWN, x, y + csBob(2.6, px, moving), px, { bare: !got, step: csStep(5.2, moving), flip: walk < 1 && (s < 4.6 || stand < asideX()) });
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

  // Stops while the player is still looking at the throne, because the choice comes next
  const OFFER = [
    { d: 11.2, draw: drawThroneLeft, snd: 'ending_1', caps: [
      [0.059, 0.577, '“You won.  The throne is yours now.  That has always been the rule.”'],
      [0.657, 0.995, 'You thought about it for longer than you would like to admit.'] ] },
  ];
  const SCENES = [
    { d: 8.6, draw: drawPlanting, snd: 'ending_2', caps: [
      [0.076, 0.721, 'Instead, you walked outside, and planted the staff in the ground.'] ] },
    { d: 14.4, draw: drawGrowing, snd: 'ending_3', keep: true, caps: [
      [0.052, 0.364, 'It had been a tree once.  It remembered how.'],
      [0.483, 0.757, 'Morning came.  The bell did not ring.'],
      [0.760, 0.997, 'For the first time, it was tomorrow.'] ] },
    { d: 14.6, draw: drawTaking, snd: 'ending_4', keep: true, caps: [
      [0.051, 0.288, 'They came from all over the Veil.'],
      [0.353, 0.619, 'There was a staff for every one of them.'],
      [0.777, 0.947, 'Even him.'] ] },
    { d: 15.8, draw: drawLast, snd: 'ending_5', keep: true, caps: [
      [0.028, 0.302, 'The door had come back.  You could have gone home.'],
      [0.313, 0.649, 'But there was one staff left, and it was not like the last one.'],
      [0.680, 0.997, 'Nobody knew what would happen next.  That was the best part.'] ] },
  ];

  window.playThroneOffer = function (onComplete) {
    csPlay(OFFER, onComplete);
  };
  window.playEndingCutscene = function (onComplete) {
    csPlay(SCENES, onComplete);
  };
})();
