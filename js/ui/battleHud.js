// ===== battleHud.js =====
// ─── BATTLE HUD — turn order cards, banners, the player's portrait, hand fitting ──

// ── Turn order ────────────────────────────────────────────────────────────────
// One card in the row at the top of the battle. enemy is null for the player's own actions.
function turnCard(isPlayer, action, enemy, order, revealed) {
  const card = document.createElement('div');
  const label = action.label || 'Attack';
  const intent = action._intentEntry;
  const hidden = !isPlayer && !!intent && !!intent.hidden && !revealed;
  const hint = isPlayer || !intent || hidden ? '' : (intent.hintFn ? intent.hintFn() : (intent.hint || ''));
  const dmg = hint.match(/~(\d+) dmg/);
  const pri = action.priority || 0;

  let icon = `<span>${label.split(' ')[0]}</span>`;
  if (hidden) icon = '<span>?</span>';
  else if (isPlayer && action.spellObj) icon = spellIconSVG(action.spellObj, 26);
  else if (!isPlayer && intent && intent.id) {
    const plain = intent.id.replace(/^(fire|water|ice|lightning|earth|nature|plasma|air)_/, '');
    const id = SPELL_ICON_DATA[intent.id] ? intent.id : SPELL_ICON_DATA[plain] ? plain : '';
    if (id) icon = spellIconSVG({ id: id, element: (enemy && enemy.element) || 'Neutral' }, 26);
  }
  const name = hidden ? 'Hidden' : label.replace(/^[^\sA-Za-z]+\s*/, '');

  card.className = 'played-card ' + (isPlayer ? 'mine' : 'theirs');
  card.innerHTML = `<div class="pc-order">${order}</div><div class="pc-emoji">${icon}</div><div class="pc-name">${name}</div>` +
    (dmg && Number(dmg[1]) > 0 ? `<div class="pc-dmg">${dmg[1]}${action.castTwice ? '×2' : ''}</div>`
      : action.castTwice && !hidden ? '<div class="pc-dmg">×2</div>' : '') +
    (pri !== 0 ? `<div class="pc-priority">${pri > 0 ? '↑' : '↓'}${Math.abs(pri)}</div>` : '');
  if (!isPlayer && intent && !hidden) card.onclick = () => showEnemyMoveInfo(enemy, intent, name, hint);
  card.title = isPlayer ? 'Tap to take this back. Drag to reorder.'
    : `${enemy ? enemy.name : 'Enemy'}: ${name}${hint ? '\n' + hint : ''}`;
  return card;
}

// Tapping an enemy's card opens the same panel as the ℹ button on a spell
function showEnemyMoveInfo(enemy, intent, name, hint) {
  showSpellInfo({
    id: intent.id || 'power_strike', name: name, element: (enemy && enemy.element) || 'Neutral', isEnemyMove: true,
    desc: `${enemy ? enemy.name : 'The enemy'} does this when you end your turn.${hint ? ' ' + hint : ''}`,
    effectLines: intent.lines || [],
  });
}

// While the turn plays out, the same row stays up and marks the action that is happening
function showTurnOrder(flatActions) {
  const row = document.getElementById('played-card-row');
  if (!row) return;
  row.innerHTML = '';
  flatActions.forEach((entry, i) => {
    const isPlayer = entry.p.id === 'player';
    row.appendChild(turnCard(isPlayer, entry.action, isPlayer ? null : combat.enemies[entry.p.idx], i + 1, true));
  });
}

function stepTurnOrder(idx) {
  const row = document.getElementById('played-card-row');
  if (!row) return;
  const cards = row.querySelectorAll('.played-card');
  cards.forEach((card, i) => {
    card.classList.toggle('now', i === idx);
    card.classList.toggle('past', i < idx);
  });
  if (cards[idx]) row.scrollLeft = Math.max(0, cards[idx].offsetLeft - row.clientWidth / 2 + 32);
}

// ── Banners ───────────────────────────────────────────────────────────────────
let _bannerTimer = 0;
let _bannerFirst = true;

function resetBattleBanner() {
  _bannerFirst = true;
  hideBattleBanner();
}

function hideBattleBanner() {
  clearTimeout(_bannerTimer);
  const old = document.getElementById('battle-banner');
  if (old) old.remove();
}

function battleBanner(title, sub, kind) {
  hideBattleBanner();
  const arena = document.getElementById('battle-arena');
  if (!arena) return;
  const box = document.createElement('div');
  box.id = 'battle-banner';
  box.className = kind;
  box.innerHTML = `<div class="bb-title">${title}</div>${sub ? `<div class="bb-sub">${sub}</div>` : ''}`;
  arena.appendChild(box);
  _bannerTimer = setTimeout(hideBattleBanner, kind === 'turn' ? 950 : 1300);
}

// The first round names the battle. Later rounds say that it is the player's turn.
function battleRoundBanner() {
  if (combat.over || document.getElementById('part-meeting')) { _bannerFirst = false; return; }
  if (_bannerFirst) battleBanner(combat._title || 'Battle', (combat.enemies || []).map(e => e.name).join(', '), 'start');
  else battleBanner('Your turn', '', 'turn');
  _bannerFirst = false;
}

// ── Portrait ──────────────────────────────────────────────────────────────────
function drawHudPortrait() {
  const canvas = document.getElementById('hud-portrait');
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  const rows = getPlayerCharSprite(), colors = getWizColorMap();
  ctx.clearRect(0, 0, canvas.width, canvas.height);
  // Hat and face only
  for (let r = 0; r < 22; r++) {
    for (let c = 0; c < 20; c++) {
      const color = colors[(rows[r] || '')[c + 3] || '.'];
      if (!color) continue;
      ctx.fillStyle = color;
      ctx.fillRect(c * 3, r * 3, 3, 3);
    }
  }
}

// ── Hand ──────────────────────────────────────────────────────────────────────
// Overlaps the cards just enough for all of them to fit across the screen
function fitHand(cards) {
  const row = document.getElementById('card-hand-row');
  if (!row || cards.length < 2) return;
  row.classList.toggle('many', cards.length > 5);
  const cardW = cards[0].offsetWidth || 104;
  const room = (row.clientWidth || window.innerWidth) - 28;
  const loose = window.innerWidth < 700 ? -8 : -14;
  const gap = Math.min(loose, Math.floor((room - cardW) / (cards.length - 1)) - cardW);
  cards.forEach((card, i) => { if (i > 0) card.style.marginLeft = gap + 'px'; });
}
