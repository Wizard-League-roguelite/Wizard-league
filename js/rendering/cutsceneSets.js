// ===== cutsceneSets.js =====
// Places and props that more than one cutscene uses: The Veil, the great hall, the staff tree
// and the wipes between scenes. Drawing helpers are in cutsceneKit.js.

// ── The Veil: sky, dial, castle and meadow ───────────────────────────────────
//   turn: how far the dial has turned     o: { day: 0 = night, 1 = morning, brk: seconds since the dial broke }
function csDialAt(gy) { return { x: csW / 2, y: gy - csH * 0.36, r: Math.min(csW * 0.42, csH * 0.33) }; }

// The dial coming apart: arcs and runes drift out and fall
function csDialBreak(x, y, r, col, a, turn, s) {
  const k = csRange(s, 0, 4.5), ctx = csCtx;
  if (k >= 1) return;
  for (let i = 0; i < 30; i++) {
    const outer = i < 18, n = outer ? 18 : 12, rr = outer ? r : r * 0.8;
    const an = i / n * Math.PI * 2 + 0.1, push = csOut(s / 3) * (40 + csHash(i) * 110), drop = s * s * (8 + csHash(i + 40) * 16);
    ctx.save();
    ctx.translate(x + Math.cos(an) * (rr + push), y + Math.sin(an) * (rr + push) + drop);
    ctx.rotate((csHash(i + 9) - 0.5) * s * 1.6);
    ctx.strokeStyle = csRgb(col, a * 1.6 * (1 - k)); ctx.lineWidth = outer ? 4 : 2.5;
    ctx.beginPath(); ctx.arc(-Math.cos(an) * rr, -Math.sin(an) * rr, rr, an, an + Math.PI * 2 / n * 0.8); ctx.stroke();
    ctx.restore();
  }
  ctx.font = `${Math.round(r * 0.13)}px serif`;
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  for (let i = 0; i < 16; i++) {
    const an = i / 16 * Math.PI * 2 + turn, push = csOut(s / 3) * (20 + csHash(i + 5) * 90);
    ctx.fillStyle = csRgb([255, 236, 255], (1 - k) * 0.9);
    ctx.fillText(CS_RUNES[i], x + Math.cos(an) * (r * 0.87 + push), y + Math.sin(an) * (r * 0.87 + push) + s * s * (6 + csHash(i + 60) * 18));
  }
}

function _csHills(key, a, near, far) {
  if (a <= 0.004) return;
  csCtx.globalAlpha = a;
  csArt(key, -csW * 0.25, csVeilGy() - 150, csW * 1.5, csH * 0.8, (g, w, h) => {
    [[0, far, 70, 0.011], [30, near, 52, 0.017]].forEach((l, n) => {
      g.fillStyle = l[1]; g.beginPath(); g.moveTo(0, h);
      for (let x = 0; x <= w; x += 12) g.lineTo(x, 80 + l[0] - Math.sin(x * l[3] + n * 2) * l[2] * 0.5 - Math.sin(x * l[3] * 2.3 + n) * l[2] * 0.4);
      g.lineTo(w, h); g.closePath(); g.fill();
    });
  });
  csCtx.globalAlpha = 1;
}
// pal: { top, mid, low } of the ground, { road, stone, dark } of the road, { tip, root } of the grass
function _csMeadow(key, a, pal) {
  if (a <= 0.004) return;
  csCtx.globalAlpha = a;
  csArt(key, -csW * 0.4, csVeilGy() - 24, csW * 1.8, csH * 0.8, (g, w, h) => {
    const m = g.createLinearGradient(0, 0, 0, h * 0.7);
    m.addColorStop(0, pal.top); m.addColorStop(0.4, pal.mid); m.addColorStop(1, pal.low);
    g.fillStyle = m; g.beginPath(); g.moveTo(0, h);
    for (let x = 0; x <= w; x += 16) g.lineTo(x, 24 + Math.sin(x * 0.007) * 9);
    g.lineTo(w, h); g.closePath(); g.fill();
    // The road to the castle, narrowing into the distance
    g.fillStyle = pal.road; g.beginPath(); g.moveTo(w / 2 - 16, 26); g.lineTo(w / 2 + 16, 26); g.lineTo(w / 2 + 230, h); g.lineTo(w / 2 - 230, h); g.closePath(); g.fill();
    for (let r = 0; r < 26; r++) {
      const y = 28 + Math.pow(r / 26, 1.8) * h, hw = 16 + (y - 26) / h * 214, sz = 2 + r * 0.7;
      for (let i = 0; i < 9; i++) {
        g.fillStyle = csRgb(csMix(pal.stone, pal.dark, csHash(r * 9 + i)), 0.8);
        g.fillRect(w / 2 - hw + (i + csHash(r + i * 3) * 0.6) / 9 * hw * 2, y, hw / 6, sz);
      }
    }
    for (let i = 0; i < 420; i++) {
      const gy2 = 30 + Math.pow(csHash(i + 6), 1.5) * h * 0.7, gx = csHash(i) * w, k = (gy2 - 20) / h;
      if (Math.abs(gx - w / 2) < 20 + k * 230) continue;
      const gh = 6 + k * 30;
      g.fillStyle = csRgb(csMix(pal.tip, pal.root, csHash(i + 3)), 1);
      g.beginPath(); g.moveTo(gx - 1 - k * 4, gy2); g.lineTo(gx + (csHash(i + 1) - 0.5) * gh, gy2 - gh); g.lineTo(gx + 1 + k * 4, gy2); g.closePath(); g.fill();
    }
  });
  csCtx.globalAlpha = 1;
}
const CS_NIGHT_MEADOW = { top: '#2c3a5e', mid: '#1c2446', low: '#0c0c24', road: '#54486e', stone: [124, 108, 156], dark: [44, 36, 66], tip: [84, 108, 150], root: [26, 34, 70] };
const CS_DAY_MEADOW   = { top: '#8fae62', mid: '#5b8450', low: '#23463a', road: '#b49a78', stone: [214, 190, 150], dark: [128, 104, 84], tip: [176, 200, 110], root: [58, 104, 66] };

function csVeilGy() { return csH * (csTall ? 0.54 : 0.62); }  // where the meadow starts
function csVeilCastle() { return csTall ? 0.62 : 0.7; }

function csVeil(dialA, turn, o) {
  const op = o || {}, day = op.day || 0, brk = op.brk || 0, gy = csVeilGy(), d = csDialAt(gy);
  const sky = [[[12, 5, 48], [84, 128, 204]], [[43, 15, 98], [142, 176, 228]], [[116, 51, 143], [240, 200, 196]], [[168, 74, 124], [255, 220, 164]], [[28, 12, 60], [120, 120, 130]]];
  csFill([0, 0.4, 0.68, 0.8, 1].map((at, i) => [at, csRgb(csMix(sky[i][0], sky[i][1], day), 1)]));
  csDepth(0.08);
  if (day < 1) csStars(120, csH * 0.6, 1 - day);
  if (day > 0) {
    csGlow(csW * 0.76, gy - 30, csH * 0.8, [255, 226, 160], 0.85 * day);
    csCtx.fillStyle = csRgb([255, 246, 214], day);
    csCtx.beginPath(); csCtx.arc(csW * 0.76, gy + 60 - 130 * day, 44, 0, Math.PI * 2); csCtx.fill();
    for (let i = 0; i < 5; i++) csCloud(csFrac(csHash(i + 3) + csSec * 0.004) * csW * 1.4 - csW * 0.1, csH * (0.06 + i * 0.09), 420, [255, 238, 226], 0.3 * day);
  }
  // Aurora in the eight element colours
  if (day < 1) CS_ELEMENTS.forEach((e, i) => {
    const x = csW * (i + 0.5) / 8 + Math.sin(csSec * 0.35 + i) * 26;
    const lean = Math.sin(csSec * 0.25 + i * 1.3) * 60, a = (0.075 + 0.025 * Math.sin(csSec * 0.7 + i * 1.7)) * (1 - day);
    [0.35, 0.7, 1.05, 1.4].forEach(k => csShaft(x, -csH * 0.35, csW * 0.12 * k, csW * 0.26 * k, csH * 1.02, lean, e.c, a));
  });
  if (brk > 0) csDialBreak(d.x, d.y, d.r, [236, 200, 255], dialA, turn, brk);
  else csDial(d.x, d.y, d.r, [236, 200, 255], dialA, turn);
  csDepth(0.3);
  _csHills('hills', 1, '#29144e', '#3c1c64');
  _csHills('hillsDay', day, '#6f8f86', '#8fa3b4');
  csDepth(0.5);
  csCtx.fillStyle = csRgb(csMix([27, 20, 64], [92, 126, 88], day), 1); csCtx.fillRect(-csW * 0.5, gy + 2, csW * 2, csH);
  csCastle(csW / 2, gy + 6, csVeilCastle(), 0);
  csHaze(gy - 90, 150, csMix([200, 100, 190], [255, 226, 190], day), 0.3 + 0.2 * day);
  csDepth(1);
  _csMeadow('meadow', 1, CS_NIGHT_MEADOW);
  _csMeadow('meadowDay', day, CS_DAY_MEADOW);
}

// ── The staff tree ────────────────────────────────────────────────────────────
// Positions are fractions of the tree's height, from its foot. Branches: { x0, y0, x1, y1, w0, w1, a, b },
// growing while the tree goes from a to b (0..1). Leaves: { x, y, r, c, at }.
let _csTreeShape = null;
function _csBranch(tree, x0, y0, an, len, w, a, depth, seed) {
  const x1 = x0 + Math.cos(an) * len, y1 = y0 + Math.sin(an) * len, b = a + 0.2 - depth * 0.02;
  tree.limbs.push({ x0: x0, y0: y0, x1: x1, y1: y1, w0: w, w1: w * 0.62, a: a, b: b });
  if (depth >= 2) {
    const n = depth === 2 ? 5 : 8;
    for (let i = 0; i < n; i++) {
      const t = csHash(seed + i * 3.1) * Math.PI * 2, r = Math.sqrt(csHash(seed + i * 5.7)) * 0.085;
      tree.leaves.push({ x: x1 + Math.cos(t) * r * 1.25, y: y1 + Math.sin(t) * r, r: 0.024 + csHash(seed + i * 9.3) * 0.028, c: csHash(seed + i * 2.3), at: Math.min(0.93, b + csHash(seed + i) * 0.14) });
    }
  }
  if (depth >= 4) return;
  const kids = depth === 0 ? 3 : 2;
  for (let i = 0; i < kids; i++) {
    const spread = (i - (kids - 1) / 2) * (depth === 0 ? 0.62 : 0.8) + (csHash(seed + i * 17) - 0.5) * 0.3;
    // Everything bends a little back towards the light
    const next = an + spread, up = next + (-Math.PI / 2 - next) * 0.12;
    _csBranch(tree, x1, y1, up, len * (0.66 + csHash(seed + i * 23) * 0.12), w * 0.58, b - 0.04, depth + 1, seed * 1.7 + i * 31 + 3);
  }
}
function _csTreeMake() {
  const tree = { limbs: [], leaves: [], back: [] };
  // Trunk, then five limbs
  [[0, 0, 0.012, -0.12, 0.085, 0.068, 0, 0.14], [0.012, -0.12, -0.01, -0.24, 0.068, 0.058, 0.1, 0.24], [-0.01, -0.24, 0, -0.36, 0.058, 0.05, 0.2, 0.34]].forEach(l => {
    tree.limbs.push({ x0: l[0], y0: l[1], x1: l[2], y1: l[3], w0: l[4], w1: l[5], a: l[6], b: l[7] });
  });
  _csBranch(tree, -0.01, -0.27, -2.8, 0.24, 0.036, 0.26, 0, 5);
  _csBranch(tree, 0, -0.29, -0.34, 0.24, 0.036, 0.28, 0, 19);
  _csBranch(tree, 0, -0.34, -2.2, 0.2, 0.036, 0.3, 0, 41);
  _csBranch(tree, 0, -0.34, -0.94, 0.2, 0.036, 0.32, 0, 67);
  _csBranch(tree, 0, -0.36, -1.56, 0.2, 0.04, 0.32, 0, 83);
  // Leaves behind the limbs, so the crown is not hollow
  for (let i = 0; i < 150; i++) {
    const t = csHash(i + 500) * Math.PI * 2, r = Math.sqrt(csHash(i + 700));
    tree.back.push({ x: Math.cos(t) * r * 0.5, y: -0.66 + Math.sin(t) * r * 0.25, r: 0.03 + csHash(i + 900) * 0.03, c: csHash(i + 300) * 0.6, at: 0.6 + csHash(i + 100) * 0.3 });
  }
  // Lighter towards the top left, where the light comes from
  tree.leaves.forEach(l => { l.c = csClamp(l.c * 0.75 + (-l.y - 0.55) * 0.55 - l.x * 0.12, 0, 1); });
  tree.leaves.sort((p, q) => p.c - q.c);
  return tree;
}
function _csLeaves(list, x, y, h, g, day, bright) {
  const cold = [[30, 50, 84], [44, 88, 112], [74, 136, 144], [156, 220, 200]], warm = [[36, 82, 58], [62, 124, 66], [104, 164, 78], [196, 214, 110]];
  list.forEach((l, i) => {
    const k = csOut(csRange(g, l.at, l.at + 0.07));
    if (k <= 0) return;
    const flower = bright && i % 13 === 5, tone = l.c < 0.24 ? 0 : (l.c < 0.5 ? 1 : (l.c < 0.72 ? 2 : 3));
    const z = l.r * h * k * (flower ? 0.4 : (tone === 3 ? 0.6 : 1)), sway = Math.sin(csSec * 1.1 + l.x * 7) * 2.4;
    const c = csMix(cold[tone], warm[tone], day);
    csCtx.fillStyle = flower ? '#ffe2ff' : csRgb(bright ? c : csMix(c, [16, 24, 50], 0.35), 1);
    csCtx.fillRect(x + l.x * h + sway - z, y + l.y * h - z, z * 2, z * 2);
  });
}
function csTreeH() { return csTall ? Math.min(500, csW * 0.88) : csH * 0.72; }
// (x, y): the foot of the trunk; h: full height; g: 0..1 how far it has grown; day: 0..1
function csTree(x, y, h, g, day) {
  if (g <= 0) return;
  if (!_csTreeShape) _csTreeShape = _csTreeMake();
  const ctx = csCtx, thick = csLerp(0.25, 1, csRange(g, 0, 0.8));
  csGlow(x, y - h * 0.55, h * 0.85, csMix([200, 130, 255], [255, 236, 190], day), 0.4 * csRange(g, 0, 0.4) * (1 - 0.4 * day));
  _csLeaves(_csTreeShape.back, x, y, h, g, day, 0);
  // Roots
  [[-1, 0.15], [1, 0.17], [-0.5, 0.1], [0.55, 0.11]].forEach(r => {
    const l = r[1] * h * csRange(g, 0.02, 0.4), w = h * 0.028 * thick;
    ctx.fillStyle = csRgb(csMix([58, 36, 60], [98, 66, 52], day), 1);
    ctx.beginPath(); ctx.moveTo(x - w, y - h * 0.05 * thick); ctx.quadraticCurveTo(x + r[0] * l * 0.4, y - h * 0.012, x + r[0] * l, y + h * 0.014);
    ctx.quadraticCurveTo(x + r[0] * l * 0.4, y + h * 0.016, x + w, y + h * 0.008); ctx.closePath(); ctx.fill();
  });
  const bark = csMix([74, 46, 74], [122, 82, 58], day), lit = csMix([196, 140, 214], [214, 164, 104], day);
  _csTreeShape.limbs.forEach(b => {
    const k = csOut(csRange(g, b.a, b.b));
    if (k <= 0) return;
    const x1 = csLerp(b.x0, b.x1, k), y1 = csLerp(b.y0, b.y1, k), ln = Math.hypot(b.x1 - b.x0, b.y1 - b.y0);
    const nx = -(b.y1 - b.y0) / ln * h, ny = (b.x1 - b.x0) / ln * h, w0 = b.w0 / 2 * thick, w1 = csLerp(b.w0 * 0.3, b.w1, k) / 2 * thick;
    const ax = x + b.x0 * h, ay = y + b.y0 * h, bx = x + x1 * h, by = y + y1 * h;
    ctx.fillStyle = csRgb(bark, 1);
    ctx.beginPath(); ctx.moveTo(ax + nx * w0, ay + ny * w0); ctx.lineTo(bx + nx * w1, by + ny * w1); ctx.lineTo(bx - nx * w1, by - ny * w1); ctx.lineTo(ax - nx * w0, ay - ny * w0); ctx.closePath(); ctx.fill();
    ctx.fillStyle = csRgb(lit, 0.5);
    ctx.beginPath(); ctx.moveTo(ax + nx * w0, ay + ny * w0); ctx.lineTo(bx + nx * w1, by + ny * w1); ctx.lineTo(bx + nx * w1 * 0.35, by + ny * w1 * 0.35); ctx.lineTo(ax + nx * w0 * 0.35, ay + ny * w0 * 0.35); ctx.closePath(); ctx.fill();
  });
  _csLeaves(_csTreeShape.leaves, x, y, h, g, day, 1);
}
// Where staffs hang on the tree: the top end of each one, in units
const CS_HOOKS = [[-0.5, -0.36], [-0.36, -0.34], [-0.22, -0.31], [0.24, -0.33], [0.38, -0.35], [0.52, -0.37]];
function csHook(i, x, y, h) { return { x: x + CS_HOOKS[i][0] * h, y: y + CS_HOOKS[i][1] * h }; }

// ── Wipes ─────────────────────────────────────────────────────────────────────
// Something close to the camera passes by and the next scene is behind it.
// k: 0 = not there yet, 1 = covers the picture, 2 = gone. kind: 'tree' or 'pillar'
function csWipe(k, kind) {
  if (k <= 0 || k >= 2) return;
  const w = csW * 1.16, x = csW * 1.1 - (csW * 1.1 + w * 1.1) * k / 2;
  csFlat();
  csArt('wipe' + kind, x, 0, w, csH, (g, aw, ah) => {
    if (kind === 'pillar') {
      csBricks(g, 0, 0, aw, ah, 74, [74, 60, 100], 12);
    } else {
      // Bark, lit by the moon from the front
      g.fillStyle = '#1b1d3d'; g.fillRect(0, 0, aw, ah);
      const n = Math.ceil(aw / 26);
      for (let c = 0; c < n; c++) {
        const cx = c / n * aw, tone = csHash(c + 3);
        g.fillStyle = csRgb(csMix([20, 22, 48], [58, 62, 112], tone), 1);
        g.beginPath(); g.moveTo(cx, 0);
        for (let r = 1; r <= 9; r++) g.lineTo(cx + (csHash(c * 9 + r) - 0.5) * 16, ah * r / 9);
        for (let r = 9; r >= 0; r--) g.lineTo(cx + 18 + (csHash(c * 9 + 9 + r) - 0.5) * 12, ah * r / 9);
        g.closePath(); g.fill();
        g.fillStyle = 'rgba(6,6,20,0.6)';
        for (let r = 0; r < 5; r++) g.fillRect(cx + csHash(c + r * 7) * 12, csHash(c * 3 + r) * ah, 14, 4);
      }
    }
    const e = g.createLinearGradient(0, 0, aw, 0);
    e.addColorStop(0, 'rgba(4,3,14,0.95)'); e.addColorStop(0.12, 'rgba(4,3,14,0.35)'); e.addColorStop(0.5, 'rgba(4,3,14,0)'); e.addColorStop(0.88, 'rgba(4,3,14,0.35)'); e.addColorStop(1, 'rgba(4,3,14,0.95)');
    g.fillStyle = e; g.fillRect(0, 0, aw, ah);
  });
}

// ── The great hall ───────────────────────────────────────────────────────────
// cold: 0 = warm torchlight, 1 = the torches have turned violet. The far wall is at depth 0.75.
function csHall(gy, cold) {
  const flame = csMix([255, 156, 62], [132, 96, 255], cold);
  csFill([[0, '#0c0718'], [0.5, '#1f1432'], [1, '#0a0614']]);
  csDepth(0.75);
  const ww = Math.min(csW * 1.1, 980), top = gy - csH * 0.78;
  csArt('hallback', csW / 2 - ww / 2, top, ww, gy - top, (g, w, h) => {
    csBricks(g, 0, 0, w, h, 24, [52, 40, 74], 7);
    const m = g.createLinearGradient(0, 0, 0, h);
    m.addColorStop(0, 'rgba(6,3,14,0.9)'); m.addColorStop(0.6, 'rgba(6,3,14,0.25)'); m.addColorStop(1, 'rgba(6,3,14,0.5)');
    g.fillStyle = m; g.fillRect(0, 0, w, h);
    // Tall window behind the throne
    g.fillStyle = '#1a0f24'; csArchPath(g, w / 2, h * 0.78, 250, h * 0.66); g.fill();
    const wg = g.createLinearGradient(0, h * 0.1, 0, h * 0.78);
    wg.addColorStop(0, '#7a1c44'); wg.addColorStop(1, '#2c0c2c');
    g.fillStyle = wg; csArchPath(g, w / 2, h * 0.77, 222, h * 0.63); g.fill();
    g.fillStyle = '#1a0f24';
    [-56, 0, 56].forEach(o => g.fillRect(w / 2 + o - 4, h * 0.14, 8, h * 0.64));
    [0.34, 0.54].forEach(o => g.fillRect(w / 2 - 111, h * o, 222, 8));
  });
  csGlow(csW / 2, gy - 250, 300, csMix([190, 50, 110], [120, 80, 255], cold), 0.35);
  csDepth(1);
  // Floor, carpet and steps
  csArt('hallfloor', -csW * 0.2, gy - 4, csW * 1.4, csH * 0.6, (g, w, h) => {
    const m = g.createLinearGradient(0, 0, 0, h);
    m.addColorStop(0, '#3a2c50'); m.addColorStop(0.5, '#1c1430'); m.addColorStop(1, '#0a0614');
    g.fillStyle = m; g.fillRect(0, 0, w, h);
    g.strokeStyle = 'rgba(8,4,18,0.65)'; g.lineWidth = 2;
    for (let i = -14; i <= 14; i++) { g.beginPath(); g.moveTo(w / 2 + i * 34, 0); g.lineTo(w / 2 + i * 150, h); g.stroke(); }
    for (let i = 1; i < 9; i++) { const y = Math.pow(i / 9, 1.8) * h; g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke(); }
    const c = g.createLinearGradient(0, 0, 0, h);
    c.addColorStop(0, '#8a1630'); c.addColorStop(1, '#3c0a1c');
    g.fillStyle = '#b8863a'; g.beginPath(); g.moveTo(w / 2 - 62, 0); g.lineTo(w / 2 + 62, 0); g.lineTo(w / 2 + 226, h); g.lineTo(w / 2 - 226, h); g.closePath(); g.fill();
    g.fillStyle = c; g.beginPath(); g.moveTo(w / 2 - 56, 0); g.lineTo(w / 2 + 56, 0); g.lineTo(w / 2 + 206, h); g.lineTo(w / 2 - 206, h); g.closePath(); g.fill();
  });
  csArt('dais', csW / 2 - 200, gy - 46, 400, 60, (g, w, h) => {
    [[70, 0, '#5d4a78'], [36, 18, '#4d3c66'], [0, 36, '#3e3054']].forEach(d => {
      g.fillStyle = d[2]; g.fillRect(d[0], d[1], 400 - d[0] * 2, 20);
      g.fillStyle = 'rgba(255,220,255,0.14)'; g.fillRect(d[0], d[1], 400 - d[0] * 2, 3);
    });
    g.fillStyle = '#8a1630'; g.fillRect(146, 0, 108, 60);
    g.fillStyle = 'rgba(0,0,0,0.3)'; g.fillRect(146, 17, 108, 3); g.fillRect(146, 35, 108, 3);
  });
  // Pillars, banners and torches, nearer pairs further out
  [[190, 0.62], [300, 0.85], [450, 1.2], [650, 1.6]].forEach((p, i) => {
    const w = 54 * p[1], foot = gy + (p[1] - 0.62) * 150, h = csH * 1.2;
    if (p[0] - w > csW * 0.62) return;
    csArt('pillar' + i, csW / 2 - p[0] - w, foot - h, w * 2, h + 20 * p[1], (g, aw, ah) => {
      csBricks(g, w * 0.5, 0, w, ah - 20 * p[1], 26 * p[1], [82, 66, 108], 50 + i);
      const e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0);
      e.addColorStop(0, 'rgba(0,0,0,0.6)'); e.addColorStop(0.6, 'rgba(0,0,0,0.05)'); e.addColorStop(1, 'rgba(0,0,0,0.4)');
      g.fillStyle = e; g.fillRect(w * 0.5, 0, w, ah);
      g.fillStyle = '#4a3a62'; g.fillRect(w * 0.3, ah - 34 * p[1], w * 1.4, 34 * p[1]);
    });
    csArt('pillarR' + i, csW / 2 + p[0] - w, foot - h, w * 2, h + 20 * p[1], (g, aw, ah) => {
      csBricks(g, w * 0.5, 0, w, ah - 20 * p[1], 26 * p[1], [82, 66, 108], 60 + i);
      const e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0);
      e.addColorStop(0, 'rgba(0,0,0,0.4)'); e.addColorStop(0.4, 'rgba(0,0,0,0.05)'); e.addColorStop(1, 'rgba(0,0,0,0.6)');
      g.fillStyle = e; g.fillRect(w * 0.5, 0, w, ah);
      g.fillStyle = '#4a3a62'; g.fillRect(w * 0.3, ah - 34 * p[1], w * 1.4, 34 * p[1]);
    });
    [-1, 1].forEach(sd => {
      const x = csW / 2 + sd * p[0], e = CS_ELEMENTS[i * 2 + (sd > 0 ? 1 : 0)], bw = w * 0.5, by = foot - 330 * p[1], sway = Math.sin(csSec * 1.1 + i + sd) * 3;
      csCtx.fillStyle = csRgb(csMix(e.c, [30, 10, 30], 0.45), 1);
      csCtx.beginPath(); csCtx.moveTo(x - bw / 2, by); csCtx.lineTo(x + bw / 2, by); csCtx.lineTo(x + bw / 2 + sway, by + 116 * p[1]); csCtx.lineTo(x + sway, by + 98 * p[1]); csCtx.lineTo(x - bw / 2 + sway, by + 116 * p[1]); csCtx.closePath(); csCtx.fill();
      csCtx.fillStyle = csRgb(e.c, 1);
      csCtx.beginPath(); csCtx.arc(x + sway * 0.4, by + 44 * p[1], bw * 0.2, 0, Math.PI * 2); csCtx.fill();
      // Torch
      const ty = foot - 158 * p[1], f = 0.82 + 0.18 * Math.sin(csSec * 9 + i * 2 + sd), z = p[1];
      csGlow(x, ty - 12 * z, 170 * z, flame, 0.6 * f);
      csCtx.fillStyle = '#2a1a16'; csCtx.fillRect(x - 5 * z, ty, 10 * z, 30 * z); csCtx.fillRect(x - 11 * z, ty - 4 * z, 22 * z, 7 * z);
      [[9, 34, flame], [6, 23, csMix(flame, [255, 230, 150], 0.6)], [3, 12, [255, 250, 226]]].forEach((q, n) => {
        csCtx.fillStyle = csRgb(q[2], 0.95);
        csCtx.beginPath(); csCtx.moveTo(x - q[0] * z, ty - 4 * z); csCtx.quadraticCurveTo(x - q[0] * z, ty - q[1] * z * 0.6, x + Math.sin(csSec * 7 + i + n) * 4 * z, ty - (4 + q[1] * f) * z);
        csCtx.quadraticCurveTo(x + q[0] * z, ty - q[1] * z * 0.6, x + q[0] * z, ty - 4 * z); csCtx.closePath(); csCtx.fill();
      });
      csDrift(5, i * 9 + sd * 3, x - 14 * z, ty - 130 * z, 28 * z, 120 * z, 0, -46, flame, 3 * z, 0.9);
    });
  });
}
function csThrone(x, y, s) {
  csArt('throne' + s, x - 90 * s, y - 214 * s, 180 * s, 216 * s, (g, w, h) => {
    g.scale(s, s);
    g.fillStyle = '#170c1f';
    [[-52, 0.3], [-28, 0.7], [0, 1], [28, 0.7], [52, 0.3]].forEach(p => {
      g.beginPath(); g.moveTo(90 + p[0] - 16, 90); g.lineTo(90 + p[0], 70 - p[1] * 68); g.lineTo(90 + p[0] + 16, 90); g.closePath(); g.fill();
    });
    csBricks(g, 24, 74, 132, 140, 20, [46, 28, 56], 90);
    g.fillStyle = '#5c1024'; g.fillRect(46, 92, 88, 110);
    g.fillStyle = 'rgba(255,90,90,0.16)'; g.fillRect(46, 92, 88, 4);
    csBricks(g, 6, 140, 30, 74, 18, [66, 44, 76], 91); csBricks(g, 144, 140, 30, 74, 18, [66, 44, 76], 92);
    g.fillStyle = '#b8863a'; g.fillRect(4, 134, 34, 7); g.fillRect(142, 134, 34, 7); g.fillRect(24, 72, 132, 4);
  });
}
