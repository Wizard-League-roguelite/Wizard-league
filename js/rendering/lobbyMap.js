// ===== lobbyMap.js =====
// ─── LOBBY MAP — the town the wizard walks around in between runs ─────────────
// This file holds the layout, walking, taps and the places' panels. The pictures are in lobbyArt.js.

// Places, with the middle of their door as a share of the screen: [x, y] on a wide screen
// and on a phone held upright
const LOBBY_LOCATIONS = [
  { id:'castle',  label:'The castle',     wide:[0.50, 0.50], tall:[0.50, 0.33] },
  { id:'archive', label:'Past runs',      wide:[0.09, 0.67], tall:[0.17, 0.51] },
  { id:'guild',   label:'Library',        wide:[0.25, 0.70], tall:[0.17, 0.69] },
  { id:'library', label:'Spell decks',    wide:[0.16, 0.935], tall:[0.17, 0.88] },
  { id:'veil',    label:'The Mistgate',   wide:[0.335, 0.90], tall:[0.50, 0.945] },
  { id:'talents', label:'Talent tree',    wide:[0.84, 0.935], tall:[0.83, 0.88] },
  { id:'vault',   label:'Staff workshop', wide:[0.75, 0.70], tall:[0.83, 0.69] },
  { id:'tailor',  label:'Your wizard',    wide:[0.91, 0.67], tall:[0.83, 0.51] },
];

// Where roads meet. The places above are part of the same web of roads.
const LOBBY_CROSSINGS = {
  bridge: { wide:[0.50, 0.62], tall:[0.50, 0.40] },
  fork:   { wide:[0.50, 0.68], tall:[0.50, 0.445] },
  top:    { wide:[0.50, 0.745], tall:[0.50, 0.605] },
  left:   { wide:[0.405, 0.81], tall:[0.32, 0.655] },
  right:  { wide:[0.595, 0.81], tall:[0.68, 0.655] },
  plaza:  { wide:[0.50, 0.935], tall:[0.50, 0.755] },
};
const LOBBY_FOUNTAIN = { wide:[0.50, 0.80], tall:[0.50, 0.66] };

// Roads to draw: from, to, and how far the bend is from the straight line
const LOBBY_ROADS = {
  wide: [['bridge', 'fork', 0], ['fork', 'top', 0], ['left', 'guild', 0.02], ['guild', 'archive', 0.03], ['left', 'veil', 0.01], ['plaza', 'library', 0.06],
    ['right', 'vault', 0.02], ['vault', 'tailor', 0.03], ['plaza', 'talents', 0.06]],
  tall: [['bridge', 'fork', 0], ['fork', 'top', 0], ['fork', 'archive', 0.02], ['left', 'guild', 0.02], ['plaza', 'library', 0.02], ['plaza', 'veil', 0],
    ['fork', 'tailor', 0.02], ['right', 'vault', 0.02], ['plaza', 'talents', 0.02]],
};
// The ring around the fountain is walked from crossing to crossing
const LOBBY_RING = [['top', 'left'], ['top', 'right'], ['left', 'plaza'], ['right', 'plaza']];

let _lobbyPlayerX = 0.5, _lobbyPlayerY = 0.9; // share of the screen
let _lobbyAt = 'plaza';         // the crossing or place the wizard is at, or last passed
let _lobbyRoute = [];           // the crossings still to walk to
let _lobbyWalkDest = null;      // the place to open on arrival
let _lobbyFacingLeft = false;
let _lobbyStartAt = null;       // start here instead of the plaza, after a visit to the tailor
let _lobbyTick = 0;             // counts sixtieths of a second
let _lobbyLast = 0;
let _lobbyAnimFrame = null;
let _lobbyHoveredId = null;
let _lobbyCinematic = null;     // null | 'castle_enter' | 'castle_teeth' | 'castle_fade'
let _lobbyCinematicTick = 0;
let _lobbyNews = {};            // which places have something new
let _lobbyNewsAt = 0;
let _lobbyStill = null;         // the painted land, and what it was painted for
let _lobbyStillKey = '';
let _lobbyL = null;             // the layout for the present screen size

// ── Layout ────────────────────────────────────────────────────────────────────
// Sizes in cells for a screen of W by H pixels. One cell is p pixels, always whole device pixels.
function _lobbyLayout(W, H) {
  if (_lobbyL && _lobbyL.W === W && _lobbyL.H === H) return _lobbyL;
  const tall = H > W * 1.05, shape = tall ? 'tall' : 'wide';
  const dpr = window.devicePixelRatio || 1;
  const p = Math.max(1, Math.floor(dpr * (tall ? Math.min(W / 180, H / 320) : Math.min(W / 400, H / 165)))) / dpr;
  const w = Math.ceil(W / p), h = Math.ceil(H / p);
  const L = { W: W, H: H, p: p, w: w, h: h, tall: tall, shape: shape };
  L.hy = Math.round(h * (tall ? 0.305 : 0.47));
  L.gate = Math.round(h * (tall ? 0.33 : 0.52));                       // the castle's foot
  L.cs = tall ? Math.min(w * 0.66 / 116, (L.gate - 6) / 95) : Math.min(w * 0.40 / 116, (L.gate - 3) / 95);
  L.moat = L.gate + 2;
  L.moatH = Math.round(h * (tall ? 0.035 : 0.055)) + 4;
  L.bridge = L.moat + L.moatH + 3;
  L.fx = Math.round(w / 2);
  L.fy = Math.round(LOBBY_FOUNTAIN[shape][1] * h);
  L.ring = [Math.min(34, w * 0.15), 12];
  L.moon = tall ? [0.9, 0.135] : [0.78, 0.11];
  L.far = tall ? [0.08, 0.27, 0.93, 0.80] : [0.07, 0.23, 0.93, 0.79];
  L.farScale = tall ? 0.72 : Math.max(0.8, Math.min(1.3, h / 200));
  L.at = {};
  LOBBY_LOCATIONS.forEach(loc => { L.at[loc.id] = loc[shape]; });
  Object.keys(LOBBY_CROSSINGS).forEach(id => { L.at[id] = LOBBY_CROSSINGS[id][shape]; });
  L.at.castle = [0.5, L.gate / h];
  L.at.bridge = [0.5, (L.bridge + 3) / h];
  L.near = {};
  Object.keys(L.at).forEach(id => { L.near[id] = []; });
  const join = (a, b) => { L.near[a].push(b); L.near[b].push(a); };
  LOBBY_ROADS[shape].forEach(r => join(r[0], r[1]));
  LOBBY_RING.forEach(r => join(r[0], r[1]));
  join('bridge', 'castle');
  // Shown at another shape a moment ago: the roads have moved, so stand on the nearest crossing
  if (_lobbyL && _lobbyL.shape !== shape) { _lobbyAt = 'plaza'; _lobbyRoute = []; _lobbyWalkDest = null; _lobbyPlayerX = L.at.plaza[0]; _lobbyPlayerY = L.at.plaza[1]; }
  _lobbyL = L;
  return L;
}

function _lobbyCell(L, id) { return [Math.round(L.at[id][0] * L.w), Math.round(L.at[id][1] * L.h)]; }

// ── The still picture ─────────────────────────────────────────────────────────
function _lobbyPaintStill(L) {
  const planted = isNewGamePlus() ? staffMeta().planted : 0;
  const dpr = window.devicePixelRatio || 1;
  const key = [L.W, L.H, dpr, planted, STAFF_ORDER.filter(id => isStaffUnlocked(id)).length, _veilIsUnlocked()].join('|');
  if (_lobbyStill && _lobbyStillKey === key) return;
  _lobbyStillKey = key;
  if (!_lobbyStill) _lobbyStill = document.createElement('canvas');
  _lobbyStill.width = Math.round(L.W * dpr); _lobbyStill.height = Math.round(L.H * dpr);
  const g = _lobbyStill.getContext('2d');
  g.setTransform(L.p * dpr, 0, 0, L.p * dpr, 0, 0);

  laSky(g, L); laFarLands(g, L); laGround(g, L);
  laCastle(g, L.w / 2, L.gate, L.cs);
  laMoat(g, L); laBridge(g, L);
  LOBBY_ROADS[L.shape].forEach(r => {
    const a = _lobbyCell(L, r[0]), b = _lobbyCell(L, r[1]);
    laRoad(g, a, [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + r[2] * L.h], b, 5);
  });
  laRoad(g, [L.fx, L.fy], [L.fx, L.fy], _lobbyCell(L, 'plaza'), 5);
  laPlaza(g, L);

  // Trees and rocks stand where there is room, further ones first
  const things = [];
  for (let i = 0; i < 260 && things.length < (L.tall ? 26 : 34); i++) {
    const x = Math.round(csHash(i + 30) * L.w), y = Math.round(L.bridge + 6 + csHash(i + 330) * (L.h - L.bridge));
    if (_lobbyRoom(L, x, y) && !things.some(o => Math.abs(o[0] - x) < 11 && Math.abs(o[1] - y) < 8)) things.push([x, y, i]);
  }
  LOBBY_LOCATIONS.forEach(loc => { if (loc.id !== 'castle') things.push(_lobbyCell(L, loc.id).concat([-1, loc.id])); });
  things.push([L.fx, L.fy, -1, 'square']);
  things.sort((a, b) => a[1] - b[1]);
  things.forEach(o => {
    if (o[3] === 'square') { if (planted) laStaffTree(g, o[0], o[1], planted); else laFountain(g, o[0], o[1]); }
    else if (o[3]) LOBBY_BUILDINGS[o[3]](g, o[0], o[1]);
    else if (o[2] % 5 === 0) laRock(g, o[0], o[1]);
    else if (o[2] % 5 === 1) laBush(g, o[0], o[1], o[2]);
    else laTree(g, o[0], o[1], 0.8 + csHash(o[2] + 7) * 0.35, o[2] % 3 === 0, o[2]);
  });
  _lobbyLamps(L).forEach(c => laLamp(g, c[0], c[1]));
}

function _lobbyLamps(L) {
  const x = L.ring[0] + 8;
  return [[L.fx - x, L.fy + 8], [L.fx + x, L.fy + 8], [L.fx - 15 * L.cs - 4, L.bridge + 5], [L.fx + 15 * L.cs + 4, L.bridge + 5]];
}

// Whether a tree at x, y would be clear of the buildings, their names and the roads
function _lobbyRoom(L, x, y) {
  if (Math.abs(x - L.fx) < L.ring[0] + 18 && y > L.fy - 34) return false;
  if (Math.abs(x - L.fx) < 22) return false;
  if (LOBBY_LOCATIONS.some(loc => { const c = _lobbyCell(L, loc.id); return Math.abs(x - c[0]) < 33 && y > c[1] - 26 && y < c[1] + 36; })) return false;
  return !LOBBY_ROADS[L.shape].some(r => {
    const a = _lobbyCell(L, r[0]), b = _lobbyCell(L, r[1]);
    for (let t = 0; t <= 1; t += 0.1) {
      const rx = a[0] + (b[0] - a[0]) * t, ry = a[1] + (b[1] - a[1]) * t + 2 * t * (1 - t) * r[2] * L.h;
      if (Math.abs(x - rx) < 13 && y > ry - 5 && y < ry + 24) return true;
    }
    return false;
  });
}

// ── Opening the lobby ─────────────────────────────────────────────────────────
function showBetweenRuns_map() {
  const canvas = document.getElementById('lobby-map-canvas');
  if (!canvas) return;
  const wrap = canvas.parentElement;
  const dpr = window.devicePixelRatio || 1;
  const cssW = Math.round(wrap.clientWidth  || window.innerWidth);
  const cssH = Math.round(wrap.clientHeight || window.innerHeight);
  canvas.width  = Math.round(cssW * dpr);
  canvas.height = Math.round(cssH * dpr);
  canvas.style.width  = cssW + 'px';
  canvas.style.height = cssH + 'px';

  _lobbyL = null;
  const L = _lobbyLayout(cssW, cssH);
  _lobbyAt = _lobbyStartAt || 'plaza';
  _lobbyStartAt = null;
  _lobbyPlayerX = L.at[_lobbyAt][0]; _lobbyPlayerY = L.at[_lobbyAt][1];
  _lobbyRoute = []; _lobbyWalkDest = null; _lobbyHoveredId = null;
  _lobbyCinematic = null; _lobbyCinematicTick = 0;
  _lobbyNewsAt = 0;

  canvas.onclick = _lobbyClick;
  canvas.onmousemove = _lobbyHover;
  canvas.style.cursor = 'default';
  renderLobbyHud();

  if (_lobbyAnimFrame) cancelAnimationFrame(_lobbyAnimFrame);
  _lobbyLast = performance.now();
  _lobbyAnimFrame = requestAnimationFrame(_lobbyLoop);

  if (window._pendingVeilUnlock) {
    window._pendingVeilUnlock = false;
    setTimeout(() => {
      if (typeof playVeilUnlockAnimation === 'function') playVeilUnlockAnimation();
    }, 800);
  }
}

// The wizard's card in the corner, with what the next run starts with, and the button that starts it
function renderLobbyHud() {
  const hud = document.getElementById('lobby-hud'), go = document.getElementById('lobby-go');
  if (!hud || !go) return;
  const meta = getMeta();
  const book = SPELLBOOK_CATALOGUE[meta.startingBookId];
  const mist = getTotalMist();
  const run = sandboxMode ? null : loadRunSave(activeSaveSlot);
  hud.innerHTML = `<div class="lh-top"><span class="lh-name"></span><span class="lh-phos">✦ ${meta.phos || 0}</span></div>
    <div class="lh-kit"><span>Deck</span> ${book ? book.name : 'Starter deck'}</div>
    ${isNewGamePlus() ? '' : `<div class="lh-kit"><span>Staff</span> ${currentStaff().slots.filter(id => id).length} of 5 parts</div>`}
    ${mist ? `<div class="lh-kit"><span>Mist</span> ${mist}</div>` : ''}`;
  hud.querySelector('.lh-name').textContent = playerName || 'Wizard';
  go.innerHTML = run
    ? `<button class="game-btn" onclick="continueSavedRun()">Continue run<span class="menu-note">${savedRunSummary(run)}</span></button>
       <button class="game-btn quiet" onclick="lobbyStartRun()">New run</button>`
    : `<button class="game-btn" onclick="lobbyStartRun()">Begin run</button>`;
}

// ── Every frame ───────────────────────────────────────────────────────────────
function _lobbyLoop(now) {
  // The same speed on every screen, whether it draws 60 or 120 pictures a second
  const step = Math.max(0, Math.min(4, (now - _lobbyLast) * 0.06));
  _lobbyLast = now;
  _lobbyTick += step;
  _lobbyCinematicStep(step);
  if (_lobbyCinematic !== 'done') _lobbyMovePlayer(step);
  if (_lobbyCinematic === 'done') { _lobbyCinematic = null; _lobbyAnimFrame = null; lobbyStartRun(); return; }
  _lobbyDraw();
  _lobbyAnimFrame = requestAnimationFrame(_lobbyLoop);
}

function _lobbyCinematicStep(step) {
  if (!_lobbyCinematic) return;
  _lobbyCinematicTick += step;
  let next = null;
  if (_lobbyCinematic === 'castle_enter' && !_lobbyRoute.length) next = 'castle_teeth';
  else if (_lobbyCinematic === 'castle_teeth' && _lobbyCinematicTick > 46) next = 'castle_fade';
  else if (_lobbyCinematic === 'castle_fade' && _lobbyCinematicTick > 32) next = 'done';
  if (next) { _lobbyCinematic = next; _lobbyCinematicTick = 0; }
}

function _lobbyMovePlayer(step) {
  if (!_lobbyRoute.length || !_lobbyL) return;
  const L = _lobbyL, to = L.at[_lobbyRoute[0]];
  const dx = (to[0] - _lobbyPlayerX) * L.w, dy = (to[1] - _lobbyPlayerY) * L.h;
  const dist = Math.sqrt(dx * dx + dy * dy);
  const speed = (_lobbyCinematic === 'castle_enter' ? 0.55 : 1.5) * step;
  if (dist <= speed + 0.1) {
    _lobbyPlayerX = to[0]; _lobbyPlayerY = to[1];
    _lobbyAt = _lobbyRoute.shift();
    if (!_lobbyRoute.length && _lobbyWalkDest) {
      const dest = _lobbyWalkDest;
      _lobbyWalkDest = null;
      _openLobbyLocation(dest);
    }
    return;
  }
  if (Math.abs(dx) > 1) _lobbyFacingLeft = dx < 0;
  _lobbyPlayerX += dx / dist * speed / L.w;
  _lobbyPlayerY += dy / dist * speed / L.h;
}

function _lobbyDraw() {
  const canvas = document.getElementById('lobby-map-canvas');
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  const dpr = window.devicePixelRatio || 1;
  const L = _lobbyLayout(Math.round(canvas.width / dpr), Math.round(canvas.height / dpr));
  const t = _lobbyTick, k = _lobbyCinematicTick;
  _lobbyPaintStill(L);
  if (t >= _lobbyNewsAt) {
    LOBBY_LOCATIONS.forEach(loc => { _lobbyNews[loc.id] = _lobbyBuildingHasNotif(loc.id); });
    _lobbyNewsAt = t + 60;
  }

  // The bars land with a jolt
  let jolt = 0;
  if (_lobbyCinematic === 'castle_teeth' && k > 16 && k < 28) jolt = Math.round(Math.sin(k * 2.4) * (28 - k) / 5);
  ctx.setTransform(1, 0, 0, 1, 0, jolt * dpr);
  ctx.drawImage(_lobbyStill, 0, 0);
  ctx.setTransform(dpr * L.p, 0, 0, dpr * L.p, 0, jolt * dpr);

  laStars(ctx, L, t);
  laLandsAlive(ctx, L, t);
  laWaterAlive(ctx, L, t);
  let bars = 0;
  if (_lobbyCinematic === 'castle_teeth') bars = Math.min(1, k * k / 256);
  if (_lobbyCinematic === 'castle_fade') bars = 1;
  laGate(ctx, L, bars);
  [-1, 1].forEach(d => laTorch(ctx, L.w / 2 + d * Math.round(18 * L.cs), L.gate - Math.round(12 * L.cs), t, d));
  _lobbyLamps(L).forEach((c, i) => laGlow(ctx, '255,200,110', c[0], c[1] - 16, 13 + Math.sin(t * 0.07 + i), 0.4));

  const at = id => _lobbyCell(L, id);
  laSmoke(ctx, at('vault')[0] + 14, at('vault')[1] - 46, t);
  laSmoke(ctx, at('library')[0] + 11, at('library')[1] - 48, t + 90);
  LOBBY_TREE_LIGHTS.forEach((o, i) => {
    const a = 0.55 + 0.4 * Math.sin(t * 0.045 + i * 1.3), c = at('talents');
    laGlow(ctx, '220,255,120', c[0] + o[0], c[1] + o[1], 5, a * 0.7);
    laOval(ctx, '#f4ffb0', c[0] + o[0], c[1] + o[1], 1.5, 1.5);
  });
  if (_veilIsUnlocked()) laPortalAlive(ctx, at('veil')[0], at('veil')[1], t);
  if (isNewGamePlus()) {
    for (let i = 0; i < 9; i++) {
      const f = (t * 0.0024 + i / 9) % 1;
      laR(ctx, `rgba(232,180,255,${Math.sin(f * Math.PI).toFixed(2)})`, L.fx + Math.sin(i * 2.4 + f * 5) * 22, L.fy - 36 + f * 40, 2, 1);
    }
  } else laFountainAlive(ctx, L.fx, L.fy, t);

  _drawLobbyPlayer(ctx, L);
  laFireflies(ctx, L, t);

  ctx.setTransform(dpr, 0, 0, dpr, 0, jolt * dpr);
  LOBBY_LOCATIONS.forEach(loc => _drawLobbyName(ctx, loc, L));
  if (_lobbyCinematic === 'castle_fade') {
    ctx.fillStyle = `rgba(6,3,16,${Math.min(1, k / 28)})`;
    ctx.fillRect(0, -9, L.W, L.H + 18);
  }
}

// A place's name on a small sign, with a dot when there is something new inside
function _drawLobbyName(ctx, loc, L) {
  const hot = _lobbyHoveredId === loc.id || _lobbyWalkDest === loc.id;
  const c = _lobbyCell(L, loc.id), castle = loc.id === 'castle';
  const text = loc.id === 'veil' && !_veilIsUnlocked() ? 'Ruined portal' : loc.label;
  const size = L.tall || L.H < 520 ? 12 : Math.max(13, Math.round(L.p * 4.6));
  ctx.font = `bold ${size}px 'Cinzel', serif`;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  const w = Math.ceil(ctx.measureText(text).width) + size * 1.1, h = Math.round(size * 1.65);
  const x = Math.round(Math.min(L.W - w / 2 - 3, Math.max(w / 2 + 3, c[0] * L.p)));
  // Under the door, but never off the bottom. The castle's sign hangs over its gate.
  const y = castle ? Math.round((L.gate - 47 * L.cs) * L.p) : Math.round(Math.min(L.H - h / 2 - (L.tall ? 12 : 2), (c[1] + 5) * L.p + h / 2));
  ctx.fillStyle = hot ? '#ffe2a0' : '#8a6430';
  ctx.beginPath(); ctx.roundRect(x - w / 2 - 1.5, y - h / 2 - 1.5, w + 3, h + 3, 6); ctx.fill();
  ctx.fillStyle = hot ? '#4a301c' : '#20140e';
  ctx.beginPath(); ctx.roundRect(x - w / 2, y - h / 2, w, h, 5); ctx.fill();
  ctx.fillStyle = hot ? '#fff2cc' : '#f0d8a4';
  ctx.fillText(text, x, y + 1);
  if (_lobbyNews[loc.id]) {
    const r = Math.max(4.5, size * 0.38);
    ctx.fillStyle = '#20140e'; ctx.beginPath(); ctx.arc(x + w / 2 - 1, y - h / 2 + 1, r + 1.5, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = '#ff6a4a'; ctx.beginPath(); ctx.arc(x + w / 2 - 1, y - h / 2 + 1, r, 0, Math.PI * 2); ctx.fill();
  }
  // An arrow over the place under the pointer
  if (hot) {
    const top = castle ? y - h / 2 - 6 : (c[1] - 50) * L.p + Math.sin(_lobbyTick * 0.12) * 4, a = size * 0.7;
    ctx.fillStyle = '#20140e'; ctx.beginPath(); ctx.moveTo(x - a - 3, top - a - 2); ctx.lineTo(x + a + 3, top - a - 2); ctx.lineTo(x, top + 4); ctx.closePath(); ctx.fill();
    ctx.fillStyle = '#ffd878'; ctx.beginPath(); ctx.moveTo(x - a, top - a); ctx.lineTo(x + a, top - a); ctx.lineTo(x, top); ctx.closePath(); ctx.fill();
  }
}

function _drawLobbyPlayer(ctx, L) {
  if (_lobbyCinematic === 'castle_teeth' || _lobbyCinematic === 'castle_fade') return;
  const walking = _lobbyRoute.length > 0;
  const x = Math.round(_lobbyPlayerX * L.w);
  let y = Math.round(_lobbyPlayerY * L.h) + 3;

  const _archId = (typeof _wizBuild !== 'undefined' && _wizBuild) ? _wizBuild.archetype : 'arcanist';
  const rows = getPlayerCharSprite(_archId);
  // Fades into the dark of the gate
  const inside = _lobbyCinematic === 'castle_enter' && _lobbyRoute.length === 1
    ? 1 - Math.min(1, Math.max(0, (_lobbyPlayerY - L.at.castle[1]) / (L.at.bridge[1] - L.at.castle[1]))) : 0;
  ctx.save();
  ctx.globalAlpha = 1 - inside * inside;
  laShade(ctx, x, y, 8);
  if (walking && Math.floor(_lobbyTick / 7) % 2) y -= 1;
  const sx = x - 12, sy = y - rows.length;
  if (_lobbyFacingLeft) {
    ctx.translate(x * 2, 0);
    ctx.scale(-1, 1);
  }
  const colorMap = _lobbyBuildColorMap();
  if (colorMap) {
    for (let row = 0; row < rows.length; row++) {
      for (let col = 0; col < 24; col++) {
        const color = colorMap[(rows[row] || '')[col] || '.'];
        if (!color) continue;
        ctx.fillStyle = color;
        ctx.fillRect(sx + col, sy + row, 1, 1);
      }
    }
  } else {
    drawSprite(ctx, rows, sx, sy, 1, _lobbyGetPlayerPal(), 24);
  }
  ctx.restore();
}

function _lobbyGetPlayerPal() {
  const b = (typeof _wizBuild !== 'undefined') ? _wizBuild : null;
  if (!b) return ['#aa6622','#cc8833','#eebb55','#ffdd88'];
  const outfit = (typeof WIZ_OUTFIT_COLORS !== 'undefined' ? WIZ_OUTFIT_COLORS : []).find(o => o.id === b.outfit);
  if (outfit) return [outfit.p0, outfit.p1, outfit.p2, outfit.p3];
  return ['#aa6622','#cc8833','#eebb55','#ffdd88'];
}

function _lobbyBuildColorMap() {
  const b = (typeof _wizBuild !== 'undefined') ? _wizBuild : null;
  if (!b) return null;
  const hatClr   = (typeof WIZ_HAT_COLORS   !== 'undefined' ? WIZ_HAT_COLORS   : []).find(c => c.id === b.hatColor);
  const outClr   = (typeof WIZ_OUTFIT_COLORS !== 'undefined' ? WIZ_OUTFIT_COLORS : []).find(c => c.id === b.outfit);
  const beardClr = (typeof WIZ_BEARD_COLORS  !== 'undefined' ? WIZ_BEARD_COLORS  : []).find(c => c.id === b.beardColor);
  const staffClr = (typeof WIZ_STAFF_COLORS  !== 'undefined' ? WIZ_STAFF_COLORS  : []).find(c => c.id === b.staffColor);
  const glowClr  = (typeof WIZ_STAFF_GLOWS   !== 'undefined' ? WIZ_STAFF_GLOWS   : []).find(g => g.id === b.staffGlow);
  const eyeClr   = (typeof WIZ_EYE_COLORS    !== 'undefined' ? WIZ_EYE_COLORS    : []).find(e => e.id === b.eyeColor);
  const showBeard = b.beardStyle !== 'none';
  return withStaffTints({
    '.': null,
    '1': outClr   ? outClr.p0    : '#aa6622',
    '2': outClr   ? outClr.p1    : '#cc8833',
    '3': outClr   ? outClr.p2    : '#eebb55',
    '4': outClr   ? outClr.p3    : '#ffdd88',
    'h': hatClr   ? hatClr.color : '#5f7dd7',
    's': (typeof SKIN_C !== 'undefined') ? SKIN_C : '#e8b888',
    'e': eyeClr   ? eyeClr.color : '#ff2222',
    'b': (typeof BOOT_C !== 'undefined') ? BOOT_C : '#3a2010',
    'w': (showBeard && beardClr) ? beardClr.color : null,
    'f': staffClr ? staffClr.color : '#b87739',
    'g': glowClr  ? glowClr.color  : null,
  });
}

function _lobbyBuildingHasNotif(id) {
  try {
    const meta = getMeta();
    const phos = meta.phos || 0;
    if (id === 'vault') return hasUnseenPart();
    if (id === 'library') {
      if ((meta.unseenBookIds || []).length > 0) return true;
      if (typeof SPELLBOOK_CATALOGUE === 'undefined') return false;
      const bul = meta.bookUpgradeLevels || {};
      const bsl = meta.bookSlotUpgrades  || {};
      for (const bid of (meta.ownedBookIds || [])) {
        const cat = SPELLBOOK_CATALOGUE[bid];
        if (!cat) continue;
        const lvl = bul[bid] || 0;
        if (lvl < 4 && phos >= ((cat.upgradeCosts || [])[lvl] || 0)) return true;
        const ps = bsl[bid] || {};
        if ((ps.spellSlots   || 0) < 3 && phos >= ((ps.spellSlots   || 0) + 1) * 10) return true;
      }
      const def = bsl['default'] || {};
      if ((def.spellSlots   || 0) < 3 && phos >= ((def.spellSlots   || 0) + 1) * 10) return true;
      return false;
    }
    if (id === 'talents') {
      // Something in the tree can be bought
      const cards = KT_GENERAL_CARDS.concat(Object.values(KT_ELEMENTAL_CARDS).flat());
      const owned = meta.ktUnlocked || [];
      if (cards.some(c => {
        if (owned.indexOf(c.id) < 0) return phos >= c.phosCost;
        const lvl = ktGetCardLevel(meta, c.id);
        return lvl < c.maxLevel && phos >= c.levelCosts[lvl];
      })) return true;
      return ['ktBudgetGeneralLevel', 'ktBudgetElementalLevel'].some(k => (meta[k] || 0) < KT_BUDGET_UPGRADE_COSTS.length && phos >= KT_BUDGET_UPGRADE_COSTS[meta[k] || 0]);
    }
  } catch(e) {}
  return false;
}

// ── Taps ──────────────────────────────────────────────────────────────────────
function _lobbyPlaceUnder(e) {
  const canvas = document.getElementById('lobby-map-canvas');
  if (!canvas || !_lobbyL) return null;
  const L = _lobbyL, r = canvas.getBoundingClientRect();
  const x = (e.clientX - r.left) / r.width * L.w, y = (e.clientY - r.top) / r.height * L.h;
  let hit = null, best = Infinity;
  LOBBY_LOCATIONS.forEach(loc => {
    if (loc.id === 'castle') return;
    const c = _lobbyCell(L, loc.id), dx = Math.abs(x - c[0]), dy = y - c[1];
    if (dx > 28 || dy < -46 || dy > 16) return;
    const d = dx + Math.abs(dy + 15);
    if (d < best) { best = d; hit = loc.id; }
  });
  if (!hit && Math.abs(x - L.w / 2) < 50 * L.cs && y > L.gate - 90 * L.cs && y < L.bridge) hit = 'castle';
  return hit;
}

function _lobbyHover(e) {
  const canvas = document.getElementById('lobby-map-canvas');
  if (!canvas) return;
  _lobbyHoveredId = _lobbyCinematic ? null : _lobbyPlaceUnder(e);
  canvas.style.cursor = _lobbyHoveredId ? 'pointer' : 'default';
}

// The shortest way along the roads, without the starting point
function _lobbyPath(from, to) {
  const near = _lobbyL.near, seen = [from], queue = [[from]];
  while (queue.length > 0) {
    const path = queue.shift(), last = path[path.length - 1];
    if (last === to) return path.slice(1);
    near[last].forEach(id => {
      if (seen.indexOf(id) >= 0) return;
      seen.push(id);
      queue.push(path.concat([id]));
    });
  }
  return [to];
}

function _lobbyClick(e) {
  // A tap on the way into the castle skips to the end of it
  if (_lobbyCinematic) { _lobbyRoute = []; _lobbyCinematic = 'castle_fade'; _lobbyCinematicTick = 24; return; }
  const id = _lobbyPlaceUnder(e);
  if (!id) return;
  const stop = id === 'castle' ? 'bridge' : id;
  // A second tap on the same place goes straight there
  if (_lobbyWalkDest === id) {
    _lobbyRoute = []; _lobbyWalkDest = null; _lobbyAt = stop;
    _lobbyPlayerX = _lobbyL.at[stop][0]; _lobbyPlayerY = _lobbyL.at[stop][1];
    _openLobbyLocation(id);
    return;
  }
  // Between two crossings the wizard carries on to the next one first, unless the way is back
  let route = _lobbyRoute.length ? [_lobbyRoute[0]].concat(_lobbyPath(_lobbyRoute[0], stop)) : _lobbyPath(_lobbyAt, stop);
  if (_lobbyRoute.length && route[1] === _lobbyAt) route = route.slice(1);
  if (!route.length) { _openLobbyLocation(id); return; }
  _lobbyRoute = route;
  _lobbyWalkDest = id;
}

function _openLobbyLocation(id) {
  if (id === 'castle') {
    // The wizard walks into the gate, and the bars drop behind them
    _lobbyCinematic = 'castle_enter';
    _lobbyCinematicTick = 0;
    _lobbyRoute = ['castle'];
    _lobbyWalkDest = null;
    return;
  }
  if (id === 'tailor') {
    _lobbyStartAt = 'tailor';
    stopLobbyMap(); _wizBuilderFromLobby = true; showCharacterScreen(); return;
  }
  const panel = document.getElementById('lobby-panel');
  const content = document.getElementById('lobby-panel-content');
  if (!panel || !content) return;

  const meta = getMeta();
  const loc = LOBBY_LOCATIONS.find(l => l.id === id);
  const title = loc ? loc.label : '';
  const phosLabel = `<div class="lobby-phos-bar">✦ ${meta.phos || 0} Phos available</div>`;

  if (id === 'archive') {
    const history = meta.runHistory || [];
    let html = `<div class="lobby-panel-title">${title}</div>`;
    if (!history.length) {
      html += '<div class="brun-empty">No runs recorded yet.</div>';
    } else {
      html += history.map(r => `
        <div class="brun-hist-row">
          <div class="brun-hist-el">${r.emoji||'⚔'} ${r.element||'?'} <span style="color:#688bae;font-size:.66rem;margin-left:.3rem;">${r.zone && r.zone !== r.element ? '→ '+r.zone+' Zone' : ''}</span></div>
          <div class="brun-hist-stats">
            <span>${r.battles||0} battles</span>
            <span style="color:#c8a830">${r.gold||0}g</span>
            <span style="color:#a080ff">${r.phos||0}✦</span>
          </div>
          <div style="display:flex;gap:.8rem;font-size:.66rem;color:#838383;margin-top:.2rem;">
            <span>⚔ ${r.dmgDealt||0} dealt</span><span>🛡 ${r.dmgTaken||0} taken</span>
          </div>
          <div class="brun-hist-date">${r.date||''}</div>
        </div>`).join('');
    }
    content.innerHTML = html;
    panel.style.display = 'block';
  } else if (id === 'vault') {
    openStaffWorkshop(content, title);
    panel.style.display = 'block';
  } else if (id === 'library') {
    markBooksSeen();
    content.innerHTML = `<div class="lobby-panel-title">${title}</div>`;
    renderBookUpgradesTab(content, meta);
    panel.style.display = 'block';
  } else if (id === 'talents') {
    content.innerHTML = `<div class="lobby-panel-title">${title}</div>`;
    renderKnowledgeTreeTab(content, meta);
    panel.style.display = 'block';
  } else if (id === 'guild') {
    closeLobbyPanel();
    if (typeof showLibrary === 'function') showLibrary();
  } else if (id === 'veil') {
    _renderVeilContent(content);
    panel.style.display = 'block';
  }
}

function closeLobbyPanel() {
  const panel = document.getElementById('lobby-panel');
  if (panel) panel.style.display = 'none';
  renderLobbyHud(); // the deck, staff or Phos may have changed
  // Resume map loop
  if (!_lobbyAnimFrame) { _lobbyLast = performance.now(); _lobbyAnimFrame = requestAnimationFrame(_lobbyLoop); }
}

function stopLobbyMap() {
  if (_lobbyAnimFrame) { cancelAnimationFrame(_lobbyAnimFrame); _lobbyAnimFrame = null; }
  const canvas = document.getElementById('lobby-map-canvas');
  if (canvas) { canvas.onclick = null; canvas.onmousemove = null; }
}
