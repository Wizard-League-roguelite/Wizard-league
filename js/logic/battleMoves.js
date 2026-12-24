// ===== battleMoves.js =====
// ─── BATTLE MOVES — Counter, Blood Cast and Steal ────────────────────────────
// Hex and Barrier (battleChoices.js) are always in hand. These three are won during a run, from
// "New Move" stops on the map and from shops, and only the equipped ones are in hand.
//   Counter     Pick an enemy. Its next hit that gets past Armor this turn deals half, and the
//               other half goes back to it. Wasted if it doesn't hit.
//   Blood Cast  The next spell queued after it is cast twice, for some health. The health is paid
//               when the second cast happens. Paying it is not attack damage.
//   Steal       Take the target's Barrier, or else its Stone, or else its Armor.
// From zone 2 on, enemies use them too (pickEnemyChoice in battleChoices.js).

const MOVE_SLOTS          = 2;
const MOVE_SLOTS_MAX      = 3;
const COUNTER_COOLDOWN    = 3;
const BLOOD_CAST_COOLDOWN = 3;
const STEAL_COOLDOWN      = 3;
const BLOOD_CAST_COST     = 0.10;   // share of max HP, for both sides

const BATTLE_MOVE_IDS = ['_counter', '_blood_cast', '_steal'];
const BATTLE_MOVES = {
  _counter: { id:'_counter', emoji:'↩️', name:'Counter', element:'Neutral', baseCooldown:COUNTER_COOLDOWN,
    desc:'Pick the enemy you expect to hit you. You take half, and it takes the rest',
    effectLines:[['counter', 'Works on the next attack from that enemy that hurts you this turn, so play it before the attack. If none comes, it is wasted.']] },
  _blood_cast: { id:'_blood_cast', emoji:'🩸', name:'Blood Cast', element:'Neutral', baseCooldown:BLOOD_CAST_COOLDOWN,
    desc:'Pay health to cast your next spell twice. It takes no action',
    effectLines:[['bloodcast', 'Costs 10% of your max HP, paid when the second cast happens. Paying it does not break your Hex. It passes over Basic Attack, Armor and spells that a second cast would not improve.']] },
  _steal: { id:'_steal', emoji:'🫳', name:'Steal', element:'Neutral', baseCooldown:STEAL_COOLDOWN,
    desc:"Take an enemy's Barrier or boost for yourself",
    effectLines:[['steal', 'Takes the first of these it finds: Barrier, Stone, Armor. If the target has none of them, it is wasted.']] },
};

// Spells that gain nothing from a second cast. Blood Cast passes them over for the next one.
const BLOOD_CAST_SKIPS = ['molten_surge', 'temper', 'deep_current', 'recharge', 'residual_current',
  'stone_stance', 'seed_surge', 'wind_wall', 'storm_rush'];

// What a spell uses up, on the caster and on the enemies. Blood Cast puts it back for the second
// cast, so both casts count the full amount.
const BLOOD_CAST_KEEPS = {
  melt_down:       { me:[], them:['block'] },
  overheat:        { me:['burnStacks'], them:[] },
  char_bloom:      { me:[], them:['burnStacks'] },
  tsunami:         { me:[], them:['foamStacks'] },
  cleanse_current: { me:['burnStacks','frostStacks','frozen','stunned','rootStacks','shockStacks','foamStacks'], them:[] },
  shatter:         { me:[], them:['frostStacks','frozen'] },
  blitz:           { me:[], them:['shockStacks'] },
  static_cleanse:  { me:['burnStacks','frostStacks','frozen','stunned','rootStacks','shockStacks','foamStacks','block','stoneStacks','firewallStacks'], them:[] },
  grounded:        { me:['burnStacks','frostStacks','frozen','stunned','rootStacks','shockStacks','foamStacks'], them:[] },
  detonator:       { me:[], them:['surgeActive','surgeValue'] },
  superheated:     { me:[], them:['surgeActive','surgeValue'] },
  cataclysm:       { me:['stoneStacks'], them:[] },
  natures_wrath:   { me:[], them:['rootStacks','overgrowthStacks'] },
  reap:            { me:['seeds'], them:['seeds'] },
  bloom_storm:     { me:[], them:['seeds'] },
  static_bloom:    { me:[], them:['seeds'] },
  break_momentum:  { me:['momentumStacks'], them:[] },
  quintuple_hit:   { me:['tornadoAoENext'], them:[] },
  twin_strike:     { me:['tornadoAoENext'], them:[] },
  windy_takedown:  { me:['tornadoAoENext'], them:[] },
  sleeper_gust:    { me:['tornadoAoENext'], them:[] },
};

// ── Owned and equipped ───────────────────────────────────────────────────────
function resetRunMoves(){
  player.moves = [];
  player.equippedMoves = [];
  player.moveSlots = MOVE_SLOTS;
}

function moveSlots(){ return player.moveSlots || MOVE_SLOTS; }
function unownedMoves(){ return BATTLE_MOVE_IDS.filter(id => !(player.moves||[]).includes(id)); }
function movesInHand(){ return sandboxMode ? BATTLE_MOVE_IDS : (player.equippedMoves||[]); }

// Adds a move to the run. True if it could be equipped right away.
function gainMove(id){
  if(!player.moves) resetRunMoves();
  if(!player.moves.includes(id)) player.moves.push(id);
  log(`✦ New move: ${BATTLE_MOVES[id].emoji} ${BATTLE_MOVES[id].name}!`, 'win');
  return equipMove(id);
}

function equipMove(id){
  if(player.equippedMoves.includes(id)) return true;
  if(player.equippedMoves.length >= moveSlots()) return false;
  player.equippedMoves.push(id);
  return true;
}

function unequipMove(id){
  player.equippedMoves = player.equippedMoves.filter(m => m !== id);
}

function addMoveSlot(){
  player.moveSlots = moveSlots() + 1;
  // A move that was waiting for room goes straight in
  const waiting = (player.moves||[]).filter(id => !player.equippedMoves.includes(id));
  if(waiting.length > 0) equipMove(waiting[0]);
}

// ── Counter ──────────────────────────────────────────────────────────────────
function resetCounters(){
  combat.counterOn = -1;      // enemy the player is waiting for
  combat.counterDue = 0;      // damage on its way back to that enemy
  (combat.enemies||[]).forEach(e => { e._counterOn = false; e._counterDue = 0; });
}

function castCounter(enemyIdx){
  const e = combat.enemies[enemyIdx];
  combat.moveCD._counter = COUNTER_COOLDOWN;
  if(!e || !e.alive){ log('↩️ Your Counter finds no one.', 'status'); return; }
  combat.counterOn = enemyIdx;
  log(`↩️ You get ready to counter ${e.name}.`, 'player');
  renderStatusTags();
}

// Called for every attack that is about to take HP. Returns the damage that is left.
// The rest is paid back once the whole action is over, so a spell with several hits is countered whole.
function counterTakes(side, dmg, opts){
  if(opts && opts.isCounter) return dmg;
  const e = combat.enemies[combat.activeEnemyIdx];
  if(!e || !e.alive) return dmg;
  const back = Math.floor(dmg / 2);
  if(side === 'player'){
    if(combat.counterOn !== combat.activeEnemyIdx) return dmg;
    combat.counterDue += back;
  } else {
    if(!e._counterOn) return dmg;
    e._counterDue += back;
  }
  return dmg - back;
}

// After each action: pays back what was countered in it, and uses up that Counter
function settleCounters(){
  if(combat.over) return;
  if(combat.counterDue > 0){
    const idx = combat.counterOn, due = combat.counterDue;
    combat.counterOn = -1;
    combat.counterDue = 0;
    if(combat.enemies[idx].alive){
      setActiveEnemy(idx);
      _fxPop('player', 0, 'Countered!', '#ffd27a', 24);
      applyDirectDamage('player', 'enemy', due, '↩️ Your Counter', { isCounter:true });
    }
  }
  combat.enemies.forEach((e, i) => {
    if(combat.over || !(e._counterDue > 0)) return;
    const due = e._counterDue;
    e._counterOn = false;
    e._counterDue = 0;
    if(!e.alive) return;
    setActiveEnemy(i);
    _fxPop('enemy', i, 'Countered!', '#ffd27a', 24);
    applyDirectDamage('enemy', 'player', due, `↩️ ${e.name}'s Counter`, { isCounter:true });
  });
}

// ── Blood Cast ───────────────────────────────────────────────────────────────
function bloodCastCost(maxHP){ return Math.max(1, Math.round(maxHP * BLOOD_CAST_COST)); }

// Marks the queued spell that a queued Blood Cast doubles: the first one after it, or else the
// last one before it. Returns that action, or null.
function bindBloodCast(queue){
  queue.forEach(a => { a.castTwice = false; });
  const at = queue.findIndex(a => a.isBloodCast);
  if(at < 0) return null;
  const isSpell = a => a.isSpellAction && !a.isPlasma && !BLOOD_CAST_SKIPS.includes(a.spellObj.id);
  const before = queue.slice(0, at).filter(isSpell);
  const found = queue.slice(at + 1).find(isSpell) || (before.length > 0 ? before[before.length - 1] : null);
  if(!found) return null;
  found.castTwice = true;
  return found;
}

// Called when the turn is committed. Blood Cast isn't an action of its own, so it leaves the queue.
function commitBloodCast(queue){
  if(!queue.some(a => a.isBloodCast)) return queue;
  if(bindBloodCast(queue)) combat.moveCD._blood_cast = BLOOD_CAST_COOLDOWN;
  else log('🩸 No spell your Blood Cast can double, so it costs nothing.', 'status');
  return queue.filter(a => !a.isBloodCast);
}

// True if the spell that was just cast is cast again. Pays for it.
function payBloodCast(){
  if(!combat._castTwice) return false;
  combat._castTwice = false;
  const cost = bloodCastCost(maxHPFor('player'));
  if(player.hp <= cost){
    log('🩸 You do not have enough health left for your Blood Cast.', 'status');
    return false;
  }
  player.hp -= cost;
  _runDmgTaken += cost;
  log(`🩸 You pay ${cost} HP and cast it again! (${player.hp}/${maxHPFor('player')})`, 'player');
  updateHPBars();
  return true;
}

// What the spell is about to use up, noted before the first cast. Null if it uses up nothing.
function noteBloodKeeps(spellId){
  const keeps = BLOOD_CAST_KEEPS[spellId];
  if(!combat._castTwice || !keeps) return null;
  const copy = (st, keys) => keys.map(k => k === 'seeds' ? (st.seeds||[]).map(seed => ({...seed})) : st[k]);
  return { keeps, me:copy(status.player, keeps.me), them:combat.enemies.map(e => copy(e.status, keeps.them)) };
}

function restoreBloodKeeps(noted){
  if(!noted) return;
  noted.keeps.me.forEach((k, i) => { status.player[k] = noted.me[i]; });
  combat.enemies.forEach((e, n) => {
    if(!e.alive || n >= noted.them.length) return;
    noted.keeps.them.forEach((k, i) => { e.status[k] = noted.them[n][i]; });
  });
}

// ── Steal ────────────────────────────────────────────────────────────────────
// What Steal would take from an enemy, or from the player if e is null
function stealableFrom(e){
  const st = e ? e.status : status.player;
  if(st.barrier) return 'Barrier';
  if(Math.floor(st.stoneStacks||0) > 0) return 'Stone';
  if(Math.floor(st.block||0) > 0) return 'Armor';
  return '';
}

function castSteal(enemyIdx){
  const e = combat.enemies[enemyIdx];
  combat.moveCD._steal = STEAL_COOLDOWN;
  const what = e && e.alive ? stealableFrom(e) : '';
  if(!what){ log('🫳 There is nothing to steal.', 'status'); return; }
  const me = status.player;
  let text = 'a Barrier';
  if(what === 'Barrier'){
    e.status.barrier = false;
    me.barrier = true;
  } else {
    text = _moveStacks(what, e.status, me);
  }
  log(`🫳 You steal ${text} from ${e.name}!`, 'player');
  _fxPop('enemy', enemyIdx, 'Stolen!', '#9fe0b0', 24);
  renderStatusTags();
}

function _moveStacks(what, from, to){
  if(what === 'Stone'){
    const n = Math.floor(from.stoneStacks);
    from.stoneStacks = 0;
    to.stoneStacks = (to.stoneStacks||0) + n;
    return `${n} Stone`;
  }
  const n = Math.floor(from.block);
  from.block = 0;
  to.block = (to.block||0) + n;
  return `${n} Armor`;
}

function enemySteal(e, enemyIdx){
  const what = stealableFrom(null);
  if(!what){ log(`🫳 ${e.name} finds nothing to steal.`, 'enemy'); return; }
  let text = 'Barrier';
  if(what === 'Barrier'){
    status.player.barrier = false;
    e.status.barrier = true;
  } else {
    text = _moveStacks(what, status.player, e.status);
  }
  log(`🫳 ${e.name} steals your ${text}!`, 'enemy');
  _fxPop('player', 0, 'Stolen!', '#ff9a7a', 24);
  renderStatusTags();
}

// ── Cards in hand ────────────────────────────────────────────────────────────
function moveCardHint(id){
  if(id === '_blood_cast') return `−${bloodCastCost(maxHPFor('player'))} HP · Next spell ×2`;
  if(id === '_counter') return 'Halves a hit and returns it';
  const e = combat.enemies[combat.targetIdx];
  const what = e && e.alive ? stealableFrom(e) : '';
  return what ? `Takes its ${what}` : 'Nothing to take yet';
}

function queueMove(id){
  const def = BATTLE_MOVES[id];
  const snapTgt = combat.targetIdx;
  const label = `${def.emoji} ${def.name}`;
  if(id === '_counter') queueAction(label, () => castCounter(snapTgt), { spellObj:def });
  else if(id === '_steal') queueAction(label, () => castSteal(snapTgt), { spellObj:def });
  else queueAction(label, () => {}, { spellObj:def, isFree:true, isBloodCast:true });
}

// Returns how many equipped moves are not in hand because they are cooling down or queued
function addMoveCards(handEl, isMyTurn, queueFull){
  let away = 0;
  movesInHand().forEach(id => {
    const def = BATTLE_MOVES[id];
    const queued = (combat.actionQueue||[]).some(a => a.label === `${def.emoji} ${def.name}`);
    if((combat.moveCD[id]||0) > 0 || queued){ away++; return; }
    handEl.appendChild(_makeSpellCard(def, () => {
      if(!isMyTurn || (queueFull && id !== '_blood_cast')) return;
      queueMove(id);
    }, false, false, moveCardHint(id)));
  });
  return away;
}

// ── Winning one ──────────────────────────────────────────────────────────────
function showMoveRewardScreen(){
  const cont = document.getElementById('br-choices');
  const choices = unownedMoves();
  if(!cont || choices.length === 0){
    _currentRewardTier = 'minor';
    _renderUpgradeChoices('minor');
    showScreen('battle-reward-screen');
    return;
  }
  document.getElementById('br-title').textContent = '✦ New Move ✦';
  document.getElementById('br-sub').textContent = `Choose one. You can have ${moveSlots()} equipped at a time.`;
  document.getElementById('br-reroll-btn').style.display = 'none';
  cont.innerHTML = '';
  choices.forEach(id => {
    cont.appendChild(_moveChoiceRow(id, 'Battle move', () => {
      if(gainMove(id)) _afterRewardChosen();
      else _showMoveSwap(id);
    }));
  });
  showScreen('battle-reward-screen');
}

// Every slot is taken: swap one out, or keep the new one for later
function _showMoveSwap(newId){
  const cont = document.getElementById('br-choices');
  document.getElementById('br-title').textContent = '✦ Slots Full ✦';
  document.getElementById('br-sub').textContent = `Take one off to equip ${BATTLE_MOVES[newId].name}? You can change this on the map, in the deck editor.`;
  cont.innerHTML = '';
  player.equippedMoves.forEach(id => {
    cont.appendChild(_moveChoiceRow(id, 'Take off', () => {
      unequipMove(id);
      equipMove(newId);
      _afterRewardChosen();
    }));
  });
  const later = document.createElement('button');
  later.className = 'prog-choice-btn';
  later.innerHTML = '<div class="pc-name">Keep these</div><div class="pc-desc">The new move waits in the deck editor.</div>';
  later.onclick = () => _afterRewardChosen();
  cont.appendChild(later);
}

function _moveChoiceRow(id, tagText, onPick){
  const def = BATTLE_MOVES[id];
  const btn = document.createElement('button');
  btn.className = 'prog-choice-btn';
  btn.innerHTML = `<div class="pc-tag">${tagText}</div>` +
    `<div class="move-choice">${spellIconSVG(def, 40)}<div><div class="pc-name">${def.name}</div><div class="pc-desc">${def.desc}.</div></div></div>`;
  btn.onclick = onPick;
  const row = document.createElement('div');
  row.className = 'spell-choice-row';
  row.appendChild(btn);
  row.appendChild(makeSpellInfoBtn(def));
  return row;
}

// ── Deck editor, on the map ──────────────────────────────────────────────────
function renderMovesEditor(cont){
  const owned = player.moves || [];
  const on = player.equippedMoves || [];
  cont.appendChild(_beSectionHdr(`✦ Moves — ${on.length} / ${moveSlots()} equipped`));
  if(owned.length === 0){
    cont.appendChild(_beEmpty('No moves yet. Win one at a New Move stop on the map.'));
    return;
  }
  owned.forEach(id => {
    const def = BATTLE_MOVES[id];
    const isOn = on.includes(id);
    const row = _beItemRow(`${def.emoji} ${def.name}`, def.desc, () => {
      if(isOn) unequipMove(id);
      else equipMove(id);
      _beRender();
    }, makeSpellInfoBtn(def));
    const btn = row.lastChild;
    btn.textContent = isOn ? 'Take off' : on.length >= moveSlots() ? 'Slots full' : 'Equip';
    btn.disabled = !isOn && on.length >= moveSlots();
    cont.appendChild(row);
  });
}
