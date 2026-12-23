// ===== staffArt.js =====
// ─── STAFF ART — the pixel pictures of staffs and their parts ────────────────
// A staff is painted from the top down onto a small grid: a crown whose two arms hold the orb,
// the wrapped grip, a piece set into the shaft, and the foot. Each part is made of something
// (STAFF_PART_MADE_OF), and every component has a shape for each of those materials, so a part
// looks different on the crown than on the foot. Light comes from the upper left.
//
//   staffArtHTML(slots, px, shadow, light)  a canvas with the whole staff
//   partArtHTML(partId, i, px, shadow)      a canvas with one part, as it looks on component i
//   paintStaffArt()                         call after the HTML is on the page

const SA_W = 44, SA_H = 136, SA_CX = 22;
// The cut-out of the grid that shows one component: [left, top, width, height]
const SA_BANDS = [[0, 0, 44, 42], [10, 13, 24, 25], [9, 54, 28, 36], [8, 83, 28, 28], [10, 109, 24, 27]];

const STAFF_PART_MADE_OF = {
  iron_will:'metal', focus_lens:'crystal', storm_core:'crystal', battle_rhythm:'metal', quick_hands:'cloth',
  hardy_soul:'crystal', iron_skin:'metal', ember_heart:'ember', survivors_grit:'leaf', bulwark:'crystal',
  gold_hoard:'metal', warlords_banner:'cloth', loaded_dice:'bone', scavenger:'leather', keen_eye:'crystal',
};
// A mark on the orb of some parts. '#' light, 'o' dark.
const STAFF_PART_MARKS = {
  storm_core:  ['...#', '..#.', '.##.', '..##', '..#.', '.#..'],
  keen_eye:    ['.o.', 'ooo', 'ooo', 'ooo', '.o.'],
  loaded_dice: ['o...o', '.....', '..o..', '.....', 'o...o'],
  bulwark:     ['.#.', '###', '.#.'],
  gold_hoard:  ['.o.', 'o.o', '.o.'],
};

let _saGrid = [];         // colors of the grid being painted, null where empty
let _saCache = {};        // finished pictures: key -> [[x, y, length, color], ...]
let _saQueue = [];        // canvases waiting for paintStaffArt
let _saNext = 0;

// ── Color and shape helpers ───────────────────────────────────────────────────
// Two hex digits for a value from 0 to 255
function _saHex(v) { return '0123456789abcdef'.charAt(Math.floor(v / 16)) + '0123456789abcdef'.charAt(v % 16); }
// k below 0 goes toward a cool shadow, above 0 toward warm light
function saShade(hex, k) {
  const to = k < 0 ? [22, 12, 34] : [255, 246, 220], a = Math.abs(k);
  let out = '#';
  for (let i = 0; i < 3; i++) {
    const c = parseInt(hex.substr(1 + i * 2, 2), 16);
    out += _saHex(Math.round(c + (to[i] - c) * a));
  }
  return out;
}
// Real metal and cloth are duller than the bright colors used on the small wizard
function _saMute(hex) {
  const c = [1, 3, 5].map(i => parseInt(hex.substr(i, 2), 16));
  const mean = (c[0] + c[1] + c[2]) / 3;
  return '#' + c.map(v => _saHex(Math.round((v + (mean - v) * 0.2) * 0.95))).join('');
}
// Five steps from shadow to shine
function _saRamp(hex) { return [saShade(hex, -0.72), saShade(hex, -0.45), saShade(hex, -0.12), saShade(hex, 0.25), saShade(hex, 0.7)]; }

function _saHash(x, y) { const v = Math.sin(x * 127.1 + y * 311.7) * 43758.5453; return v - Math.floor(v); }

function _saDot(x, y, color) {
  x = Math.round(x); y = Math.round(y);
  if (x >= 0 && x < SA_W && y >= 0 && y < SA_H) _saGrid[y * SA_W + x] = color;
}
// Step of a ramp for light l from 0 to 1
function _saStep(l) { return Math.max(0, Math.min(4, Math.floor(l * 5))); }

// A round blob, lit from the upper left
function _saBall(x, y, r, ramp) {
  for (let j = -Math.ceil(r); j <= Math.ceil(r); j++) {
    for (let i = -Math.ceil(r); i <= Math.ceil(r); i++) {
      if (i * i + j * j > r * r + 0.3) continue;
      _saDot(x + i, y + j, ramp[_saStep(0.5 - (i * 0.62 + j * 0.78) / (r + 0.6) * 0.48)]);
    }
  }
}
// A tapering branch through three points, from thick (r0) to thin (r1)
function _saBranch(a, b, c, r0, r1, ramp) {
  for (let n = 0; n <= 40; n++) {
    const t = n / 40, u = 1 - t;
    _saBall(u * u * a[0] + 2 * u * t * b[0] + t * t * c[0], u * u * a[1] + 2 * u * t * b[1] + t * t * c[1], r0 + (r1 - r0) * t, ramp);
  }
}
// Rows of a turned shape around the pole. widths: half width of each row
function _saTurned(y, widths, ramp) {
  widths.forEach((w, j) => {
    // Edges that face up catch the light and edges that face down are in shadow
    const cx = _saPole(y + j), up = j > 0 && widths[j - 1] < w ? 0.12 : 0, down = j + 1 < widths.length && widths[j + 1] < w ? 0.24 : 0;
    for (let i = -w; i <= w; i++) _saDot(cx + i, y + j, ramp[_saStep(0.52 - (i / (w + 1)) * 0.5 + up - down)]);
  });
}
// A cut stone: a long hexagon whose faces each catch the light differently
function _saGem(x, y, hw, hh, ramp) {
  for (let j = -hh; j <= hh; j++) {
    const w = Math.round(hw * Math.min(1, (1 - Math.abs(j) / hh) * 1.9 + 0.12));
    for (let i = -w; i <= w; i++) {
      let s = i < 0 ? 3 : 1;
      if (Math.abs(i) <= hw * 0.36) s = j < 0 ? 3 : 2;
      if (Math.abs(i) === w && i > 0) s = 0;
      if (j < 0 && i < 0 && i + j < -hh * 0.75) s = 4;
      _saDot(x + i, y + j, ramp[s]);
    }
  }
}
function _saLeaf(x, y, dir, size, ramp) {
  for (let i = 0; i < size; i++) {
    const h = Math.round(Math.sin((i + 0.6) / size * Math.PI) * size * 0.3);
    for (let j = -h; j <= h; j++) _saDot(x + dir * i, y - i * 0.5 + j, ramp[j < 0 ? 3 : j === 0 ? 4 : 2]);
  }
}
// Middle of the pole on a row. Real wood is never quite straight.
function _saPole(y) { return SA_CX + Math.round(Math.sin(y * 0.055 + 0.7) * 1.1); }

// ── The wood ──────────────────────────────────────────────────────────────────
function _saWood(from, to, wood) {
  const ramp = _saRamp(wood);
  for (let y = from; y <= to; y++) {
    const cx = _saPole(y), knot = Math.max(0, 1 - Math.abs(y - 50) / 4) + Math.max(0, 1 - Math.abs(y - 107) / 3);
    const l = 2 + (knot > 0.4 ? 1 : 0), r = 2 + (knot > 0.7 ? 1 : 0);
    for (let i = -l; i <= r; i++) {
      let s = i === -l ? 3 : i <= 0 ? 2 : i === r ? 0 : 1;
      // Grain: long thin streaks
      if (_saHash(i + 7, Math.floor((y + i * 5) / 7)) > 0.7) s = Math.max(0, s - 1);
      _saDot(cx + i, y, ramp[s]);
    }
  }
  // A knot, and the stub of a twig with its last leaf
  if (from < 50) {
    _saDot(_saPole(50), 49, ramp[0]); _saDot(_saPole(50) - 1, 50, ramp[0]); _saDot(_saPole(50), 51, ramp[0]); _saDot(_saPole(50), 50, ramp[1]);
    _saBranch([_saPole(47) + 2, 47], [_saPole(47) + 5, 46], [_saPole(47) + 6, 43], 1, 0.4, ramp);
    _saLeaf(_saPole(47) + 6, 43, 1, 5, _saRamp('#6f9a4a'));
  }
}

// ── The five components ───────────────────────────────────────────────────────
// Two arms that grow out of the pole and curl around the orb
function _saCrown(made, tint, wood) {
  const bark = _saRamp(wood), own = _saRamp(tint);
  const ramp = made === 'cloth' || made === 'leather' || !made ? bark : own;
  const x = SA_CX, tipY = made ? 5 : 15, thick = made === 'metal' ? 2.2 : 2.6;
  if (!made) { // bare wood: two short stubs
    _saBranch([x, 39], [x - 8, 36], [x - 9, 27], 2.6, 1, ramp);
    _saBranch([x, 39], [x + 9, 37], [x + 10, 30], 2.6, 1, ramp);
    return;
  }
  _saBranch([x, 39], [x - 17, 35], [x - 14, 19], thick, 1.9, ramp);
  _saBranch([x - 14, 19], [x - 12, 10], [x - 5, tipY], 1.9, 0.5, ramp);
  _saBranch([x, 39], [x + 18, 36], [x + 14, 20], thick, 1.9, ramp);
  _saBranch([x + 14, 20], [x + 13, 12], [x + 7, tipY + 3], 1.9, 0.5, ramp);
  if (made === 'metal') {
    [[-17, 21, -20, 13], [18, 23, 20, 15], [-14, 32, -19, 29], [15, 33, 19, 30]].forEach(p => _saBranch([x + p[0] + (p[0] < 0 ? 2 : -2), p[1]], [x + p[2], p[1]], [x + p[2], p[3]], 1.3, 0.4, own));
    _saTurned(36, [4, 5, 4, 5, 4], own);
  } else if (made === 'crystal') {
    [[-15, 22, 3, 8], [16, 25, 3, 7], [-11, 34, 2, 5], [12, 11, 2, 6], [-9, 9, 2, 6]].forEach(p => _saGem(x + p[0], p[1], p[2], p[3], own));
    _saTurned(37, [3, 4, 4], bark);
  } else if (made === 'ember') {
    // Charred arms with the fire still in the cracks
    const char = _saRamp('#4a342c');
    _saBranch([x, 39], [x - 17, 35], [x - 14, 19], 2.6, 1.9, char);
    _saBranch([x, 39], [x + 18, 36], [x + 14, 20], 2.6, 1.9, char);
    [[-9, 34], [-13, 29], [-14, 28], [-15, 24], [-14, 23], [11, 34], [14, 30], [15, 29], [15, 25], [14, 24], [-4, 37], [5, 37]].forEach(p => { _saDot(x + p[0], p[1], own[3]); _saDot(x + p[0], p[1] + 1, own[2]); });
  } else if (made === 'leaf') {
    [[-15, 27, -1, 6], [-13, 14, -1, 7], [-6, 6, -1, 5], [16, 29, 1, 6], [14, 17, 1, 7], [8, 9, 1, 5]].forEach(p => _saLeaf(x + p[0], p[1], p[2], p[3], own));
  } else if (made === 'bone') {
    _saBranch([x - 14, 24], [x - 19, 22], [x - 19, 15], 1.4, 0.4, own);
    _saBranch([x + 14, 25], [x + 19, 23], [x + 19, 17], 1.4, 0.4, own);
    _saTurned(37, [3, 4, 3], _saRamp('#6a4a30'));
  } else {
    // Cloth or leather bound around the arms, with an end hanging loose
    [[-15, 23], [-15, 27], [15, 24], [15, 28]].forEach(p => _saBall(x + p[0], p[1], 2.4, own));
    _saTurned(35, [4, 5, 5, 4, 5, 4], own);
    if (made === 'cloth') { _saRibbon(x + 15, 29, 1, 13, own); _saRibbon(x - 16, 28, -1, 9, own); }
  }
}

// A strip of cloth hanging from a point, moving a little in the wind
function _saRibbon(x, y, dir, len, ramp) {
  for (let j = 0; j < len; j++) {
    const sx = x + dir * (j * 0.3 + Math.sin(j * 0.55) * 1.1), w = j > len - 3 ? 1 : 2;
    for (let i = 0; i <= w; i++) _saDot(sx + i, y + j, ramp[Math.sin(j * 0.55) > 0.2 ? (i === 0 ? 3 : 2) : (i === w ? 0 : 1)]);
  }
}

function _saOrb(id, made, tint) {
  const x = SA_CX, y = 26, r = 9, ramp = _saRamp(tint);
  if (made === 'crystal') {
    // Cut faces around a flat middle
    for (let j = -r; j <= r; j++) for (let i = -r; i <= r; i++) {
      const d = Math.sqrt(i * i + j * j);
      if (d > r + 0.3) continue;
      const face = Math.floor((Math.atan2(j, i) + Math.PI) / (Math.PI / 4));   // 0 is the left, going clockwise
      const lit = [3, 4, 3, 2, 1, 0, 1, 2, 3][face];
      _saDot(x + i, y + j, ramp[d < r * 0.55 ? (i + j < -1 ? 3 : 2) : lit]);
    }
    _saDot(x - 3, y - 3, '#ffffff'); _saDot(x - 4, y - 3, '#ffffff'); _saDot(x - 3, y - 4, '#ffffff');
  } else if (made === 'ember') {
    // A coal that is brightest inside
    for (let j = -r; j <= r; j++) for (let i = -r; i <= r; i++) {
      const d = Math.sqrt(i * i + j * j);
      if (d > r + 0.3) continue;
      const crack = _saHash(Math.floor((i + j * 0.4) / 2.2), Math.floor((j - i * 0.3) / 2.6));
      _saDot(x + i, y + j, crack > 0.52 + d * 0.045 ? (d < 3.5 ? '#fff0b0' : ramp[3]) : crack > 0.3 ? ramp[d < 5 ? 2 : 1] : saShade('#4a2a24', d < 6 ? 0 : -0.4));
    }
  } else if (made === 'leaf') {
    // A seed with its leaves still closed around it
    _saBall(x, y, r, _saRamp('#a8793e'));
    for (let j = -2; j <= r; j++) for (let i = -r; i <= r; i++) {
      if (i * i + j * j > r * r + 0.3 || j < Math.abs((i + 20) % 6 - 3) - 1) continue;
      _saDot(x + i, y + j, ramp[(i + 20) % 6 === 0 ? 1 : i < -1 ? 3 : i < 4 ? 2 : 1]);
    }
    _saLeaf(x + 1, y - r, 1, 5, ramp); _saLeaf(x - 1, y - r, -1, 4, ramp);
  } else if (made === 'cloth' || made === 'leather') {
    // A tied pouch
    _saBall(x, y + 1, r - 0.6, ramp);
    [[-3, 0], [-3, 3], [2, -1], [2, 2], [1, 5], [-1, -3]].forEach(p => { _saDot(x + p[0], y + p[1], ramp[1]); _saDot(x + p[0], y + p[1] + 1, ramp[1]); });
    for (let i = -3; i <= 3; i++) { _saDot(x + i, y - 6, '#e0c080'); _saDot(x + i, y - 5, '#9a7440'); _saDot(x + i, y - 8 + Math.abs(i) % 2, ramp[3]); _saDot(x + i, y - 7, ramp[i > 1 ? 1 : 2]); }
  } else {
    _saBall(x, y, r, ramp);
    if (made === 'metal') {
      // Two riveted bands
      for (let i = -r; i <= r; i++) { const d = Math.round(Math.sqrt(Math.max(0, r * r - i * i)) * 0.3); _saDot(x + i, y + d, ramp[0]); _saDot(x + i, y + d + 1, ramp[i < 0 ? 4 : 2]); }
      _saDot(x - 4, y - 4, '#ffffff'); _saDot(x - 3, y - 5, '#ffffff'); _saDot(x - 5, y - 3, ramp[4]);
    }
  }
  const mark = STAFF_PART_MARKS[id];
  if (mark) mark.forEach((line, j) => {
    for (let i = 0; i < line.length; i++) if (line[i] !== '.') _saDot(x + i - Math.floor(line.length / 2), y + j - Math.floor(mark.length / 2), line[i] === '#' ? '#fffbe6' : ramp[0]);
  });
}

function _saGrip(made, tint) {
  const hide = made === 'crystal' || made === 'ember' || made === 'metal' ? '#6b4630' : tint, ramp = _saRamp(hide), own = _saRamp(tint);
  // A strap wound around the pole, each turn lying over the last
  for (let y = 59; y <= 78; y++) {
    const cx = _saPole(y), end = y === 59 || y === 78;
    for (let i = -4; i <= 4; i++) {
      const turn = ((y - 59) * 2 + (i + 4)) % 9;
      if ((end || turn === 0) && Math.abs(i) === 4) continue;
      let s = i < -2 ? 3 : i < 1 ? 2 : i < 3 ? 1 : 0;
      if (turn < 2) s = Math.max(0, s - 2); else if (turn === 2 && i < 2) s = Math.min(4, s + 1);
      _saDot(cx + i, y, ramp[s]);
    }
  }
  if (made === 'crystal' || made === 'ember') [62, 69, 76].forEach(y => { _saBall(_saPole(y), y, 1.6, own); _saDot(_saPole(y) - 1, y - 1, '#ffffff'); });
  else if (made === 'metal') { _saTurned(57, [4, 5, 4], own); _saTurned(68, [4, 4], own); _saTurned(78, [4, 5, 4], own); }
  else if (made === 'leaf') { _saLeaf(_saPole(63) + 4, 63, 1, 6, own); _saLeaf(_saPole(72) - 4, 72, -1, 6, own); }
  else if (made === 'bone') [61, 64, 67, 70, 73, 76].forEach(y => { _saDot(_saPole(y) - 1, y, ramp[0]); _saDot(_saPole(y), y, ramp[0]); });
  else { _saRibbon(_saPole(77) + 4, 76, 1, 11, ramp); _saRibbon(_saPole(77) + 2, 77, 1, 7, ramp); }
}

function _saShaft(made, tint, wood) {
  const own = _saRamp(tint), bark = _saRamp(wood), y = 96, x = _saPole(y);
  if (made === 'metal') _saTurned(y - 8, [4, 5, 5, 3, 3, 5, 7, 7, 7, 5, 3, 3, 5, 5, 4], own);
  else if (made === 'crystal' || made === 'ember') {
    // The wood has grown around the stone
    _saTurned(y - 10, [3, 3, 4, 5, 6, 7, 8, 8, 8, 9, 9, 9, 8, 8, 8, 7, 6, 5, 4, 3, 3], bark);
    _saGem(x, y, 6, 8, own);
    _saDot(x - 2, y - 4, '#ffffff'); _saDot(x - 3, y - 3, '#ffffff');
    if (made === 'ember') for (let j = -4; j <= 4; j++) _saDot(x + (Math.abs(j) % 2), y + j, '#fff0b0');
  } else if (made === 'leaf') {
    _saTurned(y - 4, [3, 4, 4, 4, 4, 3], bark);
    [[-3, 92, -1, 8], [3, 95, 1, 9], [-3, 101, -1, 6], [3, 103, 1, 5]].forEach(p => _saLeaf(x + p[0], p[1], p[2], p[3], own));
  } else if (made === 'bone') {
    // Teeth on a cord
    _saTurned(y - 6, [4, 4], _saRamp('#6a4a30'));
    [[-5, 8], [0, 11], [5, 8]].forEach(p => { _saBranch([x + p[0], y - 4], [x + p[0] - 1, y], [x + p[0] + 1, y - 4 + p[1]], 1.9, 0.4, own); });
  } else {
    // A knotted sash
    _saRibbon(x - 3, y, -1, 12, own); _saRibbon(x + 1, y, 1, 10, own);
    _saTurned(y - 5, [4, 5, 5, 4], own); _saBall(x, y - 2, 2.6, own);
  }
}

function _saFoot(made, tint, wood) {
  const own = _saRamp(tint), x = _saPole(118), char = _saRamp('#4a342c');
  if (made === 'metal') _saTurned(113, [4, 5, 5, 4, 4, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2, 1, 1, 1, 0, 0], own);
  else if (made === 'crystal') {
    _saGem(x - 4, 121, 2, 6, own); _saGem(x + 4, 122, 2, 5, own); _saGem(x, 123, 4, 10, own);
    _saTurned(112, [3, 4, 4, 3], _saRamp(wood));
  } else if (made === 'ember') {
    _saTurned(112, [3, 3, 4, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2, 1, 1, 0], char);
    for (let j = 0; j < 13; j++) { _saDot(x + (_saHash(j, 3) > 0.5 ? 1 : 0), 115 + j, own[j > 6 ? 4 : 3]); if (j % 3 === 0) _saDot(x - 2, 115 + j, own[2]); }
  } else if (made === 'leaf') {
    // Roots, ready to go back into the ground
    [[-9, 133], [-4, 135], [2, 134], [8, 132]].forEach(p => _saBranch([x, 113], [x + p[0] * 0.2, 124], [x + p[0], p[1]], 2.4, 0.6, _saRamp(wood)));
    _saLeaf(x + 3, 117, 1, 6, own); _saLeaf(x - 3, 121, -1, 5, own);
  } else if (made === 'bone') {
    _saBranch([x, 114], [x - 2, 124], [x + 4, 134], 3.6, 0.4, own);
    _saTurned(112, [4, 4, 4], _saRamp('#6a4a30'));
  } else {
    _saTurned(124, [3, 3, 2, 2, 1, 1, 0], _saRamp(wood));
    for (let y = 112; y < 124; y++) _saTurned(y, [(y % 4 === 0) ? 3 : 4], y % 4 === 0 ? _saRamp(saShade(tint, -0.4)) : own);
    if (made === 'cloth') _saRibbon(x + 4, 121, 1, 9, own);
  }
}

// ── Putting a picture together ────────────────────────────────────────────────
function _saPart(i, id, wood) {
  const made = STAFF_PART_MADE_OF[id], tint = _saMute(STAFF_PARTS[id].tint);
  if (i === 0) _saCrown(made, tint, wood);
  else if (i === 1) _saOrb(id, made, tint);
  else if (i === 2) _saGrip(made, tint);
  else if (i === 3) _saShaft(made, tint, wood);
  else _saFoot(made, tint, wood);
}

// Turns the grid into runs of one color, with a dark edge around everything
function _saRuns() {
  const at = (x, y) => (x < 0 || y < 0 || x >= SA_W || y >= SA_H ? null : _saGrid[y * SA_W + x]);
  const runs = [];
  for (let y = 0; y < SA_H; y++) {
    let from = 0, last = null;
    for (let x = 0; x <= SA_W; x++) {
      let c = null;
      if (x < SA_W) c = at(x, y) || (at(x - 1, y) || at(x + 1, y) || at(x, y - 1) || at(x, y + 1) ? '#120a0c' : null);
      if (c === last) continue;
      if (last) runs.push([from, y, x - from, last]);
      from = x; last = c;
    }
  }
  return runs;
}

function _saClear() {
  _saGrid = [];
  for (let i = 0; i < SA_W * SA_H; i++) _saGrid.push(null);
}

// The wood your wizard's staff is made of. Very dark woods are lifted so that their grain shows.
function staffWood() {
  const found = WIZ_STAFF_COLORS.find(c => c.id === _wizBuild.staffColor) || WIZ_STAFF_COLORS[0];
  return { dark:'#5a3c26', ebony:'#4a3a40' }[found.id] || found.color;
}

function _staffRuns(slots) {
  const wood = staffWood(), key = 'staff ' + wood + slots.map(id => id || '-').join(',');
  if (_saCache[key]) return _saCache[key];
  _saClear();
  _saWood(38, 126, wood);
  if (!slots[4]) _saTurned(127, [2, 1, 1], _saRamp(wood));
  if (slots[4]) for (let y = 114; y < SA_H; y++) for (let x = 0; x < SA_W; x++) _saGrid[y * SA_W + x] = null;
  // The orb goes first, so the crown closes around it
  if (slots[1]) _saPart(1, slots[1], wood);
  if (slots[0]) _saPart(0, slots[0], wood); else _saCrown(null, wood, wood);
  [2, 3, 4].forEach(i => { if (slots[i]) _saPart(i, slots[i], wood); });
  _saCache[key] = _saRuns();
  return _saCache[key];
}

function _partRuns(id, i) {
  const wood = staffWood(), key = 'part ' + wood + id + i;
  if (_saCache[key]) return _saCache[key];
  _saClear();
  // The grip and the shaft piece sit on a short length of the pole
  if (i === 2) _saWood(56, 81, wood);
  if (i === 3) _saWood(85, 107, wood);
  _saPart(i, id, wood);
  _saCache[key] = _saRuns();
  return _saCache[key];
}

// ── Canvases ──────────────────────────────────────────────────────────────────
// box: the cut-out of the grid to show. shadow: draw it all in one dark color
// light: [top, height] of the rows to put a soft light behind, or null
function _saCanvas(runs, box, px, shadow, light) {
  const id = 'staff-art-' + (_saNext++), w = box[2] * px, h = box[3] * px;
  _saQueue.push({ id: id, runs: runs, box: box, px: px, shadow: shadow, light: light });
  return `<canvas id="${id}" class="staff-art" width="${w}" height="${h}" style="width:${w}px;height:${h}px;"></canvas>`;
}

function staffArtHTML(slots, px, shadow, light) { return _saCanvas(_staffRuns(slots), [0, 0, SA_W, SA_H], px, !!shadow, light || null); }

function partArtHTML(id, i, px, shadow) { return _saCanvas(_partRuns(id, i), SA_BANDS[i], px, !!shadow, null); }

// The component to show a part on when none is chosen: the first open one of its color
function partHome(id) {
  const slots = STAFF_LAYOUTS[currentStaff().id].slots;
  for (let i = 0; i < 5; i++) if (slots[i] === STAFF_PARTS[id].color && isComponentOpen(i)) return i;
  return 1;
}

// Lamplight behind the chosen component, in the same large pixels as the staff
function _saLight(ctx, light, px) {
  const mid = light[0] + light[1] / 2;
  ctx.fillStyle = 'rgba(255,206,120,0.075)';
  for (let ring = 0; ring < 6; ring++) {
    const hw = SA_W / 2 - ring * 2.6, hh = light[1] * 0.72 - ring * light[1] * 0.09;
    for (let y = Math.max(0, Math.ceil(mid - hh)); y < Math.min(SA_H, mid + hh); y++) {
      const u = (y - mid) / hh, w = Math.round(hw * Math.sqrt(Math.max(0, 1 - u * u)));
      if (w > 0) ctx.fillRect((SA_CX - w) * px, y * px, w * 2 * px, px);
    }
  }
}

function paintStaffArt() {
  const queue = _saQueue;
  _saQueue = [];
  queue.forEach(q => {
    const canvas = document.getElementById(q.id);
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (q.light) _saLight(ctx, q.light, q.px);
    q.runs.forEach(r => {
      ctx.fillStyle = q.shadow ? '#0b0706' : r[3];
      ctx.fillRect((r[0] - q.box[0]) * q.px, (r[1] - q.box[1]) * q.px, r[2] * q.px, q.px);
    });
  });
}
