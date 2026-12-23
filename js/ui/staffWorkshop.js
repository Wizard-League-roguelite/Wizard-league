// ===== staffWorkshop.js =====
// ─── STAFF WORKSHOP — building the staff ─────────────────────────────────────
// One editor, used in four places: the workshop in the lobby, after each gym, at a campfire
// (one swap, old staff only) and before a new game plus run.
// Also the choice of a part after a gym, and the choice after the Game Master falls.

// The staff being edited.
//   mode: 'lobby' saves each change at once. 'refit' and 'swap' change the run when confirmed.
let _ws = { mode:'lobby', staffId:'old', slots:[], start:[], pick:0 };
// Rows of the picture that belong to each component: [top, height]
const WS_SPOTS = [[2, 14], [16, 24], [54, 28], [83, 26], [110, 26]];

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
    head = `<div class="staff-title">Zone Complete</div><div class="staff-sub">Change your staff before the next zone. After that, only a part you find on the way can go on it.</div>`;
  } else if (_ws.mode === 'swap') {
    head = `<div class="staff-title">Swap One Part</div><div class="staff-sub">Your old staff lets you change one part at each campfire.</div>`;
  } else {
    const found = STAFF_PART_IDS.filter(id => ownedPartLevel(id) > 0).length;
    head = `<div class="lobby-panel-title">${_wsTitle}</div><div class="staff-sub">Win parts from wizards who carry staffs, and from League leaders. ${found} of ${STAFF_PART_IDS.length} found.</div>`;
    if (isNewGamePlus()) head += _staffPickerHTML();
  }

  const color = layout.slots[_ws.pick], hex = STAFF_COLORS[color].hex;
  _wsBox.innerHTML = `${head}
    <div class="staff-bench">
      <div>
        <div class="staff-build">
          ${_pictureHTML()}
          <div class="staff-components">${layout.slots.map((c, i) => _componentHTML(c, i)).join('')}</div>
        </div>
        ${_bonusHTML(layout)}
      </div>
      <div class="staff-shelf">
        <div class="staff-parts-title"><span class="staff-dot" style="background:${hex};"></span> ${STAFF_COLORS[color].name} parts for the ${STAFF_COMPONENTS[_ws.pick]}</div>
        <div class="staff-parts">${STAFF_PART_IDS.filter(id => STAFF_PARTS[id].color === color).map(id => _partCardHTML(id)).join('')}</div>
      </div>
    </div>`;
  paintStaffArt();
  _wsBox.scrollTop = top;
  const btn = document.getElementById('staff-refit-done');
  if (btn) btn.textContent = _ws.mode === 'swap' && !_wsChanged() ? 'Keep it as it is' : 'Continue';
}

// Pixels of the pictures are smaller on phones
function _artPx() { return window.innerWidth < 560 ? 2 : 3; }

// The staff on the bench. Tapping a component on it chooses that component.
function _pictureHTML() {
  const px = _artPx();
  const spots = WS_SPOTS.map((s, i) => `<div class="staff-spot${isComponentOpen(i) ? '' : ' locked'}" style="top:${s[0] * px}px;height:${s[1] * px}px;" onclick="wsPickComponent(${i})"></div>`).join('');
  return `<div class="staff-picture" style="width:${SA_W * px}px;height:${SA_H * px}px;">${staffArtHTML(_ws.slots, px, false, WS_SPOTS[_ws.pick])}${spots}</div>`;
}

function _bonusHTML(layout) {
  if (layout.id === 'old' && !isNewGamePlus()) return '';
  return `<div class="staff-bonus">✦ ${layout.name}: ${layout.bonus}</div>`;
}

function _componentHTML(color, i) {
  const hex = STAFF_COLORS[color].hex, id = _ws.slots[i], open = isComponentOpen(i);
  const picked = open && i === _ws.pick;
  const body = !open ? `<div class="staff-comp-text">🔒 ${componentOpensText(i)}</div>`
    : id ? `<div class="staff-comp-part">${STAFF_PARTS[id].name} ${_levelPips(_wsLevel(id), hex)}</div><div class="staff-comp-text">${partText(id, _wsLevel(id))}</div>`
    : `<div class="staff-comp-text">Empty. Holds a ${color} part</div>`;
  return `<div class="staff-comp${picked ? ' picked' : ''}${open ? '' : ' locked'}" onclick="wsPickComponent(${i})">
    <div class="staff-comp-name"><span class="staff-dot" style="background:${hex};"></span> ${STAFF_COMPONENTS[i]}</div>${body}</div>`;
}

function _levelPips(level, hex) {
  let s = '';
  for (let i = 0; i < STAFF_PART_MAX; i++) s += `<span class="staff-pip" style="border-color:${hex};background:${i < level ? hex : 'transparent'};"></span>`;
  return `<span class="staff-pips">${s}</span>`;
}

function _partCardHTML(id) {
  const p = STAFF_PARTS[id], hex = STAFF_COLORS[p.color].hex, level = _wsLevel(id), at = _ws.slots.indexOf(id);
  if (!level) {
    const known = isPartKnown(id);
    return `<div class="staff-part missing">${_partPictureHTML(id, _ws.pick, true)}<div class="staff-part-body"><div class="staff-part-name">${known ? p.name : 'Unknown part'}</div>
      ${known ? `<div class="staff-part-text">${partText(id, 1)}</div>` : ''}<div class="staff-part-note">${known ? 'Seen, not won yet. ' : ''}Look in ${partZone(id)} zones</div></div></div>`;
  }
  // At a campfire only one component can change, so parts that would change a second are blocked
  const next = _ws.slots.slice();
  if (at >= 0) next[at] = null;
  if (at !== _ws.pick) next[_ws.pick] = id;
  const blocked = _ws.mode === 'swap' && next.filter((x, k) => x !== _ws.start[k]).length > 1;
  const where = at === _ws.pick ? 'Fitted. Tap to take off' : at >= 0 ? 'On the ' + STAFF_COMPONENTS[at] : blocked ? 'One swap only' : 'Tap to fit';
  const fresh = staffMeta().unseenParts.indexOf(id) >= 0 ? '<span class="staff-new">NEW</span>' : '';
  return `<div class="staff-part${at === _ws.pick ? ' fitted' : ''}${blocked ? ' missing' : ''}" onclick="wsTogglePart('${id}')">
    ${_partPictureHTML(id, _ws.pick, false)}<div class="staff-part-body"><div class="staff-part-name">${p.name} ${fresh}</div>
    <div class="staff-part-text">${partText(id, level)}</div>
    <div class="staff-part-note">${_levelPips(level, hex)} ${where}</div></div></div>`;
}

// A part as it looks on component i. shadow: only its outline, for parts not found yet
function _partPictureHTML(id, i, shadow) { return `<div class="staff-part-pic">${partArtHTML(id, i, i === 0 ? 1 : 2, shadow)}</div>`; }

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

// ── After a gym: one of three parts ───────────────────────────────────────────
function showPartChoice(ids, onPick) {
  const box = _staffOverlay('staff-choice-overlay');
  const wild = !!(player._staff && player._staff.wild);
  box.innerHTML = `<div class="staff-title">${wild ? 'Keep a Part of This Staff' : 'Choose a Staff Part'}</div>
    <div class="staff-sub">${wild ? 'The rest goes back to the tree when the run ends.' : 'You keep it when the run ends. A part you own goes up a level.'}</div>`;
  notePartsMet(ids);
  const list = document.createElement('div');
  list.className = 'staff-parts staff-choice';
  ids.forEach(id => {
    const p = STAFF_PARTS[id], own = ownedPartLevel(id), hex = STAFF_COLORS[p.color].hex;
    const card = document.createElement('div');
    card.className = 'staff-part';
    card.innerHTML = `${_partPictureHTML(id, partHome(id), false)}<div class="staff-part-body"><div class="staff-part-name">${p.name}</div>
      <div class="staff-part-text">${partText(id, own + 1)}</div>
      <div class="staff-part-note">${_levelPips(own + 1, hex)} ${own ? 'Level ' + own + ' to ' + (own + 1) : 'New ' + p.color + ' part'}</div></div>`;
    card.onclick = () => { _closeStaffOverlay('staff-choice-overlay'); onPick(id); };
    list.appendChild(card);
  });
  box.appendChild(list);
  paintStaffArt();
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
        ${staffArtHTML(savedStaffSlots(id), 1, false)}
        <div class="staff-part-name">Build It</div>
        <div>${_colorDots(id)}</div>
        <div class="staff-part-text">Take ${STAFF_LAYOUTS[id].name === 'Your old staff' ? 'your old staff' : STAFF_LAYOUTS[id].name} with the parts you fitted in the workshop.</div>
      </div>
      <div class="staff-start-card" onclick="staffChoiceTree()">
        ${staffArtHTML(['survivors_grit', 'survivors_grit', 'survivors_grit', 'survivors_grit', 'survivors_grit'], 1, true)}
        <div class="staff-part-name">Take What the Tree Gives</div>
        <div class="staff-part-text">A random staff with five random parts, each a level above yours. Win a Badge Trial with it and keep one of them.</div>
      </div>
    </div>
    <div class="staff-foot"><button class="staff-btn quiet" onclick="staffChoiceBack()">Back to the lobby</button></div>`;
  paintStaffArt();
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
  notePartsMet(gift.slots);
  const box = _staffOverlay('staff-start-overlay');
  const rows = gift.slots.map((id, i) => {
    const hex = STAFF_COLORS[l.slots[i]].hex, level = treeGiftLevel(id);
    return `<div class="staff-comp fixed"><div class="staff-comp-name"><span class="staff-dot" style="background:${hex};"></span> ${STAFF_COMPONENTS[i]}</div>
      <div class="staff-comp-part">${STAFF_PARTS[id].name} ${_levelPips(level, hex)}</div><div class="staff-comp-text">${partText(id, level)}</div></div>`;
  }).join('');
  box.innerHTML = `<div class="staff-title">The Tree Gives You ${l.name === 'Your old staff' ? 'Your Old Staff' : l.name}</div>
    <div class="staff-sub">It will wait on the branch until you take it.</div>
    <div class="staff-build"><div class="staff-picture">${staffArtHTML(gift.slots, _artPx(), false)}</div><div class="staff-components">${rows}</div></div>
    <div class="staff-bonus">✦ ${l.name}: ${l.bonus}</div>
    <div class="staff-foot"><button class="staff-btn" onclick="staffChoiceTake()">Take it</button>
      <button class="staff-btn quiet" onclick="showStaffChoice(_staffChoiceDone)">Back</button></div>`;
  paintStaffArt();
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
