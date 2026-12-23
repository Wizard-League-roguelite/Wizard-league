// ===== cutsceneKit.js =====
// Shared player and drawing helpers for the cutscenes (cutscene.js, castle_cutscene.js,
// dark_one_intro.js and the Veil unlock in veil.js).
//
// Scenes are drawn in "units", not pixels: the short side of the picture is always about the
// same number of units, so one layout works on a wide monitor and on a phone held upright.
// Everything that moves is a function of the scene clock, so scenes look the same at any
// frame rate and can be jumped to directly.
//
//   csPlay(scenes, onDone)   scenes: [{ d: seconds, caps: [[from, to, text]], draw(t, s) }]
//                            t = 0..1 through the scene, s = seconds into the scene
//                            optional: snd (its clip, see cutsceneAudio.js),
//                            keep: true when it carries on in the same place as the scene before
//   One scene cuts straight to the next. There are no fades, on purpose.
//   Tap, click or any key: next scene.  Skip button or Escape: end the cutscene.

let csCtx  = null;
let csW    = 1280, csH = 720;  // picture size in units
let csU    = 1;                // canvas pixels per unit
let csK    = 1;                // figure scale: larger on upright phones
let csTall = false;
let csSec  = 0;                // seconds since the cutscene started

let _csCanvas = null, _csScreen = null, _csSkipEl = null;
let _csScenes = [], _csIdx = 0, _csT = 0, _csLast = 0, _csRaf = 0;
let _csOld = null;             // the scene before a cut, held for one frame while the next one's art is made
let _csOnDone = null, _csPlaying = false, _csCalm = false;
let _csLayers = {}, _csFigs = {}, _csFigLast = {};
let _csCamX = 0, _csCamY = 0, _csZoom = 1, _csRot = 0, _csShk = 0;

// ── Maths ─────────────────────────────────────────────────────────────────────
function csClamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function csLerp(a, b, t)  { return a + (b - a) * csClamp(t, 0, 1); }
function csRange(t, a, b) { return csClamp((t - a) / (b - a), 0, 1); }
function csOut(t)         { const u = 1 - csClamp(t, 0, 1); return 1 - u * u * u; }
function csInOut(t)       { const u = csClamp(t, 0, 1); return u * u * (3 - 2 * u); }
function csFrac(v)        { return v - Math.floor(v); }
function csHash(n)        { return csFrac(Math.sin(n * 127.1 + 11.7) * 43758.5453); }
function csMix(a, b, k) {
  return [Math.round(a[0] + (b[0] - a[0]) * k), Math.round(a[1] + (b[1] - a[1]) * k), Math.round(a[2] + (b[2] - a[2]) * k)];
}
function csRgb(c, a) {
  return `rgba(${c[0]},${c[1]},${c[2]},${Math.round(csClamp(a, 0, 1) * 1000) / 1000})`;
}
function csHex(h) {
  return [parseInt(h.slice(1, 3), 16), parseInt(h.slice(3, 5), 16), parseInt(h.slice(5, 7), 16)];
}

// ── Camera ────────────────────────────────────────────────────────────────────
// Set once per frame, then draw each layer at a depth: 0 = fixed sky, 1 = the actors, above 1 = foreground.
function csCam(x, y, zoom, rot, shake) {
  _csCamX = x; _csCamY = y; _csZoom = zoom || 1; _csRot = rot || 0;
  _csShk = _csCalm ? 0 : (shake || 0);
}
function csDepth(d) {
  const ctx = csCtx;
  const z  = 1 + (_csZoom - 1) * d;
  const jx = Math.sin(csSec * 61) * _csShk * d, jy = Math.cos(csSec * 53) * _csShk * d;
  ctx.setTransform(csU, 0, 0, csU, 0, 0);
  ctx.translate(csW / 2 + jx, csH / 2 + jy);
  ctx.rotate(_csRot * d);
  ctx.scale(z, z);
  ctx.translate(-csW / 2 - _csCamX * d, -csH / 2 - _csCamY * d);
}
function csFlat() { csCtx.setTransform(csU, 0, 0, csU, 0, 0); }

// ── Cached artwork ────────────────────────────────────────────────────────────
// Detailed art (bricks, tree lines) is painted once per scene and then only copied.
function csArt(key, x, y, w, h, paint) {
  let c = _csLayers[key];
  if (!c) {
    c = document.createElement('canvas');
    c.width  = Math.max(1, Math.ceil(w * csU));
    c.height = Math.max(1, Math.ceil(h * csU));
    const g = c.getContext('2d');
    g.setTransform(csU, 0, 0, csU, 0, 0);
    paint(g, w, h);
    _csLayers[key] = c;
  }
  csCtx.drawImage(c, x, y, w, h);
}

// ── Light and atmosphere ──────────────────────────────────────────────────────
function csFill(stops) {
  const g = csCtx.createLinearGradient(0, 0, 0, csH);
  stops.forEach(s => g.addColorStop(s[0], s[1]));
  csCtx.fillStyle = g;
  csCtx.fillRect(0, 0, csW, csH);
}
function csGlow(x, y, r, col, a) {
  if (a <= 0.004 || r <= 0) return;
  const g = csCtx.createRadialGradient(x, y, 0, x, y, r);
  g.addColorStop(0,    csRgb(col, a));
  g.addColorStop(0.35, csRgb(col, a * 0.42));
  g.addColorStop(0.7,  csRgb(col, a * 0.1));
  g.addColorStop(1,    csRgb(col, 0));
  csCtx.fillStyle = g;
  csCtx.fillRect(x - r, y - r, r * 2, r * 2);
}
function csHaze(y, h, col, a) {
  const g = csCtx.createLinearGradient(0, y, 0, y + h);
  g.addColorStop(0,   csRgb(col, 0));
  g.addColorStop(0.5, csRgb(col, a));
  g.addColorStop(1,   csRgb(col, 0));
  csCtx.fillStyle = g;
  csCtx.fillRect(-csW, y, csW * 3, h);
}
// Light shaft from (x, y), width w0 at the top and w1 at the bottom, len long
function csShaft(x, y, w0, w1, len, lean, col, a) {
  const g = csCtx.createLinearGradient(0, y, 0, y + len);
  g.addColorStop(0, csRgb(col, a));
  g.addColorStop(1, csRgb(col, 0));
  csCtx.fillStyle = g;
  csCtx.beginPath();
  csCtx.moveTo(x - w0 / 2, y); csCtx.lineTo(x + w0 / 2, y);
  csCtx.lineTo(x + lean + w1 / 2, y + len); csCtx.lineTo(x + lean - w1 / 2, y + len);
  csCtx.closePath(); csCtx.fill();
}
function csStars(n, maxY, a) {
  for (let i = 0; i < n; i++) {
    const big = csHash(i + 900) > 0.88;
    const tw  = 0.55 + 0.45 * Math.sin(csSec * (0.7 + csHash(i + 50)) + i * 1.9);
    csCtx.fillStyle = csRgb(big ? [255, 240, 214] : [205, 212, 255], a * tw * (big ? 1 : 0.7));
    const sz = big ? 3 : 1.8;
    csCtx.fillRect(csHash(i) * csW, csHash(i + 300) * maxY, sz, sz);
  }
}
function csMoon(x, y, r) {
  csGlow(x, y, r * 5.5, [150, 160, 235], 0.42);
  csCtx.fillStyle = '#e9e4f4';
  csCtx.beginPath(); csCtx.arc(x, y, r, 0, Math.PI * 2); csCtx.fill();
  csCtx.fillStyle = 'rgba(160,156,200,0.45)';
  [[-0.32, -0.22, 0.24], [0.28, 0.16, 0.3], [-0.12, 0.46, 0.17], [0.4, -0.4, 0.12]].forEach(m => {
    csCtx.beginPath(); csCtx.arc(x + m[0] * r, y + m[1] * r, m[2] * r, 0, Math.PI * 2); csCtx.fill();
  });
}
function csCloud(x, y, w, col, a) {
  for (let i = 0; i < 5; i++) {
    csCtx.fillStyle = csRgb(col, a);
    csCtx.beginPath();
    csCtx.ellipse(x + (i - 2) * w * 0.2, y + Math.sin(i * 2.3) * w * 0.02, w * (0.24 - Math.abs(i - 2) * 0.045), w * 0.045, 0, 0, Math.PI * 2);
    csCtx.fill();
  }
}

// ── Particles ─────────────────────────────────────────────────────────────────
// Endless drift inside a box. vx / vy are in units per second.
function csDrift(n, seed, x, y, w, h, vx, vy, col, size, a) {
  for (let i = 0; i < n; i++) {
    const k  = seed + i * 7.3;
    const sp = 0.5 + csHash(k + 3);
    const px = x + csFrac(csHash(k) + csSec * vx * sp / w) * w + Math.sin(csSec * 0.9 + i) * 8;
    const v  = csFrac(csHash(k + 1) + csSec * vy * sp / h);
    const sz = size * (0.6 + csHash(k + 2) * 0.8);
    csCtx.fillStyle = csRgb(col, a * Math.sin(v * Math.PI) * (0.6 + 0.4 * Math.sin(csSec * 3 + i * 2)));
    csCtx.fillRect(px, y + v * h, sz, sz);
  }
}
// One explosion, s seconds after it went off
function csBurst(x, y, s, n, seed, speed, grav, life, col, size) {
  if (s <= 0 || s >= life) return;
  for (let i = 0; i < n; i++) {
    const a  = csHash(seed + i) * Math.PI * 2;
    const v  = speed * (0.35 + csHash(seed + i + 40) * 0.75);
    const k  = csOut(s / life) * life * 0.6;
    const sz = size * (0.6 + csHash(seed + i + 80) * 0.9);
    csCtx.fillStyle = csRgb(col, 1 - s / life);
    csCtx.fillRect(x + Math.cos(a) * v * k, y + Math.sin(a) * v * k + grav * s * s, sz, sz);
  }
}
// Low dust cloud spreading along the ground
function csDust(x, y, s, w, col) {
  if (s <= 0 || s >= 1.6) return;
  for (let i = 0; i < 14; i++) {
    const side = i % 2 ? 1 : -1;
    const k = csOut(s / 1.6);
    csGlow(x + side * w * k * (0.2 + csHash(i) * 0.8), y - csHash(i + 9) * 26 * k, 26 + 34 * k, col, 0.42 * (1 - s / 1.6));
  }
}
function csRing(x, y, r, squash, col, a, width) {
  if (a <= 0.004 || r <= 0) return;
  csCtx.strokeStyle = csRgb(col, a);
  csCtx.lineWidth = width;
  csCtx.beginPath(); csCtx.ellipse(x, y, r, r * squash, 0, 0, Math.PI * 2); csCtx.stroke();
}

const CS_RUNES = ['ᚠ', 'ᚢ', 'ᚦ', 'ᚨ', 'ᚱ', 'ᚲ', 'ᚷ', 'ᚹ', 'ᚾ', 'ᛁ', 'ᛃ', 'ᛇ', 'ᛈ', 'ᛉ', 'ᛊ', 'ᛏ'];
// The loop: a slowly turning rune dial. It hangs over The Veil and behind the throne.
function csDial(x, y, r, col, a, turn) {
  if (a <= 0.004) return;
  const ctx = csCtx;
  csRing(x, y, r, 1, col, a, 3);
  csRing(x, y, r * 0.8, 1, col, a * 0.7, 1.5);
  csRing(x, y, r * 0.42, 1, col, a * 0.5, 1.5);
  ctx.strokeStyle = csRgb(col, a * 0.7); ctx.lineWidth = 2;
  for (let i = 0; i < 48; i++) {
    const an = i / 48 * Math.PI * 2 - turn * 0.5, r0 = i % 4 ? 0.95 : 0.9;
    ctx.beginPath();
    ctx.moveTo(x + Math.cos(an) * r * r0, y + Math.sin(an) * r * r0);
    ctx.lineTo(x + Math.cos(an) * r, y + Math.sin(an) * r);
    ctx.stroke();
  }
  ctx.font = `${Math.round(r * 0.13)}px serif`;
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  ctx.fillStyle = csRgb(col, Math.min(1, a * 1.5));
  for (let i = 0; i < 16; i++) {
    const an = i / 16 * Math.PI * 2 + turn;
    ctx.save();
    ctx.translate(x + Math.cos(an) * r * 0.87, y + Math.sin(an) * r * 0.87);
    ctx.rotate(an + Math.PI / 2);
    ctx.fillText(CS_RUNES[i], 0, 0);
    ctx.restore();
  }
  // Two hands, running backwards
  ctx.lineCap = 'round';
  [[-turn * 4, 0.74, 4], [-turn * 0.9, 0.5, 6]].forEach(hd => {
    ctx.strokeStyle = csRgb(col, a); ctx.lineWidth = hd[2];
    ctx.beginPath(); ctx.moveTo(x, y);
    ctx.lineTo(x + Math.cos(hd[0]) * r * hd[1], y + Math.sin(hd[0]) * r * hd[1]);
    ctx.stroke();
  });
  ctx.lineCap = 'butt';
}

// ── Figures ───────────────────────────────────────────────────────────────────
// The game's own pixel sprites, relit for each scene.
//   look: { id, shade: [r,g,b], k: 0..1 how far into shadow, rim: [r,g,b], side: -1 | 1 where the light is }
//   o:    { flip, rot, a, step: 0 | 1 | 2 walking frame, bare: true for no staff }
// The Game Master: an empty hood, a gold-edged robe and bare hands
const CS_DARK_HALF = [
  '............k', '...........kk', '..........kkk', '.........kkkk', '........kkkkk', '.......kkkkkk',
  '......kkkkkkk', '.....kkkkrrrr', '.....kkkrxxxx', '.....kkrxxxxx', '.....kkrxxxxx', '.....kkrxxxxx',
  '.....dkrxxxxx', '......dkrxxxx', '...mm.dkkrrxx', '..mmmmddkkkrr', '.mmmmmmdkkkrk', '.mmmdddkkkkrk',
  '..ddkkkkkkkrk', '..dkkdkkkkkrk', '..dkkdkkkkkrk', '.ddkkdkkddddc', '.dkkkdkkkkkrk', '.dkkkddkkkkrk',
  'ddkkdkdkkkkrk', 'sskkdkkkkkkrk', 's.dkkdkkdkkrk', '..dkkkkkdkkrk', '.ddkkdkkkkrrk', '.dkkkdkkkkrdk',
  'ddkkkkdkkkrdk', 'rrrrrrrrrrrrr',
];
// The same man with the hood down: white hair, a beard and an ordinary face
const CS_HOST_HEAD = [
  '.............', '.............', '.............', '.............', '.........hhhh', '.......hhhhhh',
  '......hhhhhhh', '......hhsssss', '......hsssess', '......hsssess', '......hssssss', '......hhsshhh',
  '.....khhhhhhh', '....kkhhhhhhh', '...mm.dkhhhhh', '..mmmmddkhhhh', '.mmmmmmdkkkhh',
];
const CS_DARK_COL = { h: '#d9d4e4', e: '#1d1626', c: '#f0c870', k: '#33295c', d: '#1d1738', x: '#040208', r: '#c2923e', m: '#4c3f80', s: '#d8b498' };

function _csRows(id, el, bare) {
  if (id === 'dark' || id === 'host') return (id === 'dark' ? CS_DARK_HALF : CS_HOST_HEAD.concat(CS_DARK_HALF.slice(17))).map(r => r + r.split('').reverse().join(''));
  if (id === 'hero') return bare ? _plainCharSprite(playerCharId) : getPlayerCharSprite();
  if (id === 'young') return SPRITE_CHAR_MAGE;
  return getEnemySprite({ element: el });
}
function _csFigArt(id, el, look, step, bare) {
  const key = `${id}|${el}|${look.id}|${step}|${bare ? 1 : 0}`;
  if (_csFigs[key]) return _csFigs[key];
  const rows = _csRows(id, el, bare), pal = getElemPal(el);
  const robe = id === 'dark' || id === 'host'; // drawn in the Game Master's own colours
  const cols = robe ? 26 : 24, cell = 8, n = rows.length;
  // Faces have see-through gaps in the battle sprites. Close them so scene light does not shine
  // through, and give the Arcanist two eyes: up close the gaps read as eyes and the middle as one.
  const face = rows.map(row => {
    const s0 = row.indexOf('s'), s1 = row.lastIndexOf('s');
    if (robe || s0 < 0 || row.indexOf('e') < 0) return row;
    const wide = row.indexOf('..ee..') >= 0;
    return row.split('').map((ch, c) => {
      if (c < s0 || c > s1) return ch;
      return ch === '.' ? (wide ? 'e' : 's') : (wide && ch === 'e' ? 's' : ch);
    }).join('');
  });
  const at = (r, c) => {
    if (r < 0 || r >= n || c < 0 || c >= cols) return '.';
    if (step && r === n - 1 && (step === 1 ? c < 10 : c >= 10)) return '.';
    const ch = face[r][c] || '.';
    return bare && STAFF_CHARS.indexOf(ch) >= 0 ? '.' : ch;
  };
  const cv = document.createElement('canvas');
  cv.width = cols * cell; cv.height = n * cell;
  const g = cv.getContext('2d');
  for (let r = 0; r < n; r++) for (let c = 0; c < cols; c++) {
    const ch = at(r, c);
    let hex = robe ? CS_DARK_COL[ch] : charToColor(ch, pal);
    if (!hex) continue;
    if (ch === 'e' && !robe) hex = id === 'guard' ? pal[3] : '#1d1626';
    let col = csHex(hex);
    if (!(ch === 'e' && (robe || id === 'guard'))) {
      col = csMix(col, look.shade, look.k);
      if (ch === 'f') col = csMix(col, look.rim, 0.15);
      else if (at(r, c + look.side) === '.') col = csMix(col, look.rim, 0.72);
      else if (at(r - 1, c) === '.')     col = csMix(col, look.rim, 0.36);
      else if (at(r, c - look.side) === '.') col = csMix(col, look.shade, 0.35);
    }
    g.fillStyle = csRgb(col, 1);
    g.fillRect(c * cell, r * cell, cell, cell);
  }
  // prev: the last pose that was already on screen before this frame
  const last = _csFigLast[id + '|' + el];
  const art = { cv: cv, cols: cols, rows: n, born: csSec, prev: last && last.born === csSec ? last.prev : last };
  _csFigs[key] = art;
  _csFigLast[id + '|' + el] = art;
  return art;
}
// Draws a figure standing at (x, y); px = size of one sprite pixel in units
function csFig(id, el, look, x, y, px, o) {
  const op = o || {};
  const fresh = _csFigArt(id, el, look, op.step || 0, !!op.bare);
  // In the Godot build new artwork is blank until the next frame, so show the previous pose for one frame
  const art = fresh.born === csSec && fresh.prev ? fresh.prev : fresh;
  const w = art.cols * px, h = art.rows * px, ctx = csCtx;
  ctx.save();
  if (op.a !== undefined) ctx.globalAlpha = csClamp(op.a, 0, 1);
  ctx.translate(x, y);
  if (op.rot) { ctx.translate(0, -h * 0.4); ctx.rotate(op.rot); ctx.translate(0, h * 0.4); }
  if (op.flip) ctx.scale(-1, 1);
  ctx.drawImage(art.cv, -w * 0.48, -h, w, h);
  ctx.restore();
}
// Walking frame and bob for a given walking speed (steps per second); amount 0 = standing still
function csStep(rate, moving) { return moving ? (Math.floor(csSec * rate) % 2) + 1 : 0; }
function csBob(rate, px, moving) { return moving ? -Math.abs(Math.sin(csSec * rate * Math.PI)) * px * 1.4 : 0; }
function csShadow(x, y, w, a) {
  csCtx.fillStyle = `rgba(0,0,0,${a})`;
  csCtx.beginPath(); csCtx.ellipse(x, y, w, w * 0.2, 0, 0, Math.PI * 2); csCtx.fill();
}

// ── Scenery ───────────────────────────────────────────────────────────────────
function csBricks(g, x, y, w, h, bh, base, seed) {
  g.fillStyle = csRgb(csMix(base, [0, 0, 0], 0.45), 1);
  g.fillRect(x, y, w, h);
  const bw = bh * 2.1;
  for (let r = 0; r * bh < h; r++) {
    for (let c = -1; c * bw < w; c++) {
      const x0 = Math.max(x, x + c * bw + (r % 2 ? bw / 2 : 0) + 1), x1 = Math.min(x + w, x + (c + 1) * bw + (r % 2 ? bw / 2 : 0) - 1);
      const y0 = y + r * bh + 1, y1 = Math.min(y + h, y + (r + 1) * bh - 1);
      if (x1 - x0 < 1 || y1 - y0 < 1) continue;
      const v = csHash(seed + r * 31 + c * 7);
      g.fillStyle = csRgb(v > 0.5 ? csMix(base, [255, 255, 255], (v - 0.5) * 0.14) : csMix(base, [0, 0, 0], (0.5 - v) * 0.5), 1);
      g.fillRect(x0, y0, x1 - x0, y1 - y0);
    }
  }
}
function csArchPath(g, x, base, w, h) {
  g.beginPath();
  g.moveTo(x - w / 2, base);
  g.lineTo(x - w / 2, base - h + w / 2);
  g.arc(x, base - h + w / 2, w / 2, Math.PI, 0);
  g.lineTo(x + w / 2, base);
  g.closePath();
}
function csPine(g, x, base, h, col, lit) {
  g.fillStyle = csRgb(csMix(col, [0, 0, 0], 0.3), 1);
  g.fillRect(x - h * 0.025, base - h * 0.16, h * 0.05, h * 0.16);
  for (let i = 0; i < 5; i++) {
    const top = base - h * (0.52 + i * 0.12), bot = base - h * (0.1 + i * 0.155), hw = h * (0.24 - i * 0.04);
    g.fillStyle = csRgb(col, 1);
    g.beginPath(); g.moveTo(x, top); g.lineTo(x - hw, bot); g.lineTo(x - hw * 0.4, bot - h * 0.025); g.lineTo(x, bot + h * 0.01);
    g.lineTo(x + hw * 0.4, bot - h * 0.025); g.lineTo(x + hw, bot); g.closePath(); g.fill();
    if (lit) {
      g.fillStyle = csRgb(lit, 0.5);
      g.beginPath(); g.moveTo(x, top); g.lineTo(x + hw, bot); g.lineTo(x + hw * 0.62, bot - h * 0.012); g.closePath(); g.fill();
    }
  }
}
// The great castle, 520 wide and 400 tall, standing on (x, base). open: 0 = gate shut, 1 = open
function csCastle(x, base, s, open) {
  const ctx = csCtx;
  csGlow(x, base - 230 * s, 520 * s, [190, 24, 60], 0.5 + 0.07 * Math.sin(csSec * 0.8));
  csArt('castle' + s, x - 270 * s, base - 420 * s, 540 * s, 420 * s, (g, w, h) => {
    g.scale(s, s);
    const stone = [66, 58, 84];
    const wall = (wx, wy, ww, seed, shade) => {
      csBricks(g, wx, wy, ww, 420 - wy, 11, csMix(stone, [12, 8, 24], shade), seed);
      for (let i = 0; i * 18 < ww - 6; i++) csBricks(g, wx + i * 18, wy - 12, 11, 12, 11, csMix(stone, [12, 8, 24], shade), seed + i);
      const e = g.createLinearGradient(wx, 0, wx + ww, 0);
      e.addColorStop(0, 'rgba(0,0,0,0.42)'); e.addColorStop(0.35, 'rgba(0,0,0,0)'); e.addColorStop(1, 'rgba(0,0,0,0.5)');
      g.fillStyle = e; g.fillRect(wx, wy, ww, 420 - wy);
    };
    const roof = (rx, ry, rw, rh) => {
      g.fillStyle = '#4c1a36'; g.beginPath(); g.moveTo(rx, ry - rh); g.lineTo(rx - rw / 2, ry); g.lineTo(rx + rw / 2, ry); g.closePath(); g.fill();
      g.fillStyle = 'rgba(0,0,0,0.35)'; g.beginPath(); g.moveTo(rx, ry - rh); g.lineTo(rx - rw / 2, ry); g.lineTo(rx - rw * 0.08, ry); g.closePath(); g.fill();
    };
    wall(10, 300, 90, 3, 0.35);  wall(440, 300, 90, 5, 0.35);
    wall(234, 86, 72, 11, 0.3);  roof(270, 78, 92, 72);
    wall(168, 190, 204, 17, 0.1);
    wall(92, 124, 84, 23, 0);    roof(134, 114, 104, 84);
    wall(364, 124, 84, 29, 0);   roof(406, 114, 104, 84);
    // Banners
    [[208, 214], [332, 214]].forEach(b => {
      g.fillStyle = '#8c1a34'; g.beginPath(); g.moveTo(b[0] - 11, b[1]); g.lineTo(b[0] + 11, b[1]); g.lineTo(b[0] + 11, b[1] + 62); g.lineTo(b[0], b[1] + 50); g.lineTo(b[0] - 11, b[1] + 62); g.closePath(); g.fill();
      g.fillStyle = '#d9a441'; g.fillRect(b[0] - 3, b[1] + 16, 6, 14);
    });
    g.fillStyle = '#120a18'; csArchPath(g, 270, 420, 84, 128); g.fill();
  });
  // Windows
  [[134, 190, 20], [406, 190, 20], [270, 130, 16], [134, 270, 14], [406, 270, 14], [250, 236, 12], [290, 236, 12]].forEach((n, i) => {
    const f = 0.8 + 0.2 * Math.sin(csSec * (1.3 + i * 0.23) + i * 2);
    const wx = x + (n[0] - 270) * s, wy = base + (n[1] - 420) * s;
    csGlow(wx, wy - n[2] * 0.6 * s, n[2] * 3 * s, [255, 160, 60], 0.42 * f);
    ctx.fillStyle = csRgb([255, 196, 96], f);
    csArchPath(ctx, wx, wy, n[2] * s, n[2] * 1.7 * s); ctx.fill();
  });
  // Gate
  if (open > 0) {
    csGlow(x, base - 40 * s, 190 * s, [255, 150, 60], 0.55 * open);
    ctx.fillStyle = csRgb([255, 178, 92], 0.92 * open);
    csArchPath(ctx, x, base, 76 * s, 122 * s); ctx.fill();
  }
  if (open < 1) {
    const dw = 38 * s * (1 - open), dh = 92 * s;
    ctx.fillStyle = '#2c1a14';
    ctx.fillRect(x - 38 * s, base - dh, dw, dh); ctx.fillRect(x + 38 * s - dw, base - dh, dw, dh);
    ctx.fillStyle = '#6d5030';
    [0.2, 0.7].forEach(k => { ctx.fillRect(x - 38 * s, base - dh * k, dw, 5 * s); ctx.fillRect(x + 38 * s - dw, base - dh * k, dw, 5 * s); });
  }
}
// The Veil portal: a rune arch h tall standing on (x, base). power: 0 = dead stone, 1 = fully lit
function csPortal(x, base, h, power, vines) {
  const ctx = csCtx, w = h * 0.74, pw = w * 0.17;
  const inW = w - pw * 2, inH = h - pw, cy = base - inH * 0.5;
  csGlow(x, cy, h * 1.25, [130, 60, 245], 0.55 * power);
  // Opening
  const g = ctx.createRadialGradient(x, cy, 0, x, cy, inH * 0.62);
  g.addColorStop(0,    csRgb(csMix([14, 9, 24], [246, 222, 255], power), 1));
  g.addColorStop(0.25, csRgb(csMix([12, 8, 22], [188, 104, 255], power), 1));
  g.addColorStop(0.65, csRgb(csMix([9, 6, 18], [88, 28, 196], power), 1));
  g.addColorStop(1,    csRgb(csMix([6, 4, 12], [28, 6, 76], power), 1));
  ctx.fillStyle = g;
  csArchPath(ctx, x, base, inW + 4, inH + 2); ctx.fill();
  // Swirl
  if (power > 0.05) {
    ctx.lineCap = 'round';
    for (let i = 0; i < 16; i++) {
      const k = csFrac(i / 16 - csSec * 0.12), a0 = i * 2.4 + csSec * (1.1 + (1 - k)) ;
      ctx.strokeStyle = csRgb(i % 3 ? [214, 150, 255] : [255, 236, 255], power * Math.sin(k * Math.PI) * 0.75);
      ctx.lineWidth = 1.5 + k * 3.5;
      ctx.beginPath(); ctx.ellipse(x, cy, inW * 0.45 * k, inH * 0.43 * k, 0, a0, a0 + 1.7); ctx.stroke();
    }
    ctx.lineCap = 'butt';
  }
  // Stone
  csArt('portal' + h, x - w * 0.62, base - h * 1.06, w * 1.24, h * 1.06, (c, aw, ah) => {
    const mx = aw / 2, r = (w - pw) / 2, ay = ah - h + w / 2;
    const stone = [84, 74, 104];
    [-1, 1].forEach(sd => {
      csBricks(c, mx + sd * r - pw / 2, ay, pw, ah - ay, pw * 0.5, stone, 40 + sd * 9);
      csBricks(c, mx + sd * r - pw * 0.72, ah - pw * 0.55, pw * 1.44, pw * 0.55, pw * 0.55, csMix(stone, [255, 255, 255], 0.08), 70 + sd);
      csBricks(c, mx + sd * r - pw * 0.64, ay - pw * 0.1, pw * 1.28, pw * 0.36, pw * 0.36, csMix(stone, [255, 255, 255], 0.12), 80 + sd);
    });
    const n = 13;
    for (let i = 0; i < n; i++) {
      const a0 = Math.PI + Math.PI * i / n + 0.012, a1 = Math.PI + Math.PI * (i + 1) / n - 0.012;
      const v = csHash(i + 5);
      c.fillStyle = csRgb(csMix(stone, i === 6 ? [255, 255, 255] : [0, 0, 0], i === 6 ? 0.18 : v * 0.35), 1);
      const ro = r + pw * (i === 6 ? 0.72 : 0.5), ri = r - pw * 0.5;
      c.beginPath();
      c.moveTo(mx + Math.cos(a0) * ri, ay + Math.sin(a0) * ri); c.lineTo(mx + Math.cos(a0) * ro, ay + Math.sin(a0) * ro);
      c.lineTo(mx + Math.cos(a1) * ro, ay + Math.sin(a1) * ro); c.lineTo(mx + Math.cos(a1) * ri, ay + Math.sin(a1) * ri);
      c.closePath(); c.fill();
    }
    if (vines) {
      c.lineCap = 'round';
      for (let i = 0; i < 9; i++) {
        const sd = i % 2 ? 1 : -1, x0 = mx + sd * (r + (csHash(i) - 0.5) * pw * 1.3);
        c.strokeStyle = i % 3 ? '#24382c' : '#3a2a22'; c.lineWidth = pw * (0.09 + csHash(i + 3) * 0.12);
        c.beginPath(); c.moveTo(x0, ah);
        c.quadraticCurveTo(x0 + sd * pw * 0.7, ah - h * 0.2, x0 - sd * pw * 0.2, ah - h * (0.25 + csHash(i + 8) * 0.35)); c.stroke();
      }
      c.lineCap = 'butt';
    }
  });
  // Runes light up one after another
  const r = (w - pw) / 2, ay = base - h + w / 2;
  ctx.font = `bold ${Math.round(pw * 0.62)}px serif`;
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  for (let i = 0; i < 13; i++) {
    if (i === 6) continue;
    const an = Math.PI + Math.PI * (i + 0.5) / 13, lit = csRange(power, i / 16, i / 16 + 0.2);
    const rx = x + Math.cos(an) * r, ry = ay + Math.sin(an) * r;
    csGlow(rx, ry, pw * 0.9, [190, 110, 255], lit * 0.55);
    ctx.save(); ctx.translate(rx, ry); ctx.rotate(an + Math.PI / 2);
    ctx.fillStyle = csRgb(csMix([40, 32, 54], [240, 214, 255], lit), 0.55 + 0.45 * lit * (0.75 + 0.25 * Math.sin(csSec * 2 + i)));
    ctx.fillText(CS_RUNES[i], 0, 0); ctx.restore();
  }
  const ky = base - h - pw * 0.08;
  csGlow(x, ky, pw * 1.6, [214, 130, 255], power * 0.8);
  ctx.fillStyle = csRgb(csMix([58, 46, 72], [236, 176, 255], power), 1);
  ctx.beginPath(); ctx.moveTo(x, ky - pw * 0.3); ctx.lineTo(x + pw * 0.2, ky); ctx.lineTo(x, ky + pw * 0.3); ctx.lineTo(x - pw * 0.2, ky); ctx.closePath(); ctx.fill();
}

// The staff on its own, standing with its foot at (x, y) before it is turned. len: its full length.
// rot turns it around its middle. The orb glows; glow: 0..1; col: the orb's colour, violet if left out
function csStaff(x, y, len, rot, glow, col) {
  const u = len / 29, ctx = csCtx, c = col || [220, 150, 255];
  ctx.save();
  ctx.translate(x, y - len / 2); ctx.rotate(rot || 0);
  if (glow > 0) csGlow(0, -len / 2 - u, u * 26, c, glow);
  ctx.fillStyle = '#8a5a2c'; ctx.fillRect(-u / 2, -len / 2, u, len);
  ctx.fillStyle = '#c98e4e'; ctx.fillRect(-u / 2, -len / 2, u * 0.35, len);
  ctx.fillStyle = csRgb(csMix(c, [255, 255, 255], 0.45), 1); ctx.fillRect(-u, -len / 2 - u * 2, u * 2, u * 2);
  ctx.fillStyle = '#fff4ff'; ctx.fillRect(-u * 0.5, -len / 2 - u * 1.5, u, u);
  ctx.restore();
}

const CS_ELEMENTS = [
  { el: 'Fire',      c: [255, 96, 40] },   { el: 'Ice',    c: [140, 218, 255] },
  { el: 'Lightning', c: [255, 222, 70] },  { el: 'Earth',  c: [190, 142, 72] },
  { el: 'Water',     c: [56, 138, 255] },  { el: 'Nature', c: [84, 206, 98] },
  { el: 'Plasma',    c: [206, 92, 255] },  { el: 'Air',    c: [186, 230, 240] },
];

// Title text that always fits the screen width
function csTitle(text, y, maxPx, frac, col, glow, a, blur) {
  const ctx = csCtx;
  ctx.save();
  ctx.globalAlpha = csClamp(a, 0, 1);
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  let fs = maxPx;
  ctx.font = `bold ${fs}px 'Cinzel', serif`;
  const w = ctx.measureText(text).width;
  if (w > csW * frac) { fs = Math.floor(fs * csW * frac / w); ctx.font = `bold ${fs}px 'Cinzel', serif`; }
  ctx.shadowColor = glow; ctx.shadowBlur = blur * csU;
  ctx.fillStyle = col;
  ctx.fillText(text, csW / 2, y);
  ctx.restore();
  return fs;
}

// ── Captions ──────────────────────────────────────────────────────────────────
function _csWrap(text, maxW) {
  const rows = [];
  let cur = '';
  text.split(' ').forEach(w => {
    if (!w) return;
    const next = cur ? cur + ' ' + w : w;
    if (cur && csCtx.measureText(next).width > maxW) { rows.push(cur); cur = w; } else cur = next;
  });
  rows.push(cur);
  return rows;
}
function _csCaption(caps, t, d) {
  const line = (caps || []).find(c => t >= c[0] && t <= c[1]);
  if (!line) return;
  const ctx = csCtx;
  const a  = Math.min(csRange((t - line[0]) * d, 0, 0.5), csRange((line[1] - t) * d, 0, 0.45));
  // Sized in screen pixels so it stays readable on any device
  const px = csU / _csDpr();
  const fs = csClamp(window.innerHeight * 0.03, 16, 27) / px;
  const maxW = Math.min(csW * 0.88, 1000 / px), lh = fs * 1.42;
  ctx.font = `${fs}px 'Cinzel', serif`;
  let rows = _csWrap(line[2], maxW);
  // Even out the lines so the last one is not a single word
  if (rows.length > 1) {
    const full = ctx.measureText(line[2]).width / rows.length;
    for (let k = 1.05; k < 1.5; k += 0.07) {
      const even = _csWrap(line[2], Math.min(maxW, full * k));
      if (even.length === rows.length) { rows = even; break; }
    }
  }
  const bottom = csH - (csTall ? csH * 0.1 : csH * 0.075);
  const top = bottom - lh * rows.length;
  const g = ctx.createLinearGradient(0, top - lh * 2, 0, csH);
  g.addColorStop(0, 'rgba(3,2,10,0)');
  g.addColorStop(0.45, csRgb([3, 2, 10], 0.7 * a));
  g.addColorStop(1, csRgb([3, 2, 10], 0.9 * a));
  ctx.fillStyle = g;
  ctx.fillRect(0, top - lh * 2, csW, csH - top + lh * 2);
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  rows.forEach((r, i) => {
    const y = top + lh * (i + 0.5) + (1 - csOut(a)) * 6;
    ctx.fillStyle = csRgb([0, 0, 0], a * 0.8);
    ctx.fillText(r, csW / 2, y + 1.5 / px);
    ctx.fillStyle = csRgb([240, 226, 190], a);
    ctx.fillText(r, csW / 2, y);
  });
}

// ── Player ────────────────────────────────────────────────────────────────────
function _csDpr() { return Math.min(window.devicePixelRatio || 1, 2); }

function _csResize() {
  const w = window.innerWidth, h = window.innerHeight, dpr = _csDpr();
  const cw = Math.max(1, Math.round(w * dpr)), ch = Math.max(1, Math.round(h * dpr));
  if (_csCanvas.width === cw && _csCanvas.height === ch) return;
  _csCanvas.width = cw; _csCanvas.height = ch;
  csTall = h > w * 1.1;
  csU = Math.min(ch / 720, cw / 560);
  csW = cw / csU; csH = ch / csU;
  csK = csTall ? 1.25 : 1;
  _csLayers = {};
}

function _csTick(now) {
  if (!_csPlaying) return;
  // Clamped so that switching away and back does not jump ahead
  const dt = csClamp((now - _csLast) / 1000, 0, 0.1);
  _csLast = now; _csT += dt; csSec += dt;
  csaSync(_csT);
  if (_csT >= _csScenes[_csIdx].d) {
    if (_csIdx + 1 >= _csScenes.length) { csEnd(); return; }
    _csGoto(_csIdx + 1);
  }
  _csResize();
  _csPaint(_csScenes[_csIdx], _csT);
  // In the Godot build new artwork is blank until the next frame. So on the frame of a cut the new
  // scene is painted once to make its art, and the old one goes on top of it.
  if (_csOld) {
    const art = _csLayers, old = _csOld;
    _csOld = null;
    if (old.scene) {
      _csLayers = old.art;
      _csPaint(old.scene, old.sec);
      _csLayers = art;
    } else {
      csCtx.fillStyle = '#000'; csCtx.fillRect(0, 0, csW, csH);
    }
  }
  _csRaf = requestAnimationFrame(_csTick);
}

function _csPaint(sc, sec) {
  const t = csClamp(sec / sc.d, 0, 1);
  csFlat();
  csCtx.globalAlpha = 1;
  csCtx.clearRect(0, 0, csW, csH);
  csCam(0, 0, 1, 0, 0);
  sc.draw(t, sec);
  csFlat();
  csCtx.globalAlpha = 1;
  // Soft vignette, thin film bars
  const v = csCtx.createRadialGradient(csW / 2, csH / 2, Math.min(csW, csH) * 0.35, csW / 2, csH / 2, Math.max(csW, csH) * 0.72);
  v.addColorStop(0, 'rgba(2,1,8,0)'); v.addColorStop(1, 'rgba(2,1,8,0.62)');
  csCtx.fillStyle = v; csCtx.fillRect(0, 0, csW, csH);
  csCtx.fillStyle = '#000';
  csCtx.fillRect(0, 0, csW, csH * 0.045); csCtx.fillRect(0, csH * 0.955, csW, csH * 0.045);
  _csCaption(sc.caps, t, sc.d);
}

function _csGoto(i) {
  _csOld = { scene: _csScenes[_csIdx], sec: Math.min(_csT, _csScenes[_csIdx].d), art: _csLayers };
  _csIdx = i; _csT = 0;
  if (!_csScenes[i].keep) _csLayers = {};
  csaScene(_csScenes[i].snd);
}

function _csNext() {
  if (!_csPlaying || csSec < 0.35) return; // ignore the tap that opened the cutscene
  if (_csIdx + 1 >= _csScenes.length) csEnd(); else _csGoto(_csIdx + 1);
}
function _csKey(e) {
  if (e.key === 'Escape') csEnd(); else if (!e.repeat) _csNext();
}
function _csSkip(e) { e.stopPropagation(); csEnd(); }

function csEnd() {
  if (!_csPlaying) return;
  _csPlaying = false;
  cancelAnimationFrame(_csRaf);
  _csLayers = {}; _csFigs = {}; _csFigLast = {};
  _csScreen.removeEventListener('click', _csNext);
  document.removeEventListener('keydown', _csKey);
  if (_csSkipEl) _csSkipEl.removeEventListener('click', _csSkip);

  const done = _csOnDone;
  _csOnDone = null;
  csaClose(!done); // with a callback, whatever opens next starts its own music
  _csScreen.style.display = 'none';
  if (done) done();
}

function csPlay(scenes, onDone) {
  _csScreen = document.getElementById('cutscene-screen');
  _csCanvas = document.getElementById('cutscene-canvas');
  if (!_csScreen || !_csCanvas) { if (onDone) onDone(); return; }
  _csOnDone = onDone || null;
  _csScenes = scenes; _csIdx = 0; _csT = 0; csSec = 0;
  _csOld = { scene: null, sec: 0, art: null };
  _csLayers = {}; _csFigs = {}; _csFigLast = {};
  _csCalm = !!window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  _csScreen.style.display = 'block';
  csCtx = _csCanvas.getContext('2d');
  _csCanvas.width = 1; // forces _csResize to lay the picture out again
  _csResize();
  // The label in the corner becomes a real Skip button
  _csSkipEl = _csScreen.lastElementChild;
  if (_csSkipEl && _csSkipEl !== _csCanvas) {
    _csSkipEl.textContent = 'SKIP  »';
    _csSkipEl.style.cssText = "position:absolute;top:calc(10px + env(safe-area-inset-top, 0px));right:12px;padding:12px 18px;color:#e8dcc0;background:rgba(10,6,24,0.55);border:1px solid rgba(200,170,255,0.35);border-radius:6px;font-size:.8rem;font-family:'Cinzel',serif;letter-spacing:.12em;cursor:pointer;";
    _csSkipEl.addEventListener('click', _csSkip);
  }
  _csScreen.addEventListener('click', _csNext);
  document.addEventListener('keydown', _csKey);
  _csPlaying = true;
  csaOpen(scenes.filter(sc => sc.snd).map(sc => sc.snd));
  csaScene(scenes[0].snd);
  _csLast = performance.now();
  _csRaf = requestAnimationFrame(_csTick);
}
