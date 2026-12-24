// ===== veil.js =====
// ── The Veil UI ───────────────────────────────────────────────────────────────

function _veilIsUnlocked() {
  return !!(getMeta().darkOneDefeated);
}

function openVeilPanel() {
  const panel   = document.getElementById('lobby-panel');
  const content = document.getElementById('lobby-panel-content');
  if (!panel || !content) return;
  _renderVeilContent(content);
  panel.style.display = 'block';
}

function _renderVeilContent(content) {
  // ── Locked state — Ruined Portal ──
  if (!_veilIsUnlocked()) {
    const isSandbox = typeof sandboxMode !== 'undefined' && sandboxMode;
    let html = `
      <div class="lobby-panel-title">Ruined Portal</div>
      <canvas id="ruined-portal-preview" style="display:block;margin:0 auto 14px;image-rendering:pixelated;border-radius:4px;"></canvas>
      <div style="color:#8e7aa2;font-size:.72rem;margin-bottom:10px;font-style:italic;line-height:1.6;text-align:center;">
        An ancient archway, crumbled and still.<br>Whatever power once lived here has long since faded.
      </div>
      <div style="text-align:center;color:#946eaa;font-size:.67rem;letter-spacing:.1em;text-transform:uppercase;">
        — nothing stirs within —
      </div>
    `;
    if (isSandbox) {
      html += `
        <div style="margin-top:20px;text-align:center;">
          <button onclick="sandboxUnlockVeil()"
            style="padding:.4rem 1.2rem;border-radius:4px;font-size:.67rem;cursor:pointer;
            font-family:'Cinzel',serif;background:#0a0614;border:1px solid #5020a0;
            color:#a179d4;letter-spacing:.06em;transition:all .15s;">
            🔬 Sandbox: Unlock Mistgate
          </button>
        </div>
      `;
    }
    content.innerHTML = html;
    _drawRuinedPortalPreview(document.getElementById('ruined-portal-preview'), content);
    return;
  }

  // ── Unlocked state — full Veil UI ──
  const cfg       = getMistConfig();
  const totalMist = getTotalMist();

  let html = `
    <div class="lobby-panel-title">The Mistgate</div>
    <div style="color:#9d81d2;font-size:.72rem;margin-bottom:12px;font-style:italic;">
      Each burden you accept is another layer of Mist.
    </div>
    <div style="display:flex;align-items:center;gap:8px;margin-bottom:14px;padding:8px;
                background:#120020;border:1px solid #4020aa;border-radius:6px;">
      <label style="display:flex;align-items:center;gap:8px;cursor:pointer;font-size:.8rem;
                    color:${cfg.active?'#c080ff':'#9082ac'};">
        <input type="checkbox" id="veil-active-toggle" ${cfg.active?'checked':''} style="accent-color:#8040cc;width:14px;height:14px;">
        <span>${cfg.active
          ? `<b style="color:#c080ff;">Mist Active</b> — <span style="color:#e0a0ff;">🌫 ${totalMist} Mist</span>`
          : 'Enter the Mist'}</span>
      </label>
    </div>
  `;

  const dimmed = cfg.active ? '' : 'opacity:.35;pointer-events:none;';
  MIST_MODIFIERS.forEach(mod => {
    const currentTier = cfg.modifiers[mod.id] || 0;
    html += `
      <div style="${dimmed}margin-bottom:8px;padding:8px 10px;background:#0e0018;
                  border:1px solid ${currentTier>0?'#5030aa':'#241840'};border-radius:6px;">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:5px;">
          <span style="font-size:.76rem;color:#c0a0ee;">${mod.emoji} ${mod.label}</span>
          <span style="font-size:.67rem;color:${currentTier>0?'#a070ff':'#8b78b2'};">
            ${currentTier>0?'Tier '+currentTier+'/'+mod.tiers:'Off'}
          </span>
        </div>
        <div style="font-size:.67rem;color:${currentTier>0?'#aa88dd':'#8b78b2'};margin-bottom:6px;">
          ${currentTier>0?mod.desc(currentTier):'Inactive'}
        </div>
        <div style="display:flex;gap:4px;flex-wrap:wrap;">
          <button onclick="setMistModifier('${mod.id}',0)"
            style="${_veilBtnStyle(currentTier===0,'off')}">Off</button>`;
    for (let t = 1; t <= mod.tiers; t++) {
      const cost = mod.mistCost.slice(0, t).reduce((a,b)=>a+b, 0);
      html += `<button onclick="setMistModifier('${mod.id}',${t})"
        style="${_veilBtnStyle(currentTier===t,'tier')}">Tier ${t} <span style="color:#a179d4">(+${cost})</span></button>`;
    }
    html += `</div></div>`;
  });

  html += `
    <div style="margin-top:10px;padding:10px;background:#1a0030;border:1px solid #5020cc;
                border-radius:6px;text-align:center;">
      <span style="font-size:.9rem;color:#c080ff;letter-spacing:.04em;">
        🌫 Total Mist: <b>${totalMist}</b>
      </span>
      ${totalMist === 0 ? '<div style="font-size:.67rem;color:#8b78b2;margin-top:3px;">Enter the Mist to begin</div>' : ''}
      ${cfg.active ? `<div style="margin-top:8px;">
        <button onclick="resetVeil()" style="padding:4px 14px;border-radius:4px;font-size:.67rem;
          cursor:pointer;font-family:'Cinzel',serif;background:#1a0010;border:1px solid #6020aa;
          color:#9c80aa;transition:all .15s;">Reset All</button>
      </div>` : ''}
    </div>`;

  content.innerHTML = html;

  const toggle = document.getElementById('veil-active-toggle');
  if (toggle) {
    toggle.onchange = () => {
      const meta = getMeta();
      if (!meta.mistConfig) meta.mistConfig = { active: false, modifiers: {} };
      meta.mistConfig.active = toggle.checked;
      saveMeta();
      _renderVeilContent(content);
    };
  }
}

function _veilBtnStyle(active, type) {
  const base = `padding:3px 9px;border-radius:4px;font-size:.67rem;cursor:pointer;
                font-family:'Cinzel',serif;transition:all .15s;`;
  if (active && type === 'off') {
    return base + `background:#2a0040;border:1px solid #8040cc;color:#c080ff;`;
  }
  if (active) {
    return base + `background:#4020aa;border:1px solid #c080ff;color:#fff;`;
  }
  return base + `background:#111;border:1px solid #2a1840;color:#8b78b2;`;
}

function setMistModifier(modId, tier) {
  const meta = getMeta();
  if (!meta.mistConfig) meta.mistConfig = { active: true, modifiers: {} };
  meta.mistConfig.modifiers[modId] = tier;
  saveMeta();
  const content = document.getElementById('lobby-panel-content');
  if (content) _renderVeilContent(content);
}

function resetVeil() {
  const meta = getMeta();
  meta.mistConfig = { active: false, modifiers: {} };
  saveMeta();
  const content = document.getElementById('lobby-panel-content');
  if (content) _renderVeilContent(content);
}

// ── Ruined portal close-up preview in the locked panel ────────────────────────
function _drawRuinedPortalPreview(canvas, content) {
  if (!canvas) return;
  const panelW = (content && content.clientWidth) ? content.clientWidth : 280;
  const size   = Math.min(220, panelW - 32);
  canvas.width  = Math.round(size);
  canvas.height = Math.round(size * 1.05);
  canvas.style.width  = canvas.width  + 'px';
  canvas.style.height = canvas.height + 'px';

  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;

  // Dark stone background
  ctx.fillStyle = '#070510';
  ctx.fillRect(0, 0, W, H);

  // Ground line
  const groundY = H * 0.82;
  ctx.fillStyle = '#0e0c14';
  ctx.fillRect(0, groundY, W, H - groundY);
  ctx.strokeStyle = '#1a1525';
  ctx.lineWidth = 1;
  ctx.beginPath(); ctx.moveTo(0, groundY); ctx.lineTo(W, groundY); ctx.stroke();

  const cell = Math.max(2, Math.floor(H / 60));
  ctx.setTransform(cell, 0, 0, cell, 0, 0);
  laPortal(ctx, Math.round(W / 2 / cell), Math.round(groundY / cell) + 2, false);
}

// ── Mistgate cinematic — plays when returning to lobby after beating the Game Master ──
function _veilUnlockScene(t, s) {
  const gy = csH * (csTall ? 0.62 : 0.74), x = csW / 2, h = csTall ? 520 : 460;
  const power = csInOut(csRange(s, 1, 3.4)), after = s - 3.4;
  csCam(0, 0, csLerp(1, 1.1, csInOut(t)), 0, 5 * power * (1 - csRange(after, 0, 0.6)) + (after > 0 ? 14 * Math.exp(-after * 4) : 0));
  csFill([[0, '#07041a'], [0.55, '#241050'], [1, '#0a0520']]);
  csDepth(0.1); csStars(110, csH * 0.7, 0.9);
  csDepth(1);
  csCtx.fillStyle = '#140c2c'; csCtx.fillRect(-csW, gy, csW * 3, csH);
  csHaze(gy - 70, 150, [120, 70, 200], 0.2 + 0.25 * power);
  csCtx.save(); csCtx.translate(x, gy + 20); csCtx.scale(1, 0.22);
  csGlow(0, 0, 520, [170, 90, 255], 0.8 * power); csCtx.restore();
  csPortal(x, gy + 16, h, power, true);
  // Energy drawn in from every element
  for (let i = 0; i < 64; i++) {
    const k = csFrac(csHash(i) + csSec * 0.34), a = csHash(i + 70) * Math.PI * 2, r = (1 - k) * 560 + 10;
    csCtx.fillStyle = csRgb(CS_ELEMENTS[i % 8].c, Math.sin(k * Math.PI) * csRange(s, 0.6, 1.4) * (1 - csRange(after, 0, 0.5)));
    csCtx.fillRect(x + Math.cos(a + k * 2) * r, gy - h * 0.45 + Math.sin(a + k * 2) * r * 0.7, 6, 6);
  }
  if (after > 0) {
    csRing(x, gy - h * 0.45, 40 + csOut(after / 1.4) * 820, 0.9, [236, 196, 255], 0.9 * (1 - csRange(after, 0, 1.4)), 10);
    csBurst(x, gy - h * 0.45, after, 60, 900, 900, 80, 1.8, [236, 196, 255], 7);
  }
  csFlat();
  const a = csOut(csRange(s, 3.5, 4.1)), y = csH * (csTall ? 0.74 : 0.86);
  csTitle('THE MISTGATE WAKES', y, 60, 0.84, '#ecc8ff', '#8a40ff', a, 26);
  csTitle('Harder runs wait on the other side', y + (csTall ? 50 : 46), 26, 0.86, '#c8a4f0', '#50209a', csRange(s, 4.3, 5), 8);
}

function playVeilUnlockAnimation(onDone) {
  csPlay([{ d: 8.5, draw: _veilUnlockScene, snd: 'veil' }], onDone);
}
