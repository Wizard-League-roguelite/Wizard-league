// ===== battleArena.js =====
// ─── BATTLE ARENA — where a battle stands: a duelling ring in the zone you are walking through ──
// Uses the cells and the colours of zoneArt.js. The scene is painted once for each battle and size,
// then copied; flames, the crowd and what drifts in the air are drawn over it every frame.
//
//   road    a battle on the way: an old ring, worn and half grown over, different every time
//   rival   the rival's: standing stones and his violet flags
//   trial   a Badge Trial: a stadium with stands, a crowd and the leader's banners

let _arenaCanvas = null, _arenaKey = '', _arenaFires = [], _arenaCrowd = [];

function arenaCell(W, H) { return W < 700 ? 3 : H < 520 ? 2 : Math.max(3, Math.min(6, Math.round(H / 180))); }

function arenaKind() {
  if ((combat.enemies || []).some(e => e.isGym) || combat._isGauntletBoss) return 'trial';
  return combat._isRival ? 'rival' : 'road';
}

function drawBattleArena(ctx, W, H) {
  const el = currentZoneElement || playerElement || 'Earth', kind = arenaKind();
  const key = `${el}|${kind}|${W}|${H}|${battleNumber}|${currentGymIdx}`;
  if (key !== _arenaKey) {
    // A new canvas each time: the copy can lag a frame behind, so the first frame is painted directly
    _arenaCanvas = document.createElement('canvas');
    _arenaCanvas.width = W; _arenaCanvas.height = H;
    _paintArena(_arenaCanvas.getContext('2d'), W, H, el, kind);
    _arenaKey = key;
    _paintArena(ctx, W, H, el, kind);
  } else {
    ctx.drawImage(_arenaCanvas, 0, 0);
  }
  _drawArenaLife(ctx, W, H, el);
}

// ── The ring under the fighters ───────────────────────────────────────────────
function _arenaRing(g, R, look, color, worn, seed) {
  const thick = Math.max(2, Math.round(R.ry * 0.13));
  zaPatch(g, R.x, R.y + thick + 2, Math.round(R.rx * 1.03), R.ry + 2, 'rgba(8,4,16,0.32)', 1);
  const row = (dy, ry, rx) => Math.sqrt(Math.max(0, 1 - Math.pow((dy + 0.5) / ry, 2))) * rx;
  for (let dy = -R.ry; dy < R.ry; dy++) {
    const half = row(dy, R.ry, R.rx);
    if (dy >= 0) { zaR(g, look.stone[2], R.x - half, R.y + dy + 1, half * 2, thick); }
  }
  // The side of the step, in blocks
  for (let a = 0.05; a < Math.PI; a += 0.075) zaR(g, 'rgba(8,4,16,0.4)', R.x + Math.cos(a) * R.rx, R.y + Math.sin(a) * R.ry + 1, 1, thick);
  for (let dy = -R.ry; dy < R.ry; dy++) {
    const half = row(dy, R.ry, R.rx), k = (dy + R.ry) / (R.ry * 2);
    zaR(g, zaMix(look.stone[1], look.stone[2], 0.42 - k * 0.3), R.x - half, R.y + dy, half * 2, 1);
  }
  // Slabs, in rings that get closer together towards the far side
  const rings = [0.3, 0.52, 0.76, 0.95];
  for (let i = 0; i < rings.length; i++) {
    const n = Math.round(R.rx * rings[i] * 5);
    for (let s = 0; s < n; s++) {
      const a = s / n * Math.PI * 2;
      zaR(g, 'rgba(10,6,20,0.42)', R.x + Math.cos(a) * R.rx * rings[i], R.y + Math.sin(a) * R.ry * rings[i], 1, 1);
    }
    const cuts = [8, 14, 20, 28][i], from = i ? rings[i - 1] : 0.02;
    for (let c = 0; c < cuts; c++) {
      const a = (c + (i % 2) * 0.5) / cuts * Math.PI * 2, len = Math.max(2, Math.round((rings[i] - from) * R.rx * Math.max(Math.abs(Math.cos(a)), 0.25)));
      for (let s = 0; s < len; s++) {
        const r = from + (rings[i] - from) * s / len;
        zaR(g, 'rgba(10,6,20,0.34)', R.x + Math.cos(a) * R.rx * r, R.y + Math.sin(a) * R.ry * r, 1, 1);
      }
      // Some slabs are paler, some are gone and the ground shows
      const mid = (from + rings[i]) / 2, sa = a + Math.PI / cuts, roll = csHash(seed + i * 40 + c);
      const px = R.x + Math.cos(sa) * R.rx * mid, py = R.y + Math.sin(sa) * R.ry * mid, w = (rings[i] - from) * R.rx * 0.34;
      if (roll > 0.72) { g.globalAlpha = 0.34; zaPatch(g, px, py, w, Math.max(2, Math.round(w * 0.2)), look.stone[0], c); g.globalAlpha = 1; }
      else if (worn && roll < 0.2) { zaPatch(g, px, py, w * 0.8, Math.max(2, Math.round(w * 0.19)), look.ground[2], c); zaPatch(g, px, py, w * 0.6, Math.max(1, Math.round(w * 0.12)), look.ground[1], c + 2); }
    }
  }
  // The rim catches the light on the far side
  for (let a = Math.PI; a < Math.PI * 2; a += 0.6 / R.rx) zaR(g, look.stone[0], R.x + Math.cos(a) * R.rx, R.y + Math.sin(a) * R.ry, 1, 1);
  for (let a = 0; a < Math.PI; a += 0.6 / R.rx) if (!worn || csHash(Math.floor(a * 14) + seed) > 0.22) zaR(g, look.stone[0], R.x + Math.cos(a) * R.rx, R.y + Math.sin(a) * R.ry, 1, 1);
  // The mark in the middle: a circle and a star in the zone's colour
  const inlay = (r, a) => zaR(g, color, R.x + Math.cos(a) * R.rx * r, R.y + Math.sin(a) * R.ry * r, worn ? 1 : 2, 1);
  g.globalAlpha = worn ? 0.6 : 0.95;
  for (let a = 0; a < Math.PI * 2; a += 1 / (R.rx * 0.64)) if (!worn || csHash(Math.floor(a * 9) + seed) > 0.3) inlay(0.64, a);
  const pts = [];
  for (let i = 0; i < 8; i++) pts.push({ x: Math.cos((i + 0.5) * Math.PI / 4) * 0.62, y: Math.sin((i + 0.5) * Math.PI / 4) * 0.62 });
  g.globalAlpha = worn ? 0.36 : 0.8;
  for (let i = 0; i < 8; i++) {
    const p = pts[i], q = pts[(i + 3) % 8], n = Math.round(R.rx * 1.15);
    for (let s = 0; s < n; s++) if (!worn || csHash(Math.floor(s / 7) + i * 20 + seed) > 0.34) zaR(g, color, R.x + (p.x + (q.x - p.x) * s / n) * R.rx, R.y + (p.y + (q.y - p.y) * s / n) * R.ry, 1, 1);
  }
  g.globalAlpha = 1;
}

const ARENA_HATS = ['#c84838', '#3c78c8', '#48a048', '#d8b030', '#9058c8', '#48b0b8', '#c87838', '#b8b8c8'];

// ── The stands of a Badge Trial ───────────────────────────────────────────────
function _arenaStands(g, W, hz, s, look, color, seed) {
  const n = v => Math.max(1, Math.round(v * s)), rows = 3, rh = n(7), base = hz + n(3), top = base - n(11) - rows * rh;
  // The arcade along the top
  zaBricks(g, 0, top - n(13), W, n(13), look.stone, seed);
  zaR(g, look.stone[0], 0, top - n(14), W, n(1.4));
  for (let x = n(6); x < W; x += n(17)) {
    for (let r = 0; r < n(10); r++) {
      const k = Math.max(0, (r / n(10) - 0.5) * 2), half = n(5) * Math.sqrt(1 - k * k);
      zaR(g, zaMix(look.sky[1], look.sky[2], 0.3), x + n(4) - half, top - 1 - r, half * 2, 1);
    }
  }
  for (let x = 0; x < W; x += n(8)) zaR(g, look.stone[1], x, top - n(16.5), n(4), n(3));
  // Rows of seats, and who sits in them
  for (let r = 0; r < rows; r++) {
    const y = top + r * rh;
    zaR(g, zaMix(look.stone[2], '#0c0814', 0.5 - r * 0.11), 0, y, W, rh); zaR(g, look.stone[2], 0, y + rh - n(1.4), W, n(1.4));
    for (let x = (r % 2) * n(3); x < W; x += n(6)) if (csHash(seed + x * 3 + r * 91) > 0.26) {
      const beat = seed + x * 7 + r * 13, hat = ARENA_HATS[Math.floor(csHash(beat) * 8)], shade = 0.42 - r * 0.12;
      _arenaCrowd.push({ x: x + csHash(x + r) * 2, y: y + rh - n(1.4), beat: beat, robe: zaMix(hat, '#140c1c', shade + 0.25), hat: zaMix(hat, '#140c1c', shade), face: zaMix('#e4b088', '#140c1c', shade) });
    }
  }
  // The wall round the floor, with the leader's banners
  zaBricks(g, 0, base - n(11), W, n(13), look.stone, seed + 4);
  zaR(g, look.stone[0], 0, base - n(11), W, n(1.6));
  for (let x = n(13); x < W; x += n(34)) zaBanner(g, x, base - n(10), n(7), n(12), color);
}

function _drawSpectator(g, c, s, t) {
  const n = v => Math.max(1, Math.round(v * s));
  const y = c.y - (Math.sin(t * (2.4 + csFrac(c.beat * 0.37) * 2) + c.beat) > 0.72 ? 1 : 0);
  zaR(g, c.robe, c.x, y - n(2), n(4), n(2));
  zaR(g, c.face, c.x + n(1), y - n(3.4), n(2), n(1.6));
  zaR(g, c.hat, c.x, y - n(4), n(4), 1);
  zaR(g, c.hat, c.x + n(1), y - n(6), n(2), n(2));
}

// A stone that stands on its own at the edge of the rival's ring
function _arenaMonolith(g, x, y, s, look, seed) {
  const h = Math.round((19 + csHash(seed) * 8) * s), w = Math.round(8 * s);
  zaShade(g, x + 2 * s, y, 8 * s);
  for (let r = 0; r < h; r++) {
    const half = w / 2 * (r > h - 4 * s ? 0.7 : 1) + (csHash(seed + Math.floor(r / 3)) - 0.5) * s;
    zaR(g, look.stone[1], x - half, y - r, half * 2, 1); zaR(g, look.stone[0], x - half, y - r, half * 0.6, 1); zaR(g, look.stone[2], x + half * 0.4, y - r, half * 0.6, 1);
  }
  [0.34, 0.5, 0.66].forEach(k => zaR(g, '#b07cff', x - s, y - h * k, 2 * s, Math.max(1, s)));
}

// ── The whole scene ───────────────────────────────────────────────────────────
function _paintArena(ctx, W, H, el, kind) {
  const u = arenaCell(W, H), look = zoneLook(el), CW = Math.ceil(W / u), CH = Math.ceil(H / u);
  const upright = W < 700 && H > W, low = !upright && H < 520;
  const s = upright ? 0.95 : low ? 0.9 : 1.15, seed = 11 + battleNumber * 7 + currentGymIdx * 31;
  const hz = Math.round(CH * _horizonFrac());
  const flip = battleNumber % 2 === 0;
  _fitBattle(W, H, (combat.enemies || []).length);
  const back = _enemyFeet / u, front = _playerFeet / u;
  // Wide enough for both sides to stand on
  const R = { x: Math.round(CW * 0.49), y: Math.round((back + front) / 2 + (upright ? 1 : 2)), rx: Math.round(CW * (upright ? 0.6 : 0.46)), ry: Math.round((front - back) / 2 + (low ? 9 : 13)) };
  const color = kind === 'trial' ? ((currentGymDef() || {}).color || look.accent) : kind === 'rival' ? '#b07cff' : look.accent;
  _arenaFires = []; _arenaCrowd = [];

  ctx.save();
  ctx.scale(u, u);
  const g = ctx;
  zaBackdrop(g, el, CW, hz, flip ? 0.8 : 0.22, s * (upright ? 0.95 : 0.92), seed);

  // The ground, darker and coarser as it comes closer
  const top = look.isles ? zaMix(look.liquid[1], look.liquid[2], 0.4) : look.far[1];
  for (let y = hz; y < CH; y += 2) {
    const k = (y - hz) / (CH - hz);
    zaR(g, k < 0.1 ? zaMix(top, look.ground[1], k / 0.1) : zaMix(look.ground[1], look.ground[2], (k - 0.1) * 0.9), 0, y, CW, 2);
  }
  for (let i = 0; i < CW * 0.5; i++) {
    const k = csHash(i * 1.9 + seed), y = hz + 5 + k * k * (CH - hz), near = 0.3 + k * k * 1.2;
    g.globalAlpha = 0.36;
    zaPatch(g, csHash(i + seed) * CW, y, (8 + csHash(i + 4) * 20) * near, Math.max(1, Math.round((2 + csHash(i + 7) * 3) * near)), csHash(i + 2) > 0.5 ? look.ground[0] : look.ground[2], i);
  }
  g.globalAlpha = 1;

  if (kind === 'trial') _arenaStands(g, CW, hz, s, look, color, seed);
  else {
    // The edge of the woods, right behind the ring
    for (let i = 0; i < CW / 9; i++) {
      const x = (i + csHash(i + seed)) * 9, side = Math.abs(x / CW - 0.5) * 2;
      if (csHash(i * 3 + seed) < 0.3 + side * 0.5) zaProp(g, look.trees[Math.floor(csHash(i + seed + 3) * 3)], Math.round(x), hz + 3 + Math.round(csHash(i + 8) * 5), s * (0.7 + side * 0.4), look, seed + i * 5);
    }
  }

  _arenaRing(g, R, look, color, kind === 'road', seed);

  // What stands round the ring, from the back to the front
  const things = [];
  const add = (x, y, size, what) => { things.push({ x: Math.round(x), y: Math.round(y), s: size, what: what }); };
  const edge = a => ({ x: R.x + Math.cos(a) * R.rx * 1.07, y: R.y + Math.sin(a) * R.ry * 1.1 });
  if (kind === 'trial') {
    [-2.62, -0.52].concat(upright ? [] : [-2.95, -0.19]).forEach((a, i) => { const p = edge(a); add(csClamp(p.x, 7, CW - 7), p.y, s * (i < 2 ? 1.2 : 1.6), 'fire'); });
  } else if (kind === 'rival') {
    [-2.7, -2.25, -1.75, -1.3, -0.85, -0.4].forEach(a => { const p = edge(a); add(csClamp(p.x, 6, CW - 6), p.y, s, 'stone'); });
    [-2.95, -0.18].forEach(a => { const p = edge(a); add(csClamp(p.x, 9, CW - 12), p.y, s, 'flag'); });
  } else {
    [-2.6, -0.55].forEach((a, i) => { const p = edge(a); if (csHash(seed + i) > 0.25) add(csClamp(p.x, 7, CW - 7), p.y, s * 1.1, 'fire'); });
    if (csHash(seed + 6) > 0.5) { const p = edge(-1.95 + csHash(seed) * 0.8); add(p.x, p.y, s * 0.8, 'pillar'); }
  }
  for (let i = 0; i < 16; i++) {
    const left = i % 2 === 0, k = csHash(seed + i * 9), y = hz + 12 + k * (CH * 0.86 - hz), near = 0.9 + (y - hz) / (CH - hz) * 1.1;
    const x = left ? csHash(seed + i * 4) * CW * 0.13 : CW - csHash(seed + i * 4) * CW * 0.13;
    const out = Math.pow((x - R.x) / (R.rx + 8 * near), 2) + Math.pow((y - R.y) / (R.ry + 5), 2) > 1;
    if (out) add(x, y, s * near, kind === 'trial' ? 'rock' : look.trees[Math.floor(csHash(seed + i * 6) * 3)]);
  }
  things.sort((a, b) => a.y - b.y);
  things.forEach((o, i) => {
    if (o.what === 'fire') { zaBrazier(g, o.x, o.y, o.s, look); _arenaFires.push({ x: o.x, y: o.y - 10 * o.s, s: o.s }); }
    else if (o.what === 'stone') _arenaMonolith(g, o.x, o.y, o.s, look, seed + i);
    else if (o.what === 'pillar') { zaShade(g, o.x + 2, o.y, 8); zaBricks(g, o.x - 4, o.y - 14, 8, 14, look.stone, seed); zaR(g, look.stone[0], o.x - 5, o.y - 1, 10, 1); zaLump(g, o.x + 11, o.y - 1, 5, 3, look.stone, seed); }
    else if (o.what === 'flag') { zaR(g, '#4c3020', o.x - 1, o.y - 30 * o.s, 2, 30 * o.s); zaBanner(g, o.x + 1, o.y - 29 * o.s, 9 * o.s, 17 * o.s, '#8c5ce0'); }
    else zaProp(g, o.what, o.x, o.y, o.s, look, seed + i * 3);
  });
  for (let i = 0; i < CW / 7; i++) {
    const x = csHash(seed + i * 2.7) * CW, k = csHash(seed + i * 5.3), y = hz + 8 + k * (CH - hz - 8);
    if (Math.pow((x - R.x) / (R.rx + 3), 2) + Math.pow((y - R.y) / (R.ry + 3), 2) > 1) zaCover(g, Math.round(x), Math.round(y), 1 + k, look, i + seed);
  }
  ctx.restore();
}

// ── What moves ────────────────────────────────────────────────────────────────
function _drawArenaLife(ctx, W, H, el) {
  const u = arenaCell(W, H), t = performance.now() / 1000;
  ctx.save();
  ctx.scale(u, u);
  const s = W < 700 && H > W ? 0.95 : H < 520 ? 0.9 : 1.15;
  _arenaCrowd.forEach(c => _drawSpectator(ctx, c, s, t));
  _arenaFires.forEach((f, i) => {
    const r = Math.round((15 + Math.sin(t * 7 + i * 2)) * f.s);
    zaPatch(ctx, Math.round(f.x), Math.round(f.y), r, Math.round(r * 0.8), 'rgba(255,150,60,0.07)', 0);
    zaPatch(ctx, Math.round(f.x), Math.round(f.y), Math.round(r * 0.55), Math.round(r * 0.5), 'rgba(255,180,80,0.12)', 0);
    zaFlame(ctx, f.x, f.y, f.s, t, i);
  });
  ctx.restore();
  // Far lightning, now and then
  if (el === 'Lightning') {
    const beat = csFrac(t / 6.5);
    if (beat < 0.03 || (beat > 0.05 && beat < 0.065)) { ctx.fillStyle = 'rgba(200,210,255,0.16)'; ctx.fillRect(0, 0, W, Math.round(H * _horizonFrac())); }
  }
  drawZoneAir(ctx, el, W, H, 0, u, t, W < 700 ? 16 : 30);
}
