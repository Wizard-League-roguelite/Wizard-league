// ===== sprites.js =====
// ─── SPRITES.JS — Pixel art battlefield canvas ────────────────────────────────
// Pokemon-style battlefield: player back-left, enemies front-right.
// Canvas renders continuously via rAF loop.
// Static sprite data lives in js/data/sprite_data.js (loaded first).

// ═══ PALETTE LOOKUPS ══════════════════════════════════════════════════════════
function getElemPal(element) {
  const el = element ? element.split(/[\/\s]/)[0] : 'Neutral';
  return EL_PAL[el] || EL_PAL.Neutral;
}
function getBGTone(element) {
  const el = element ? element.split(/[\/\s]/)[0] : 'Neutral';
  return BG_TONES[el] || BG_TONES.Neutral;
}

function getElemHatSprite(element) {
  return ELEM_HAT_SPRITES[element] || ELEM_HAT_SPRITES.Fire;
}

// ═══ DRAWING ══════════════════════════════════════════════════════════════════
function charToColor(c, pal) {
  switch (c) {
    case '1': return pal[0];
    case '2': return pal[1];
    case '3': return pal[2];
    case '4': return pal[3];
    case 'h': return pal[1];
    case 's': return SKIN_C;
    case 'e': return EYE_C;
    case 'b': return BOOT_C;
    case 'w': return BEARD_C;   // white beard
    case 'f': return STAFF_C;   // wooden staff
    case 'g': return pal[3];    // staff glow — matches element highlight
    case 'A': case 'B': case 'C': case 'D': case 'E': case 'F': case 'G':
    case 'V': case 'W': case 'X': case 'Y': case 'Z': return staffTint(c, STAFF_C); // staff parts
    default:  return null;
  }
}

function drawSprite(ctx, rows, x, y, scale, pal, cols, flipH) {
  cols = cols || 12;
  for (let row = 0; row < rows.length; row++) {
    for (let col = 0; col < cols; col++) {
      const c = (rows[row] || '')[col] || '.';
      const color = charToColor(c, pal);
      if (!color) continue;
      ctx.fillStyle = color;
      const drawCol = flipH ? (cols - 1 - col) : col;
      ctx.fillRect(Math.floor(x + drawCol * scale), Math.floor(y + row * scale), scale, scale);
    }
  }
}

// ═══ BACKGROUND ══════════════════════════════════════════════════════════════
// Where the ground meets the sky in a battle, as a part of the height
function _horizonFrac() {
  return 0.36;
}

// ═══ CHARACTER SPRITE SELECTOR ════════════════════════════════════════════════
// The wizard as drawn, before the staff's parts are added
function _plainCharSprite(id) {
  if (id === 'battlemage' || id === 'warrior') return SPRITE_CHAR_WARRIOR;
  if (id === 'hexblade'   || id === 'rogue')   return SPRITE_CHAR_ROGUE;
  return SPRITE_CHAR_MAGE;
}

function getPlayerCharSprite(charId) {
  const id = charId !== undefined ? charId
           : (typeof playerCharId !== 'undefined' ? playerCharId : 'arcanist');
  return staffSprite(_plainCharSprite(id), id === 'hexblade' || id === 'rogue');
}

// ═══ POSITIONS ════════════════════════════════════════════════════════════════
// Pixels per sprite pixel. _fitBattle picks them for the size of the screen.
let P_SCALE = 4;
let E_SCALE = 3;
let S_SCALE = 3;
let _playerFeet = 0;   // y of the ground under the player
let _enemyFeet  = 0;   // y of the ground under the back row of enemies

// The player stands close, just above their own panel. Enemies stand further back, below the turn
// order. Several enemies fan out sideways, every other one a little closer.
function _fitBattle(W, H, count) {
  if (W < 700 && H > W) {              // phone held upright
    P_SCALE = H < 720 ? 3 : 4;
    E_SCALE = count > 2 || H < 720 ? 3 : 4;
    _enemyFeet  = Math.round(H * 0.41);
    _playerFeet = H - 306;
  } else if (H < 520) {                // phone held sideways
    P_SCALE = 3;
    E_SCALE = 3;
    _enemyFeet  = Math.round(H * 0.50);
    _playerFeet = H - 104;
  } else {
    P_SCALE = Math.max(4, Math.min(8, Math.round(H / 125)));
    E_SCALE = Math.max(3, P_SCALE - (count > 2 ? 2 : 1));
    _enemyFeet  = Math.round(H * 0.50);
    _playerFeet = H - 168;
  }
  S_SCALE = Math.max(3, P_SCALE - 2);
}

function playerSpritePos(W, H) {
  _fitBattle(W, H, (combat.enemies || []).length);
  const rows = getPlayerCharSprite();
  const sw = 24 * P_SCALE, sh = rows.length * P_SCALE;
  return { x: Math.round(W < 700 ? W * 0.05 : W * 0.17), y: _playerFeet - sh, w: sw, h: sh };
}

// Treants on the enemy side stand as tall as a wizard, so the small summon sprite is doubled
const SPRITE_TREANT_FOE = SPRITE_TREANT.flatMap(row => {
  const wide = row.split('').map(c => c + c).join('');
  return [wide, wide];
});

function getEnemySprite(e) {
  if (e && e.isTreant) return SPRITE_TREANT_FOE;
  const el = (e && e.element) || '';
  if (el === 'Fire' || el === 'Lightning') return SPRITE_WIZ_A;
  if (el === 'Water' || el === 'Ice')      return SPRITE_WIZ_B;
  if (el === 'Earth' || el === 'Nature')   return SPRITE_WIZ_C;
  if (el === 'Plasma' || el === 'Air')     return SPRITE_WIZ_D;
  return SPRITE_WIZ_A; // fallback
}

function enemySpritePos(idx, allEnemies, W, H) {
  const n = allEnemies.length;
  _fitBattle(W, H, n);
  const e = allEnemies[idx];
  const rows = getEnemySprite(e);
  const sw = 24 * E_SCALE, sh = rows.length * E_SCALE;

  const narrow = W < 700;
  const areaX = W * (n <= 1 ? (narrow ? 0.42 : 0.50) : narrow ? 0.10 : Math.max(0.30, 0.46 - (n - 1) * 0.06));
  const areaW = W * (n <= 1 ? 0.36 : narrow ? 0.80 : Math.min(0.62, 0.30 + (n - 1) * 0.12));
  const xFrac = n <= 1 ? 0.5 : idx / Math.max(n - 1, 1);
  // Alternate depth: even-idx slightly further back (higher Y), odd slightly closer
  const depthOffset = n > 1 ? (idx % 2 === 0 ? 0 : Math.round(H * 0.05)) : 0;
  const groundBottom = _enemyFeet + depthOffset;

  return {
    x: Math.round(areaX + xFrac * (areaW - sw)),
    y: groundBottom - sh,
    w: sw, h: sh, rows,
  };
}

function summonSpritePos(idx, W, H) {
  // Summons stand just to the right of the player
  const pp = playerSpritePos(W, H);
  const sw = 12 * S_SCALE, sh = SPRITE_TREANT.length * S_SCALE;
  return { x: pp.x + pp.w + 8 + idx * (sw + 6), y: _playerFeet - sh, w: sw, h: sh };
}

// The staff held by a wizard who carries a part you can win
function _drawCarriedStaff(ctx, x, y, rows, partId, t) {
  const part = STAFF_PARTS[partId], s = E_SCALE, h = rows.length * s;
  // In place of the staff they already hold, if they have one
  const own = rows[3].indexOf('f'), top = own >= 0 ? y : y + s * 4;
  const cx = x + (own >= 0 ? own : 1) * s;
  ctx.fillStyle = STAFF_C;
  ctx.fillRect(cx, top + s, s, y + h - top - s);
  ctx.save();
  ctx.globalAlpha = 0.28 + 0.12 * Math.sin(t * 0.08);
  ctx.fillStyle = STAFF_COLORS[part.color].hex;
  ctx.beginPath(); ctx.arc(cx + s / 2, top + s * 2, s * 4.5, 0, Math.PI * 2); ctx.fill();
  ctx.restore();
  // The part sits in the wooden fork at the top
  const colors = { B: part.tint, W: saShade(part.tint, -0.45), G: '#fff4d0', f: STAFF_C, F: saShade(STAFF_C, -0.35) };
  ['f.B.F', 'fBGWF', 'ffWFF', '.ffF.'].forEach((line, r) => {
    for (let c = 0; c < 5; c++) {
      if (line[c] === '.') continue;
      ctx.fillStyle = colors[line[c]];
      ctx.fillRect(cx + (c - 2) * s, top + r * s, s, s);
    }
  });
}

// ═══ HIT FLASH ════════════════════════════════════════════════════════════════
function triggerHitFlash(defenderSide, enemyIdx) {
  if (!combat.hitFlashes) combat.hitFlashes = [];
  combat.hitFlashes.push({
    side: defenderSide,
    idx: (enemyIdx !== undefined) ? enemyIdx : combat.activeEnemyIdx,
    frames: 10,
    color: defenderSide === 'player' ? '#FF3322' : '#FFAA33',
  });
}

// ═══ FLOATING AURA (deck mode) ════════════════════════════════════════════════
// Drawn beneath the enemy sprite when they're levitating above the horizon.
function _drawFloatAura(ctx, cx, cy, r, element, t) {
  const el = (element || '').split('/')[0];
  ctx.save();

  switch (el) {
    case 'Fire': {
      // Pulsing ember ring
      const pulse = 0.55 + 0.3 * Math.sin(t * 0.11);
      const g = ctx.createRadialGradient(cx, cy, r * 0.1, cx, cy, r);
      g.addColorStop(0, `rgba(255,120,0,${pulse})`);
      g.addColorStop(0.55, `rgba(220,50,0,${pulse * 0.6})`);
      g.addColorStop(1, 'rgba(180,20,0,0)');
      ctx.fillStyle = g;
      ctx.beginPath(); ctx.ellipse(cx, cy, r, r * 0.28, 0, 0, Math.PI * 2); ctx.fill();
      // Ember sparks orbiting
      for (let i = 0; i < 5; i++) {
        const a = (t * 0.04 + i * 1.26) % (Math.PI * 2);
        const sx = cx + Math.cos(a) * r * 0.8, sy = cy + Math.sin(a) * r * 0.22;
        const bright = 0.5 + 0.5 * Math.sin(t * 0.09 + i * 1.7);
        ctx.fillStyle = `rgba(255,${Math.round(80 + 80 * bright)},0,${bright.toFixed(2)})`;
        ctx.fillRect(Math.round(sx), Math.round(sy), 2, 2);
      }
      break;
    }
    case 'Water': {
      // Rippling water rings
      for (let ring = 0; ring < 3; ring++) {
        const phase = ((t * 0.05 + ring * 0.7) % 1);
        const rr = r * (0.4 + phase * 0.6);
        const alpha = (1 - phase) * 0.55;
        ctx.strokeStyle = `rgba(80,180,220,${alpha.toFixed(2)})`;
        ctx.lineWidth = 1.5;
        ctx.beginPath(); ctx.ellipse(cx, cy, rr, rr * 0.25, 0, 0, Math.PI * 2); ctx.stroke();
      }
      break;
    }
    case 'Ice': {
      // Snowflake arms radiating out
      const numArms = 6;
      ctx.strokeStyle = `rgba(180,230,255,0.7)`;
      ctx.lineWidth = 1;
      for (let i = 0; i < numArms; i++) {
        const a = (i / numArms) * Math.PI * 2 + t * 0.012;
        const x1 = cx + Math.cos(a) * r * 0.15, y1 = cy + Math.sin(a) * r * 0.04;
        const x2 = cx + Math.cos(a) * r * 0.9,  y2 = cy + Math.sin(a) * r * 0.24;
        ctx.beginPath(); ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.stroke();
        // crossbars
        const mx = cx + Math.cos(a) * r * 0.55, my = cy + Math.sin(a) * r * 0.15;
        const pa = a + Math.PI * 0.5;
        ctx.beginPath();
        ctx.moveTo(mx + Math.cos(pa) * r * 0.12, my + Math.sin(pa) * r * 0.03);
        ctx.lineTo(mx - Math.cos(pa) * r * 0.12, my - Math.sin(pa) * r * 0.03);
        ctx.stroke();
      }
      // Glow disk
      const ig = ctx.createRadialGradient(cx, cy, 0, cx, cy, r * 0.5);
      ig.addColorStop(0, 'rgba(200,240,255,0.35)'); ig.addColorStop(1, 'rgba(160,210,255,0)');
      ctx.fillStyle = ig;
      ctx.beginPath(); ctx.ellipse(cx, cy, r * 0.5, r * 0.13, 0, 0, Math.PI * 2); ctx.fill();
      break;
    }
    case 'Lightning': {
      // Electric arc ring with crackling spokes
      const arcAlpha = 0.5 + 0.4 * Math.sin(t * 0.18);
      ctx.strokeStyle = `rgba(180,160,255,${arcAlpha.toFixed(2)})`;
      ctx.lineWidth = 1.5;
      ctx.beginPath(); ctx.ellipse(cx, cy, r, r * 0.26, 0, 0, Math.PI * 2); ctx.stroke();
      // Lightning spokes
      for (let i = 0; i < 6; i++) {
        if ((t + i * 7) % 12 > 4) continue;
        const a = (i / 6) * Math.PI * 2 + t * 0.03;
        ctx.strokeStyle = `rgba(220,210,255,0.85)`;
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(cx + Math.cos(a) * r * 0.2, cy + Math.sin(a) * r * 0.05);
        ctx.lineTo(cx + Math.cos(a + 0.15) * r * 0.7, cy + Math.sin(a + 0.15) * r * 0.18);
        ctx.lineTo(cx + Math.cos(a) * r * 0.95, cy + Math.sin(a) * r * 0.25);
        ctx.stroke();
      }
      break;
    }
    case 'Earth': {
      // Floating stone disk
      const eg = ctx.createRadialGradient(cx, cy, r * 0.1, cx, cy, r);
      eg.addColorStop(0, 'rgba(110,70,30,0.75)'); eg.addColorStop(0.6, 'rgba(80,50,20,0.5)'); eg.addColorStop(1, 'rgba(60,35,10,0)');
      ctx.fillStyle = eg;
      ctx.beginPath(); ctx.ellipse(cx, cy, r, r * 0.27, 0, 0, Math.PI * 2); ctx.fill();
      // Rock cracks
      ctx.strokeStyle = 'rgba(50,30,8,0.6)'; ctx.lineWidth = 1;
      for (let i = 0; i < 4; i++) {
        const a = (i / 4) * Math.PI * 2 + 0.4;
        ctx.beginPath();
        ctx.moveTo(cx + Math.cos(a) * r * 0.15, cy + Math.sin(a) * r * 0.04);
        ctx.lineTo(cx + Math.cos(a + 0.3) * r * 0.7, cy + Math.sin(a + 0.3) * r * 0.19);
        ctx.stroke();
      }
      break;
    }
    case 'Nature': {
      // Vine/leaf circle
      const ng = ctx.createRadialGradient(cx, cy, 0, cx, cy, r);
      ng.addColorStop(0, 'rgba(60,160,40,0.4)'); ng.addColorStop(1, 'rgba(30,100,15,0)');
      ctx.fillStyle = ng;
      ctx.beginPath(); ctx.ellipse(cx, cy, r, r * 0.26, 0, 0, Math.PI * 2); ctx.fill();
      // Leaf pips orbiting
      for (let i = 0; i < 6; i++) {
        const a = (t * 0.025 + i * 1.047) % (Math.PI * 2);
        const lx = cx + Math.cos(a) * r * 0.78, ly = cy + Math.sin(a) * r * 0.21;
        ctx.fillStyle = i % 2 === 0 ? 'rgba(80,180,40,0.75)' : 'rgba(50,140,25,0.6)';
        ctx.fillRect(Math.round(lx) - 1, Math.round(ly) - 1, 3, 3);
      }
      break;
    }
    case 'Plasma': {
      // Rotating dual-ring
      for (let ring = 0; ring < 2; ring++) {
        const spin = t * (ring === 0 ? 0.05 : -0.03);
        const rr = r * (ring === 0 ? 1.0 : 0.55);
        const alpha = 0.5 + 0.3 * Math.sin(t * 0.1 + ring);
        ctx.strokeStyle = ring === 0 ? `rgba(180,60,255,${alpha.toFixed(2)})` : `rgba(120,220,255,${alpha.toFixed(2)})`;
        ctx.lineWidth = ring === 0 ? 2 : 1;
        ctx.beginPath();
        ctx.ellipse(cx + Math.cos(spin) * 2, cy + Math.sin(spin) * r * 0.04, rr, rr * 0.25, spin * 0.1, 0, Math.PI * 2);
        ctx.stroke();
      }
      break;
    }
    case 'Air': {
      // Swirling wind spiral
      for (let i = 0; i < 4; i++) {
        const a = (t * 0.06 + i * 1.57) % (Math.PI * 2);
        const rr = r * (0.3 + i * 0.18);
        const alpha = 0.2 + 0.15 * Math.sin(t * 0.08 + i);
        ctx.strokeStyle = `rgba(200,220,240,${alpha.toFixed(2)})`;
        ctx.lineWidth = 1;
        ctx.beginPath(); ctx.ellipse(cx, cy, rr, rr * 0.25, a, 0, Math.PI * 1.4); ctx.stroke();
      }
      break;
    }
    default: {
      // Neutral: simple soft glow
      const dg = ctx.createRadialGradient(cx, cy, 0, cx, cy, r);
      dg.addColorStop(0, 'rgba(200,180,120,0.45)'); dg.addColorStop(1, 'rgba(160,130,80,0)');
      ctx.fillStyle = dg;
      ctx.beginPath(); ctx.ellipse(cx, cy, r, r * 0.26, 0, 0, Math.PI * 2); ctx.fill();
    }
  }

  ctx.restore();
}

// ═══ MAIN RENDER ══════════════════════════════════════════════════════════════
let _battleFrame = 0;

function renderBattlefield() {
  const canvas = document.getElementById('battle-canvas');
  if (!canvas || !canvas.width) return;
  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;
  _battleFrame++;
  const t = _battleFrame;

  ctx.clearRect(0, 0, W, H);
  drawBattleArena(ctx, W, H);

  const allE = combat.enemies || [];
  battleFxGround(ctx, W, H);

  // ── Player idle animation ──
  // Gentle bob + very subtle lean (breathe cycle ~2s at 60fps)
  const playerBob   = Math.round(Math.sin(t * 0.055) * 2);       // ±2px vertical
  const playerLean  = Math.round(Math.sin(t * 0.028) * 1);       // ±1px horizontal drift

  const pp = playerSpritePos(W, H);
  const px = pp.x + playerLean + battleFxShift('player', 0);
  const py = pp.y + playerBob;

  ctx.save(); ctx.globalAlpha = 0.28 - Math.abs(playerBob) * 0.02; ctx.fillStyle = '#000';
  ctx.beginPath(); ctx.ellipse(px + pp.w/2, pp.y + pp.h + 3, pp.w*0.38, 5, 0, 0, Math.PI*2); ctx.fill();
  ctx.restore();
  if (typeof playerElement !== 'undefined') {
    const rows = getPlayerCharSprite();
    if (typeof getWizColorMap === 'function') {
      const colorMap = getWizColorMap();
      for (let row = 0; row < rows.length; row++) {
        for (let col = 0; col < 24; col++) {
          const c = (rows[row] || '')[col] || '.';
          const color = colorMap[c];
          if (!color) continue;
          ctx.fillStyle = color;
          ctx.fillRect(Math.floor(px + col * P_SCALE), Math.floor(py + row * P_SCALE), P_SCALE, P_SCALE);
        }
      }
    } else {
      drawSprite(ctx, rows, px, py, P_SCALE, getElemPal(playerElement), 24);
    }
  }

  // ── Enemies ──
  allE.forEach((e, i) => {
    const ep = enemySpritePos(i, allE, W, H);
    const ePal = getElemPal(e.element || 'Neutral');

    // Enemy sway — out of phase with player, slightly faster, each enemy offset
    const phaseOff = i * 1.3;
    const enemyBob  = e.alive ? Math.round(Math.sin(t * 0.07 + phaseOff) * 2) : 0;
    const enemySway = e.alive ? Math.round(Math.sin(t * 0.04 + phaseOff) * 1) : 0;
    const ex = ep.x + enemySway + battleFxShift('enemy', i);
    const ey = ep.y + enemyBob;

    if (e.alive) {
      ctx.save(); ctx.globalAlpha = 0.22; ctx.fillStyle = '#000';
      ctx.beginPath(); ctx.ellipse(ep.x + ep.w/2, ep.y + ep.h + 3, ep.w*0.36, 4, 0, 0, Math.PI*2); ctx.fill();
      ctx.restore();
    }

    ctx.save();
    if (!e.alive) ctx.globalAlpha = battleFxGhost(i);
    drawSprite(ctx, getEnemySprite(e), ex, ey, E_SCALE, ePal, 24);
    if (e._staffPart) _drawCarriedStaff(ctx, ex, ey, getEnemySprite(e), e._staffPart, t);
    ctx.restore();

    if (e.alive) {

      if (i === combat.targetIdx && combat.playerTurn) battleFxTarget(ctx, ep.x + ep.w / 2, ep.y);

    }
  });

  // ── Summons ──
  (combat.summons || []).filter(s => s.hp > 0).forEach((s, i) => {
    const sp = summonSpritePos(i, W, H);
    ctx.save(); ctx.globalAlpha = 0.22; ctx.fillStyle = '#000';
    ctx.beginPath(); ctx.ellipse(sp.x + sp.w/2, sp.y + sp.h + 3, sp.w*0.32, 4, 0, 0, Math.PI*2); ctx.fill();
    ctx.restore();
    drawSprite(ctx, SPRITE_TREANT, sp.x, sp.y, S_SCALE, getElemPal('Nature'));
  });

  // ── Hit flashes ──
  if (combat.hitFlashes && combat.hitFlashes.length) {
    combat.hitFlashes.forEach(flash => {
      if (flash.frames <= 0) return;
      const rect = flash.side === 'player'
        ? playerSpritePos(W, H)
        : enemySpritePos(flash.idx, allE, W, H);
      ctx.save();
      ctx.globalAlpha = (flash.frames / 10) * 0.6;
      ctx.fillStyle = flash.color;
      ctx.fillRect(rect.x, rect.y, rect.w, rect.h);
      ctx.restore();
      flash.frames--;
    });
    combat.hitFlashes = combat.hitFlashes.filter(f => f.frames > 0);
  }

  // ── Spell / effect animations ──
  if (typeof tickAnims === 'function') tickAnims(ctx, W, H);
  battleFxTick(ctx, W, H);
}

// ═══ LOOP ══════════════════════════════════════════════════════════════════════
let _battleRAF = null;

function startBattleLoop() {
  if (_battleRAF) cancelAnimationFrame(_battleRAF);
  (function loop() {
    renderBattlefield();
    _battleRAF = requestAnimationFrame(loop);
  })();
}

function stopBattleLoop() {
  if (_battleRAF) { cancelAnimationFrame(_battleRAF); _battleRAF = null; }
}

function initBattleCanvas() {
  const canvas = document.getElementById('battle-canvas');
  if (!canvas) return;
  const arena = canvas.parentElement;
  const w = (arena ? arena.offsetWidth : 0) || 480;
  const h = (arena ? arena.offsetHeight : 0) || Math.round(w * 0.38);
  canvas.width  = w;
  canvas.height = Math.max(160, h);
  // Stretch canvas CSS to fill the arena
  canvas.style.width  = '100%';
  canvas.style.height = '100%';
  // Re-size on container resize (mobile orientation change, browser bar show/hide)
  if (arena && !arena._battleResizeObserver) {
    arena._battleResizeObserver = new ResizeObserver(() => {
      const nw = arena.offsetWidth || 480;
      const nh = Math.max(160, arena.offsetHeight || Math.round(nw * 0.38));
      if (nw !== canvas.width || nh !== canvas.height) {
        canvas.width  = nw;
        canvas.height = nh;
        if (typeof renderEnemyCards === 'function') renderEnemyCards();
      }
    });
    arena._battleResizeObserver.observe(arena);
  }
}
