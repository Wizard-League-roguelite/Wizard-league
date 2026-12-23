// ===== zoneLand.js =====
// ─── ZONE LAND — the ground of the zone map: hills, rivers or islands, roads, and the leader's hall ──
// Uses the cells and the colours of zoneArt.js.

const LAND_LEDGES = [3.5, 6.5, 9.5, 12.4];   // the land steps up after these stops

function mapCell(W) { return W < 700 ? 2 : 3; }

// Smooth random hills between 0 and 1, for where the woods and the bare ground are
function _landNoise(x, y, seed) {
  const i = Math.floor(x), j = Math.floor(y), fx = x - i, fy = y - j;
  const at = (a, b) => csHash(a * 7.3 + b * 31.1 + seed);
  const sx = fx * fx * (3 - 2 * fx), sy = fy * fy * (3 - 2 * fy);
  const top = at(i, j) * (1 - sx) + at(i + 1, j) * sx, low = at(i, j + 1) * (1 - sx) + at(i + 1, j + 1) * sx;
  return top * (1 - sy) + low * sy;
}

function _riverX(y, L) {
  const k = csClamp((y - L.hz) / (L.H - L.hz), 0, 1);
  const wind = 0.5 + 0.33 * Math.sin(k * 9.5 + L.seed) + 0.05 * Math.sin(k * 31);
  return L.W * csLerp(0.2, wind, Math.min(1, k * 9));
}
// half: half its width on this row, more where it runs across the slope
function _landRiver(y, L) {
  const k = csClamp((y - L.hz) / (L.H - L.hz), 0, 1), lean = (_riverX(y + 2, L) - _riverX(y - 2, L)) / 4;
  return { x: _riverX(y, L), half: (1.5 + Math.min(1, k * 5) * L.W * 0.01 + Math.sin(k * 40) * 0.6) * Math.min(3, Math.sqrt(1 + lean * lean)) };
}
function _inRiver(x, y, L, room) {
  const r = _landRiver(y, L);
  return Math.abs(x - r.x) < r.half + room;
}

function _ledgeAt(i, x, L) {
  const y = L.tierY(LAND_LEDGES[i]) + Math.sin(x * 0.035 + i * 2 + L.seed) * 5 + Math.sin(x * 0.11 + i) * 1.6;
  return { y: Math.round(y), h: Math.round(csClamp(_landNoise(x / 34, i * 5.5, L.seed) * 2.2 - 0.5, 0, 1) * 8) };
}
function _onLedge(x, y, L) {
  return LAND_LEDGES.some((t, i) => { const e = _ledgeAt(i, x, L); return e.h > 0 && y > e.y - 2 && y < e.y + e.h + 5; });
}

function _landIsle(p, L) {
  return { x: p.x, y: p.y + 6, rx: (L.W < 260 ? 23 : 31) + csHash(p.x) * 6, ry: 14 + csHash(p.y) * 3 };
}

// ── Solid ground, with steps in it and a river through it ─────────────────────
function _drawFirmLand(g, L) {
  const look = L.look, W = L.W, H = L.H, hz = L.hz;
  for (let y = hz; y < H; y += 3) {
    const k = (y - hz) / (H - hz);
    zaR(g, k < 0.12 ? zaMix(look.far[1], look.ground[1], k / 0.12) : zaMix(look.ground[1], look.ground[2], (k - 0.12) * 0.55), 0, y, W, 3);
  }
  for (let i = 0; i < W * H / 2600; i++) {
    const x = csHash(i + L.seed) * W, y = hz + 12 + csHash(i * 2.1 + L.seed) * (H - hz - 12), light = csHash(i + 70) > 0.5;
    g.globalAlpha = 0.34;
    zaPatch(g, x, y, 10 + csHash(i + 9) * 22, 3 + Math.round(csHash(i + 5) * 6), light ? look.ground[0] : look.ground[2], i);
  }
  g.globalAlpha = 1;

  for (let i = 0; i < LAND_LEDGES.length; i++) {
    for (let x = 0; x < W; x++) {
      const e = _ledgeAt(i, x, L);
      if (e.h < 1) continue;
      const crack = csHash(Math.floor(x / 3) + i * 50);
      zaR(g, look.ground[0], x, e.y - 2, 1, 2);
      zaR(g, look.cliff[1], x, e.y, 1, e.h);
      zaR(g, look.cliff[0], x, e.y, 1, crack > 0.6 ? Math.ceil(e.h * 0.7) : 1);
      if (crack < 0.22) zaR(g, look.cliff[2], x, e.y, 1, e.h);
      zaR(g, look.cliff[2], x, e.y + e.h - 1, 1, 1);
      zaR(g, 'rgba(8,4,16,0.26)', x, e.y + e.h, 1, 3);
    }
  }

  for (let y = hz + 1; y < H; y++) {
    const r = _landRiver(y, L), l = Math.round(r.x - r.half), w = Math.round(r.half * 2);
    const fall = LAND_LEDGES.some((t, i) => { const e = _ledgeAt(i, Math.round(r.x), L); return y >= e.y && y < e.y + e.h; });
    zaR(g, look.shore, l - 2, y, w + 4, 1);
    zaR(g, look.liquid[2], l, y, w, 1);
    zaR(g, look.liquid[1], l + 1, y, Math.max(1, w - 1), 1);
    if (fall) for (let x = 0; x < w; x += 2) zaR(g, look.liquid[0], l + x, y, 1, 1);
    else if (csHash(y + L.seed) > 0.6) zaR(g, look.liquid[0], l + 1 + csHash(y * 1.7) * (w - 4), y, 2 + csHash(y) * 3, 1);
  }
}

// ── Islands: in the sea, or in the sky ────────────────────────────────────────
function _drawIsles(g, L) {
  const look = L.look, W = L.W, H = L.H, hz = L.hz, sky = L.el === 'Air';
  for (let y = hz; y < H; y += 3) zaR(g, zaMix(look.liquid[1], look.liquid[2], Math.min(1, (y - hz) / (H - hz) * 1.6)), 0, y, W, 3);
  for (let i = 0; i < W * H / (sky ? 5200 : 420); i++) {
    const x = csHash(i + L.seed) * W, y = hz + 4 + csHash(i * 2.1 + L.seed) * (H - hz);
    if (sky) { g.globalAlpha = 0.55; zaCloud(g, x, y, 34 + csHash(i) * 50, ['#f4f8ff', look.liquid[1], look.liquid[2]], i); }
    else { g.globalAlpha = 0.4; zaR(g, look.liquid[0], x, y, 3 + csHash(i) * 7, 1); zaR(g, look.liquid[2], x + 1, y + 1, 3 + csHash(i) * 6, 1); }
  }
  g.globalAlpha = 1;

  const isles = L.isles.slice().sort((a, b) => a.y - b.y);
  isles.forEach((s, n) => {
    if (sky) {
      const deep = Math.round(s.ry * 1.5);
      for (let r = 0; r < deep; r++) {
        const half = s.rx * Math.pow(1 - r / deep, 0.62) + Math.sin(r * 1.9 + n) * 1.6, l = Math.round(s.x - half), w = Math.round(half * 2);
        zaR(g, look.cliff[1], l, s.y + r, w, 1); zaR(g, look.cliff[0], l, s.y + r, w * 0.3, 1); zaR(g, look.cliff[2], l + w * 0.72, s.y + r, w * 0.28, 1);
      }
    } else {
      zaPatch(g, s.x, s.y + 3, s.rx + 7, s.ry + 6, look.shore, n);
      zaPatch(g, s.x, s.y + 3, s.rx + 3, s.ry + 3, '#e8fcf8', n);
      zaPatch(g, s.x, s.y + 3, s.rx + 1, s.ry + 1, look.cliff[1], n);
    }
  });
  isles.forEach((s, n) => {
    zaPatch(g, s.x, s.y, s.rx, s.ry, look.ground[2], n);
    zaPatch(g, s.x, s.y - 1, s.rx - 1, s.ry - 1, look.ground[1], n);
    g.globalAlpha = 0.7;
    zaPatch(g, s.x - s.rx * 0.2, s.y - s.ry * 0.28, s.rx * 0.6, Math.round(s.ry * 0.5), look.ground[0], n + 3);
    g.globalAlpha = 1;
  });
}

// ── Roads. Where there is no ground under them, they are plank bridges. ───────
function _drawLandRoads(g, L) {
  const look = L.look, half = L.W < 260 ? 2.4 : 2.2;
  const steps = [];
  L.edges.forEach(e => {
    const f = L.pos[e[0]], t = L.pos[e[1]];
    if (!f || !t) return;
    const c = L.bend(e), n = Math.round(Math.hypot(t.x - f.x, t.y - f.y));
    for (let i = 0; i <= n; i++) {
      const p = znPathPoint(f, c, t, i / n), q = znPathPoint(f, c, t, Math.min(1, (i + 1) / n)), b = znPathPoint(f, c, t, Math.max(0, (i - 1) / n));
      const d = Math.hypot(q.x - b.x, q.y - b.y) || 1;
      const onIsle = s => Math.pow((p.x - s.x) / (s.rx * 0.96), 2) + Math.pow((p.y - s.y) / (s.ry * 0.96), 2) < 1;
      const bridge = look.isles ? !L.isles.some(onIsle) : _inRiver(p.x, p.y, L, 2);
      steps.push({ x: p.x, y: p.y, nx: -(q.y - b.y) / d, ny: (q.x - b.x) / d, i: i, bridge: bridge });
    }
  });
  steps.forEach(s => {
    if (s.bridge) zaR(g, 'rgba(8,4,20,0.3)', s.x - half, s.y + 4, half * 2 + 1, 2);
    else zaR(g, look.road[2], s.x - half - 1, s.y - half - 0.4, half * 2 + 2, half * 2 + 1.6);
  });
  steps.forEach(s => {
    if (s.bridge) return;
    zaR(g, look.road[1], s.x - half, s.y - half + 0.4, half * 2, half * 2 - 0.4);
  });
  steps.forEach(s => {
    if (!s.bridge) {
      const r = csHash(s.x * 3.1 + s.y * 7.7);
      if (r > 0.42) zaR(g, r > 0.72 ? look.road[0] : look.road[2], s.x + (csHash(s.x + s.i) - 0.5) * half * 1.6, s.y + (csHash(s.y + s.i) - 0.5) * half * 1.4, r > 0.86 ? 2 : 1, 1);
      return;
    }
    const wide = half + 1.2, col = s.i % 3 === 0 ? '#2c1c14' : s.i % 3 === 1 ? '#a87848' : '#84583a';
    for (let a = -wide; a <= wide; a += 0.7) zaR(g, col, s.x + s.nx * a, s.y + s.ny * a, 1, 1);
  });
  steps.forEach(s => {
    if (!s.bridge || s.i % 6) return;
    [-1, 1].forEach(side => { zaR(g, '#5c3c28', s.x + s.nx * side * (half + 1.6), s.y + s.ny * side * (half + 1.6) - 2, 1, 3); zaR(g, '#d8a868', s.x + s.nx * side * (half + 1.6), s.y + s.ny * side * (half + 1.6) - 3, 1, 1); });
  });
}

// ── What stands by the stops ──────────────────────────────────────────────────
function _drawTent(g, x, y) {
  zaShade(g, x + 2, y, 11);
  for (let r = 0; r < 12; r++) {
    const half = 9 * (1 - r / 12);
    zaR(g, '#a85c34', x - half, y - r, half * 2, 1); zaR(g, '#d08850', x - half, y - r, half * 0.8, 1);
  }
  for (let r = 0; r < 8; r++) zaR(g, '#24120e', x - 3 * (1 - r / 8), y - r, 6 * (1 - r / 8), 1);
  zaR(g, '#5c3420', x, y - 14, 1, 3);
}
function _drawStall(g, x, y) {
  zaShade(g, x + 2, y, 12);
  zaR(g, '#4c3020', x - 9, y - 13, 2, 13); zaR(g, '#4c3020', x + 7, y - 13, 2, 13);
  zaR(g, '#7c5030', x - 9, y - 6, 18, 6); zaR(g, '#a87444', x - 9, y - 6, 18, 1);
  zaR(g, '#e85c5c', x - 6, y - 8, 2, 2); zaR(g, '#5cc8e8', x - 2, y - 8, 2, 2); zaR(g, '#a4e05c', x + 3, y - 8, 2, 2);
  for (let c = 0; c < 6; c++) { zaR(g, c % 2 ? '#f0e4cc' : '#2c9c70', x - 11 + c * 4, y - 17, 4, 5); zaR(g, 'rgba(0,0,0,0.22)', x - 11 + c * 4, y - 13, 4, 1); }
}
function _drawRivalFlags(g, x, y) {
  [-19, 17].forEach(o => { zaR(g, '#4c3020', x + o - 1, y - 24, 1, 26); zaBanner(g, x + o, y - 23, 6, 14, '#8c5ce0'); });
}

// ── The whole land. L holds its size in cells, its colours, and where the stops are. ──
function drawMapLand(ctx, W, H, horizY, pos, edges) {
  const u = mapCell(W), el = currentZoneElement || 'Earth', nodes = _zoneGraph.nodes, cells = {};
  nodes.forEach(n => { cells[n.id] = { x: pos[n.id].x / u, y: pos[n.id].y / u }; });
  const L = {
    W: Math.ceil(W / u), H: Math.ceil(H / u), hz: Math.round(horizY / u), el: el, look: zoneLook(el),
    seed: 3 + currentGymIdx * 17, pos: cells, edges: edges, isles: [], tierY: t => _znTierToY(t, H) / u,
    // The bend is worked out in pixels, so the road lies exactly where the player walks
    bend: e => { const c = znPathBend(e[0], e[1], pos[e[0]], pos[e[1]]); return { x: c.x / u, y: c.y / u }; },
  };
  const look = L.look, small = L.W < 260;
  nodes.forEach(n => {
    const s = _landIsle(cells[n.id], L);
    if (n.type === 'gym') { s.rx = small ? 74 : 96; s.ry = 20; s.y += 4; }
    L.isles.push(s);
  });

  ctx.save();
  ctx.scale(u, u);
  const g = ctx;
  zaBackdrop(g, el, L.W, L.hz, small ? 0.2 : 0.17, small ? 0.85 : 1.25, L.seed);

  // The ground kept clear: roads, stops and their names
  const clear = [];
  edges.forEach(e => {
    const f = cells[e[0]], t = cells[e[1]], c = L.bend(e);
    for (let k = 0; k <= 1.001; k += 0.08) { const p = znPathPoint(f, c, t, k); clear.push({ x: p.x, y: p.y, w: 5, up: 4, low: 6 }); }
  });
  nodes.forEach(n => clear.push({ x: cells[n.id].x, y: cells[n.id].y, w: n.type === 'gym' ? 70 : 19, up: 14, low: 24 }));
  const free = (x, y, r, tall) => clear.every(p => Math.abs(p.x - x) > p.w + r || y < p.y - p.up || y - tall > p.y + p.low);

  // More islands, for the view
  if (look.isles) {
    for (let i = 0; i < 90; i++) {
      const s = { x: csHash(i + L.seed) * L.W, y: L.hz + 40 + csHash(i * 3.3 + L.seed) * (L.H - L.hz - 60), rx: 14 + csHash(i + 6) * 20, ry: 7 + Math.round(csHash(i + 8) * 6) };
      if (L.isles.every(o => Math.abs(o.x - s.x) > o.rx + s.rx + 5 || Math.abs(o.y - s.y) > o.ry + s.ry + 12) && free(s.x, s.y + 4, s.rx, 14)) L.isles.push(s);
    }
    _drawIsles(g, L);
  } else {
    _drawFirmLand(g, L);
  }
  _drawLandRoads(g, L);

  // Flat stones under each stop
  nodes.forEach(n => {
    if (n.type === 'gym') return;
    const p = cells[n.id], w = n.type === 'rival' ? 17 : small ? 15 : 13;
    zaPatch(g, p.x, p.y + 8, w + 1, 7, look.road[2], 1);
    zaPatch(g, p.x, p.y + 7, w, 6, look.stone[1], 1);
    zaPatch(g, p.x - 1, p.y + 6, w - 3, 4, look.stone[0], 2);
  });

  // Woods, rocks and small growth, thick in some places and bare in others
  const spots = [], gapX = 12, gapY = 8;
  for (let gy = L.hz + 14; gy < L.H + 6; gy += gapY) {
    for (let gx = 0; gx < L.W; gx += gapX) {
      const id = gx * 1.7 + gy * 53.3 + L.seed, x = gx + csHash(id) * gapX, y = gy + csHash(id + 1) * gapY;
      const thick = _landNoise(x / 46, y / 34, L.seed), roll = csHash(id + 2);
      const isle = look.isles ? L.isles.find(s => Math.pow((x - s.x) / (s.rx * 0.8), 2) + Math.pow((y - s.y) / (s.ry * 0.74), 2) < 1) : null;
      if (look.isles && !isle) continue;
      if (!look.isles && (_inRiver(x, y, L, 7) || _onLedge(x, y, L))) continue;
      if (roll < (look.isles ? 0.62 : csClamp((thick - 0.42) * 2.4, 0.02, 0.72)) && free(x, y, look.isles ? 3 : 6, look.isles ? 4 : 14)) {
        spots.push({ x: x, y: y, s: 0.75 + csHash(id + 3) * 0.45, kind: look.trees[Math.floor(csHash(id + 4) * 3)], seed: id });
      } else if (roll > 0.66 && free(x, y, 2, 4)) {
        spots.push({ x: x, y: y, s: 1, kind: roll > 0.95 ? 'rock' : 'cover', seed: id });
      }
    }
  }
  spots.sort((a, b) => a.y - b.y);
  spots.forEach(o => {
    if (o.kind === 'cover') zaCover(g, Math.round(o.x), Math.round(o.y), o.s, look, o.seed);
    else zaProp(g, o.kind, Math.round(o.x), Math.round(o.y), o.s * (o.kind === 'mesa' ? 0.8 : 1), look, o.seed);
  });

  nodes.forEach(n => {
    const p = cells[n.id];
    // On the side with room for it: inside the picture, off the river, clear of the other stops
    const roomy = side => {
      const x = p.x + side * 25;
      return x > 11 && x < L.W - 11 && (look.isles || !_inRiver(x, p.y + 8, L, 11)) && nodes.every(o => o.id === n.id || Math.abs(cells[o.id].x - x) > 24 || Math.abs(cells[o.id].y - p.y) > 26);
    };
    const inner = p.x > L.W / 2 ? -1 : 1, side = roomy(inner) ? inner : roomy(-inner) ? -inner : 0;
    if (n.type === 'campfire' && side) _drawTent(g, Math.round(p.x + side * 25), Math.round(p.y + 9));
    if (n.type === 'shop' && side)     _drawStall(g, Math.round(p.x + side * 26), Math.round(p.y + 9));
    if (n.type === 'rival')    _drawRivalFlags(g, Math.round(p.x), Math.round(p.y + 7));
    if (n.type === 'gym')      zaHall(g, Math.round(p.x), Math.round(p.y + 17), 1.35, look, (currentGymDef() || {}).color || look.accent, 5);
  });

  // A little darker towards the sides
  for (let i = 0; i < 10; i++) {
    const w = Math.round(L.W * 0.016);
    zaR(g, csRgb([8, 4, 18], 0.26 * (1 - i / 10)), i * w, L.hz, w, L.H); zaR(g, csRgb([8, 4, 18], 0.26 * (1 - i / 10)), L.W - (i + 1) * w, L.hz, w, L.H);
  }
  ctx.restore();
}
