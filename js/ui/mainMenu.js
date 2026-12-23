// ===== mainMenu.js =====
// ─── MAIN MENU — the moving picture behind the title, save files and new save screens ──
// The picture is the meadow and castle from the opening, drawn with the cutscene kit
// (cutsceneKit.js), on its own canvas. It stops as soon as another screen opens.

const MENU_SCREENS = ['title-screen', 'save-select-screen', 'hub-screen'];
let _menuRaf = 0;
let _menuLast = 0;

function _menuResize(canvas) {
  const w = window.innerWidth, h = window.innerHeight;
  if (canvas.width === w && canvas.height === h) return;
  canvas.width = w; canvas.height = h;
  csTall = h > w * 1.1;
  csU = Math.min(h / 720, w / 560);
  csW = w / csU; csH = h / csU;
  csK = csTall ? 1.25 : 1;
  _csLayers = {};
}

function _menuDraw() {
  // Beside the menu on a wide screen, above it on a phone held upright
  csCam(csTall ? 0 : -csW * 0.17, csTall ? csH * 0.03 : 0, 1 + 0.015 * Math.sin(csSec * 0.12), 0, 0);
  csFlat();
  csCtx.clearRect(0, 0, csW, csH);
  csVeil(0.4, csSec * 0.03);
  const d = csDialAt(csVeilGy()), gy = csVeilGy();
  csDepth(0.08);
  CS_ELEMENTS.forEach((e, i) => {
    const a = -Math.PI / 2 + i * Math.PI / 4 + csSec * 0.05;
    const x = d.x + Math.cos(a) * d.r * 1.02, y = d.y + Math.sin(a) * d.r * 1.02;
    csGlow(x, y, 58 + 10 * Math.sin(csSec * 1.1 + i), e.c, 0.8);
    csCtx.fillStyle = csRgb(csMix(e.c, [255, 255, 255], 0.5), 1);
    csCtx.beginPath(); csCtx.arc(x, y, 7, 0, Math.PI * 2); csCtx.fill();
  });
  csDepth(1);
  // The player's wizard, looking up at the castle
  const px = (csTall ? 3.2 : 4) * csK, x = csW / 2, y = gy + (csTall ? csH * 0.13 : csH * 0.25);
  csShadow(x, y, px * 11, 0.45);
  csGlow(x - px * 9, y - px * 27, 90, [206, 150, 255], 0.55 + 0.15 * Math.sin(csSec * 1.7));
  csFig('menu', 'Water', { id: 'veil', shade: [24, 12, 58], k: 0.3, rim: [226, 160, 255], side: -1 }, x, y, px, {});
  csDrift(26, 7, 0, gy - 40, csW, csH * 0.5, 10, -14, [230, 200, 255], 3, 0.6);
}

function _menuTick(now) {
  _menuRaf = 0;
  const on = MENU_SCREENS.some(id => document.getElementById(id).classList.contains('active'));
  const canvas = document.getElementById('menu-canvas');
  if (!on || _csPlaying || !canvas) { stopMenuScene(); return; }
  // 30 pictures a second is plenty here, and is easy on a phone's battery
  if (now - _menuLast >= 31) {
    csSec += Math.min(0.1, (now - _menuLast) / 1000);
    _menuLast = now;
    csCtx = canvas.getContext('2d');
    _menuResize(canvas);
    _menuDraw();
  }
  _menuRaf = requestAnimationFrame(_menuTick);
}

function startMenuScene() {
  const canvas = document.getElementById('menu-canvas');
  if (!canvas || _menuRaf) return;
  canvas.style.display = 'block';
  canvas.width = 1;  // lays the picture out again
  _menuLast = performance.now();
  _menuRaf = requestAnimationFrame(_menuTick);
}

function stopMenuScene() {
  if (_menuRaf) cancelAnimationFrame(_menuRaf);
  _menuRaf = 0;
  _csLayers = {}; _csFigs = {}; _csFigLast = {};
  const canvas = document.getElementById('menu-canvas');
  if (canvas) canvas.style.display = 'none';
}

// ── Continue ──────────────────────────────────────────────────────────────────
// The save file played last, or the first one that has a wizard in it. -1 when there is none.
function lastPlayedSlot() {
  const last = parseInt(localStorage.getItem('wizard_league_last_slot'), 10);
  const tryOrder = [last, 0, 1, 2];
  for (let i = 0; i < tryOrder.length; i++) {
    const data = tryOrder[i] >= 0 && tryOrder[i] < 3 ? loadSlot(tryOrder[i]) : null;
    if (data && data.playerName) return tryOrder[i];
  }
  return -1;
}

function noteLastSlot(slot) {
  try { localStorage.setItem('wizard_league_last_slot', String(slot)); } catch (e) {}
}

function drawTitleMenu() {
  const slot = lastPlayedSlot();
  const go = document.getElementById('title-continue');
  if (slot >= 0) {
    go.innerHTML = `Continue<span class="menu-note">${loadSlot(slot).playerName}</span>`;
    go.onclick = () => selectSaveSlot(slot);
  } else {
    go.textContent = 'New game';
    go.onclick = () => selectSaveSlot(0);
  }
}

// ── The castle hall, behind the screens that set up a run ─────────────────────
const HALL_SCREENS = ['element-screen', 'passive-screen'];
let _hallRaf = 0;
let _hallLast = 0;
let _hallStill = null;
let _hallKey = '';

function _hallTick(now) {
  _hallRaf = 0;
  const canvas = document.getElementById('hall-canvas');
  if (!HALL_SCREENS.some(id => document.getElementById(id).classList.contains('active'))) {
    canvas.style.display = 'none';
    _hallStill = null; _hallKey = '';
    return;
  }
  if (now - _hallLast >= 60) {
    _hallLast = now;
    const W = window.innerWidth, H = window.innerHeight, p = Math.max(2, Math.round(Math.min(W, H) / 230));
    const w = Math.ceil(W / p), h = Math.ceil(H / p), color = playerColor || '#7844a4';
    const key = [W, H, color].join('|');
    if (_hallKey !== key) {
      _hallKey = key;
      if (canvas.width !== W || canvas.height !== H) { canvas.width = W; canvas.height = H; }
      if (!_hallStill) _hallStill = document.createElement('canvas');
      _hallStill.width = W; _hallStill.height = H;
      const g = _hallStill.getContext('2d');
      g.setTransform(p, 0, 0, p, 0, 0);
      laHall(g, w, h, color);
    }
    const ctx = canvas.getContext('2d');
    ctx.setTransform(1, 0, 0, 1, 0, 0);
    ctx.drawImage(_hallStill, 0, 0);
    ctx.setTransform(p, 0, 0, p, 0, 0);
    laHallPillars(w).forEach((x, i) => {
      laGlow(ctx, '255,170,80', x, h * 0.52, 46, 0.3);
      laTorch(ctx, x, Math.round(h * 0.52), now * 0.06, i * 2);
    });
  }
  _hallRaf = requestAnimationFrame(_hallTick);
}

// Called by showScreen
function menuForScreen(id) {
  if (id === 'title-screen') drawTitleMenu();
  if (HALL_SCREENS.indexOf(id) >= 0) {
    document.getElementById('hall-canvas').style.display = 'block';
    if (!_hallRaf) { _hallLast = 0; _hallRaf = requestAnimationFrame(_hallTick); }
  }
  if (MENU_SCREENS.indexOf(id) >= 0) startMenuScene();
}

// The title is already on screen when the page loads
drawTitleMenu();
startMenuScene();
