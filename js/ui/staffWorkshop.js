// ===== staffWorkshop.js =====
// ─── STAFF WORKSHOP — building the staff ─────────────────────────────────────
// One editor, used in four places: the workshop in the lobby, after each gym, at a campfire
// (one swap, old staff only) and before a new game plus run.
// Also the choice of a part after a gym, and the choice after the Game Master falls.

// The staff being edited.
//   mode: 'lobby' saves each change at once. 'refit' and 'swap' change the run when confirmed.
let _ws = { mode:'lobby', staffId:'old', slots:[], start:[], pick:0 };
let _wsBox = null;      // the element the editor is drawn in
let _wsTitle = '';
let _wsOnDone = null;

// ── Opening the editor ────────────────────────────────────────────────────────
function openStaffWorkshop(content, title) {
  const meta = staffMeta();
  _wsBox = content;
  _wsTitle = title;
  _ws = { mode:'lobby', staffId: meta.staffId, slots: savedStaffSlots(meta.staffId), start: [], pick: 0 };
  _wsRender();
  markPartsSeen();
}

// Between zones: change anything
function showStaffRefit(onDone) { _openRunEditor('refit', onDone); }

// At a campfire: change one component
function showStaffSwap(onDone) { _openRunEditor('swap', onDone); }

function _openRunEditor(mode, onDone) {
  const s = player._staff;
  if (!s) { onDone(); return; }
  _wsOnDone = onDone;
  // The parts scroll, and the button under them stays in view
  const panel = _staffOverlay('staff-refit-overlay');
  panel.innerHTML = '<div class="staff-scroll" id="staff-refit-body"></div><div class="staff-foot"><button class="staff-btn" id="staff-refit-done" onclick="wsDone()">Continue</button></div>';
  _wsBox = document.getElementById('staff-refit-body');
  _ws = { mode: mode, staffId: s.id, slots: s.slots.slice(), start: s.slots.slice(), pick: 0 };
  _wsRender();
  markPartsSeen();
}

// A panel over the whole screen. Returns the element to fill.
function _staffOverlay(id) {
  _closeStaffOverlay(id);
  const overlay = document.createElement('div');
  overlay.id = id;
  overlay.className = 'staff-overlay';
  const panel = document.createElement('div');
  panel.className = 'staff-panel';
  overlay.appendChild(panel);
  document.body.appendChild(overlay);
  return panel;
}
function _closeStaffOverlay(id) {
  const old = document.getElementById(id);
  if (old) old.remove();
}

// ── Editing ───────────────────────────────────────────────────────────────────
function _wsLevel(id) { return _ws.mode === 'lobby' ? ownedPartLevel(id) : runPartLevel(id); }

function _wsChanged() { return _ws.slots.filter((id, i) => id !== _ws.start[i]).length; }

function wsPickComponent(i) {
  if (!isComponentOpen(i)) return;
  _ws.pick = i;
  _wsRender();
}

// Fits a part in the chosen component, or takes it off if it is already there
function wsTogglePart(id) {
  const at = _ws.slots.indexOf(id), i = _ws.pick;
  const next = _ws.slots.slice();
  if (at === i) next[i] = null;
  else {
    if (at >= 0) next[at] = null;
    next[i] = id;
  }
  if (_ws.mode === 'swap' && next.filter((p, k) => p !== _ws.start[k]).length > 1) return;
  _ws.slots = next;
  if (_ws.mode === 'lobby') {
    staffMeta().staffSlots[_ws.staffId] = next;
    saveMeta();
  }
  _wsRender();
}

function wsPickStaff(id) {
  if (!isStaffUnlocked(id)) return;
  staffMeta().staffId = id;
  _ws.staffId = id;
  _ws.slots = savedStaffSlots(id);
  _ws.pick = 0;
  saveMeta();
  _wsRender();
}

function wsDone() {
  const onDone = _wsOnDone;
  if (_wsChanged()) {
    refitStaff(_ws.slots);
    updateStatsUI();
  }
  _closeStaffOverlay('staff-refit-overlay');
  _wsBox = null;
  _wsOnDone = null;
  if (onDone) onDone();
}

// ── Drawing the editor ────────────────────────────────────────────────────────
function _wsRender() {
  if (!_wsBox) return;
  const layout = STAFF_LAYOUTS[_ws.staffId];
  const top = _wsBox.scrollTop;
  let head = '';
  if (_ws.mode === 'refit') {
    head = `<div class="staff-title">Zone Complete</div><div class="staff-sub">Change your staff before the next zone. It is locked until the next leader falls.</div>`;
  } else if (_ws.mode === 'swap') {
    head = `<div class="staff-title">Swap One Part</div><div class="staff-sub">Your old staff lets you change one part at each campfire.</div>`;
  } else {
    const found = STAFF_PART_IDS.filter(id => ownedPartLevel(id) > 0).length;
    head = `<div class="lobby-panel-title">${_wsTitle}</div><div class="staff-sub">Win parts from wizards who carry staffs, and from gym leaders. ${found} of ${STAFF_PART_IDS.length} found.</div>`;
    if (isNewGamePlus()) head += _staffPickerHTML();
  }

  const color = layout.slots[_ws.pick], hex = STAFF_COLORS[color].hex;
  _wsBox.innerHTML = `${head}
    <div class="staff-build">
      <div class="staff-picture">${staffPictureSVG(layout.id, _ws.slots)}</div>
      <div class="staff-components">${layout.slots.map((c, i) => _componentHTML(c, i)).join('')}</div>
    </div>
    ${_bonusHTML(layout)}
    <div class="staff-parts-title" style="color:${hex};border-color:${hex}55;">${STAFF_COLORS[color].name} parts for the ${STAFF_COMPONENTS[_ws.pick]}</div>
    <div class="staff-parts">${STAFF_PART_IDS.filter(id => STAFF_PARTS[id].color === color).map(id => _partCardHTML(id)).join('')}</div>`;
  _wsBox.scrollTop = top;
  const btn = document.getElementById('staff-refit-done');
  if (btn) btn.textContent = _ws.mode === 'swap' && !_wsChanged() ? 'Keep it as it is' : 'Continue';
}

function _bonusHTML(layout) {
  if (layout.id === 'old' && !isNewGamePlus()) return '';
  return `<div class="staff-bonus">✦ ${layout.name}: ${layout.bonus}</div>`;
}

function _componentHTML(color, i) {
  const hex = STAFF_COLORS[color].hex, id = _ws.slots[i], open = isComponentOpen(i);
  const picked = open && i === _ws.pick;
  const body = !open ? `<div class="staff-comp-text">🔒 ${componentOpensText(i)}</div>`
    : id ? `<div class="staff-comp-part">${partIconSVG(id, 18)} ${STAFF_PARTS[id].name} ${_levelPips(_wsLevel(id), hex)}</div><div class="staff-comp-text">${partText(id, _wsLevel(id))}</div>`
    : `<div class="staff-comp-text">Empty. Holds a ${color} part</div>`;
  return `<div class="staff-comp${picked ? ' picked' : ''}${open ? '' : ' locked'}" style="border-color:${hex}${picked ? '' : '55'};" onclick="wsPickComponent(${i})">
    <div class="staff-comp-name" style="color:${hex};">${STAFF_COMPONENTS[i]}</div>${body}</div>`;
}

function _levelPips(level, hex) {
  let s = '';
  for (let i = 0; i < STAFF_PART_MAX; i++) s += `<span class="staff-pip" style="border-color:${hex};background:${i < level ? hex : 'transparent'};"></span>`;
  return `<span class="staff-pips">${s}</span>`;
}

function _partCardHTML(id) {
  const p = STAFF_PARTS[id], hex = STAFF_COLORS[p.color].hex, level = _wsLevel(id), at = _ws.slots.indexOf(id);
  if (!level) {
    return `<div class="staff-part missing"><div class="staff-part-name">${partIconSVG(id, 22)} ${p.name}</div>
      <div class="staff-part-text">${partText(id, 1)}</div><div class="staff-part-note">Not found yet</div></div>`;
  }
  // At a campfire only one component can change, so parts that would change a second are blocked
  const next = _ws.slots.slice();
  if (at >= 0) next[at] = null;
  if (at !== _ws.pick) next[_ws.pick] = id;
  const blocked = _ws.mode === 'swap' && next.filter((x, k) => x !== _ws.start[k]).length > 1;
  const where = at === _ws.pick ? 'Fitted. Tap to take off' : at >= 0 ? 'On the ' + STAFF_COMPONENTS[at] : blocked ? 'One swap only' : 'Tap to fit';
  const fresh = staffMeta().unseenParts.indexOf(id) >= 0 ? '<span class="staff-new">NEW</span>' : '';
  return `<div class="staff-part${at === _ws.pick ? ' fitted' : ''}${blocked ? ' missing' : ''}" style="border-color:${hex}${at === _ws.pick ? '' : '66'};" onclick="wsTogglePart('${id}')">
    <div class="staff-part-name">${partIconSVG(id, 22)} ${p.name} ${fresh}</div>
    <div class="staff-part-text">${partText(id, level)}</div>
    <div class="staff-part-note">${_levelPips(level, hex)} ${where}</div></div>`;
}

function _colorDots(layoutId) {
  return STAFF_LAYOUTS[layoutId].slots.map(c => `<span class="staff-dot" style="background:${STAFF_COLORS[c].hex};"></span>`).join('');
}

// New game plus: the row of staffs to build on
function _staffPickerHTML() {
  return `<div class="staff-picker">${STAFF_ORDER.map(id => {
    const l = STAFF_LAYOUTS[id], open = isStaffUnlocked(id);
    return `<div class="staff-pick${id === _ws.staffId ? ' picked' : ''}${open ? '' : ' locked'}" onclick="wsPickStaff('${id}')">
      <div class="staff-pick-name">${l.name}</div><div>${_colorDots(id)}</div>
      <div class="staff-pick-text">${open ? l.bonus : 'Beat ' + l.leader + ' to unlock'}</div></div>`;
  }).join('')}</div>`;
}

// ── Picture of a staff ────────────────────────────────────────────────────────
// Five sections, top to bottom. Each fitted part shows as its color and icon.
function staffPictureSVG(layoutId, slots) {
  const wood = '#8a6238', dark = '#5c3f22', out = [];
  const col = STAFF_LAYOUTS[layoutId].slots;
  const tint = i => (slots[i] && isComponentOpen(i) ? STAFF_PARTS[slots[i]].tint : '#2c2622');
  const edge = i => STAFF_COLORS[col[i]].hex;
  // pole
  out.push(`<rect x="37" y="34" width="6" height="250" fill="${wood}"/><rect x="41" y="34" width="2" height="250" fill="${dark}"/>`);
  // crown
  out.push(`<polygon points="16,38 18,10 29,24 40,4 51,24 62,10 64,38" fill="${tint(0)}" stroke="${edge(0)}" stroke-width="2"/>`);
  // orb
  out.push(`<circle cx="40" cy="82" r="21" fill="${edge(1)}" opacity="0.18"/><circle cx="40" cy="82" r="15" fill="${tint(1)}" stroke="${edge(1)}" stroke-width="2"/>`);
  if (slots[1]) out.push(`<rect x="33" y="74" width="5" height="5" fill="#ffffff" opacity="0.6"/>`);
  // grip
  out.push(`<rect x="33" y="122" width="14" height="36" fill="${tint(2)}" stroke="${edge(2)}" stroke-width="2"/>`);
  out.push(`<rect x="33" y="130" width="14" height="3" fill="${dark}"/><rect x="33" y="139" width="14" height="3" fill="${dark}"/><rect x="33" y="148" width="14" height="3" fill="${dark}"/>`);
  // shaft
  out.push(`<polygon points="40,176 50,198 40,220 30,198" fill="${tint(3)}" stroke="${edge(3)}" stroke-width="2"/>`);
  // foot
  out.push(`<polygon points="31,240 49,240 46,266 40,290 34,266" fill="${tint(4)}" stroke="${edge(4)}" stroke-width="2"/>`);
  return `<svg viewBox="0 0 80 294" width="80" height="294" xmlns="http://www.w3.org/2000/svg">${out.join('')}</svg>`;
}

// ── After a gym: one of three parts ───────────────────────────────────────────
function showPartChoice(ids, onPick) {
  const box = _staffOverlay('staff-choice-overlay');
  const wild = !!(player._staff && player._staff.wild);
  box.innerHTML = `<div class="staff-title">${wild ? 'Keep a Part of This Staff' : 'Choose a Staff Part'}</div>
    <div class="staff-sub">${wild ? 'The rest goes back to the tree when the run ends.' : 'You keep it when the run ends. A part you own goes up a level.'}</div>`;
  const list = document.createElement('div');
  list.className = 'staff-parts staff-choice';
  ids.forEach(id => {
    const p = STAFF_PARTS[id], own = ownedPartLevel(id), hex = STAFF_COLORS[p.color].hex;
    const card = document.createElement('div');
    card.className = 'staff-part';
    card.style.borderColor = hex;
    card.innerHTML = `<div class="staff-part-name">${partIconSVG(id, 22)} ${p.name}</div>
      <div class="staff-part-text">${partText(id, own + 1)}</div>
      <div class="staff-part-note">${_levelPips(own + 1, hex)} ${own ? 'Level ' + own + ' to ' + (own + 1) : 'New ' + p.color + ' part'}</div>`;
    card.onclick = () => { _closeStaffOverlay('staff-choice-overlay'); onPick(id); };
    list.appendChild(card);
  });
  box.appendChild(list);
}

// ── Before a new game plus run: build a staff, or take one from the tree ──────
let _staffChoiceDone = null;

function showStaffChoice(onDone) {
  _staffChoiceDone = onDone;
  const box = _staffOverlay('staff-start-overlay');
  const id = staffMeta().staffId, up = m => Math.round((m - 1) * 100);
  box.innerHTML = `<div class="staff-title">The Staff Tree</div>
    <div class="staff-sub">Enemies this run have ${up(ngHPMult())}% more HP and hit ${up(ngDmgMult())}% harder.</div>
    <div class="staff-start">
      <div class="staff-start-card" onclick="staffChoiceBuild()">
        <div class="staff-part-name">Build It</div>
        <div>${_colorDots(id)}</div>
        <div class="staff-part-text">Take ${STAFF_LAYOUTS[id].name === 'Your old staff' ? 'your old staff' : STAFF_LAYOUTS[id].name} with the parts you fitted in the workshop.</div>
        <div class="staff-part-note">${savedStaffSlots(id).filter(p => !!p).map(p => partIconSVG(p, 18)).join('')}</div>
      </div>
      <div class="staff-start-card" onclick="staffChoiceTree()">
        <div class="staff-part-name">Take What the Tree Gives</div>
        <div class="staff-part-text">A random staff with five random parts, each a level above yours. Beat a gym with it and keep one of them.</div>
      </div>
    </div>
    <div class="staff-foot"><button class="staff-btn quiet" onclick="staffChoiceBack()">Back to the lobby</button></div>`;
}

function _startWithStaff(fromTree) {
  _useTreeGift = fromTree;
  _closeStaffOverlay('staff-start-overlay');
  const done = _staffChoiceDone;
  _staffChoiceDone = null;
  if (done) done();
}
function staffChoiceBuild() { _startWithStaff(false); }
function staffChoiceTake()  { _startWithStaff(true); }
function staffChoiceBack() {
  _closeStaffOverlay('staff-start-overlay');
  showBetweenRuns();
}

// Shows the staff the tree is offering
function staffChoiceTree() {
  const gift = treeGift(), l = STAFF_LAYOUTS[gift.id];
  const box = _staffOverlay('staff-start-overlay');
  const rows = gift.slots.map((id, i) => {
    const hex = STAFF_COLORS[l.slots[i]].hex, level = treeGiftLevel(id);
    return `<div class="staff-comp" style="border-color:${hex}55;"><div class="staff-comp-name" style="color:${hex};">${STAFF_COMPONENTS[i]}</div>
      <div class="staff-comp-part">${partIconSVG(id, 18)} ${STAFF_PARTS[id].name} ${_levelPips(level, hex)}</div><div class="staff-comp-text">${partText(id, level)}</div></div>`;
  }).join('');
  box.innerHTML = `<div class="staff-title">The Tree Gives You ${l.name === 'Your old staff' ? 'Your Old Staff' : l.name}</div>
    <div class="staff-sub">It will wait on the branch until you take it.</div>
    <div class="staff-build"><div class="staff-picture">${staffPictureSVG(gift.id, gift.slots)}</div><div class="staff-components">${rows}</div></div>
    <div class="staff-bonus">✦ ${l.name}: ${l.bonus}</div>
    <div class="staff-foot"><button class="staff-btn" onclick="staffChoiceTake()">Take it</button>
      <button class="staff-btn quiet" onclick="showStaffChoice(_staffChoiceDone)">Back</button></div>`;
}

// ── After the Game Master falls: take the throne, or plant the staff ────────────
function showEndingChoice(onThrone, onPlant) {
  const box = _staffOverlay('ending-choice-overlay');
  const again = isNewGamePlus();
  const opened = performance.now();
  box.innerHTML = `<div class="staff-title">The Throne Is Empty</div>
    <div class="staff-sub">The Game Master has stepped aside. Your staff hums in your hand.</div>`;
  const row = document.createElement('div');
  row.className = 'staff-start';
  [
    ['Take the Throne', 'The game needs a master. The loop goes on, and everything stays as it was. The choice will be here the next time you win.', onThrone],
    ['Plant Your Staff', again
      ? 'The loop breaks again, and the tree grows taller.'
      : 'The loop breaks. Your staff grows into a tree in the town square that gives you new staffs. You keep your parts, but enemies are stronger from now on. This starts new game plus and cannot be undone.', onPlant],
  ].forEach(([name, text, go]) => {
    const card = document.createElement('div');
    card.className = 'staff-start-card';
    card.innerHTML = `<div class="staff-part-name">${name}</div><div class="staff-part-text">${text}</div>`;
    card.onclick = () => {
      if (performance.now() - opened < 500) return; // a second tap meant for the cutscene must not choose
      _closeStaffOverlay('ending-choice-overlay');
      go();
    };
    row.appendChild(card);
  });
  box.appendChild(row);
}
