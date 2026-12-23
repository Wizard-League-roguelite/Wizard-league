// ===== mapHud.js =====
// ─── MAP HUD — progress to the gym, which paths are open, and the card for a picked stop ──

let _znPicked = -1;    // the stop whose card is open

// ── Positions ─────────────────────────────────────────────────────────────────
// Stops stand a little off the grid, so the paths look walked and not ruled
function znNodePos(node, w, h) {
  const x = _znColToX(node.col, w), y = _znTierToY(node.tier, h);
  if (node.type === 'gym' || node.tier === 1) return { x: x, y: y };
  const a = Math.sin(node.id * 12.9 + 4.1) * 43758.5, b = Math.sin(node.id * 78.2 + 1.7) * 43758.5;
  return {
    x: Math.round(x + ((a - Math.floor(a)) - 0.5) * Math.min(w * 0.09, 90)),
    y: Math.round(y + ((b - Math.floor(b)) - 0.5) * 44),
  };
}

// How far down the screen the player stands. Low on a phone held sideways, to show the road ahead.
function mapEyeLine(h) { return h < 520 ? h * 0.76 : h * 0.6; }

// The bend of a path. The road, the walk along it and the lights all use this one.
function znPathBend(fromId, toId, f, t) {
  const dx = t.x - f.x, dy = t.y - f.y;
  const dist = Math.sqrt(dx * dx + dy * dy) || 1;
  const perp = Math.min(dist * 0.12, 28) * ((fromId * 7 + toId * 13) % 2 === 0 ? 1 : -1);
  return { x: (f.x + t.x) * 0.5 - dy / dist * perp, y: (f.y + t.y) * 0.5 + dx / dist * perp };
}

function znPathPoint(f, c, t, k) {
  const m = 1 - k;
  return { x: m * m * f.x + 2 * m * k * c.x + k * k * t.x, y: m * m * f.y + 2 * m * k * c.y + k * k * t.y };
}

// ── What can still be reached ─────────────────────────────────────────────────
function znReachable() {
  const ahead = Array.from(_znAvailableIds()), seen = {};
  while (ahead.length) {
    const id = ahead.pop();
    if (seen[id]) continue;
    seen[id] = true;
    _zoneGraph.edges.forEach(e => { if (e[0] === id) ahead.push(e[1]); });
  }
  return seen;
}

// Colours the roads: gold where the player walked, bright where they can go now,
// dark where they can no longer go
function drawPathStates(ctx, pos) {
  const open = _znAvailableIds(), reach = znReachable();
  _zoneGraph.edges.forEach(e => {
    const f = pos[e[0]], t = pos[e[1]];
    if (!f || !t) return;
    const c = znPathBend(e[0], e[1], f, t);
    const walked = _completedNodeIds.has(e[0]) && _completedNodeIds.has(e[1]);
    const now = e[0] === _playerNodeId && open.has(e[1]);
    const live = now || (reach[e[0]] && reach[e[1]]);
    ctx.save();
    ctx.lineCap = 'round';
    ctx.beginPath(); ctx.moveTo(f.x, f.y); ctx.quadraticCurveTo(c.x, c.y, t.x, t.y);
    if (walked)     { ctx.strokeStyle = 'rgba(255,196,90,0.55)'; ctx.lineWidth = 6; }
    else if (now)   { ctx.strokeStyle = 'rgba(255,236,180,0.40)'; ctx.lineWidth = 12; }
    else if (live)  { ctx.strokeStyle = 'rgba(236,216,184,0.30)'; ctx.lineWidth = 11; }
    else            { ctx.strokeStyle = 'rgba(4,3,10,0.62)'; ctx.lineWidth = 15; }
    ctx.stroke();
    ctx.restore();
  });
}

// Small lights that run along the paths the player can take now
function drawPathLights(ctx, w, h) {
  if (!_zoneGraph || _playerNodeId < 0 || _znTravelling) return;
  const from = _zoneGraph.nodes.find(n => n.id === _playerNodeId);
  if (!from) return;
  const f = znNodePos(from, w, h), open = _znAvailableIds(), clock = performance.now() / 1500;
  _zoneGraph.nodes.forEach(n => {
    if (!open.has(n.id)) return;
    const t = znNodePos(n, w, h), c = znPathBend(from.id, n.id, f, t);
    for (let i = 0; i < 4; i++) {
      const k = (clock + i / 4) % 1, p = znPathPoint(f, c, t, k);
      ctx.globalAlpha = Math.sin(k * Math.PI);
      ctx.fillStyle = '#fff0b8';
      ctx.beginPath(); ctx.arc(p.x, p.y, n.id === _znPicked ? 5 : 3.5, 0, Math.PI * 2); ctx.fill();
    }
  });
  ctx.globalAlpha = 1;
}

// ── Progress ──────────────────────────────────────────────────────────────────
function drawMapProgress() {
  const el = document.getElementById('map-progress');
  if (!el || !_zoneGraph) return;
  const here = _zoneGraph.nodes.find(n => n.id === _playerNodeId);
  const tier = here ? here.tier : 0, gym = currentGymDef();
  let html = '';
  for (let t = 1; t < ZN_TIERS; t++) html += `<span class="mp-step${t < tier ? ' done' : t === tier ? ' here' : ''}"></span>`;
  html += `<span class="mp-gym">${_nodeIcon('crown', gym ? gym.color : '#e8c060', 18)}</span>`;
  el.innerHTML = html;
  const left = ZN_TIERS - tier;
  el.title = `${left} ${left === 1 ? 'stop' : 'stops'} to the Badge Trial`;
}

// ── The card for a stop ───────────────────────────────────────────────────────
function _znNodeInfo(node) {
  const gym = currentGymDef();
  switch (node.type) {
    case 'gym':      return { kind: 'Badge Trial', title: gym ? gym.name : 'Badge Trial', text: gym ? (gymBuildFor(gym) || gym).signature || '' : '', go: 'Challenge' };
    case 'rival':    return { kind: 'Rival', title: RIVAL.name, text: 'Beat your rival to earn a passive ability.', go: 'Fight' };
    case 'campfire': return { kind: 'Campfire', title: 'A place to rest', text: 'Heal before you go on.', go: 'Rest' };
    case 'shop':     return { kind: 'Shop', title: 'Travelling shop', text: 'Spend your gold.', go: 'Visit' };
  }
  const enc = node.enc || {};
  const who = enc.isPack ? enc.members.map(m => m.name) : [enc.name || 'Wizard'];
  const els = enc.isPack ? enc.members.map(m => m.element) : [enc.element || 'Neutral'];
  const kinds = [];
  els.forEach(el => { if (kinds.indexOf(el) < 0) kinds.push(el); });
  return {
    kind: enc.isPack ? `Battle against ${who.length}` : 'Battle',
    title: enc.isPack ? enc.packName || who.join(', ') : who[0],
    text: '', enemies: kinds, reward: _znNodeCfg(node, gym), gold: enc.gold || 0, go: 'Fight',
  };
}

function pickMapNode(nodeId) {
  if (_znTravelling) return;
  const node = _zoneGraph.nodes.find(n => n.id === nodeId);
  if (!node) return;
  const open = _znAvailableIds().has(nodeId);
  if (open && _znPicked === nodeId) { goToPickedNode(); return; }  // a second tap goes there
  _znPicked = nodeId;
  document.querySelectorAll('.zn-node').forEach(el => el.classList.toggle('zn-picked', el.dataset.node === String(nodeId)));

  const cfg = _znNodeCfg(node, currentGymDef()), info = _znNodeInfo(node);
  const rows = [];
  if (info.enemies) rows.push(info.enemies.map(el => `<span class="zp-chip">${elemHatSVG(el, 14)} ${el}</span>`).join(''));
  if (info.reward) rows.push(`<span class="zp-chip">${_nodeIcon(info.reward.iconType, info.reward.color, 16)} ${info.reward.label}</span>`);
  if (info.gold) rows.push(`<span class="zp-chip">💰 ${info.gold} gold</span>`);
  if (node.enc && node.enc._staffPart) rows.push(`<span class="zp-chip zp-part">🪄 ${partMapName(node.enc._staffPart)}</span>`);

  let foot = '';
  if (open) foot = `<button type="button" class="game-btn" onclick="goToPickedNode()">${info.go}</button>`;
  else if (nodeId === _playerNodeId) foot = '<div class="zp-note">You are here</div>';
  else if (_completedNodeIds.has(nodeId)) foot = '<div class="zp-note">Done</div>';
  else foot = `<div class="zp-note">${znReachable()[nodeId] ? 'Further along your path' : 'You can no longer reach this'}</div>`;

  const card = document.getElementById('zn-preview');
  card.innerHTML = `<div class="zp-icon" style="border-color:${cfg.color};">${_nodeIcon(cfg.iconType, cfg.color, 34)}</div>
    <div class="zp-body"><div class="zp-kind" style="color:${cfg.color};">${info.kind}</div><div class="zp-title">${info.title}</div>
    ${info.text ? `<div class="zp-text">${info.text}</div>` : ''}<div class="zp-chips">${rows.join('')}</div></div>
    <div class="zp-foot">${foot}</div>`;
  card.style.display = 'flex';
  document.getElementById('map-screen').classList.add('has-pick');
  // Keep the stop itself in view above its card
  const overlay = document.getElementById('zone-map-overlay'), stage = document.getElementById('zone-map-stage');
  const y = znNodePos(node, stage.offsetWidth, stage.offsetHeight).y;
  const floor = overlay.clientHeight - card.offsetHeight - 90;
  if (y - overlay.scrollTop > floor) overlay.scrollTop = y - floor;
}

function closeMapCard() {
  _znPicked = -1;
  const card = document.getElementById('zn-preview');
  if (card) card.style.display = 'none';
  document.getElementById('map-screen').classList.remove('has-pick');
  document.querySelectorAll('.zn-picked').forEach(el => el.classList.remove('zn-picked'));
}

function goToPickedNode() {
  const id = _znPicked;
  if (id < 0 || _znTravelling) return;
  closeMapCard();
  _startNodeEncounter(id);
}

// ── The land under the paths ──────────────────────────────────────────────────
// far, near: the ground from the horizon to the start. spot: patches on it. pool: what lies in the hollows.
const MAP_LAND = {
  Fire:      { far: '#3a1410', near: '#190908', spot: ['#48190f', '#140606'], rim: '#5c1a08', pool: '#d8480c', shine: '#ffb040', rock: ['#5a3a34', '#2c1a18'], tree: 'dead' },
  Water:     { far: '#1c5a70', near: '#0c2c44', spot: ['#23687e', '#0b2840'], rim: '#c8b078', pool: '#2a8ab0', shine: '#a0e4f4', rock: ['#5a7484', '#283c4a'], tree: 'palm' },
  Ice:       { far: '#a4c4dc', near: '#5a80a4', spot: ['#bcd8ea', '#6c92b4'], rim: '#e4f2fa', pool: '#4a90c0', shine: '#c8f0ff', rock: ['#c0d4e4', '#5c7c98'], tree: 'snow' },
  Lightning: { far: '#38305c', near: '#17132c', spot: ['#443a6e', '#130f26'], rim: '#4c4478', pool: '#7a6ad0', shine: '#ffe870', rock: ['#6a6088', '#2c2744'], tree: 'singed' },
  Earth:     { far: '#7a5228', near: '#3a2410', spot: ['#8a6032', '#301c0c'], rim: '#9a7040', pool: '#5a3816', shine: '#c89858', rock: ['#a08058', '#54391e'], tree: 'scrub' },
  Nature:    { far: '#3c7a30', near: '#17401c', spot: ['#4a8c38', '#143818'], rim: '#6a7c3c', pool: '#2c7c98', shine: '#a4e0ec', rock: ['#7c887c', '#38443c'], tree: 'pine' },
  Plasma:    { far: '#4a1c60', near: '#1c0a30', spot: ['#5a2474', '#180828'], rim: '#7a2c88', pool: '#d040c0', shine: '#ffb0ff', rock: ['#7c5890', '#34204a'], tree: 'spire' },
  Air:       { far: '#6484a8', near: '#263c60', spot: ['#7898ba', '#223656'], rim: '#a8c4dc', pool: '#c4dcf0', shine: '#ffffff', rock: ['#a4b8cc', '#506884'], tree: 'cloud' },
};

function _mapDeadTree(ctx, x, y, s) {
  const u = Math.max(2, Math.round(s * 2.4));
  ctx.fillStyle = '#0e0605';
  [[-1, -13, 2, 13], [1, -9, 4, 1], [4, -13, 1, 5], [-5, -7, 4, 1], [-5, -11, 1, 5], [-2, -16, 1, 4], [1, -15, 1, 3]].forEach(r => ctx.fillRect(x + r[0] * u, y + r[1] * u, r[2] * u, r[3] * u));
  ctx.fillStyle = '#e0561a';
  ctx.fillRect(x - u, y - 3 * u, u, 2 * u);
}

function _mapTree(ctx, kind, x, y, s) {
  switch (kind) {
    case 'dead':   _mapDeadTree(ctx, x, y, s);                  break;
    case 'palm':   _palmTree(ctx, x, y, s);                     break;
    case 'snow':   _snowPine(ctx, x, y, s);                     break;
    case 'singed': _lightningTree(ctx, x, y, s);                break;
    case 'scrub':  _scrubTree(ctx, x, y, s);                    break;
    case 'spire':  _crystalSpire(ctx, x, y, s, 0, x);           break;
    case 'cloud':  _cloudPlatform(ctx, x, y, Math.round(46 * s), Math.round(16 * s), true); break;
    default:       _drawPine(ctx, x, y, s);                     break;
  }
}

// A rough round patch, built from square pixels
function _mapBlob(ctx, x, y, rx, ry, color, seed) {
  const u = 4;
  ctx.fillStyle = color;
  for (let dy = -ry; dy < ry; dy += u) {
    const k = dy / ry;
    const w = Math.sqrt(Math.max(0, 1 - k * k)) * rx;
    const left = Math.round((x - w - Math.sin(dy * 0.31 + seed) * rx * 0.13) / u) * u;
    const right = Math.round((x + w + Math.sin(dy * 0.23 + seed * 2) * rx * 0.13) / u) * u;
    ctx.fillRect(left, Math.round((y + dy) / u) * u, Math.max(u, right - left), u);
  }
}

function _mapRock(ctx, x, y, s, land) {
  _mapBlob(ctx, x, y + 4, 15 * s, 7 * s, 'rgba(0,0,0,0.35)', x);
  _mapBlob(ctx, x, y - 3 * s, 12 * s, 9 * s, land.rock[1], x);
  _mapBlob(ctx, x - 2 * s, y - 6 * s, 8 * s, 5 * s, land.rock[0], x + 1);
}

function _mapPool(ctx, x, y, s, land) {
  _mapBlob(ctx, x, y, 58 * s, 25 * s, land.rim, x);
  _mapBlob(ctx, x, y + 3, 49 * s, 19 * s, land.pool, x);
  ctx.fillStyle = land.shine;
  for (let i = 0; i < 5; i++) ctx.fillRect(Math.round(x - 30 * s + i * 13 * s), Math.round(y - 6 * s + (i * 7 % 4) * 5 * s), Math.round(10 * s), 3);
}

function drawMapLand(ctx, W, H, horizY, pos, edges) {
  const land = MAP_LAND[currentZoneElement] || MAP_LAND.Earth;
  const rnd = i => { const v = Math.sin(i * 127.1 + currentGymIdx * 31.7 + 9.2) * 43758.5; return v - Math.floor(v); };

  // Mountains behind it, the far range paler than the near one
  for (let range = 0; range < 3; range++) {
    ctx.fillStyle = land.far;
    const high = horizY * (0.52 - range * 0.13), wide = 210 - range * 45;
    ctx.globalAlpha = 0.3 + range * 0.22;
    for (let x = 0; x < W; x += 4) {
      const at = (x + range * 97) / wide, i = Math.floor(at), k = at - i;
      const from = 0.25 + rnd(i + range * 50) * 0.75, to = 0.25 + rnd(i + 1 + range * 50) * 0.75;
      const dip = Math.abs(k - 0.5) * 2;   // 1 at a peak, 0 in the valley between two
      const top = high * (k < 0.5 ? from : to) * (0.35 + 0.65 * dip) + Math.sin(x * 0.13 + range) * 4;
      const y = Math.round((horizY - top) / 4) * 4;
      ctx.fillRect(x, y, 4, horizY + 14 - y);
    }
  }
  ctx.globalAlpha = 1;

  // The ground, with a rolling edge against the sky
  const g = ctx.createLinearGradient(0, horizY, 0, H);
  g.addColorStop(0, land.far); g.addColorStop(0.55, land.near); g.addColorStop(1, land.near);
  ctx.fillStyle = g;
  ctx.fillRect(0, horizY + 14, W, H - horizY - 14);
  ctx.fillStyle = land.far;
  for (let x = 0; x < W; x += 4) {
    const top = Math.round((horizY + Math.sin(x * 0.011) * 8 + Math.sin(x * 0.031 + 2) * 4) / 4) * 4;
    ctx.fillRect(x, top, 4, horizY + 14 - top);
  }

  // Everything stays off the paths and the stops
  const taken = [];
  edges.forEach(e => {
    const f = pos[e[0]], t = pos[e[1]], c = znPathBend(e[0], e[1], f, t);
    for (let k = 0; k <= 1.001; k += 0.1) taken.push(znPathPoint(f, c, t, k));
  });
  const room = (x, y, r) => taken.every(p => Math.abs(p.x - x) > r + 14 || Math.abs(p.y - y) > r * 0.6 + 26);

  const patches = Math.round(W * H / 42000);
  ctx.globalAlpha = 0.34;
  for (let i = 0; i < patches; i++) {
    const r = 40 + rnd(i + 900) * 90;
    _mapBlob(ctx, rnd(i + 300) * W, horizY + 50 + rnd(i + 600) * (H - horizY - 50), r, r * 0.36, land.spot[i % 2], i);
  }
  ctx.globalAlpha = 1;

  const things = [];
  const place = (count, seed, r, kind) => {
    for (let i = 0; i < count; i++) {
      const x = Math.round(rnd(seed + i * 3) * W), y = Math.round(horizY + 60 + rnd(seed + i * 3 + 1) * (H - horizY - 80));
      if (!room(x, y, r)) continue;
      if (things.some(o => Math.abs(o.x - x) < r + o.r && Math.abs(o.y - y) < (r + o.r) * 0.6)) continue;
      things.push({ x: x, y: y, r: r, kind: kind, s: 0.8 + rnd(seed + i * 3 + 2) * 0.5 });
    }
  };
  const many = W * H / 1000000;
  place(Math.round(12 * many), 2000, 60, 'pool');
  place(Math.round((land.tree === 'cloud' ? 50 : 110) * many), 3000, 20, 'tree');
  place(Math.round(60 * many), 5000, 14, 'rock');
  things.sort((a, b) => a.y - b.y);
  things.forEach(o => {
    if (o.kind === 'pool') _mapPool(ctx, o.x, o.y, o.s, land);
    else if (o.kind === 'rock') _mapRock(ctx, o.x, o.y, o.s, land);
    else _mapTree(ctx, land.tree, o.x, o.y, o.s);
  });

  // Darker towards the sides, so the paths stand out
  const v = ctx.createLinearGradient(0, 0, W, 0);
  v.addColorStop(0, 'rgba(6,3,10,0.5)'); v.addColorStop(0.2, 'rgba(6,3,10,0)'); v.addColorStop(0.8, 'rgba(6,3,10,0)'); v.addColorStop(1, 'rgba(6,3,10,0.5)');
  ctx.fillStyle = v;
  ctx.fillRect(0, 0, W, H);
}
