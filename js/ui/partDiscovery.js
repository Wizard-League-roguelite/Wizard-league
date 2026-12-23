// ===== partDiscovery.js =====
// ─── FINDING STAFF PARTS — the sighting on the map, the meeting, and the find ─
// 1. On the map, a wizard who carries a part is marked, and a button leads to them. A part you
//    have never met shows only as an outline.
// 2. When their battle starts, a banner shows what the part is and what it does.
// 3. After the win, the part rises into view and can go on your staff at once.

// ── 1. On the map ─────────────────────────────────────────────────────────────
function partMapName(id) {
  const p = STAFF_PARTS[id];
  if (!isPartKnown(id)) return `Unknown ${p.color} part`;
  const level = ownedPartLevel(id);
  return level ? `${p.name}, level ${Math.min(STAFF_PART_MAX, level + 1)}` : p.name;
}

// The node of this zone's carrier, if the player can still walk to it
function _reachableCarrier() {
  if (!_zoneGraph) return null;
  const node = _zoneGraph.nodes.find(n => n.enc && n.enc._staffPart);
  if (!node || _completedNodeIds.has(node.id)) return null;
  const ahead = Array.from(_znAvailableIds()), seen = [];
  while (ahead.length) {
    const id = ahead.pop();
    if (id === node.id) return node;
    if (seen.indexOf(id) >= 0) continue;
    seen.push(id);
    _zoneGraph.edges.forEach(e => { if (e[0] === id) ahead.push(e[1]); });
  }
  return null;
}

// The button at the bottom of the map. Called each time the map is drawn.
function drawPartSighting() {
  const btn = document.getElementById('part-sighting');
  if (!btn) return;
  const node = _reachableCarrier();
  btn.style.display = node ? 'flex' : 'none';
  if (!node) return;
  const id = node.enc._staffPart;
  btn.innerHTML = `${partArtHTML(id, partHome(id), 1, !isPartKnown(id))}<div><div class="sighting-title">A wizard here carries a staff</div>
    <div class="sighting-part">${partMapName(id)}. Tap to look</div></div>`;
}

// Scrolls the map to the carrier
function showPartSighting() {
  const node = _reachableCarrier(), overlay = document.getElementById('zone-map-overlay');
  if (!node || !overlay) return;
  const y = _znTierToY(node.tier, ZN_TIERS * ZN_TIER_H + ZN_PAD * 2);
  const from = overlay.scrollTop, to = Math.max(0, y - overlay.clientHeight * 0.45), start = performance.now();
  const step = () => {
    const k = Math.min(1, (performance.now() - start) / 500);
    overlay.scrollTop = from + (to - from) * k * k * (3 - 2 * k);
    if (k < 1) requestAnimationFrame(step);
  };
  requestAnimationFrame(step);
  pickMapNode(node.id);
}

// ── 2. Meeting the carrier ────────────────────────────────────────────────────
let _meetTimer = 0;

function showPartMeeting(id) {
  const first = !isPartKnown(id), level = ownedPartLevel(id);
  notePartsMet([id]);
  hidePartMeeting();
  const box = document.createElement('div');
  box.id = 'part-meeting';
  box.innerHTML = `<div class="staff-part-pic">${partArtHTML(id, partHome(id), partHome(id) === 0 ? 1 : 2, false)}</div><div>
    <div class="sighting-title">${first ? 'You have never seen this before' : 'Their staff holds'}</div>
    <div class="staff-part-name">${STAFF_PARTS[id].name}</div>
    <div class="staff-part-text">${partText(id, level + 1)}</div>
    <div class="staff-part-note">${level ? 'Win to raise yours to level ' + Math.min(STAFF_PART_MAX, level + 1) : 'Win to take it'}</div></div>`;
  document.body.appendChild(box);
  paintStaffArt();
  _meetTimer = setTimeout(hidePartMeeting, 3800);
}
function hidePartMeeting() {
  clearTimeout(_meetTimer);
  const old = document.getElementById('part-meeting');
  if (old) old.remove();
}

// ── 3. The find ───────────────────────────────────────────────────────────────
let _foundDone = null;

// won: {id, level} from takeStaffReward
function showPartFound(won, onDone) {
  _foundDone = onDone;
  const id = won.id, p = STAFF_PARTS[id], hex = STAFF_COLORS[p.color].hex, fresh = won.level === 1;
  const slots = player._staff.slots, fits = partFits(id), on = slots.indexOf(id);
  const box = _staffOverlay('part-found-overlay');
  const change = fresh ? partText(id, 1) : `<span class="found-old">${partText(id, won.level - 1)}</span> › ${partText(id, won.level)}`;
  // Empty places first
  const places = fits.filter(i => !slots[i]).concat(fits.filter(i => !!slots[i]));
  const note = on >= 0 ? `It is already on your ${STAFF_COMPONENTS[on]}, so it works from now on.`
    : places.length ? 'Fit it now, or keep it for later.' : 'It is waiting in your workshop.';
  box.innerHTML = `<div class="found">
    <canvas id="part-found-canvas" class="staff-art" width="${FOUND_W * 4}" height="${FOUND_H * 4}" style="width:${FOUND_W * 4}px;height:${FOUND_H * 4}px;"></canvas>
    <div class="sighting-title">${fresh ? 'New part found' : 'Level ' + won.level}</div>
    <div class="found-name">${p.name}</div>
    <div class="staff-comp-text">${_levelPips(won.level, hex)}</div>
    <div class="found-text">${change}</div>
    <div class="staff-sub">${note}</div>
    ${places.map(i => `<button class="staff-btn found-fit" onclick="partFoundFit('${id}', ${i})">Fit on the ${STAFF_COMPONENTS[i]}${slots[i] ? ', replacing ' + STAFF_PARTS[slots[i]].name : ''}</button>`).join('')}
    <button class="staff-btn quiet found-fit" onclick="partFoundClose()">${places.length ? 'Keep it for later' : 'Continue'}</button></div>`;
  _drawFound(_partRuns(id, partHome(id)), SA_BANDS[partHome(id)], hex, performance.now());
}

function partFoundFit(id, i) {
  fitPart(id, i);
  updateStatsUI();
  partFoundClose();
}
function partFoundClose() {
  _closeStaffOverlay('part-found-overlay');
  const done = _foundDone;
  _foundDone = null;
  if (done) done();
}

// The part rises out of the dark into turning rays of light, with sparks around it
const FOUND_W = 68, FOUND_H = 52;

function _drawFound(runs, band, hex, start) {
  const canvas = document.getElementById('part-found-canvas');
  if (!canvas) return; // closed
  const ctx = canvas.getContext('2d'), sec = (performance.now() - start) / 1000, px = 4, cx = FOUND_W / 2, cy = FOUND_H / 2;
  const rise = 1 - Math.pow(1 - Math.min(1, sec / 0.9), 3), lit = Math.min(1, Math.max(0, (sec - 0.35) / 0.6));
  ctx.clearRect(0, 0, canvas.width, canvas.height);
  const cell = (x, y, a, color) => { ctx.globalAlpha = a; ctx.fillStyle = color; ctx.fillRect(Math.round(x) * px, Math.round(y) * px, px, px); };
  // Rays, in the same large pixels as the part
  for (let ray = 0; ray < 10; ray++) {
    const a = ray / 10 * Math.PI * 2 + sec * 0.25;
    for (let d = 12; d < 34; d += 1.5) {
      const x = cx + Math.cos(a) * d, y = cy + Math.sin(a) * d * 0.8;
      if (x < 0 || x >= FOUND_W || y < 0 || y >= FOUND_H) break;
      cell(x, y, lit * 0.5 * (1 - (d - 12) / 22), ray % 2 ? hex : '#ffe2a0');
    }
  }
  for (let i = 0; i < 14; i++) {
    const k = (sec * 0.45 + _saHash(i, 1)) % 1, a = _saHash(i, 2) * Math.PI * 2, d = 8 + k * 20;
    cell(cx + Math.cos(a) * d, cy + Math.sin(a) * d * 0.7 - k * 6, lit * (1 - k), i % 3 ? '#ffe9b8' : hex);
  }
  // The part itself: only an outline until the light reaches it
  const x0 = Math.round(cx - band[2] / 2) - band[0], y0 = Math.round(cy - band[3] / 2 + (1 - rise) * 16 + Math.sin(sec * 2) * 0.8 * lit) - band[1];
  ctx.globalAlpha = Math.min(1, sec * 3);
  runs.forEach(r => {
    ctx.fillStyle = lit < 0.35 ? '#0b0706' : lit < 0.55 ? '#fff4d8' : r[3];
    ctx.fillRect((r[0] + x0) * px, (r[1] + y0) * px, r[2] * px, px);
  });
  ctx.globalAlpha = 1;
  requestAnimationFrame(() => _drawFound(runs, band, hex, start));
}
