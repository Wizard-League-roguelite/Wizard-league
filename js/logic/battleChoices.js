// ===== battleChoices.js =====
// ─── BATTLE CHOICES — Hex and Barrier ────────────────────────────────────────
// Two rules that make a turn a decision instead of "cast everything that is ready":
//   Hex       Cast it, take no attack damage that turn, and the target loses its next turn.
//             From zone 2 on, enemies cast it too: hit the caster past its Armor to break it.
//   Barrier   Stops one hit completely, however big, and stays until something hits it. Strong
//             against one big hit, weak against many small ones, and it keeps a Hex safe.
//             From zone 2 on, enemies raise them too.
// "Attack damage" is damage from hits and spells that got past Armor. Burn, Frost, zone effects
// and anything else that ticks between turns do not count (they pass noSurge to applyDirectDamage).

const HEX_COOLDOWN          = 3;     // turns from one Hex to the next, for the player
const BARRIER_COOLDOWN      = 3;

const ENEMY_CHOICE_FROM_TURN = 2;    // never on the first turn of a battle
const ENEMY_CHOICE_REST      = 3;    // turns an enemy waits after any move but Barrier
const ENEMY_BARRIER_REST     = 1;    // shorter, so a Hex can follow behind the Barrier
const ENEMY_CHOICE_CHANCE    = 0.35; // of using any move, then one of the moves that fit is picked
const ENEMY_STEAL_MIN_ARMOR  = 15;
const ENEMY_MAGIC_FROM_ZONE  = 1;    // Hex, Barrier and the moves in battleMoves.js. Index: 1 is the second zone

function resetBattleChoices(){
  combat.hexCD = 0;
  combat.barrierCD = 0;
  combat.moveCD = { _counter:0, _blood_cast:0, _steal:0 };
  resetTurnChoices();
}

// At the start of planning, once Burn and the like have dealt their damage
function resetTurnChoices(){
  combat.hexTarget = -1;          // enemy the player hexed this turn
  combat.attackDmgTaken = 0;      // by the player, this turn
  combat._enemyChoiceMade = false;
  combat._castTwice = false;
  combat._secondCast = false;
  clearStoppedHits();
  resetCounters();
  (combat.enemies||[]).forEach(e => {
    e._attackDmgTaken = 0;
    e._hexing = false;
    e._bloodPaid = false;
    e._choicePlanned = '';
    if((e._choiceRest||0) > 0) e._choiceRest--;
  });
}

// ── Attack damage, reported by applyDirectDamage ─────────────────────────────
function noteAttackOnPlayer(dmg){
  const first = !combat.attackDmgTaken;
  combat.attackDmgTaken = (combat.attackDmgTaken||0) + dmg;
  if(first && combat.hexTarget >= 0){
    log('🕸️ The hit breaks your Hex!', 'status');
    _fxPop('player', 0, 'Hex broken', '#d79cff', 22);
  }
  renderBattleTip();
}

function noteAttackOnEnemy(e, dmg){
  const before = e._attackDmgTaken||0;
  e._attackDmgTaken = before + dmg;
  const idx = combat.enemies.indexOf(e);
  if(e._choicePlanned === 'hex' && before === 0){
    log(`🕸️ ${e.name}'s Hex is broken!`, 'win');
    _fxPop('enemy', idx, 'Hex broken', '#d79cff', 22);
  }
  renderBattleTip();
}

// ── Hex: the player's side ───────────────────────────────────────────────────
function castHex(enemyIdx){
  const e = combat.enemies[enemyIdx];
  combat.hexCD = HEX_COOLDOWN;
  if(!e || !e.alive){ log('🕸️ Your Hex finds no one.', 'status'); return; }
  combat.hexTarget = enemyIdx;
  if(combat.attackDmgTaken > 0){
    log('🕸️ You were hit this turn, so your Hex fails.', 'status');
    _fxPop('player', 0, 'Hex broken', '#d79cff', 22);
    return;
  }
  log(`🕸️ You cast Hex on ${e.name}. It holds if no attack hurts you this turn.`, 'player');
}

// ── Barrier ──────────────────────────────────────────────────────────────────
function castBarrier(){
  combat.barrierCD = BARRIER_COOLDOWN;
  status.player.barrier = true;
  log('🔷 You raise a Barrier. It stops the next hit completely.', 'player');
}

// Spends the Barrier of that side, if there is one. True if the hit was stopped.
// status.hitStopped stays true until that side is hit again or the next cast starts, so that nothing
// the hit was carrying lands either (see applyFrost, applyRoot, applyFoam, applyBurn, _applySurge).
function barrierStops(side){
  status[side].hitStopped = false;
  if(side === 'player' && playerElement === 'Plasma' && status.player.stallActive) return false;   // Stall takes the hit already
  if(!status[side].barrier) return false;
  status[side].barrier = false;
  status[side].hitStopped = true;
  const name = side === 'player' ? 'Your' : combat.enemies[combat.activeEnemyIdx].name + "'s";
  log(`🔷 ${name} Barrier stops the hit and shatters!`, 'status');
  _fxPop(side, side === 'player' ? 0 : combat.activeEnemyIdx, 'Blocked!', '#8fd0ff', 24);
  renderStatusTags();
  return true;
}

function clearStoppedHits(){
  status.player.hitStopped = false;
  combat.enemies.forEach(e => { e.status.hitStopped = false; });
}

// ── The enemy's side ─────────────────────────────────────────────────────────
// Returns the move for an enemy that is about to plan its turn, or ''
function pickEnemyChoice(e, actions){
  if(actions < 1 || e.isTreant || e._silenced > 0) return '';
  if(combat._enemyChoiceMade || combat.turnInBattle < ENEMY_CHOICE_FROM_TURN || e._choiceRest > 0) return '';
  if(currentGymIdx < ENEMY_MAGIC_FROM_ZONE) return '';
  if(Math.random() >= ENEMY_CHOICE_CHANCE) return '';
  const options = ['hex'];
  if(!e.status.barrier) options.push('barrier');
  if(actions > 1) options.push('counter');
  if(actions > 1 && e.hp > e.enemyMaxHP * 0.3 && (e.abilities||[]).some(a => a.cd <= 0 && _isDamageAbility(a.id))) options.push('blood_cast');
  if(status.player.barrier || (status.player.stoneStacks||0) >= 1 || (status.player.block||0) >= ENEMY_STEAL_MIN_ARMOR) options.push('steal');
  const choice = options[Math.floor(Math.random() * options.length)];
  combat._enemyChoiceMade = true;   // one enemy at a time
  e._choiceRest = choice === 'barrier' ? ENEMY_BARRIER_REST : ENEMY_CHOICE_REST;
  return choice;
}

function _isDamageAbility(id){
  const v = ENEMY_SPELL_VALUES[id];
  return !!v && v.baseDmg > 0;
}

// Adds the move to the enemy's turn. Hex and Barrier come last, the others only work if they come first.
function queueEnemyChoice(idx, choice, queue){
  const e = combat.enemies[idx];
  if(choice === 'blood_cast'){
    // The enemy planned its spells without knowing about this. Without one to double, it raises a Barrier.
    const spell = queue.find(a => a._intentEntry && _isDamageAbility(a._intentEntry.id || ''));
    if(spell) _doubleEnemySpell(idx, spell);
    else if(e.status.barrier) return;
    else choice = 'barrier';
  }
  e._choicePlanned = choice;
  const text = {
    hex:        ['🕸️ Hex', 'hex', `If ${e.name} takes no attack damage this turn, you lose your next turn. Get a hit past its Armor to break it.`],
    barrier:    ['🔷 Barrier', 'barrier', `The next hit on ${e.name} after this will do nothing. Open with something small.`],
    counter:    ['↩️ Counter', 'counter', `After this, half the damage of your next attack on ${e.name} this turn comes back to you.`],
    blood_cast: ['🩸 Blood Cast', 'bloodcast', `${e.name} pays health to cast ${e._bloodSpell} twice this turn.`],
    steal:      ['🫳 Steal', 'steal', `${e.name} takes your Barrier. If you have none, it takes your Stone or Armor.`],
  }[choice];
  const intent = { label:text[0], id:choice, hidden:false, hint:'', lines:[[text[1], text[2]]] };
  const action = { label:intent.label, intentIdx:0, _intentEntry:intent, fn:() => _enemyChoiceAct(idx, choice) };
  if(choice === 'hex' || choice === 'barrier'){
    e.intentQueue.push(intent);
    queue.push(action);
  } else {
    e.intentQueue.unshift(intent);
    queue.unshift(action);
  }
}

function _doubleEnemySpell(idx, action){
  const e = combat.enemies[idx];
  const once = action.fn;
  e._bloodSpell = action.label.replace(/^[^\sA-Za-z]+\s*/, '');
  action.castTwice = true;
  action.fn = () => {
    once();
    if(!e._bloodPaid || !e.alive || combat.over) return;
    log(`🩸 ${e.name} casts it again!`, 'enemy');
    clearStoppedHits();
    combat._secondCast = true;
    once();
    combat._secondCast = false;
  };
}

function _enemyChoiceAct(idx, choice){
  const e = combat.enemies[idx];
  if(combat.over || !e.alive) return;
  if(choice === 'barrier'){
    e.status.barrier = true;
    log(`🔷 ${e.name} raises a Barrier!`, 'enemy');
  } else if(choice === 'hex'){
    e._hexing = true;
    log(e._attackDmgTaken ? `🕸️ ${e.name}'s Hex on you fails.` : `🕸️ ${e.name} casts Hex on you!`, 'enemy');
  } else if(choice === 'counter'){
    e._counterOn = true;
    log(`↩️ ${e.name} gets ready to counter you.`, 'enemy');
  } else if(choice === 'steal'){
    enemySteal(e, idx);
  } else {
    const cost = bloodCastCost(e.enemyMaxHP);
    if(e.hp <= cost){ log(`🩸 ${e.name} is too weak for its Blood Cast.`, 'enemy'); return; }
    e.hp -= cost;
    e._bloodPaid = true;
    log(`🩸 ${e.name} pays ${cost} HP. Its spell will be cast twice!`, 'enemy');
  }
  renderStatusTags();
}

// ── End of the turn: what held and what was broken ───────────────────────────
function settleTurnChoices(){
  const target = combat.enemies[combat.hexTarget];
  const held = !!target && target.alive && !combat.attackDmgTaken;
  if(held){
    target._hexed = true;
    log(`🕸️ Your Hex takes hold. ${target.name} loses its next turn!`, 'win');
    _fxPop('enemy', combat.hexTarget, 'Hexed!', '#d79cff', 28);
  }
  combat.enemies.forEach((e, i) => {
    if(!e.alive) return;
    if(e._hexing && !e._attackDmgTaken){
      status.player.stunned = Math.max(status.player.stunned||0, 1);
      log(`🕸️ ${e.name}'s Hex takes hold. You lose your next turn!`, 'enemy');
      _fxPop('player', 0, 'Hexed!', '#d79cff', 28);
    }
    e._hexing = false;
    e._choicePlanned = '';
  });
  combat.hexTarget = -1;
  if(combat.counterOn >= 0) log('↩️ Nothing to counter. Your Counter is wasted.', 'status');
  resetCounters();
  renderStatusTags();
  renderBattleTip();
}

// Spends a Hex on this enemy. True if it loses the turn that is starting.
function takeHexedTurn(e){
  e._hexedNow = !!e._hexed;
  e._hexed = false;
  if(e._hexedNow) log(`🕸️ ${e.name} is hexed and cannot act this turn.`, 'status');
  return e._hexedNow;
}

// ── The line under the turn order ────────────────────────────────────────────
// Says what is at stake this turn, and keeps count while the turn plays out.
function battleTipLines(){
  const lines = [];
  if(combat.over) return lines;
  (combat.enemies||[]).forEach(e => {
    if(!e.alive) return;
    const taken = e._attackDmgTaken||0;
    if(e._hexedNow) lines.push({ good:true, text:`${e.name} is hexed and does nothing this turn.` });
    if(e._choicePlanned === 'hex'){
      lines.push(taken > 0 ? { good:true, text:`${e.name}'s Hex is broken.` }
        : { good:false, text:`${e.name} is casting Hex. Get a hit past its ${e.status.barrier ? 'Barrier and Armor' : 'Armor'}, or you lose your next turn.` });
    }
    if(e._choicePlanned === 'counter') lines.push({ good:false, text:`${e.name} will counter: half of your next attack on it comes back. Lead with something small.` });
    if(e._choicePlanned === 'blood_cast') lines.push({ good:false, text:`${e.name} will cast ${e._bloodSpell} twice.` });
    if(e._choicePlanned === 'steal') lines.push({ good:false, text:`${e.name} is about to steal your Barrier, Stone or Armor.` });
  });
  const queued = combat.actionQueue || [];
  if(queued.some(a => a.isBloodCast)){
    const twice = bindBloodCast(queued);
    lines.push(twice ? { good:true, text:`${twice.spellObj.name} will be cast twice, for ${bloodCastCost(maxHPFor('player'))} HP.` }
      : { good:false, text:'Blood Cast needs a spell it can double this turn.' });
  }
  const hexPlanned = combat.hexTarget >= 0 || (combat.actionQueue||[]).some(a => a.spellObj && a.spellObj.id === '_hex');
  if(hexPlanned){
    lines.push(combat.attackDmgTaken > 0 ? { good:false, text:'An attack broke your Hex.' }
      : { good:true, text:'Your Hex holds if no attack gets past your Armor or Barrier this turn.' });
  }
  return lines;
}

function renderBattleTip(){
  const box = document.getElementById('battle-tip');
  if(!box) return;
  const lines = battleTipLines();
  box.innerHTML = lines.map(l => `<div class="bt-line${l.good ? ' good' : ''}">${l.text}</div>`).join('');
  box.style.display = lines.length ? '' : 'none';
}
