// ===== zoneArt.js =====
// ─── ZONE ART — the look of each zone, shared by its map (zoneLand.js) and its arena (battleArena.js) ──
//
// Everything here is painted in "cells": the canvas is scaled first, so one cell is a square of
// 2 to 4 screen pixels. Scenes are painted once and kept. Only what moves is drawn every frame.
// Colours come in threes, [lit, middle, dark], with the light falling from the upper left.

const ZONE_LOOK = {
  Fire: {
    sky: ['#14060f', '#4a1018', '#b03a18'], far: ['#5a2024', '#3c141c', '#260c14'],
    ground: ['#64302a', '#4a2420', '#331719'], cliff: ['#7c3c2a', '#40201c', '#241012'],
    road: ['#a08a7c', '#6c5852', '#2a1a1a'], liquid: ['#ffd458', '#f4761e', '#a83010'], shore: '#241012',
    rock: ['#86685e', '#503c3a', '#2a1c1e'], leaf: ['#ff9a3c', '#c84a1c', '#5c1c14'], wood: ['#4c302c', '#2c1a1c', '#180c10'],
    accent: '#ff7a30', stone: ['#8c7068', '#5e4844', '#34262a'], trees: ['dead', 'dead', 'spike'], cover: 'ember',
  },
  Water: {
    sky: ['#061230', '#123c68', '#3c88a0'], far: ['#2c6c88', '#1c4c6c', '#143a58'],
    ground: ['#ecd49c', '#d0b078', '#a48458'], cliff: ['#b08c60', '#7c6044', '#4c3c34'],
    road: ['#c89a64', '#946a40', '#4c3424'], liquid: ['#a4e4ec', '#2c7c9c', '#1a5478'], shore: '#6cc0cc',
    rock: ['#8ca0a8', '#586c78', '#34444e'], leaf: ['#7cc85c', '#3c8c44', '#1e5834'], wood: ['#a87c4c', '#7c5834', '#4c3422'],
    accent: '#58d4f4', stone: ['#a8bcc0', '#748c94', '#445860'], trees: ['palm', 'palm', 'rock'], cover: 'shell', isles: true,
  },
  Ice: {
    sky: ['#081030', '#1c3868', '#6c9cc4'], far: ['#a8c8e4', '#7ca4cc', '#5880b0'],
    ground: ['#e8f2fa', '#c4daec', '#98b8d8'], cliff: ['#a8cce8', '#6c98c4', '#44709c'],
    road: ['#a8b4c8', '#74849c', '#46546c'], liquid: ['#f0fcff', '#84c8e8', '#4c94c4'], shore: '#f4faff',
    rock: ['#b4c8dc', '#7890ac', '#4c6480'], leaf: ['#eef6fc', '#3e7078', '#1e4454'], wood: ['#7c6050', '#543e38', '#342628'],
    accent: '#7ce8ff', stone: ['#cce0f0', '#8cacc8', '#587898'], trees: ['snowpine', 'snowpine', 'spike'], cover: 'snow',
  },
  Lightning: {
    sky: ['#0a0a20', '#221e4c', '#5c4c90'], far: ['#3a3668', '#28254e', '#1a1836'],
    ground: ['#504e7a', '#3c3a62', '#282648'], cliff: ['#5e5a8c', '#343058', '#1e1c38'],
    road: ['#a09cb8', '#6c6888', '#2a283e'], liquid: ['#f0f4ff', '#809cf4', '#4050a4'], shore: '#282648',
    rock: ['#8c88ac', '#58547c', '#302e4a'], leaf: ['#fff08c', '#e8c030', '#8c6c24'], wood: ['#4c4668', '#302c48', '#1a182c'],
    accent: '#ffe050', stone: ['#9490b4', '#645f88', '#383552'], trees: ['dead', 'rod', 'crystal'], cover: 'spark', crystal: ['#f0f4ff', '#809cf4', '#4050a4'],
  },
  Earth: {
    sky: ['#140c20', '#4c2c30', '#b87c4c'], far: ['#a0643e', '#744630', '#4e2e26'],
    ground: ['#bc8a54', '#9c6e42', '#74502f'], cliff: ['#c8844c', '#8c5432', '#543020'],
    road: ['#e4c898', '#b89868', '#6c5034'], liquid: ['#a8dcc8', '#4c9490', '#2c5c64'], shore: '#6c8848',
    rock: ['#c49468', '#8c6242', '#54382a'], leaf: ['#8cac50', '#5c7c3c', '#36502c'], wood: ['#7c5434', '#543824', '#342218'],
    accent: '#ffc060', stone: ['#d0a878', '#987250', '#5c4232'], trees: ['cactus', 'mesa', 'rock'], cover: 'dry',
  },
  Nature: {
    sky: ['#081028', '#143a50', '#3c7c78'], far: ['#2c645c', '#1e4c48', '#143638'],
    ground: ['#609848', '#467c38', '#30602e'], cliff: ['#8c7850', '#5c4c34', '#362c20'],
    road: ['#c4aa7c', '#98805a', '#54422e'], liquid: ['#b8ecf0', '#3c98b8', '#1e5c88'], shore: '#8ca058',
    rock: ['#98a494', '#647066', '#3a443e'], leaf: ['#84c454', '#3e8a3a', '#1e5630'], wood: ['#7c5a38', '#543a26', '#342418'],
    accent: '#a4f06c', stone: ['#a8ac98', '#747c6c', '#444c42'], trees: ['oak', 'oak', 'pine'], cover: 'flower',
  },
  Plasma: {
    sky: ['#0a0420', '#34104c', '#8c2c8c'], far: ['#642c80', '#461c60', '#2c1044'],
    ground: ['#62387c', '#4a2864', '#301848'], cliff: ['#7c4494', '#46205c', '#280f3a'],
    road: ['#b498c8', '#7c6094', '#34223f'], liquid: ['#ffdcff', '#e458dc', '#80289c'], shore: '#301848',
    rock: ['#94709c', '#604470', '#382644'], leaf: ['#ffc0ff', '#bc54e4', '#602894'], wood: ['#5c3c6c', '#3c2448', '#22122c'],
    accent: '#ff80f0', stone: ['#a084b4', '#6c5080', '#3c2a4c'], trees: ['crystal', 'crystal', 'spike'], cover: 'spark',
  },
  Air: {
    sky: ['#0e1838', '#2c4c80', '#88a8d0'], far: ['#7c9cc4', '#5c7cac', '#446494'],
    ground: ['#a4cc84', '#78a868', '#508060'], cliff: ['#aca8b8', '#787490', '#4c4a64'],
    road: ['#dcc498', '#a88c64', '#5c4a3c'], liquid: ['#eef4fc', '#a4bcdc', '#7898c4'], shore: '#c4d8f0',
    rock: ['#c0c0cc', '#8888a0', '#565670'], leaf: ['#d8f0b0', '#7cb878', '#4c8464'], wood: ['#a08060', '#705644', '#44362e'],
    accent: '#c8f4ff', stone: ['#dce4ec', '#a4b0c4', '#6c7890'], trees: ['oak', 'pine', 'rock'], cover: 'flower', isles: true,
  },
};

function zoneLook(el) { return ZONE_LOOK[el] || ZONE_LOOK.Earth; }

// ── Cells ─────────────────────────────────────────────────────────────────────
function zaR(g, col, x, y, w, h) {
  g.fillStyle = col;
  g.fillRect(Math.round(x), Math.round(y), Math.round(w), Math.round(h));
}
function zaMix(a, b, k) {
  return '#' + csMix(csHex(a), csHex(b), k).map(v => _saHex(v)).join('');
}

// A lump, lit from the upper left: a rock, a bush, the crown of a tree
function zaLump(g, x, y, rx, ry, cols, seed) {
  for (let tone = 0; tone < 3; tone++) {
    const k = [1, 0.8, 0.46][tone], ox = -rx * 0.16 * tone, oy = -ry * 0.2 * tone;
    g.fillStyle = cols[2 - tone];
    const h = Math.max(1, Math.round(ry * k));
    for (let dy = -h; dy < h; dy++) {
      const at = (dy + 0.5) / h, half = Math.sqrt(1 - at * at) * rx * k;
      const rough = (csHash(seed + dy * 3.7 + tone * 19) - 0.5) * Math.min(3, rx * 0.35);
      const from = Math.round(x + ox - half - rough), to = Math.round(x + ox + half + rough * 0.6);
      if (to > from) g.fillRect(from, Math.round(y + oy + dy), to - from, 1);
    }
  }
}

// A flat patch on the ground
function zaPatch(g, x, y, rx, ry, col, seed) {
  g.fillStyle = col;
  for (let dy = -ry; dy < ry; dy++) {
    const at = (dy + 0.5) / ry, half = Math.sqrt(Math.max(0, 1 - at * at)) * rx;
    const l = Math.round(x - half - Math.sin(dy * 1.3 + seed) * rx * 0.1), r = Math.round(x + half + Math.sin(dy * 0.9 + seed * 2) * rx * 0.1);
    if (r > l) g.fillRect(l, Math.round(y + dy), r - l, 1);
  }
}

function zaShade(g, x, y, rx) { zaPatch(g, x, y, rx, Math.max(1, Math.round(rx * 0.3)), 'rgba(8,4,16,0.34)', x); }

// ── Things that stand on the ground. x, y is the middle of the foot, s is the size (1 = a tree on the map) ──
function _zaOak(g, x, y, s, look, seed) {
  const h = Math.round(9 * s), w = Math.max(2, Math.round(2.4 * s)), r = 7 * s;
  zaShade(g, x + 2 * s, y, 7 * s);
  zaR(g, look.wood[1], x - w / 2, y - h, w, h);
  zaR(g, look.wood[0], x - w / 2, y - h, Math.max(1, w / 3), h);
  zaLump(g, x + 3.6 * s, y - h - 1 * s, r * 0.7, r * 0.6, look.leaf, seed + 1);
  zaLump(g, x - 3.4 * s, y - h - 2 * s, r * 0.74, r * 0.62, look.leaf, seed + 2);
  zaLump(g, x, y - h - 5.4 * s, r * 0.86, r * 0.74, look.leaf, seed + 3);
}

function _zaPine(g, x, y, s, look, seed, snow) {
  const steps = 4, th = Math.max(2, Math.round(3 * s));
  zaShade(g, x + 2 * s, y, 6 * s);
  zaR(g, look.wood[1], x - s, y - th, Math.max(2, 2 * s), th);
  for (let i = 0; i < steps; i++) {
    const wide = (7 - i * 1.45) * s, high = Math.round(6.4 * s), base = Math.round(y - th - i * 4.2 * s);
    for (let r = 0; r < high; r++) {
      const half = Math.max(0.5, wide * (1 - r / high) + (r % 3 === 0 ? 0.6 : 0));
      const l = Math.round(x - half), w = Math.max(1, Math.round(half * 2));
      zaR(g, look.leaf[2], l, base - r, w, 1);
      zaR(g, look.leaf[1], l, base - r, Math.max(1, Math.round(w * 0.62)), 1);
      if (snow && r >= high * 0.45) zaR(g, look.leaf[0], l, base - r, Math.max(1, Math.round(w * 0.7)), 1);
      else if (!snow && r > 0 && r % 2 === 0) zaR(g, look.leaf[0], l + 1, base - r, Math.max(1, Math.round(w * 0.16)), 1);
    }
  }
}

function _zaPalm(g, x, y, s, look, seed) {
  const h = Math.round(15 * s), lean = (csHash(seed) - 0.5) * 8 * s;
  zaShade(g, x + 2 * s, y, 6 * s);
  for (let i = 0; i < h; i++) {
    const k = i / h, px = x + lean * k * k;
    zaR(g, i % 3 === 0 ? look.wood[2] : look.wood[1], px - s * 0.8, y - i, Math.max(2, 1.8 * s), 1);
    zaR(g, look.wood[0], px - s * 0.8, y - i, 1, 1);
  }
  const tx = x + lean, ty = y - h;
  for (let f = 0; f < 7; f++) {
    const a = Math.PI * (0.02 + f * 0.16), len = 9 * s;
    for (let i = 0; i < len; i++) {
      const k = i / len, px = tx - Math.cos(a) * i, py = ty - Math.sin(a) * i * 0.62 + k * k * 7 * s;
      zaR(g, look.leaf[f % 3 === 0 ? 0 : 1], px, py, Math.max(1, s), Math.max(1, (1.8 - k) * s));
      if (i % 2 === 0) zaR(g, look.leaf[2], px, py + s, Math.max(1, s), Math.max(1, 1.4 * s));
    }
  }
  zaR(g, look.wood[2], tx - s, ty, Math.max(2, 2 * s), Math.max(1, 1.5 * s));
}

// A bare tree. The tips glow in the zone's colour.
function _zaDead(g, x, y, s, look, seed) {
  const h = Math.round(15 * s), w = Math.max(2, Math.round(2.2 * s));
  zaShade(g, x + 2 * s, y, 5 * s);
  for (let i = 0; i < h; i++) {
    const tw = Math.max(1, Math.round(w * (1 - i / h * 0.6)));
    zaR(g, look.wood[1], x - tw / 2 + Math.sin(i * 0.4 + seed) * s * 0.6, y - i, tw, 1);
    zaR(g, look.wood[0], x - tw / 2 + Math.sin(i * 0.4 + seed) * s * 0.6, y - i, 1, 1);
  }
  for (let b = 0; b < 5; b++) {
    const from = h * (0.42 + b * 0.13), side = b % 2 ? 1 : -1, len = (6.5 - b * 0.8) * s;
    for (let i = 0; i < len; i++) zaR(g, look.wood[1], x + side * i, y - from - i * 0.75, Math.max(1, s), Math.max(1, s));
    if (csHash(seed + b) > 0.4) zaR(g, look.leaf[b % 2], x + side * len, y - from - len * 0.75 - s, Math.max(1, s), Math.max(1, s));
  }
}

// A sharp stone, ice or crystal point
function _zaPoint(g, x, y, w, h, lean, cols) {
  for (let r = 0; r < h; r++) {
    const k = r / h, half = Math.max(0.5, w * (1 - k)), cx = x + lean * k;
    const l = Math.round(cx - half), wide = Math.max(1, Math.round(half * 2));
    zaR(g, cols[1], l, y - r, wide, 1);
    zaR(g, cols[0], l, y - r, Math.max(1, Math.round(wide * 0.34)), 1);
    if (wide > 2) zaR(g, cols[2], l + wide - Math.max(1, Math.round(wide * 0.3)), y - r, Math.max(1, Math.round(wide * 0.3)), 1);
  }
}

function _zaSpikes(g, x, y, s, cols, seed) {
  zaShade(g, x + s, y, 7 * s);
  _zaPoint(g, x - 4 * s, y, 2.2 * s, (6 + csHash(seed) * 5) * s, -3 * s, cols);
  _zaPoint(g, x + 4 * s, y, 2 * s, (5 + csHash(seed + 1) * 5) * s, 3 * s, cols);
  _zaPoint(g, x, y + s, 2.8 * s, (12 + csHash(seed + 2) * 6) * s, (csHash(seed + 3) - 0.5) * 3 * s, cols);
}

function _zaRock(g, x, y, s, look, seed) {
  zaShade(g, x + s, y, 7 * s);
  zaLump(g, x, y - 2.6 * s, 6 * s, 3.6 * s, look.rock, seed);
  if (csHash(seed + 5) > 0.45) zaLump(g, x + 5 * s, y - 1.2 * s, 3 * s, 2 * s, look.rock, seed + 3);
}

// A tall flat-topped rock, in layers
function _zaMesa(g, x, y, s, look, seed) {
  const h = Math.round((11 + csHash(seed) * 7) * s), w = (6 + csHash(seed + 1) * 3) * s;
  zaShade(g, x + 3 * s, y, w * 1.4);
  for (let r = 0; r < h; r++) {
    const k = r / h, half = w * (1.25 - k * 0.5 + (r % 5 === 0 ? 0.08 : 0)) + (k > 0.86 ? s : 0);
    const l = Math.round(x - half), wide = Math.round(half * 2);
    zaR(g, r % 5 === 0 ? look.cliff[2] : look.cliff[1], l, y - r, wide, 1);
    zaR(g, look.cliff[0], l, y - r, Math.max(1, Math.round(wide * 0.3)), 1);
    zaR(g, look.cliff[2], l + Math.round(wide * 0.78), y - r, Math.max(1, Math.round(wide * 0.22)), 1);
  }
  zaR(g, look.ground[0], x - w * 0.88, y - h, w * 1.76, Math.max(1, s));
}

function _zaCactus(g, x, y, s, look) {
  const h = Math.round(11 * s), w = Math.max(2, Math.round(2.6 * s));
  zaShade(g, x + s, y, 4 * s);
  const post = (px, base, tall, wide) => {
    zaR(g, look.leaf[1], px, base - tall, wide, tall);
    zaR(g, look.leaf[0], px, base - tall, Math.max(1, wide / 3), tall);
    zaR(g, look.leaf[2], px + wide - 1, base - tall + 1, 1, tall - 1);
  };
  post(x - w / 2, y, h, w);
  zaR(g, look.leaf[1], x - 4 * s, y - 5 * s, 4 * s, Math.max(1, 1.6 * s));
  post(x - 4.6 * s, y - 4 * s, 4.6 * s, Math.max(1, 1.8 * s));
  zaR(g, look.leaf[1], x, y - 6.5 * s, 4 * s, Math.max(1, 1.6 * s));
  post(x + 3 * s, y - 5.4 * s, 4 * s, Math.max(1, 1.8 * s));
}

// An iron mast that catches lightning
function _zaRod(g, x, y, s, look) {
  const h = Math.round(20 * s), u = Math.max(1, Math.round(s));
  zaShade(g, x + s, y, 5 * s);
  zaR(g, look.stone[2], x - 3 * s, y - 2 * s, 6 * s, 2 * s);
  zaR(g, look.stone[1], x - 2 * s, y - 4 * s, 4 * s, 2 * s);
  zaR(g, look.stone[2], x - u, y - h, u * 2, h - 3 * s);
  zaR(g, look.stone[0], x - u, y - h, u, h - 3 * s);
  for (let i = 0; i < 3; i++) {
    const w = (4 - i) * s;
    zaR(g, '#b87c3c', x - w, y - (9 + i * 3.4) * s, w * 2, u);
    zaR(g, '#f0b860', x - w, y - (9 + i * 3.4) * s, w * 0.6, u);
  }
  zaR(g, look.accent, x - 1.6 * s, y - h - 2.4 * s, 3.2 * s, 3 * s);
  zaR(g, '#fffce0', x - 0.8 * s, y - h - 1.8 * s, Math.max(1, 1.4 * s), Math.max(1, 1.4 * s));
}

function zaProp(g, kind, x, y, s, look, seed) {
  switch (kind) {
    case 'oak':      _zaOak(g, x, y, s, look, seed);                 break;
    case 'pine':     _zaPine(g, x, y, s, look, seed, false);         break;
    case 'snowpine': _zaPine(g, x, y, s, look, seed, true);          break;
    case 'palm':     _zaPalm(g, x, y, s, look, seed);                break;
    case 'dead':     _zaDead(g, x, y, s, look, seed);                break;
    case 'crystal':  _zaSpikes(g, x, y, s, look.crystal || look.leaf, seed); break;
    case 'spike':    _zaSpikes(g, x, y, s, look.cliff, seed);        break;
    case 'mesa':     _zaMesa(g, x, y, s, look, seed);                break;
    case 'cactus':   _zaCactus(g, x, y, s, look);                    break;
    case 'rod':      _zaRod(g, x, y, s, look);                       break;
    default:         _zaRock(g, x, y, s, look, seed);                break;
  }
}

// The small things between them: grass, flowers, cracks, shells
function zaCover(g, x, y, s, look, seed) {
  const u = Math.max(1, Math.round(s)), pick = csHash(seed);
  const tuft = (col, tip) => {
    zaR(g, col, x - 2 * u, y - u, u, u * 2); zaR(g, col, x, y - 2 * u, u, u * 3); zaR(g, col, x + 2 * u, y - u, u, u * 2);
    zaR(g, tip, x, y - 2 * u, u, u);
  };
  switch (look.cover) {
    case 'flower':
      tuft(look.ground[2], look.ground[0]);
      if (pick > 0.5) {
        const col = ['#ffd860', '#ffa8c8', '#f4f0ff', '#c4a0ff'][Math.floor(pick * 40) % 4];
        zaR(g, col, x + 3 * u, y - 2 * u, 3 * u, u); zaR(g, col, x + 4 * u, y - 3 * u, u, 3 * u); zaR(g, '#fff4c0', x + 4 * u, y - 2 * u, u, u);
      }
      break;
    case 'ember': case 'spark':
      zaR(g, look.ground[2], x - 3 * u, y, 4 * u, u); zaR(g, look.ground[2], x, y + u, 4 * u, u);
      if (pick > 0.55) { zaR(g, look.cover === 'ember' ? look.liquid[1] : look.accent, x - u, y, 2 * u, u); zaR(g, look.liquid[0], x, y, u, u); }
      break;
    case 'snow':
      zaR(g, look.ground[2], x - 3 * u, y + u, 7 * u, u); zaR(g, '#ffffff', x - 2 * u, y, 5 * u, u);
      break;
    case 'shell':
      if (pick > 0.6) { zaR(g, '#fff0e0', x, y, 2 * u, u); zaR(g, '#f0a890', x, y + u, 2 * u, u); }
      else zaR(g, look.ground[2], x - 2 * u, y, 4 * u, u);
      break;
    default:
      tuft(pick > 0.5 ? look.leaf[1] : look.ground[2], look.ground[0]);
  }
}

// ── Built things ──────────────────────────────────────────────────────────────
function zaBricks(g, x, y, w, h, cols, seed) {
  zaR(g, cols[1], x, y, w, h);
  for (let r = 0; r < h; r += 3) {
    zaR(g, cols[2], x, y + r + 2, w, 1);
    for (let c = (r / 3) % 2 ? 3 : 0; c < w; c += 6) {
      zaR(g, cols[2], x + c, y + r, 1, 2);
      if (csHash(seed + r * 7 + c) > 0.62) zaR(g, cols[0], x + c + 1, y + r, Math.min(4, w - c - 1), 1);
    }
  }
}

function zaBanner(g, x, y, w, h, col) {
  zaR(g, '#2a1a14', x - 1, y - 1, w + 2, 1);
  zaR(g, col, x, y, w, h - 2);
  zaR(g, 'rgba(0,0,0,0.28)', x + w - Math.max(1, w / 4), y, Math.max(1, w / 4), h - 2);
  zaR(g, col, x, y + h - 2, w / 3, 2); zaR(g, col, x + w - w / 3, y + h - 2, w / 3, 2);
  zaR(g, '#fff0c0', x + w / 2 - 1, y + h * 0.3, 2, 2);
}

// A stone bowl on a post. The flame is drawn over it every frame by zaFlame.
function zaBrazier(g, x, y, s, look) {
  zaShade(g, x + s, y, 4 * s);
  zaR(g, look.stone[2], x - s, y - 8 * s, 2 * s, 8 * s);
  zaR(g, look.stone[1], x - s, y - 8 * s, s, 8 * s);
  zaR(g, look.stone[1], x - 2.4 * s, y - s, 4.8 * s, s);
  zaR(g, look.stone[2], x - 3 * s, y - 10 * s, 6 * s, 2.4 * s);
  zaR(g, look.stone[0], x - 3 * s, y - 10 * s, 6 * s, Math.max(1, s * 0.7));
}

function zaFlame(g, x, y, s, t, seed) {
  const beat = Math.sin(t * 9 + seed * 5) * 0.5 + Math.sin(t * 15 + seed * 3) * 0.3;
  const h = (6 + beat * 1.6) * s;
  [['#e0501c', 2.6, 1], ['#ff9a30', 1.8, 0.74], ['#ffe890', 0.9, 0.44]].forEach(f => {
    for (let r = 0; r < h * f[2]; r += Math.max(1, s * 0.8)) {
      const half = f[1] * s * (1 - r / (h * f[2])), sway = Math.sin(t * 7 + seed + r * 0.5) * r * 0.12;
      zaR(g, f[0], x - half + sway, y - r, Math.max(1, half * 2), Math.max(1, s));
    }
  });
}

// The leader's hall: a gate between towers, in the zone's stone, with the leader's colours.
// Its foot is at x, y. It is 74 cells wide at s = 1.
function zaHall(g, x, y, s, look, color, seed) {
  const n = v => Math.round(v * s), wall = look.stone;
  const roof = [color, zaMix(color, '#140a18', 0.36), zaMix(color, '#140a18', 0.64)];
  zaPatch(g, x, y, n(44), n(6), 'rgba(8,4,16,0.4)', 3);
  const tower = (tx, w, h) => {
    zaBricks(g, tx - n(w / 2), y - n(h), n(w), n(h), wall, seed + tx);
    zaR(g, wall[0], tx - n(w / 2), y - n(h), Math.max(1, n(1.4)), n(h));
    zaR(g, wall[2], tx + n(w / 2) - n(2), y - n(h), n(2), n(h));
    zaR(g, wall[0], tx - n(w / 2) - 1, y - n(h), n(w) + 2, Math.max(1, n(1.6)));
    const rh = n(w * 1.25);
    for (let r = 0; r < rh; r++) {
      const half = (n(w / 2) + 2) * (1 - r / rh), yy = y - n(h) - 1 - r;
      zaR(g, roof[1], tx - half, yy, half * 2, 1);
      zaR(g, roof[0], tx - half, yy, half * 0.6, 1);
      zaR(g, roof[2], tx + half * 0.45, yy, half * 0.55, 1);
    }
    zaR(g, '#ffe09a', tx - 1, y - n(h) - rh - 3, 2, 3);
    [0.34, 0.66].forEach(k => {
      if (h * k > 12) { zaR(g, '#1c1018', tx - n(1.5) - 1, y - n(h * k) - 1, n(3) + 2, n(5) + 1); zaR(g, '#ffce68', tx - n(1.5), y - n(h * k), n(3), n(5)); }
    });
  };
  tower(x - n(20), 13, 38); tower(x + n(20), 13, 38);
  // The gate wall
  zaBricks(g, x - n(15), y - n(30), n(30), n(30), wall, seed);
  for (let c = -15; c < 15; c += 5) zaR(g, wall[0], x + n(c), y - n(33), n(3), n(3));
  const arch = (w, h, col) => {
    for (let r = 0; r < n(h); r++) {
      const k = Math.max(0, (r - n(h) * 0.55) / (n(h) * 0.45)), half = n(w / 2) * Math.sqrt(1 - k * k);
      zaR(g, col, x - half, y - r, half * 2, 1);
    }
  };
  arch(22, 25, wall[0]); arch(19, 23, '#160c18'); arch(15, 20, zaMix(color, '#160c18', 0.55));
  zaBanner(g, x - n(29), y - n(27), n(5), n(14), roof[0]);
  zaBanner(g, x + n(24), y - n(27), n(5), n(14), roof[0]);
  // The outer walls run off to the sides, lower and lower
  [-1, 1].forEach(side => {
    for (let i = 0; i < 3; i++) {
      const w = n(9), wx = side < 0 ? x - n(27) - w * (i + 1) : x + n(27) + w * i, h = n(15 - i * 4);
      zaBricks(g, wx, y - h, w, h, wall, seed + i * 11 + side);
      zaR(g, wall[0], wx, y - h - n(2), n(4), n(2));
    }
  });
}

// ── The sky and what stands on the horizon ────────────────────────────────────
function zaSky(g, W, hz, look, seed) {
  const bands = Math.max(6, Math.round(hz / 5)), sky = look.sky;
  for (let i = 0; i < bands; i++) {
    const k = i / (bands - 1), col = k < 0.55 ? zaMix(sky[0], sky[1], k / 0.55) : zaMix(sky[1], sky[2], (k - 0.55) / 0.45);
    const y = Math.round(hz * i / bands), end = Math.round(hz * (i + 1) / bands);
    zaR(g, col, 0, y, W, end - y + 1);
    if (i) for (let x = i % 2; x < W; x += 2) zaR(g, col, x, y - 1, 1, 1);
  }
  for (let i = 0; i < W * hz / 260; i++) {
    const y = csHash(seed + i * 2.3) * hz * 0.62, big = csHash(i + 40) > 0.93;
    zaR(g, csHash(i + 80) > 0.6 ? '#fff0d0' : '#a8b4e0', csHash(seed + i * 5.1) * W, y, big ? 2 : 1, big ? 2 : 1);
  }
}

function zaMoon(g, x, y, r, look) {
  const col = zaMix('#f4f0e0', look.sky[2], 0.16), low = zaMix('#c0bcc8', look.sky[2], 0.3);
  zaPatch(g, x, y, r + 5, r + 5, 'rgba(255,250,230,0.05)', 0);
  zaPatch(g, x, y, r + 2, r + 2, 'rgba(255,250,230,0.09)', 0);
  for (let dy = -r; dy < r; dy++) {
    const half = Math.sqrt(r * r - (dy + 0.5) * (dy + 0.5));
    zaR(g, low, x - half, y + dy, half * 2, 1);
    zaR(g, col, x - half, y + dy, half * 1.5, 1);
  }
  [[-0.4, -0.3, 0.2], [0.1, 0.25, 0.24], [-0.3, 0.45, 0.13], [0.25, -0.4, 0.12]].forEach(c => {
    zaR(g, low, x + c[0] * r, y + c[1] * r, Math.max(1, c[2] * r * 2), Math.max(1, c[2] * r * 1.5));
  });
}

function zaCloud(g, x, y, w, cols, seed) {
  const n = 4 + Math.round(w / 16);
  for (let i = 0; i < n; i++) {
    const k = (i + 0.5) / n, r = w * (0.09 + csHash(seed + i) * 0.09) * (1.35 - Math.abs(k - 0.5) * 1.4);
    zaLump(g, x + (k - 0.5) * w, y - r * 0.4, r * 1.5, Math.max(2, r * 0.7), cols, seed + i * 3);
  }
}

// One range of hills or peaks across the picture. sharp: 1 = mountains, 0 = hills.
function zaRange(g, W, hz, high, wide, col, lit, sharp, seed, cap) {
  for (let x = 0; x < W; x++) {
    const at = x / wide + seed, i = Math.floor(at), k = at - i;
    const a = 0.35 + csHash(i) * 0.65, b = 0.35 + csHash(i + 1) * 0.65;
    const soft = k * k * (3 - 2 * k), peak = Math.abs(k - 0.5) * 2;
    const top = high * (sharp ? (k < 0.5 ? a : b) * (0.3 + 0.7 * peak) : a + (b - a) * soft) + Math.sin(x * 0.7) * 0.6 + Math.sin(x * 0.23 + seed) * 0.8;
    const y = Math.round(hz - top), rising = sharp ? k >= 0.5 : b > a;
    zaR(g, col, x, y, 1, hz - y + 2);
    zaR(g, lit, x, y, 1, rising ? Math.max(1, Math.round(top * 0.16)) : 1);
    if (cap && top > high * 0.5) zaR(g, cap, x, y, 1, Math.max(1, Math.round((top - high * 0.5) * (rising ? 0.7 : 0.45))));
  }
}

// The one big thing on each zone's horizon. at: where, from 0 to 1. s: 1 = about 60 cells wide.
function zaLandmark(g, el, W, hz, at, s, look, seed) {
  const x = Math.round(W * at), n = v => Math.round(v * s);
  switch (el) {
    case 'Fire': {   // a volcano, running over
      const h = n(40), top = n(9), foot = n(52);
      for (let r = 0; r < h; r++) {
        const k = r / h, half = top + (foot - top) * Math.pow(1 - k, 1.7), y = hz - r;
        zaR(g, look.far[2], x - half, y, half * 2, 1);
        zaR(g, look.far[1], x - half, y, half * 1.1, 1);
        zaR(g, look.far[0], x - half, y, half * 0.36, 1);
      }
      [[-0.34, 1], [0.1, 0.72], [0.5, 0.9]].forEach((run, i) => {
        for (let r = 0; r < h * run[1]; r++) {
          const spread = 1 + r * 0.05, lx = x + run[0] * top + run[0] * r * 0.7 + Math.sin(r * 0.45 + i * 2) * s * 1.5;
          zaR(g, look.liquid[2], lx - 1, hz - h + r, spread + 2, 1);
          zaR(g, look.liquid[r % 5 < 2 ? 0 : 1], lx, hz - h + r, spread, 1);
        }
      });
      zaR(g, look.liquid[1], x - top, hz - h - 1, top * 2, n(2)); zaR(g, look.liquid[0], x - top * 0.6, hz - h - 1, top * 1.2, 1);
      for (let i = 0; i < 6; i++) zaLump(g, x + n(2 + i * i * 1.3), hz - h - n(5 + i * 4.4), n(4 + i * 1.7), n(3 + i), ['#7c3830', '#4c2028', '#30141e'], seed + i);
      break;
    }
    case 'Nature': {   // a tree older than the forest
      const h = n(34), wood = [look.far[0], look.far[1], look.far[2]];
      for (let r = 0; r < h; r++) {
        const half = n(3.4) + Math.pow(1 - r / h, 4) * n(9);
        zaR(g, wood[2], x - half, hz - r, half * 2, 1); zaR(g, wood[1], x - half, hz - r, half * 0.9, 1);
      }
      const crown = ['#5ca070', '#34745c', '#1e4e48'];
      [[-17, 27, 12], [17, 28, 12], [-8, 34, 13], [9, 36, 13], [0, 43, 12]].forEach((c, i) => zaLump(g, x + n(c[0]), hz - n(c[1]), n(c[2]) * 1.2, n(c[2]) * 0.7, crown, seed + i * 4));
      for (let i = 0; i < 14; i++) zaR(g, '#f8f0a0', x + n((csHash(i + 3) - 0.5) * 46), hz - n(22 + csHash(i + 9) * 24), 1, 1);
      break;
    }
    case 'Lightning':   // a storm over a tower of masts
      [-13, 0, 14].forEach((o, i) => _zaRod(g, x + n(o), hz + 1, s * (i === 1 ? 1.7 : 1.15), look));
      zaCloud(g, x, hz - n(46), n(92), ['#6c64a0', '#443e74', '#2a264e'], seed);
      for (let i = 0, bx = x, y = hz - n(44); y < hz - n(36); i++, y += 2) { bx += (csHash(i + seed) - 0.5) * 6; zaR(g, '#fff8c0', bx, y, 2, 2); }
      break;
    case 'Ice':   // a glacier wall with the northern lights over it
      for (let c = 0; c < W; c++) {
        const wave = Math.sin(c * 0.045 + seed) * 5 + Math.sin(c * 0.021) * 7;
        g.fillStyle = 'rgba(110,240,190,0.13)'; g.fillRect(c, Math.round(hz * 0.24 + wave), 1, Math.round(hz * 0.2));
        g.fillStyle = 'rgba(130,200,255,0.10)'; g.fillRect(c, Math.round(hz * 0.36 + wave * 0.7), 1, Math.round(hz * 0.2));
      }
      [[-22, 26, 9], [-7, 42, 12], [11, 33, 10], [25, 21, 8]].forEach(p => _zaPoint(g, x + n(p[0]), hz + 1, n(p[2]), n(p[1]), n(3), ['#eef8ff', '#a4cce8', '#6c9cc8']));
      break;
    case 'Earth':   // flat-topped mountains
      [[-26, 24, 13], [2, 38, 17], [31, 19, 11]].forEach((m, i) => {
        const h = n(m[1]), w = n(m[2]);
        for (let r = 0; r < h; r++) {
          const k = r / h, half = w * (k < 0.4 ? 1.7 - k * 1.75 : 1), l = x + n(m[0]) - half;
          const band = Math.floor(r / Math.max(2, n(3))) % 3;
          zaR(g, look.cliff[band === 0 ? 2 : 1], l, hz - r, half * 2, 1);
          zaR(g, look.cliff[0], l, hz - r, half * 0.5, 1);
          zaR(g, look.cliff[2], l + half * 1.5, hz - r, half * 0.5, 1);
        }
      });
      break;
    case 'Water':   // a lighthouse on the far shore
      zaLump(g, x, hz, n(20), n(7), look.rock, seed);
      for (let r = 0; r < n(32); r++) {
        const half = n(4.4) - r * 0.05;
        zaR(g, Math.floor(r / Math.max(2, n(5))) % 2 ? '#d8d0c8' : '#b04848', x - half, hz - n(5) - r, half * 2, 1);
        zaR(g, 'rgba(8,8,30,0.3)', x + half * 0.3, hz - n(5) - r, half * 0.7, 1);
      }
      zaR(g, '#2c2430', x - n(5), hz - n(38), n(10), n(1.6)); zaR(g, '#fff0a0', x - n(2.6), hz - n(43), n(5.2), n(5)); zaR(g, '#8c3440', x - n(3.6), hz - n(46), n(7.2), n(3));
      for (let i = 0; i < n(60); i++) { g.fillStyle = csRgb([255, 240, 170], 0.2 * (1 - i / n(60))); g.fillRect(x + n(3) + i, Math.round(hz - n(41) - i * 0.12), 1, Math.max(2, Math.round(2 + i * 0.16))); }
      break;
    case 'Plasma':   // a ringed world and black spires
      zaMoon(g, x, Math.round(hz * 0.42), n(13), { sky: ['#c040d8', '#c040d8', '#c040d8'] });
      for (let a = 0; a < 6.283; a += 0.03) {
        const rx = Math.cos(a) * n(24), ry = Math.sin(a) * n(5) + Math.cos(a) * n(5);
        if (Math.sin(a) > -0.2 || Math.abs(rx) > n(13)) zaR(g, '#ffb4f8', x + rx, hz * 0.42 + ry, 1, 1);
      }
      [[-24, 24, 4], [-15, 34, 5], [16, 29, 5], [27, 18, 4]].forEach(p => _zaPoint(g, x + n(p[0]), hz + 1, n(p[2]), n(p[1]), 0, look.far));
      break;
    default:   // Air: islands that hang in the sky
      [[-20, 30, 15], [14, 44, 11], [31, 22, 9]].forEach((p, i) => {
        const w = n(p[2]), y = hz - n(p[1]);
        for (let r = 0; r < w; r++) {
          const half = w * Math.pow(1 - r / w, 0.7) + Math.sin(r * 1.7 + i) * 1.2;
          zaR(g, look.cliff[1], x + n(p[0]) - half, y + r, half * 2, 1); zaR(g, look.cliff[0], x + n(p[0]) - half, y + r, half * 0.5, 1); zaR(g, look.cliff[2], x + n(p[0]) + half * 0.5, y + r, half * 0.5, 1);
        }
        zaR(g, look.ground[0], x + n(p[0]) - w, y - 1, w * 2, 1); zaR(g, look.ground[1], x + n(p[0]) - w, y, w * 2, n(2));
        _zaOak(g, x + n(p[0]) - w * 0.3, y, s * 0.62, look, seed + i);
        zaR(g, '#e8f4ff', x + n(p[0]) + w * 0.45, y, Math.max(1, n(1.4)), n(p[1] * 0.7));
      });
  }
}

// Sky, landmark and hills down to the line hz. The map and the arena of a zone share it.
function zaBackdrop(g, el, W, hz, at, s, seed) {
  const look = zoneLook(el);
  zaSky(g, W, hz, look, seed);
  if (el !== 'Plasma') zaMoon(g, Math.round(W * (at < 0.5 ? 0.84 : 0.16)), Math.round(hz * 0.34), Math.max(5, Math.round(8 * s)), look);
  const haze = [zaMix(look.sky[1], look.sky[0], 0.1), zaMix(look.sky[1], look.sky[0], 0.4), zaMix(look.sky[1], look.sky[0], 0.6)];
  zaCloud(g, W * 0.56, hz * 0.4, 46 * s, haze, seed + 5);
  zaCloud(g, W * 0.06, hz * 0.6, 38 * s, haze, seed + 9);
  const sharp = el === 'Nature' || el === 'Earth' || el === 'Water' ? 0 : 1, cap = el === 'Ice' ? '#f4faff' : '';
  const back = zaMix(look.far[0], look.sky[2], 0.45), backLit = zaMix(look.far[0], look.sky[2], 0.2);
  if (el !== 'Air') zaRange(g, W, hz, hz * 0.42, 34 * s, back, backLit, sharp, seed, cap);
  zaLandmark(g, el, W, hz, at, s, look, seed);
  if (el === 'Air') { for (let i = 0; i < 6; i++) zaCloud(g, W * (i + 0.4) / 6, hz + 1, W * 0.26, [look.far[0], look.far[1], look.far[2]], seed + i); }
  else zaRange(g, W, hz, hz * 0.17, 40 * s, look.far[1], look.far[0], 0, seed + 3, '');
}

// ── What drifts in the air. Drawn every frame, in screen pixels, over a view of w by h that starts at top. ──
function drawZoneAir(ctx, el, w, h, top, u, t, count) {
  const look = zoneLook(el);
  for (let i = 0; i < count; i++) {
    const a = csHash(i * 3 + 1), b = csHash(i * 3 + 2), c = csHash(i * 3 + 3), pace = 0.6 + c * 0.8;
    let x = a, y = b, col = look.accent, sw = u, sh = u, fade = 1;
    switch (el) {
      case 'Fire':      y = 1 - csFrac(b + t * 0.05 * pace); x = a + Math.sin(t * pace + i) * 0.012; col = look.liquid[i % 2]; fade = y; break;
      case 'Ice':       y = csFrac(b + t * 0.045 * pace); x = csFrac(a + t * 0.012 + Math.sin(t * 0.6 + i) * 0.01); col = '#ffffff'; sw = sh = i % 4 ? u : u * 2; break;
      case 'Nature':    y = csFrac(b + Math.sin(t * 0.3 * pace + i) * 0.03); x = csFrac(a + Math.cos(t * 0.24 * pace + i * 2) * 0.03); col = '#f4ff90'; fade = Math.max(0, Math.sin(t * 1.6 * pace + i * 3)); break;
      case 'Air':       x = csFrac(a + t * 0.05 * pace); sw = u * (6 + Math.round(c * 9)); col = '#ffffff'; fade = 0.34; break;
      case 'Water':     x = csFrac(a + t * 0.006 * pace); sw = u * 4; col = '#d8fbff'; fade = Math.max(0, Math.sin(t * 1.2 * pace + i * 2)) * 0.6; y = 0.4 + b * 0.6; break;
      case 'Lightning': y = csFrac(b + t * 0.9 * pace); x = csFrac(a - t * 0.1); sh = u * 5; col = '#a0b4f4'; fade = 0.42; break;
      case 'Earth':     x = csFrac(a + t * 0.03 * pace); y = csFrac(b + Math.sin(t * 0.7 + i) * 0.012); sw = u * 2; col = '#f0d0a0'; fade = 0.5; break;
      default:          y = 1 - csFrac(b + t * 0.03 * pace); col = look.leaf[i % 2]; fade = 0.45 + 0.55 * Math.sin(t * 2 * pace + i);
    }
    if (fade <= 0.04) continue;
    ctx.globalAlpha = Math.min(1, fade);
    ctx.fillStyle = col;
    ctx.fillRect(Math.round(x * w), Math.round(top + y * h), sw, sh);
  }
  ctx.globalAlpha = 1;
}
