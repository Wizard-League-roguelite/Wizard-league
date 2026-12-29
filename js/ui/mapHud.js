// ===== mapHud.js =====
// ─── MAP HUD — progress to the gym, which paths are open, and the card for a picked stop ──

let _znPicked = -1;    // the stop whose card is open

// ── Positions ─────────────────────────────────────────────────────────────────
// Stops stand a little off the grid, so the paths look walked and not ruled
function znNodePos(node, w, h) {
  const x = _znColToX(node.col, w), y = _znTierToY(node.tier, h);
  if (node.type === 'gym' || node.tier === 1) return { x: x, y: y };
  const a = Math.sin(node.id * 12.9 + 4.1) * 43758.5, b = Math.sin(node.id * 78.2 + 1.7) * 43758.5;
  const off = Math.round(x + ((a - Math.floor(a)) - 0.5) * Math.min(w * 0.09, 90));
  return {
    x: Math.max(48, Math.min(w - 48, off)),  // room for the name under it on narrow phones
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
    if (walked)     { ctx.strokeStyle = 'rgba(255,206,100,0.62)'; ctx.lineWidth = 5; }
    else if (now)   { ctx.strokeStyle = 'rgba(255,236,180,0.42)'; ctx.lineWidth = 12; }
    else if (live)  return ctx.restore();
    else            { ctx.strokeStyle = 'rgba(8,4,16,0.46)'; ctx.lineWidth = 17; }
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
