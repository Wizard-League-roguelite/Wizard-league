// ===== battleFx.js =====
// ─── BATTLE EFFECTS — numbers that pop up, steps and flinches, target marker, light ──
// Everything here only reads the battle. It compares each fighter with the frame before, so any
// change to HP, Armor or a status shows up, whatever caused it.

const FX_STATUS = [
  ['burnStacks',     'Burn',     '#ff8a3c'],
  ['frostStacks',    'Frost',    '#9fe4ff'],
  ['rootStacks',     'Root',     '#7ddc5a'],
  ['shockStacks',    'Shock',    '#ffe04a'],
  ['foamStacks',     'Foam',     '#7ab8ff'],
  ['stoneStacks',    'Stone',    '#d2ac6c'],
  ['momentumStacks', 'Momentum', '#c4f0f4'],
];

let _fxPops  = [];     // numbers in the air
let _fxSeen  = [];     // last known state of each enemy
let _fxMe    = null;   // last known state of the player
let _fxLunge = null;   // who is stepping forward to act

function battleFxReset() {
  _fxPops = [];
  _fxSeen = [];
  _fxMe = null;
  _fxLunge = null;
  resetBattleBanner();
}

// ── Steps and flinches ────────────────────────────────────────────────────────
function battleFxLunge(side, idx) {
  _fxLunge = { side: side, idx: idx, at: performance.now() };
}

// How far to draw this fighter from where they stand
function battleFxShift(side, idx) {
  const now = performance.now();
  const away = side === 'player' ? -1 : 1;
  let dx = 0;
  if (_fxLunge && _fxLunge.side === side && _fxLunge.idx === idx) {
    const k = (now - _fxLunge.at) / 300;
    if (k < 1) dx -= away * Math.sin(k * Math.PI) * 26;
  }
  const seen = side === 'player' ? _fxMe : _fxSeen[idx];
  if (seen) {
    const k = (now - seen.hitAt) / 280;
    if (k < 1) dx += away * (1 - k) * 12 + Math.sin(k * 30) * 4 * (1 - k);
  }
  return Math.round(dx);
}

// A beaten enemy fades away
function battleFxGhost(idx) {
  const seen = _fxSeen[idx];
  if (!seen || !seen.deadAt) return seen ? 1 : 0;
  return Math.max(0, 1 - (performance.now() - seen.deadAt) / 600);
}

// ── HP bars: a pale strip shows what was just lost, then drains ───────────────
// idx -1 is the player
function battleFxTrail(idx, pct) {
  const seen = idx < 0 ? _fxMe : _fxSeen[idx];
  return seen ? Math.max(seen.trail, pct).toFixed(1) : pct;
}

function _fxDrain(seen, pct, elId, now) {
  if (seen.trail <= pct) { seen.trail = pct; return; }
  if (now - seen.hitAt < 380) return;
  seen.trail = Math.max(pct, seen.trail - 1.4);
  const el = document.getElementById(elId);
  if (el) el.style.width = seen.trail.toFixed(1) + '%';
}

// ── Numbers ───────────────────────────────────────────────────────────────────
function _fxPop(side, idx, text, color, size) {
  const now = performance.now();
  // Wait for the one before it, so that several do not cover each other
  let at = now;
  _fxPops.forEach(p => { if (p.side === side && p.idx === idx && p.at + 300 > at) at = p.at + 300; });
  _fxPops.push({ side: side, idx: idx, text: text, color: color, size: size, at: at });
}

function _fxLook(side, idx, seen, hp, maxHP, st, now) {
  const lost = seen.hp - hp;
  if (lost > 0) {
    const share = lost / Math.max(1, maxHP);
    _fxPop(side, idx, '-' + Math.round(lost), side === 'player' ? '#ff5a48' : '#fff0c0', share > 0.25 ? 44 : share > 0.1 ? 34 : 26);
    seen.hitAt = now;
  } else if (lost < 0) {
    _fxPop(side, idx, '+' + Math.round(-lost), '#6fe070', 28);
  }
  seen.hp = hp;
  const block = Math.round(st.block || 0);
  if (block > seen.block) _fxPop(side, idx, '+' + (block - seen.block) + ' Armor', '#8cc8ff', 20);
  seen.block = block;
  FX_STATUS.forEach((s, i) => {
    const v = Math.floor(st[s[0]] || 0);
    if (v > seen.stacks[i]) _fxPop(side, idx, '+' + (v - seen.stacks[i]) + ' ' + s[1], s[2], 18);
    seen.stacks[i] = v;
  });
}

function _fxStart(hp, maxHP, st) {
  return {
    hp: hp, trail: Math.max(0, hp / Math.max(1, maxHP) * 100), hitAt: -9999, deadAt: 0,
    block: Math.round(st.block || 0), stacks: FX_STATUS.map(s => Math.floor(st[s[0]] || 0)),
  };
}

function battleFxTick(ctx, W, H) {
  const now = performance.now();
  const max = maxHPFor('player');
  if (!_fxMe) _fxMe = _fxStart(player.hp, max, status.player);
  _fxLook('player', 0, _fxMe, player.hp, max, status.player, now);
  _fxDrain(_fxMe, Math.max(0, player.hp / max * 100), 'player-hud-hp-trail', now);
  const foes = combat.enemies || [];
  foes.forEach((e, i) => {
    while (_fxSeen.length <= i) {
      const late = foes[_fxSeen.length];
      _fxSeen.push(_fxStart(late.hp, late.enemyMaxHP, late.status));
    }
    const seen = _fxSeen[i];
    _fxLook('enemy', i, seen, e.hp, e.enemyMaxHP, e.status, now);
    if (!e.alive && !seen.deadAt) seen.deadAt = now;
    if (e.alive) _fxDrain(seen, Math.max(0, e.hp / e.enemyMaxHP * 100), 'foe-trail-' + i, now);
  });

  if (status.player.barrier) _fxBarrier(ctx, playerSpritePos(W, H));
  foes.forEach((e, i) => { if (e.alive && e.status.barrier) _fxBarrier(ctx, enemySpritePos(i, foes, W, H)); });

  ctx.save();
  ctx.textAlign = 'center';
  ctx.lineJoin = 'round';
  _fxPops.forEach(p => {
    const k = (now - p.at) / 1100;
    if (k < 0 || k >= 1 || (p.side === 'enemy' && !foes[p.idx])) return;
    const r = p.side === 'player' ? playerSpritePos(W, H) : enemySpritePos(p.idx, foes, W, H);
    const grow = k < 0.12 ? 0.6 + k / 0.12 * 0.6 : k < 0.22 ? 1.2 - (k - 0.12) * 2 : 1;
    const size = Math.round((W < 700 ? p.size * 0.8 : p.size) * grow);
    const x = r.x + r.w / 2, y = r.y + r.h * 0.45 - k * (W < 700 ? 96 : 130);
    ctx.globalAlpha = k > 0.7 ? (1 - k) / 0.3 : 1;
    ctx.font = 'bold ' + size + "px 'Cinzel', serif";
    ctx.lineWidth = Math.max(3, size / 6);
    ctx.strokeStyle = '#120806';
    ctx.strokeText(p.text, x, y);
    ctx.fillStyle = p.color;
    ctx.fillText(p.text, x, y);
  });
  ctx.restore();
  _fxPops = _fxPops.filter(p => now - p.at < 1100);
}

// ── Barrier: a six-sided pane in front of the wizard ──────────────────────────
function _fxBarrier(ctx, r) {
  const x = r.x + r.w / 2, y = r.y + r.h / 2, w = r.w * 0.72, h = r.h * 0.62;
  ctx.save();
  ctx.beginPath();
  ctx.moveTo(x, y - h); ctx.lineTo(x + w, y - h / 2); ctx.lineTo(x + w, y + h / 2);
  ctx.lineTo(x, y + h); ctx.lineTo(x - w, y + h / 2); ctx.lineTo(x - w, y - h / 2);
  ctx.closePath();
  ctx.fillStyle = 'rgba(120,190,255,0.16)';
  ctx.strokeStyle = 'rgba(170,220,255,0.85)';
  ctx.lineWidth = 3;
  ctx.fill();
  ctx.stroke();
  ctx.restore();
}

// ── Target marker ─────────────────────────────────────────────────────────────
function battleFxTarget(ctx, x, top) {
  const y = top - 10 + Math.round(Math.sin(performance.now() * 0.006) * 3);
  ctx.save();
  ctx.beginPath();
  ctx.moveTo(x - 11, y - 12); ctx.lineTo(x + 11, y - 12); ctx.lineTo(x, y + 2);
  ctx.closePath();
  ctx.fillStyle = '#ffd070';
  ctx.strokeStyle = '#2a1206';
  ctx.lineWidth = 3;
  ctx.stroke();
  ctx.fill();
  ctx.restore();
}

// ── Light: a pool under each fighter, darkness at the edges ───────────────────
function _fxPool(ctx, x, y, rx, color) {
  const rgb = color.slice(1).match(/../g).map(h => parseInt(h, 16)).join(',');
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(1, 0.26);
  const g = ctx.createRadialGradient(0, 0, 0, 0, 0, rx);
  g.addColorStop(0, 'rgba(' + rgb + ',0.42)');
  g.addColorStop(0.55, 'rgba(' + rgb + ',0.18)');
  g.addColorStop(1, 'rgba(' + rgb + ',0)');
  ctx.fillStyle = g;
  ctx.beginPath(); ctx.arc(0, 0, rx, 0, Math.PI * 2); ctx.fill();
  ctx.restore();
}

function battleFxGround(ctx, W, H) {
  const side = ctx.createLinearGradient(0, 0, W, 0);
  side.addColorStop(0, 'rgba(4,2,10,0.34)'); side.addColorStop(0.18, 'rgba(4,2,10,0)');
  side.addColorStop(0.82, 'rgba(4,2,10,0)'); side.addColorStop(1, 'rgba(4,2,10,0.34)');
  ctx.fillStyle = side; ctx.fillRect(0, 0, W, H);
  const down = ctx.createLinearGradient(0, H * 0.6, 0, H);
  down.addColorStop(0, 'rgba(4,2,10,0)'); down.addColorStop(1, 'rgba(4,2,10,0.62)');
  ctx.fillStyle = down; ctx.fillRect(0, Math.round(H * 0.6), W, H);

  const pp = playerSpritePos(W, H);
  _fxPool(ctx, pp.x + pp.w / 2, pp.y + pp.h, pp.w * 1.05, '#ffd890');
  (combat.enemies || []).forEach((e, i) => {
    if (!e.alive) return;
    const ep = enemySpritePos(i, combat.enemies, W, H);
    _fxPool(ctx, ep.x + ep.w / 2, ep.y + ep.h, ep.w * 0.95, i === combat.targetIdx ? '#ffb84a' : '#c8b8e8');
  });
}
