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
const ENEMY_CHOICE_REST      = 3;    // turns an enemy waits after a Hex
const ENEMY_BARRIER_REST     = 1;    // shorter, so a Hex can follow behind the Barrier
const ENEMY_HEX_CHANCE       = 0.15;
const ENEMY_BARRIER_CHANCE   = 0.15;
const ENEMY_MAGIC_FROM_ZONE  = 1;    // Hex and Barrier. Index: 1 is the second zone

function resetBattleChoices(){
  combat.hexCD = 0;
  combat.barrierCD = 0;
  resetTurnChoices();
}

// At the start of planning, once Burn and the like have dealt their damage
function resetTurnChoices(){
  combat.hexTarget = -1;          // enemy the player hexed this turn
  combat.attackDmgTaken = 0;      // by the player, this turn
  combat._enemyChoiceMade = false;
  (combat.enemies||[]).forEach(e => {
    e._attackDmgTaken = 0;
    e._hexing = false;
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
function barrierStops(side){
  if(!status[side].barrier) return false;
  status[side].barrier = false;
  const name = side === 'player' ? 'Your' : combat.enemies[combat.activeEnemyIdx].name + "'s";
  log(`🔷 ${name} Barrier stops the hit and shatters!`, 'status');
  _fxPop(side, side === 'player' ? 0 : combat.activeEnemyIdx, 'Blocked!', '#8fd0ff', 24);
  renderStatusTags();
  return true;
}

// ── The enemy's side ─────────────────────────────────────────────────────────
// Returns 'hex', 'barrier' or '' for an enemy that is about to plan its turn
function pickEnemyChoice(e, actions){
  if(actions < 1 || e.isTreant || e._silenced > 0) return '';
  if(combat._enemyChoiceMade || combat.turnInBattle < ENEMY_CHOICE_FROM_TURN || e._choiceRest > 0) return '';
  if(currentGymIdx < ENEMY_MAGIC_FROM_ZONE) return '';
  const roll = Math.random();
  let choice = '';
  if(roll < ENEMY_HEX_CHANCE) choice = 'hex';
  else if(roll < ENEMY_HEX_CHANCE + ENEMY_BARRIER_CHANCE) choice = e.status.barrier ? '' : 'barrier';
  if(!choice) return '';
  combat._enemyChoiceMade = true;   // one enemy at a time
  e._choiceRest = choice === 'barrier' ? ENEMY_BARRIER_REST : ENEMY_CHOICE_REST;
  return choice;
}

// Adds the Hex or Barrier as the last action of the enemy's turn
function queueEnemyChoice(idx, choice, queue){
  const e = combat.enemies[idx];
  e._choicePlanned = choice;
  let intent;
  if(choice === 'barrier'){
    intent = { label:'🔷 Barrier', id:'barrier', hidden:false, hint:'',
      lines:[['barrier', `The next hit on ${e.name} after this will do nothing. Open with something small.`]] };
  } else {
    intent = { label:'🕸️ Hex', id:'hex', hidden:false, hint:'',
      lines:[['hex', `If ${e.name} takes no attack damage this turn, you lose your next turn. Get a hit past its Armor to break it.`]] };
  }
  e.intentQueue.push(intent);
  queue.push({ label:intent.label, intentIdx:e.intentQueue.length-1, _intentEntry:intent, fn:() => {
    const me = combat.enemies[idx];
    if(combat.over || !me.alive) return;
    if(choice === 'barrier'){
      me.status.barrier = true;
      log(`🔷 ${me.name} raises a Barrier!`, 'enemy');
      renderStatusTags();
    } else {
      me._hexing = true;
      log(me._attackDmgTaken ? `🕸️ ${me.name}'s Hex on you fails.` : `🕸️ ${me.name} casts Hex on you!`, 'enemy');
    }
  }});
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
  });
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
