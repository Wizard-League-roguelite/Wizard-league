// ===== lobbyArt.js =====
// ─── LOBBY ART — the castle, the town and the land around them ───────────────
//
// Everything is painted in "cells": the canvas is scaled first, so one cell is a square of 2 or
// more screen pixels. lobbyMap.js paints the still parts once and keeps them; the functions
// under "What moves" run every frame. Colours come in threes, [lit, middle, dark], with the
// light falling from the upper left.

const LA = {
  sky:    ['#0d0a2c', '#1a1148', '#321a62', '#582878', '#8c3c80', '#c0607c'],
  far:    ['#4c2a6c', '#38205a', '#281848'],
  grass:  ['#4e8a54', '#3a7048', '#2a563c'],
  road:   ['#ccb08a', '#a08464', '#5a4438'],
  water:  ['#a8e4f4', '#3c88bc', '#24548c'],
  stone:  ['#a49cbc', '#746c94', '#484068'],
  dark:   ['#7c7498', '#565074', '#342e50'],
  wood:   ['#b07c4c', '#80552f', '#4c301e'],
  roof:   ['#c04858', '#8c2c48', '#581c38'],
  slate:  ['#6c8cc0', '#466498', '#2c4070'],
  plum:   ['#a868d0', '#7844a4', '#4c2a74'],
  moss:   ['#8cb058', '#5e8440', '#3a5a30'],
  leaf:   ['#7cc060', '#428c48', '#245c3c'],
  pine:   ['#4c9468', '#2c6c54', '#1a4640'],
  gold:   ['#ffe8a0', '#e8b040', '#94601c'],
  glass:  '#ffd070',
  ink:    '#1c1230',
};

// ── Cells ─────────────────────────────────────────────────────────────────────
function laR(g, col, x, y, w, h) {
  g.fillStyle = col;
  g.fillRect(Math.round(x), Math.round(y), Math.max(1, Math.round(w)), Math.max(1, Math.round(h)));
}

// A filled oval made of whole rows
function laOval(g, col, cx, cy, rx, ry) {
  g.fillStyle = col;
  const top = Math.round(cy - ry), n = Math.max(1, Math.round(ry * 2));
  for (let i = 0; i < n; i++) {
    const v = (i + 0.5) / n * 2 - 1, half = Math.round(Math.sqrt(1 - v * v) * rx);
    if (half > 0) g.fillRect(Math.round(cx) - half, top + i, half * 2, 1);
  }
}

function laGlow(g, rgb, cx, cy, r, a) {
  const light = g.createRadialGradient(cx, cy, 0, cx, cy, r);
  light.addColorStop(0, `rgba(${rgb},${a.toFixed(3)})`);
  light.addColorStop(1, `rgba(${rgb},0)`);
  g.fillStyle = light;
  g.fillRect(cx - r, cy - r, r * 2, r * 2);
}

function laShade(g, x, y, rx) { laOval(g, 'rgba(12,8,36,0.38)', x, y, rx, Math.max(1, rx * 0.2)); }

function laBricks(g, x, y, w, h, cols, seed) {
  laR(g, cols[1], x, y, w, h);
  for (let r = 0; r < h; r += 4) {
    laR(g, cols[2], x, y + Math.min(h - 1, r + 3), w, 1);
    for (let c = (r / 4) % 2 ? 4 : 0; c < w; c += 8) {
      const bh = Math.min(3, h - r);
      laR(g, cols[2], x + c, y + r, 1, bh);
      if (csHash(seed + r * 7 + c) > 0.6) laR(g, cols[0], x + c + 1, y + r, Math.min(6, w - c - 1), 1);
    }
  }
  laR(g, cols[0], x, y, 1, h);
  laR(g, 'rgba(20,10,48,0.3)', x + w - Math.max(2, w * 0.16), y, Math.max(2, w * 0.16), h);
}

function laPlanks(g, x, y, w, h, cols) {
  laR(g, cols[1], x, y, w, h);
  for (let c = 0; c < w; c += 4) { laR(g, cols[2], x + c, y, 1, h); if (c % 8 === 0) laR(g, cols[0], x + c + 1, y, 1, h); }
  laR(g, 'rgba(20,10,48,0.3)', x + w - w * 0.18, y, w * 0.18, h);
}

// A roof seen from the front: rows of shingles from a wide foot to a narrower top
function laRoof(g, cx, foot, half, top, h, cols, seed) {
  for (let r = 0; r < h; r++) {
    const w = Math.round(top + (half - top) * (1 - r / h)), y = foot - r - 1;
    laR(g, r % 4 === 0 ? cols[2] : cols[1], cx - w, y, w * 2, 1);
    if (r % 4 === 3) laR(g, cols[0], cx - w, y, w * 1.3, 1);
    if (r % 4 !== 0) for (let c = (r >> 2) % 2 ? 2 : 5; c < w * 2; c += 6) laR(g, cols[2], cx - w + c, y, 1, 1);
    laR(g, cols[0], cx - w, y, 1, 1);
  }
  laR(g, cols[2], cx - half - 1, foot - 1, half * 2 + 2, 1);
}

// A pointed tower roof with a flag pole ball
function laCone(g, cx, foot, half, h, cols) {
  for (let r = 0; r < h; r++) {
    const w = Math.max(1, Math.round(half * (1 - r / h))), y = foot - r - 1;
    laR(g, cols[1], cx - w, y, w * 2, 1);
    laR(g, cols[0], cx - w, y, Math.max(1, w * 0.5), 1);
    laR(g, cols[2], cx + w * 0.4, y, Math.max(1, w * 0.6), 1);
  }
  laR(g, cols[2], cx - half, foot - 1, half * 2, 1);
  laR(g, LA.gold[1], cx - 1, foot - h - 2, 2, 2);
}

function laArch(g, col, cx, foot, w, h) {
  const r = w / 2;
  laR(g, col, cx - r, foot - h + r, w, h - r);
  for (let i = 0; i < r; i++) {
    const half = Math.round(Math.sqrt(Math.max(0, 1 - ((r - i - 0.5) / r) ** 2)) * r);
    if (half > 0) laR(g, col, cx - half, foot - h + i, half * 2, 1);
  }
}

function laWindow(g, cx, foot, w, h) {
  laArch(g, LA.ink, cx, foot + 1, w + 2, h + 2);
  laArch(g, LA.glass, cx, foot, w, h);
  laR(g, '#fff2c0', cx - w / 2, foot - h * 0.45, w / 2, 1);
  laR(g, '#a8642c', cx - (w > 4 ? 0.5 : 0), foot - h, 1, h);
}

function laDoor(g, cx, foot, w, h) {
  laArch(g, LA.ink, cx, foot, w + 2, h + 1);
  laArch(g, LA.wood[1], cx, foot, w, h);
  laR(g, LA.wood[2], cx, foot - h + 1, 1, h - 1);
  laR(g, LA.gold[1], cx + w / 2 - 2, foot - h * 0.4, 1, 1);
}

function laTooth(g, x, y, w, cols, step) {
  for (let c = 0; c < w - 1; c += step * 2) { laR(g, cols[1], x + c, y - step, Math.min(step, w - c), step); laR(g, cols[0], x + c, y - step, Math.min(step, w - c), 1); }
}

function laBanner(g, x, y, w, h, col) {
  laR(g, LA.gold[2], x - 1, y - 1, w + 2, 1);
  laR(g, col, x, y, w, h - 2);
  laR(g, 'rgba(0,0,0,0.28)', x + w - 1, y, 1, h - 2);
  laR(g, col, x, y + h - 2, w / 3, 2); laR(g, col, x + w - w / 3, y + h - 2, w / 3, 2);
  laR(g, LA.gold[0], x + w / 2 - 1, y + h * 0.3, 2, 2);
}

// ── Nature ────────────────────────────────────────────────────────────────────
function laTree(g, x, y, s, pine, seed) {
  laShade(g, x + 2, y, 8 * s);
  laR(g, LA.wood[2], x - 1, y - 6 * s, 3, 6 * s); laR(g, LA.wood[1], x - 1, y - 6 * s, 1, 6 * s);
  if (pine) {
    for (let k = 0; k < 3; k++) {
      const foot = y - (4 + k * 6) * s, half = (8 - k * 2) * s, h = 9 * s;
      for (let r = 0; r < h; r++) {
        const w = Math.max(1, Math.round(half * (1 - r / h)));
        laR(g, r < 1 ? LA.pine[2] : LA.pine[1], x - w, foot - r, w * 2, 1);
        if (r > 0) laR(g, LA.pine[0], x - w, foot - r, Math.max(1, w * 0.4), 1);
      }
    }
    return;
  }
  [[2, -10, 8, 2], [-5, -10, 6, 1], [5, -12, 6, 1], [0, -16, 7, 1], [-4, -16, 4, 0], [1, -19, 3, 0]].forEach(b =>
    laOval(g, LA.leaf[b[3]], x + b[0] * s, y + b[1] * s, b[2] * s, b[2] * s * 0.85));
  for (let i = 0; i < 9; i++) {
    const a = csHash(seed + i) * 6.3, r = csHash(seed + i + 40) * 7 * s;
    laR(g, i % 3 ? LA.leaf[2] : LA.leaf[0], x + Math.cos(a) * r, y - 14 * s + Math.sin(a) * r * 0.8, 2, 1);
  }
}

function laBush(g, x, y, seed) {
  laShade(g, x + 1, y, 6);
  laOval(g, LA.leaf[2], x, y - 2, 6, 3); laOval(g, LA.leaf[1], x - 1, y - 3, 5, 3); laOval(g, LA.leaf[0], x - 2, y - 4, 2, 1);
  const c = ['#ff9cc0', '#ffe080', '#c8a0ff'][Math.floor(csHash(seed) * 3)];
  laR(g, c, x - 3, y - 2, 1, 1); laR(g, c, x + 2, y - 3, 1, 1); laR(g, c, x, y - 1, 1, 1);
}

function laRock(g, x, y) {
  laOval(g, LA.dark[2], x, y - 1, 5, 3); laOval(g, LA.dark[1], x - 1, y - 2, 4, 2); laR(g, LA.dark[0], x - 3, y - 4, 3, 1);
}

function laLamp(g, x, y) {
  laShade(g, x, y, 3);
  laR(g, LA.ink, x - 1, y - 14, 2, 14); laR(g, LA.dark[1], x - 1, y - 14, 1, 14);
  laR(g, LA.ink, x - 2, y - 19, 5, 5); laR(g, LA.glass, x - 1, y - 18, 3, 3); laR(g, LA.ink, x - 1, y - 20, 3, 1);
}

// ── The land ──────────────────────────────────────────────────────────────────
function laSky(g, L) {
  const h = L.hy + 2, n = LA.sky.length;
  laR(g, LA.sky[0], 0, 0, L.w, h);
  for (let i = 1; i < n; i++) {
    const y = Math.round(h * (0.1 + 0.9 * i / n));
    laR(g, LA.sky[i], 0, y, L.w, h - y);
    // A dithered edge between two bands
    for (let x = 0; x < L.w; x += 2) { laR(g, LA.sky[i], x, y - 1, 1, 1); if (x % 4 === 0) laR(g, LA.sky[i], x + 1, y - 3, 1, 1); }
  }
  // The moon
  const mx = L.moon[0] * L.w, my = L.moon[1] * L.h;
  laGlow(g, '230,216,255', mx, my, 26, 0.24);
  laOval(g, '#f4ecd8', mx, my, 9, 9); laOval(g, '#d4c4c4', mx + 3, my + 2, 5, 5); laOval(g, '#f4ecd8', mx + 1, my, 5, 5);
  laOval(g, '#d4c4c4', mx - 4, my - 3, 2, 1.5); laOval(g, '#d4c4c4', mx - 2, my + 5, 2, 1);
  // Two rows of hills
  [[0.17, LA.far[0], 3], [0.09, LA.far[1], 9]].forEach(row => {
    for (let x = 0; x < L.w; x += 2) {
      const u = x / 60 + row[2];
      const up = row[0] * L.hy * (0.75 + 0.45 * Math.sin(u) + 0.25 * Math.sin(u * 2.7 + 1) + 0.1 * Math.sin(u * 7));
      laR(g, row[1], x, L.hy - up, 2, up + 3);
    }
  });
}

// The four lands a run passes through, far off on the horizon
function laFarLands(g, L) {
  const y = L.hy, k = L.farScale;
  const at = i => Math.round(L.far[i] * L.w);
  // Fire: a volcano
  let x = at(0);
  for (let r = 0; r < 34 * k; r++) { const w = (7 * k + (34 * k - r) * 0.75); laR(g, '#4a1e3c', x - w, y - r, w * 2, 1); laR(g, '#6c2c44', x - w, y - r, w * 0.5, 1); }
  laR(g, '#ff9a3c', x - 6 * k, y - 34 * k, 12 * k, 2);
  [[-3, 16], [1, 24], [4, 12]].forEach(s => { for (let r = 0; r < s[1] * k; r += 2) laR(g, r < 6 ? '#ffc050' : '#e8602c', x + s[0] * k + Math.sin(r * 0.5) * 1.5, y - 33 * k + r, 2, 2); });
  // Nature: the great tree
  x = at(1);
  laR(g, '#2a2448', x - 3 * k, y - 22 * k, 6 * k, 23 * k);
  [[0, -26, 17, 8, '#1e4c54'], [-9, -23, 9, 5, '#286058'], [8, -27, 10, 6, '#286058'], [-2, -31, 11, 5, '#3a7c60'], [-6, -33, 5, 2, '#58a070']].forEach(b => laOval(g, b[4], x + b[0] * k, y + b[1] * k, b[2] * k, b[3] * k));
  // Lightning: storm spires
  x = at(2);
  [[-9, 22], [0, 34], [9, 18]].forEach(s => {
    for (let r = 0; r < s[1] * k; r++) laR(g, r % 6 < 1 ? '#5a4c90' : '#2c2458', x + s[0] * k - (1 - r / (s[1] * k)) * 5 * k, y - r, (1 - r / (s[1] * k)) * 10 * k + 1, 1);
    laR(g, '#ffe050', x + s[0] * k, y - s[1] * k - 2, 2, 3);
  });
  // Air: floating islands
  x = at(3);
  [[0, -40, 13], [-17, -27, 7], [15, -24, 6]].forEach(s => {
    const ix = x + s[0] * k, iy = y + s[1] * k, r = s[2] * k;
    for (let i = 0; i < r * 0.8; i++) laR(g, i % 3 ? '#5c5488' : '#443c70', ix - r * (1 - i / r), iy + i, r * 2 * (1 - i / r), 1);
    laOval(g, '#58987c', ix, iy, r, Math.max(1.5, 2 * k)); laR(g, '#88c898', ix - r * 0.6, iy - 1, r * 0.8, 1);
    laOval(g, '#2c6c5c', ix + r * 0.2, iy - 4 * k, 3 * k, 3 * k);
  });
}

function laGround(g, L) {
  laR(g, LA.grass[2], 0, L.hy, L.w, L.h - L.hy);
  const depth = L.h - L.hy;
  laR(g, LA.grass[1], 0, L.hy + depth * 0.22, L.w, depth);
  for (let x = 0; x < L.w; x += 2) if (csHash(x) > 0.4) laR(g, LA.grass[1], x, L.hy + depth * 0.22 - 1 - csHash(x + 3) * 3, 2, 4);
  for (let i = 0; i < L.w * L.h / 1500; i++) {
    const x = csHash(i + 500) * L.w, y = L.hy + depth * (0.16 + 0.84 * csHash(i + 900)), r = 8 + csHash(i + 70) * 18;
    laOval(g, i % 2 ? 'rgba(98,160,92,0.2)' : 'rgba(20,52,52,0.2)', x, y, r, r * 0.22);
  }
  // Tufts and flowers
  for (let i = 0; i < L.w * depth / 130; i++) {
    const x = csHash(i + 2000) * L.w, y = L.hy + depth * (0.2 + 0.8 * csHash(i + 3000)), k = csHash(i + 4000);
    if (k > 0.9) { laR(g, ['#ffd0e4', '#ffe890', '#d0b8ff'][i % 3], x, y, 1, 1); laR(g, LA.grass[2], x, y + 1, 1, 1); }
    else { laR(g, k > 0.45 ? LA.grass[0] : LA.grass[2], x, y - 1, 1, 2); laR(g, k > 0.45 ? LA.grass[0] : LA.grass[2], x + 2, y, 1, 1); }
  }
}

// Where the moat's far edge is at column x
function laMoatTop(L, x) { return L.moat + Math.round(1.6 * Math.sin(x * 0.045 + 1) + Math.sin(x * 0.11)); }

function laMoat(g, L) {
  for (let x = 0; x < L.w; x++) {
    const y = laMoatTop(L, x);
    laR(g, '#241c3c', x, y - 2, 1, 2);
    laR(g, LA.water[2], x, y, 1, L.moatH);
    laR(g, LA.water[1], x, y + 3, 1, L.moatH - 5);
    laR(g, '#6c9468', x, y + L.moatH, 1, 1); laR(g, LA.grass[2], x, y + L.moatH + 1, 1, 2);
  }
}

function laBridge(g, L) {
  const w = 24 * L.cs, top = L.gate, h = L.bridge - top + 2, x = L.w / 2 - w / 2;
  laR(g, 'rgba(10,8,36,0.5)', x - 1, L.moat + 3, w + 2, L.moatH - 2);
  for (let r = 0; r < h; r += 3) { laR(g, r % 2 ? LA.wood[1] : '#94663a', x, top + r, w, 3); laR(g, LA.wood[2], x, top + r + 2, w, 1); }
  [x - 1, x + w - 1].forEach(px => {
    laR(g, LA.wood[2], px, top + 2, 2, h - 2);
    for (let r = 4; r < h; r += 8) { laR(g, LA.wood[0], px, top + r - 4, 2, 6); laR(g, LA.gold[1], px, top + r - 5, 2, 1); }
  });
}

// A road from a to b, bent through c. Points are in cells.
function laRoad(g, a, c, b, w) {
  const len = Math.hypot(b[0] - a[0], b[1] - a[1]) * 1.2, n = Math.max(4, Math.ceil(len));
  const at = i => { const t = i / n, m = 1 - t; return [m * m * a[0] + 2 * m * t * c[0] + t * t * b[0], m * m * a[1] + 2 * m * t * c[1] + t * t * b[1]]; };
  for (let i = 0; i <= n; i++) { const p = at(i); laOval(g, LA.road[2], p[0], p[1] + 1, w + 1, w * 0.5 + 1); }
  for (let i = 0; i <= n; i++) { const p = at(i); laOval(g, LA.road[1], p[0], p[1], w, w * 0.5); }
  for (let i = 0; i < n; i++) {
    const p = at(i), k = csHash(i * 3 + a[0]);
    laR(g, k > 0.5 ? LA.road[0] : '#86694e', p[0] + (csHash(i + a[1] * 7) - 0.5) * w * 1.6, p[1] + (k - 0.5) * w * 0.7, 2 + (k > 0.8 ? 1 : 0), 1);
  }
}

function laPlaza(g, L) {
  const x = L.fx, y = L.fy, rx = L.ring[0], ry = L.ring[1];
  laOval(g, LA.road[2], x, y + 1, rx + 7, ry + 5);
  laOval(g, LA.road[1], x, y, rx + 6, ry + 4);
  for (let k = 0; k < 3; k++) {
    const r = 1.12 - k * 0.24, n = Math.round(38 * r * rx / 34);
    for (let i = 0; i < n; i++) {
      const a = (i + (k % 2) * 0.5) / n * Math.PI * 2;
      laR(g, (i + k) % 3 ? LA.road[0] : '#86694e', x + Math.cos(a) * rx * r - 1, y + Math.sin(a) * ry * r, 3, 1);
    }
  }
}

// ── The castle ────────────────────────────────────────────────────────────────
// Its foot is at x, y. It is 116 cells wide and 92 high at s = 1.
function laCastle(g, x, y, s) {
  const n = v => Math.round(v * s), st = LA.stone, dk = LA.dark;
  laGlow(g, '255,150,150', x, y - n(46), n(74), 0.2);
  // Behind: the keep and its two thin towers
  [-1, 1].forEach(d => {
    laBricks(g, x + d * n(25) - n(5), y - n(62), n(10), n(62), dk, 5);
    laTooth(g, x + d * n(25) - n(6), y - n(62), n(12), dk, Math.max(2, n(2)));
    laCone(g, x + d * n(25), y - n(62), n(7), n(15), LA.roof);
    laWindow(g, x + d * n(25), y - n(48), n(3), n(6));
  });
  laBricks(g, x - n(13), y - n(72), n(26), n(72), dk, 9);
  laTooth(g, x - n(14), y - n(72), n(28), dk, Math.max(2, n(3)));
  laCone(g, x, y - n(72), n(14), n(22), LA.roof);
  laWindow(g, x, y - n(57), n(7), n(11));
  // Outer walls
  [-1, 1].forEach(d => {
    laBricks(g, x + d * n(49) - n(9), y - n(22), n(18), n(22), dk, 21);
    laTooth(g, x + d * n(49) - n(9), y - n(22), n(18), dk, Math.max(2, n(3)));
  });
  // The front wall
  laBricks(g, x - n(36), y - n(40), n(72), n(40), st, 2);
  laTooth(g, x - n(36), y - n(40), n(72), st, Math.max(2, n(4)));
  laR(g, st[2], x - n(36), y - n(35), n(72), 1);
  // Corner towers
  [-1, 1].forEach(d => {
    const tx = x + d * n(38);
    laBricks(g, tx - n(9), y - n(54), n(18), n(54), st, 31);
    laR(g, st[0], tx - n(10), y - n(54), n(20), 1); laR(g, st[2], tx - n(10), y - n(53), n(20), 2);
    laTooth(g, tx - n(10), y - n(54), n(20), st, Math.max(2, n(3)));
    laCone(g, tx, y - n(55), n(12), n(21), LA.roof);
    laWindow(g, tx, y - n(36), n(5), n(9));
    laWindow(g, tx, y - n(16), n(4), n(7));
  });
  [-1, 1].forEach(d => laBanner(g, x + d * n(21) - n(4), y - n(33), n(8), n(18), '#b8304c'));
  // The gate's frame. The way in and its bars are drawn every frame.
  laArch(g, st[2], x, y, n(28), n(31));
  laArch(g, st[0], x, y, n(26), n(30));
  laArch(g, '#120a26', x, y, n(20), n(26));
  laR(g, LA.gold[1], x - n(2), y - n(30), n(4), n(4));
}

// ── The town ──────────────────────────────────────────────────────────────────
// Every building stands with the middle of its door at x, y and is about 46 cells wide.
function laLogSign(g, x, y, draw) {
  laR(g, LA.ink, x - 6, y - 1, 12, 10); laR(g, LA.wood[0], x - 5, y, 10, 8); laR(g, LA.wood[1], x - 5, y + 6, 10, 2);
  draw(x, y);
}

const LOBBY_BUILDINGS = {
  // Past runs: a hall of records under a clock
  archive(g, x, y) {
    laShade(g, x + 3, y, 25);
    laBricks(g, x - 20, y - 20, 40, 20, LA.stone, 7);
    laRoof(g, x, y - 20, 23, 12, 13, LA.slate, 1);
    laBricks(g, x - 7, y - 38, 14, 20, LA.stone, 12);
    laCone(g, x, y - 38, 9, 11, LA.slate);
    laOval(g, LA.ink, x, y - 30, 5, 5); laOval(g, '#fff0cc', x, y - 30, 4, 4);
    laR(g, LA.ink, x, y - 33, 1, 4); laR(g, LA.ink, x, y - 30, 3, 1);
    laWindow(g, x - 13, y - 6, 5, 8); laWindow(g, x + 13, y - 6, 5, 8);
    laDoor(g, x, y, 9, 13);
  },
  // The library: columns, a wide stair and a dome
  guild(g, x, y) {
    laShade(g, x + 3, y, 27);
    laOval(g, LA.plum[2], x, y - 31, 14, 12); laOval(g, LA.plum[1], x - 1, y - 32, 12, 11); laOval(g, LA.plum[0], x - 5, y - 36, 4, 4);
    laR(g, LA.gold[1], x - 1, y - 46, 2, 5);
    laBricks(g, x - 21, y - 25, 42, 23, LA.dark, 3);
    laR(g, LA.stone[0], x - 24, y - 30, 48, 2); laR(g, LA.stone[1], x - 24, y - 28, 48, 3); laR(g, LA.stone[2], x - 23, y - 25, 46, 1);
    laWindow(g, x - 12, y - 7, 6, 12); laWindow(g, x + 12, y - 7, 6, 12);
    [-21, -7, 6, 20].forEach(c => { laR(g, LA.stone[2], x + c - 1, y - 24, 4, 21); laR(g, LA.stone[0], x + c - 2, y - 24, 2, 21); laR(g, LA.stone[1], x + c, y - 24, 1, 21); });
    laDoor(g, x, y - 2, 9, 16);
    laR(g, LA.stone[0], x - 24, y - 3, 48, 1); laR(g, LA.stone[1], x - 24, y - 2, 48, 2); laR(g, LA.stone[2], x - 25, y, 50, 1);
    // An open book over the door
    laR(g, LA.ink, x - 6, y - 24, 12, 6); laR(g, '#fff4d8', x - 5, y - 23, 5, 4); laR(g, '#e4d0b0', x + 1, y - 23, 4, 4);
  },
  // Spell decks: a tall, narrow card shop
  library(g, x, y) {
    laShade(g, x + 3, y, 21);
    laPlanks(g, x - 16, y - 27, 32, 27, LA.wood);
    laR(g, '#e4c898', x - 14, y - 27, 28, 11); laR(g, LA.wood[2], x - 16, y - 16, 32, 2);
    [-16, -1, 14].forEach(c => laR(g, LA.wood[2], x + c, y - 27, 2, 27));
    laRoof(g, x, y - 26, 21, 3, 22, LA.plum, 3);
    laR(g, LA.dark[1], x + 9, y - 46, 5, 11); laR(g, LA.dark[0], x + 8, y - 47, 7, 2);
    laWindow(g, x, y - 32, 6, 8);
    laWindow(g, x - 8, y - 18, 5, 6); laWindow(g, x + 7, y - 18, 5, 6);
    laDoor(g, x - 6, y, 9, 13);
    laR(g, LA.ink, x + 3, y - 12, 11, 9); laR(g, LA.glass, x + 4, y - 11, 9, 7);
    [['#d84850', 4], ['#4880d8', 7], ['#50a858', 10]].forEach(c => laR(g, c[0], x + c[1], y - 9, 2, 5));
    laR(g, LA.wood[2], x + 17, y - 24, 7, 1);
    // Two cards on the sign
    laR(g, LA.ink, x + 17, y - 22, 8, 10); laR(g, '#fff4d8', x + 18, y - 21, 4, 7); laR(g, '#d84850', x + 21, y - 20, 3, 7); laR(g, LA.gold[0], x + 22, y - 18, 1, 2);
  },
  // Staff workshop: a wood carver's hut, open at the front
  vault(g, x, y) {
    laShade(g, x + 3, y, 26);
    laR(g, LA.dark[1], x + 11, y - 44, 7, 16); laR(g, LA.dark[0], x + 10, y - 45, 9, 2); laR(g, LA.dark[2], x + 16, y - 43, 2, 14);
    laPlanks(g, x - 21, y - 21, 42, 21, LA.wood);
    laR(g, '#3a1c18', x - 12, y - 19, 24, 19); laR(g, '#a8582c', x - 11, y - 18, 22, 13); laR(g, '#e89848', x - 8, y - 17, 16, 9);
    laR(g, LA.wood[2], x - 10, y - 7, 20, 2); laR(g, LA.wood[0], x - 10, y - 8, 20, 1);
    laR(g, LA.wood[2], x - 9, y - 5, 2, 5); laR(g, LA.wood[2], x + 7, y - 5, 2, 5);
    laR(g, LA.wood[1], x - 7, y - 10, 12, 1); laR(g, '#6cd0f0', x + 5, y - 12, 3, 3);
    laRoof(g, x, y - 20, 26, 13, 14, LA.moss, 5);
    [-22, -13, 12, 20].forEach(c => { laR(g, LA.wood[2], x + c, y - 21, 3, 21); laR(g, LA.wood[0], x + c, y - 21, 1, 21); });
    // Staffs by the door, and logs to carve
    [[-28, '#ff6858'], [-25, '#ffe060'], [-22, '#68b0ff']].forEach((c, i) => { laR(g, LA.wood[0], x + c[0], y - 17 + i, 1, 17 - i); laOval(g, c[1], x + c[0] + 0.5, y - 19 + i, 2, 2); });
    [[17, -3], [22, -3], [27, -3], [19, -7], [24, -7], [22, -11]].forEach(l => { laOval(g, LA.wood[2], x + l[0], y + l[1] + 1, 3, 3); laOval(g, LA.wood[0], x + l[0], y + l[1] + 1, 2, 2); });
  },
  // Your wizard: a tailor's shop under a wizard's hat
  tailor(g, x, y) {
    laShade(g, x + 3, y, 25);
    laR(g, '#d8bc94', x - 18, y - 22, 36, 22); laR(g, 'rgba(20,10,48,0.22)', x + 12, y - 22, 6, 22);
    [-18, 16].forEach(c => laR(g, LA.wood[2], x + c, y - 22, 2, 22)); laR(g, LA.wood[2], x - 18, y - 2, 36, 2);
    // The hat: a wide brim, a gold band and a tip that leans over
    for (let r = 0; r < 25; r++) {
      const w = Math.round(15 * (1 - r / 27)), lean = r > 13 ? (r - 13) * (r - 13) * 0.07 : 0, yy = y - 25 - r;
      laR(g, LA.slate[1], x - w + lean, yy, w * 2, 1); laR(g, LA.slate[0], x - w + lean, yy, Math.max(1, w * 0.5), 1); laR(g, LA.slate[2], x + w * 0.5 + lean, yy, Math.max(1, w * 0.5), 1);
    }
    laR(g, LA.gold[1], x - 14, y - 28, 28, 3); laR(g, LA.gold[0], x - 14, y - 28, 12, 1); laR(g, LA.gold[0], x - 3, y - 29, 6, 5); laR(g, LA.slate[2], x - 1, y - 28, 2, 3);
    laOval(g, LA.slate[2], x, y - 23, 25, 3); laOval(g, LA.slate[1], x - 1, y - 24, 24, 2); laR(g, LA.slate[0], x - 18, y - 25, 14, 1);
    laDoor(g, x - 8, y, 9, 13);
    // A robe in the window
    laR(g, LA.ink, x + 1, y - 16, 14, 13); laR(g, LA.glass, x + 2, y - 15, 12, 11);
    laR(g, '#7844a4', x + 6, y - 11, 4, 7); laR(g, '#7844a4', x + 5, y - 7, 6, 3); laR(g, '#a868d0', x + 6, y - 11, 1, 7); laR(g, LA.ink, x + 7, y - 13, 2, 2);
    for (let i = 0; i < 8; i++) { laR(g, i % 2 ? '#fff0d8' : '#d04858', x + i * 2, y - 19, 2, 3); }
  },
  // The talent tree: its lights are drawn every frame
  talents(g, x, y) {
    laShade(g, x + 2, y, 24);
    laGlow(g, '180,255,120', x, y - 28, 30, 0.2);
    laR(g, LA.wood[2], x - 5, y - 20, 11, 20); laR(g, LA.wood[1], x - 4, y - 20, 6, 20); laR(g, LA.wood[0], x - 4, y - 20, 2, 18);
    laR(g, LA.wood[2], x - 9, y - 2, 19, 2); laR(g, LA.wood[1], x - 8, y - 3, 4, 2);
    laR(g, LA.ink, x - 2, y - 9, 5, 7); laR(g, '#c8ff80', x - 1, y - 8, 3, 6);
    [[3, -26, 21, 11, 2], [-12, -26, 11, 8, 1], [11, -29, 12, 9, 1], [0, -36, 15, 10, 1], [-9, -33, 8, 5, 0], [6, -40, 8, 4, 0]].forEach(b => laOval(g, LA.leaf[b[4]], x + b[0], y + b[1], b[2], b[3]));
    for (let i = 0; i < 26; i++) laR(g, i % 3 ? LA.leaf[2] : '#a8e070', x - 18 + csHash(i + 11) * 38, y - 42 + csHash(i + 61) * 22, 2, 1);
  },
  veil(g, x, y) { laPortal(g, x, y, _veilIsUnlocked()); },
};

// Where the lights hang in the talent tree
const LOBBY_TREE_LIGHTS = [[-14, -26], [13, -27], [-5, -38], [6, -35], [-9, -31], [17, -31], [2, -27]];

// The Mistgate, or the ruin it is before the player wakes it
function laPortal(g, x, y, awake) {
  const st = awake ? LA.stone : LA.dark;
  laShade(g, x + 2, y, 20);
  laR(g, st[2], x - 18, y - 2, 36, 3); laR(g, st[1], x - 17, y - 3, 34, 2); laR(g, st[0], x - 17, y - 3, 34, 1);
  laArch(g, st[2], x, y - 3, 32, 39); laArch(g, st[1], x - 1, y - 3, 30, 38);
  for (let i = 0; i < 9; i++) {
    const a = Math.PI + i / 8 * Math.PI;
    laR(g, i % 2 ? st[0] : st[2], x + Math.cos(a) * 13 - 1, y - 27 + Math.sin(a) * 13, 3, 2);
  }
  for (let r = 0; r < 5; r++) [-15, 11].forEach(c => { laR(g, st[2], x + c, y - 8 - r * 4, 4, 1); laR(g, st[0], x + c, y - 7 - r * 4, 2, 1); });
  laArch(g, awake ? '#2c1458' : '#1c1432', x, y - 3, 21, 32);
  if (awake) { laR(g, LA.gold[1], x - 2, y - 43, 4, 5); laR(g, '#e8a8ff', x - 1, y - 42, 2, 3); return; }
  // Broken: a piece of the arch is missing, and vines have grown over it
  laR(g, '#1c1432', x + 6, y - 40, 5, 6);
  laR(g, st[1], x + 19, y - 4, 6, 5); laR(g, st[0], x + 19, y - 4, 4, 1); laR(g, st[1], x - 24, y - 2, 4, 3);
  for (let i = 0; i < 12; i++) laR(g, LA.leaf[1 + i % 2], x - 15 + Math.sin(i) * 2, y - 34 + i * 2.6, 3, 2);
}

function laFountain(g, x, y) {
  laOval(g, LA.ink, x, y + 1, 21, 8);
  laOval(g, LA.stone[1], x, y, 20, 7); laOval(g, LA.stone[0], x, y - 1, 20, 7);
  laOval(g, LA.water[2], x, y - 1, 17, 5); laOval(g, LA.water[1], x, y, 16, 4);
  laR(g, LA.stone[2], x - 2, y - 14, 5, 14); laR(g, LA.stone[0], x - 2, y - 14, 2, 14);
  laOval(g, LA.stone[2], x, y - 13, 9, 3); laOval(g, LA.stone[0], x, y - 14, 9, 3); laOval(g, LA.water[1], x, y - 14, 7, 2);
  laR(g, LA.stone[2], x - 1, y - 20, 3, 6); laR(g, LA.stone[0], x - 1, y - 20, 1, 6);
}

// New game plus: the tree grown from the planted staff, with the unlocked staffs hanging in it
function laStaffTree(g, x, y, planted) {
  const s = 1 + 0.06 * Math.min(4, planted - 1), bark = ['#a4748c', '#745068', '#483048'];
  laGlow(g, '226,170,255', x, y - 26, 36 * s, 0.3);
  laShade(g, x, y + 1, 20);
  [[-13, 3], [12, 3], [-7, 5], [7, 5]].forEach(r => { for (let i = 0; i < 6; i++) laR(g, bark[2], x + r[0] * i / 5, y - 4 + (r[1] + 3) * i / 5, 3, 2); });
  for (let r = 0; r < 28 * s; r++) { const w = 5 - r * 0.09; laR(g, bark[1], x - w, y + 1 - r, w * 2, 1); laR(g, bark[0], x - w, y + 1 - r, 2, 1); laR(g, bark[2], x + w - 2, y + 1 - r, 2, 1); }
  laR(g, '#fff0ff', x, y - 24, 1, 22);
  const c = ['#e0a8f4', '#a868c8', '#6c4090'];
  [[0, -34, 26, 11, 2], [-15, -34, 12, 8, 1], [15, -35, 12, 8, 1], [0, -43, 17, 10, 1], [-10, -42, 9, 5, 0], [8, -48, 8, 4, 0]].forEach(b => laOval(g, c[b[4]], x + b[0] * s, y + b[1] * s, b[2] * s, b[3] * s));
  for (let i = 0; i < 24; i++) laR(g, i % 3 ? c[2] : '#ffd8ff', x - 22 + csHash(i + 21) * 44, y - 50 + csHash(i + 81) * 24, 2, 1);
  STAFF_ORDER.filter(id => isStaffUnlocked(id)).forEach((id, i) => {
    const sx = x + [12, -13, 20, -21, 6][i], sy = y - 27;
    laR(g, LA.wood[0], sx, sy, 1, 13);
    laOval(g, STAFF_COLORS[STAFF_LAYOUTS[id].slots[0]].hex, sx + 0.5, sy, 2, 2);
    laR(g, STAFF_COLORS[STAFF_LAYOUTS[id].slots[1]].hex, sx, sy + 3, 1, 2);
  });
}

// ── What moves ────────────────────────────────────────────────────────────────
function laStars(g, L, t) {
  const h = L.hy * 0.62;
  for (let i = 0; i < 70; i++) {
    const a = (i % 3 ? 0.35 : 0.7) + 0.28 * Math.sin(t * 0.05 + i * 1.7);
    if (a < 0.2) continue;
    laR(g, `rgba(236,226,255,${a.toFixed(2)})`, csHash(i + 5) * L.w, csHash(i + 205) * csHash(i + 305) * h, i % 13 ? 1 : 2, 1);
  }
  // A shooting star now and then
  const k = (t % 520) / 26, turn = Math.floor(t / 520);
  if (k < 1) for (let i = 0; i < 6; i++) laR(g, `rgba(255,255,255,${((1 - k) * (1 - i / 6)).toFixed(2)})`, L.w * (0.1 + 0.6 * csHash(turn)) + k * 60 - i * 3, L.h * 0.04 + k * 16 - i, 3, 1);
}

function laLandsAlive(g, L, t) {
  const k = L.farScale, vx = L.far[0] * L.w, vy = L.hy - 35 * k;
  for (let i = 0; i < 5; i++) {
    const p = (t * 0.004 + i / 5) % 1;
    laOval(g, `rgba(96,64,96,${(0.5 * (1 - p)).toFixed(2)})`, vx + Math.sin(p * 4 + i) * 3 + p * 9, vy - p * 20 * k, 2 + p * 5, 2 + p * 3);
  }
  laR(g, `rgba(255,230,140,${(0.4 + 0.4 * Math.sin(t * 0.08)).toFixed(2)})`, vx - 4 * k, vy + 1, 8 * k, 1);
  const f = t % 260, sx = L.far[2] * L.w;
  if (f < 9 && f % 4 < 3) {
    laGlow(g, '200,190,255', sx, L.hy - 44 * k, 20 * k, 0.5);
    let x = sx + 3, y = L.hy - 58 * k;
    for (let i = 0; i < 6; i++) { laR(g, '#fff8c8', x, y, 2, 4 * k); y += 4 * k; x += (csHash(i + Math.floor(t / 260)) - 0.5) * 7; }
  }
}

function laWaterAlive(g, L, t) {
  for (let i = 0; i < L.w / 7; i++) {
    const x = (csHash(i + 60) * L.w + t * 0.12) % L.w, y = laMoatTop(L, x) + 2 + csHash(i + 160) * (L.moatH - 5);
    if (Math.abs(x - L.w / 2) < 14 * L.cs) continue;
    const a = 0.35 + 0.35 * Math.sin(t * 0.05 + i * 2);
    laR(g, `rgba(168,228,244,${a.toFixed(2)})`, x, y, 3 + csHash(i) * 5, 1);
  }
}

// The dark inside the gate and its bars. down is how far the bars have dropped, 0 to 1.
function laGate(g, L, down) {
  const x = L.w / 2, y = L.gate, n = v => Math.round(v * L.cs), w = n(20), h = n(26);
  laArch(g, '#120a26', x, y, w, h);
  if (down <= 0) laGlow(g, '255,190,110', x, y - n(4), n(9), 0.5);
  const drop = Math.round(n(5) + (h - n(5)) * down);
  for (let c = 1; c < w; c += Math.max(3, n(4))) {
    const u = (c - w / 2) / (w / 2), roof = Math.round((1 - Math.sqrt(Math.max(0, 1 - u * u))) * w / 2);
    if (drop > roof) { laR(g, '#8c84a8', x - w / 2 + c, y - h + roof, 1, drop - roof); laR(g, '#c8c0dc', x - w / 2 + c, y - h + drop - 1, 1, 1); }
  }
  for (let r = n(8); r < drop; r += Math.max(4, n(6))) laR(g, '#6c6488', x - w / 2, y - h + r, w, 1);
}

function laTorch(g, x, y, t, seed) {
  laGlow(g, '255,170,80', x, y - 3, 11 + Math.sin(t * 0.2 + seed) * 1.5, 0.45);
  laR(g, LA.ink, x - 1, y, 3, 5);
  const h = 4 + Math.round(1.4 * Math.sin(t * 0.31 + seed) + Math.sin(t * 0.53 + seed));
  laR(g, '#f0702c', x - 1, y - h, 3, h); laR(g, '#ffe090', x, y - h + 2, 1, Math.max(1, h - 2)); laR(g, '#ffb040', x, y - h - 1, 1, 1);
}

function laSmoke(g, x, y, t) {
  for (let i = 0; i < 4; i++) {
    const p = (t * 0.005 + i / 4) % 1;
    laOval(g, `rgba(206,196,220,${(0.42 * (1 - p)).toFixed(2)})`, x + Math.sin(p * 5 + i) * 2 + p * 5, y - p * 17, 1.5 + p * 3, 1.5 + p * 2);
  }
}

function laFountainAlive(g, x, y, t) {
  laR(g, '#e8fbff', x, y - 27 - Math.round(1.5 * Math.sin(t * 0.12)), 1, 8);
  for (let i = 0; i < 14; i++) {
    const p = (t * 0.022 + i / 14) % 1, d = i % 2 ? 1 : -1, low = i % 4 > 1;
    const dx = d * p * (low ? 13 : 7), dy = low ? -14 - 5 * Math.sin(p * Math.PI) + p * 14 : -26 - 4 * Math.sin(p * Math.PI) + p * 12;
    laR(g, i % 3 ? '#a8e4f4' : '#f0fcff', x + dx, y + dy, 1, 2);
  }
  for (let i = 0; i < 3; i++) { const p = (t * 0.012 + i / 3) % 1; laR(g, `rgba(200,240,250,${(0.8 * (1 - p)).toFixed(2)})`, x - 15 * p, y + 1 + (i % 2), 4, 1); laR(g, `rgba(200,240,250,${(0.8 * (1 - p)).toFixed(2)})`, x + 13 * p, y + (i % 2), 4, 1); }
}

function laPortalAlive(g, x, y, t) {
  laGlow(g, '190,110,255', x, y - 18, 25 + Math.sin(t * 0.05) * 2, 0.4);
  laArch(g, '#6c2cb4', x, y - 3, 21, 32);
  for (let i = 0; i < 30; i++) {
    const p = (i / 30 + t * 0.003) % 1, a = i * 2.4 + t * 0.03, r = 1 - p;
    laR(g, ['#e8b0ff', '#b060f0', '#ffe8ff'][i % 3], x + Math.cos(a) * r * 9, y - 18 + Math.sin(a) * r * 11, p > 0.5 ? 1 : 2, 1);
  }
}

function laFireflies(g, L, t) {
  for (let i = 0; i < 16; i++) {
    const a = Math.sin(t * 0.03 + i * 2.1);
    if (a < 0.1) continue;
    const x = csHash(i + 700) * L.w + Math.sin(t * 0.011 + i) * 9, y = L.bridge + csHash(i + 800) * (L.h - L.bridge) * 0.94 + Math.cos(t * 0.014 + i * 3) * 5;
    laR(g, `rgba(230,255,140,${(a * 0.28).toFixed(2)})`, x - 1, y - 1, 3, 3); laR(g, `rgba(250,255,190,${a.toFixed(2)})`, x, y, 1, 1);
  }
}

// ── Inside the castle ─────────────────────────────────────────────────────────
// The hall where a run is set up. The windows and banners take the colour of the chosen element.
function laHall(g, w, h, color) {
  const floor = Math.round(h * 0.8), wall = ['#443a60', '#352c4e', '#251d3a'];
  laBricks(g, 0, 0, w, floor, wall, 4);
  // Light falls off towards the ceiling
  for (let i = 0; i < 8; i++) laR(g, 'rgba(12,8,30,0.13)', 0, 0, w, floor * (0.62 - i * 0.075));
  // Windows. The middle of the hall is left plain, behind the words and cards.
  const pillars = laHallPillars(w), narrow = pillars.length === 2;
  const windows = narrow ? [[w / 2, floor * 0.25, 30, floor * 0.2]]
    : [0, 2].map(i => [(pillars[i] + pillars[i + 1]) / 2, floor * 0.61, 26, floor * 0.46]);
  windows.forEach(v => {
    laArch(g, wall[2], v[0], v[1] + 1, v[2] + 6, v[3] + 4);
    laArch(g, '#2a1a58', v[0], v[1], v[2], v[3]);
    g.globalAlpha = 0.34; laArch(g, color, v[0], v[1], v[2], v[3]); g.globalAlpha = 1;
    laR(g, wall[2], v[0] - 1, v[1] - v[3], 2, v[3]);
    for (let k = 1; k < 4; k++) laR(g, wall[2], v[0] - v[2] / 2, v[1] - v[3] * k * 0.24, v[2], 1);
  });
  pillars.forEach((x, i) => {
    laBricks(g, x - 7, 0, 14, floor, LA.dark, 13);
    laR(g, LA.dark[0], x - 9, floor - 5, 18, 2); laR(g, LA.dark[1], x - 9, floor - 3, 18, 5);
    if (i === 0 || i === pillars.length - 1) laBanner(g, x - 5, floor * 0.16, 10, floor * 0.3, color);
  });
  // The floor, with a carpet
  laR(g, '#2c2444', 0, floor, w, h - floor);
  laR(g, '#4c4068', 0, floor, w, 1);
  for (let r = 0, y = floor; y < h; r++) {
    const step = 4 + r * 2;
    laR(g, '#1e1832', 0, y + step - 1, w, 1);
    for (let c = -10; c <= 10; c++) { const x = w / 2 + (c + (r % 2) * 0.5) * (22 + r * 7); laR(g, '#1e1832', x, y, 1, step); }
    y += step;
  }
  for (let y = floor + 1; y < h; y++) {
    const half = w * 0.17 + (y - floor) * 0.7;
    laR(g, '#7c2440', w / 2 - half, y, half * 2, 1);
    laR(g, LA.gold[1], w / 2 - half + 2, y, 2, 1); laR(g, LA.gold[1], w / 2 + half - 4, y, 2, 1);
  }
}

function laHallPillars(w) {
  const n = w > 300 ? 4 : 2, out = [];
  for (let i = 0; i < n; i++) out.push(Math.round(n === 2 ? (i ? w - 5 : 5) : w * (0.07 + 0.86 * i / 3)));
  return out;
}
