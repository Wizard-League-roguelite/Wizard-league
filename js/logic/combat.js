// ===== combat.js =====
// ─── COMBAT LOOP ──────────────────────────────────────────────────────────────
// startRound, queue system, endBattle, summon attacks.
// Calls into hit.js for damage resolution.

// ===============================
// QUEUE-BASED SIMULTANEOUS SYSTEM
// ===============================
// Player queues up to N actions, then presses End Turn.
// Enemy simultaneously queues its actions.
// Both sides resolve action-by-action with a short delay between each pair.

// Tick player CDs once per round (called at end of round, not start).
function _tickPlayerCDs(){
  if(combat.basicCD>0) combat.basicCD--;
  if(combat.hexCD>0) combat.hexCD--;
  if(combat.barrierCD>0) combat.barrierCD--;
  BATTLE_MOVE_IDS.forEach(id=>{ if(combat.moveCD[id]>0) combat.moveCD[id]--; });
  // Tick all books' spells so CDs advance regardless of which book is active
  (player.spellbooks||[]).forEach(book => {
    book.spells.forEach(s=>{ if(s.currentCD>0) s.currentCD--; });
  });
}

// Apply catalogue book effects after a spell action resolves
function _applyBookSpellEffect(action) {
  if (!action || !action.isSpellAction || !action.bookCatalogueId) return;
  if (typeof SPELLBOOK_CATALOGUE === 'undefined') return;
  const cat = SPELLBOOK_CATALOGUE[action.bookCatalogueId];
  if (!cat) return;
  const book = (player.spellbooks||[]).find(b => b.catalogueId === action.bookCatalogueId);
  const lvl = book ? (book.upgradeLevel || 0) : 0;
  const spell = action.spellObj;

  if (combat.over) return;

  // onSpellExecute hook
  if (cat.onSpellExecute && spell) {
    try { cat.onSpellExecute(spell, lvl); } catch(e) { console.warn('Book onSpellExecute error:', e); }
  }

  if (combat.over) return;

  // Echo Grimoire: first non-builtin spell each turn gets bonus damage
  const aura = cat.aura ? cat.aura(lvl) : {};
  if (aura.echoBonus && combat._echoReady && spell && !spell.isBuiltin) {
    combat._echoReady = false;
    const echoDmg = Math.round((player.attackPower || 0) * aura.echoBonus);
    if (echoDmg > 0 && !combat.over) {
      const anyEnemy = aliveEnemies ? aliveEnemies()[0] : null;
      if (anyEnemy) {
        setActiveEnemy(combat.enemies.indexOf(anyEnemy));
        applyDirectDamage('player', 'enemy', echoDmg, '🌀 Echo');
        log(`🌀 Echo Grimoire: +${echoDmg} echo damage!`, 'player');
      }
    }
  }
}

// Steps after a battle that belong to the run (loot, game over, the next boss). Abandoning the
// run cancels the ones still waiting, so they can't pull the player back out of the lobby.
let _runStep = 0;
function runLater(fn, ms){
  const step = _runStep;
  setTimeout(()=>{ if(step === _runStep) fn(); }, ms);
}
function cancelRunSteps(){
  _runStep++;
  combat._gen = (combat._gen||0) + 1;   // stops a turn that is still playing out
  combat.over = true;
}

function startRound(){
  if(combat.over) return;

  // Reset per-turn flags
  combat.meltDoubleTurn         = false;
  combat._seedSurgePending      = false; // Seed Surge expires if unused
  combat._surgeTriggeredThisTurn  = false;
  combat._residualCurrentPending  = false;
  combat._residualCurrentValue    = 0;

  // ── Apply pending 1-turn power bonuses (Overcharge/Feedback) ──
  // Clear last round's bonus first, then promote pending to this-turn bonus.
  status.player.nextTurnPowerBonus = 0;
  if(status.player.overchargePowerPending > 0){
    status.player.nextTurnPowerBonus = status.player.overchargePowerPending;
    log(`⚡ +${status.player.overchargePowerPending} Power this turn (Overcharge/Feedback)`, 'status');
    status.player.overchargePowerPending = 0;
    // Note: player.power is NOT mutated — this bonus expires at next round start
  }

  // ── Charge Shot auto-fire ──
  if(status.player.chargeShotCharging){
    status.player.chargeShotCharging = false;
    const csDmg = 50 + attackPowerFor('player','enemy') + (status.player.chargeShotDmgBonus||0);
    status.player.chargeShotDmgBonus = 0;
    aliveEnemies().forEach(e=>{
      setActiveEnemy(combat.enemies.indexOf(e));
      applyDirectDamage('player','enemy', csDmg, '🎯⚡ Charge Shot');
    });
    clearStoppedHits();
    log(`🎯⚡ Charge Shot FIRES! ${csDmg} dmg to all`, 'player');
    if(combat.over) return;
  }

  // ── Seed System: Verdant Patience check, then tick ──
  if(typeof _checkVerdantPatience === 'function') _checkVerdantPatience();
  if(!combat.over && typeof _tickSeeds === 'function') _tickSeeds();
  if(combat.over) return;

  // ── Surge System: Static Build + Conductivity tick ──
  if(typeof _tickSurgeBuilds === 'function') _tickSurgeBuilds();
  if(combat.over) return;

  // ── Duo passive ticks (Scorched Earth etc.) ──
  if(typeof _tickDuoEffects === 'function') _tickDuoEffects();
  if(combat.over) return;

  // ── Surge and Seeds a gym leader has put on the player ──
  _tickLeaderSurge();
  _tickLeaderSeeds();
  if(combat.over) return;

  // ── Per-enemy round ticks ──
  combat.enemies.forEach((e,i)=>{
    if(!e.alive) return;
    setActiveEnemy(i);
    if(e.basicCD>0) e.basicCD--;
    if(leaderHasPassive('lightning_overload')) e.status.lightningMult = 2.0; // recovers each turn

    // Tick ability cooldowns
    if(e.abilities) e.abilities.forEach(a=>{ if(a.cd>0) a.cd--; });
    // Tick static field
    if(e._staticFieldTurns > 0){
      e._staticFieldTurns--;
      if(e._staticFieldTurns <= 0 && e._staticPowerBonus){
        e.statPow = Math.max(0, (e.statPow||0) - e._staticPowerBonus);
        e._staticPowerBonus = 0;
        log(`🌩️ ${e.name}'s Static Field fades.`, 'status');
      }
    }

    // Shock: decay 25% each round
    e.status.shockStacks = Math.floor((e.status.shockStacks||0) * 0.75);

    // Foam expires
    if(e.status.foamStacks>0) e.status.foamStacks--;

    // Gale Bind (Air+Nature duo): temporary root expires before normal decay
    if(e.status._galeBind > 0){
      e.status.rootStacks = Math.max(0, e.status.rootStacks - e.status._galeBind);
      e.status._galeBind = 0;
    }
    // Root decay
    if(e.status.rootStacks>0){
      e.status.rootStacks--;
      if(typeof _rootedBloomDecay === 'function') _rootedBloomDecay('enemy');
    }

    // Stone stance reset + decay (25%, skip if Living Mountain enemy)
    e.status.stoneStanceThisTurn = false;
    if(e.status.stoneStacks>0){
      const decay = Math.max(1, Math.floor(e.status.stoneStacks*0.25));
      e.status.stoneStacks = Math.max(0, e.status.stoneStacks - decay);
    }

    // Wildfire: 33% chance to double enemy burn
    if(hasPassive('fire_wildfire') && e.status.burnStacks>0 && Math.random()<0.33){
      e.status.burnStacks *= 2;
      log(`🌪️ Wildfire! ${e.name} burn ×2 (×${e.status.burnStacks})`, 'status');
    }

    // Burn tick (1 or 1.5 per stack; Grease Fire doubles once)
    if(e.status.burnStacks>0){
      const grease = status.player.greasefirePending;
      const mult = grease ? 2 : 1;
      if(grease){ status.player.greasefirePending = false; log('🛢️ Grease Fire: burn tick doubled!','status'); }
      const bdmg = Math.ceil(e.status.burnStacks * burnDmgPerStack('player', effectPowerFor('player','enemy')) * mult);
      if(bdmg>0) applyEffectDamage('player','enemy', bdmg, '🔥 Burn');
      if(combat.over) return;
    }

    // Frost tick (1 or 3 per stack; skip while frozen)
    if(e.status.frostStacks>0 && !e.status.frozen){
      const frostPer = hasPassive('ice_permafrost_core') ? 3 : 1;
      const fdmg = Math.floor(e.status.frostStacks) * frostPer;
      if(fdmg>0) applyEffectDamage('player','enemy', fdmg, `❄️ Frost (×${e.status.frostStacks.toFixed(1)})`);
      if(combat.over) return;
    }
    // Frost decay: 1 stack per round regardless of frozen state
    if(e.status.frostStacks>0){
      e.status.frostStacks = Math.max(0, e.status.frostStacks - 1);
      if(e.status.frozen && e.status.frostStacks <= 0){
        e.status.frozen = false;
        log(`🧊 ${e.name} thaws out.`, 'status');
      }
    }

    // Frozen Ground: apply 2 Frost to all enemies for N rounds
    if(status.player.frozenGroundTurns > 0){
      applyFrost('player','enemy', 2);
    }
  });
  if(combat.over) return;

  // Frozen Ground countdown
  if(status.player.frozenGroundTurns > 0){
    status.player.frozenGroundTurns--;
    if(status.player.frozenGroundTurns===0) log('❄️ Frozen Ground fades.', 'status');
  }

  // Spreading Vines: 1 root to all enemies + 1 armor for N rounds
  if(status.player.spreadingVinesTurns > 0){
    aliveEnemies().forEach(e=>{
      setActiveEnemy(combat.enemies.indexOf(e));
      applyRoot('player','enemy', 1);
    });
    gainBlock('player', 1);
    status.player.spreadingVinesTurns--;
    if(status.player.spreadingVinesTurns===0) log('🌿 Spreading Vines fades.', 'status');
  }

  // ── Player per-round ticks ──
  // Shock: decay 25% each round
  status.player.shockStacks = Math.floor((status.player.shockStacks||0) * 0.75);
  if(status.player.foamStacks>0) status.player.foamStacks--;
  if(status.player.rootStacks>0){
    status.player.rootStacks--;
    if(typeof _rootedBloomDecay === 'function') _rootedBloomDecay('player');
  }
  status.player.stoneStanceThisTurn = false;
  if(hasPassive('lightning_overload')) status.player.lightningMult = 2.0; // recovers each turn
  if(status.player.stoneStacks>0 && !hasPassive('earth_living_mountain')){
    const decay = Math.max(1, Math.floor(status.player.stoneStacks*0.25));
    status.player.stoneStacks = Math.max(0, status.player.stoneStacks - decay);
  }
  if(status.player.debuffImmune>0) status.player.debuffImmune--;
  if(status.player.rageBoostTurns>0){
    status.player.rageBoostTurns--;
    if(status.player.rageBoostTurns===0) status.player.rageBoostPow=0;
  }

  // Fortify: convert pending armor into Stone stacks (1 stack per 5 armor)
  if(status.player.fortifyPending>0){
    const armorLeft = Math.min(status.player.fortifyPending, status.player.block||0);
    const stacks = Math.max(1, Math.floor(armorLeft/5));
    status.player.block = Math.max(0, (status.player.block||0) - armorLeft);
    status.player.fortifyPending = 0;
    addStoneStacks('player', stacks);
    log(`🏰 Fortify breaks — ${armorLeft} Armor → ${stacks} Stone stacks`, 'status');
  }

  // Player burn tick
  if(status.player.burnStacks>0){
    const anyEnemy = combat.enemies.find(e=>e.alive);
    if(anyEnemy) setActiveEnemy(combat.enemies.indexOf(anyEnemy));
    const bdmg = Math.ceil(status.player.burnStacks * burnDmgPerStack('enemy', status.player.burnSourcePower||0));
    if(bdmg>0){ applyEffectDamage('enemy','player', bdmg, '🔥 Burn'); if(combat.over) return; }
  }

  // Player frost tick
  if(status.player.frostStacks>0 && !status.player.frozen){
    const frostPer = enemyHasPassive('ice_permafrost_core') ? 3 : 1;
    const fdmg = Math.floor(status.player.frostStacks) * frostPer;
    if(fdmg>0){ applyEffectDamage('enemy','player', fdmg, `❄️ Frost (×${status.player.frostStacks.toFixed(1)})`); if(combat.over) return; }
  }
  // Frost decay: 1 stack per round regardless of frozen state
  if(status.player.frostStacks>0){
    status.player.frostStacks = Math.max(0, status.player.frostStacks - 1);
    if(status.player.frozen && status.player.frostStacks <= 0){
      status.player.frozen = false;
      log(`🧊 You thaw out.`, 'status');
    }
  }

  // Restore target reference
  if(!combat.enemies[combat.targetIdx]||!combat.enemies[combat.targetIdx].alive)
    combat.targetIdx=firstAliveIdx();
  setActiveEnemy(combat.targetIdx);

  // ── Zone passive tick ──
  applyZoneTick();
  if(combat.over) return;

  // Summon auto-attacks
  resolveSummonAttacks();
  if(combat.over) return;

  // Player stunned: skip planning, all enemies act
  if(status.player.stunned>0){
    status.player.stunned--;
    log(`${playerEmoji} You cannot act this turn!`,'status');
    renderStatusTags();
    setPlayerTurnUI(false);
    _tickPlayerCDs(); // stun = lost turn, still tick CDs
    let delay=400;
    combat.enemies.forEach((e,i)=>{
      if(!e.alive) return;
      setTimeout(()=>{ if(combat.over) return; setActiveEnemy(i); executeOneEnemyAction(i); }, delay);
      delay+=300;
    });
    setTimeout(startRound, delay+200);
    return;
  }

  // ── Air: Wind Wall delayed damage fires at round start ──
  if(playerElement==='Air' && (status.player.windWallPending||0) > 0 && !combat.over){
    const wpDmg = status.player.windWallPending;
    status.player.windWallPending = 0;
    const anyEnemy = combat.enemies.find(e=>e.alive);
    if(anyEnemy) setActiveEnemy(combat.enemies.indexOf(anyEnemy));
    applyEffectDamage('enemy','player', wpDmg, '🌬️ Wind Wall — delayed damage arrives');
    if(combat.over) return;
    setActiveEnemy(combat.targetIdx);
  }

  combat.turnInBattle++;
  combat.actionQueue=[];
  combat._aoPriorityShift=0;
  combat.actionsLeft=actionsPerTurnFor('player') + staffExtraActions();
  // ── Air: Slipstream talent — bonus action every N turns ──
  if(playerElement==='Air' && player._slipstreamInterval && combat.turnInBattle % player._slipstreamInterval === 0){
    combat.actionsLeft++;
    log(`💨 Slipstream: +1 bonus action! (turn ${combat.turnInBattle})`, 'status');
  }
  // ── Air: Sleeper Gust bonus actions ──
  if(playerElement==='Air' && (status.player.nextTurnBonusActions||0) > 0){
    const bonus = status.player.nextTurnBonusActions;
    combat.actionsLeft += bonus;
    log(`💨 +${bonus} bonus action${bonus>1?'s':''} from Sleeper Gust!`, 'status');
    status.player.nextTurnBonusActions = 0;
  }
  // ── Duo: Thermal Draft (Air+Fire) — Momentum from total enemy Burn ──
  if(hasPassive('duo_thermal_draft') && playerElement==='Air'){
    const totalBurn = combat.enemies.reduce((s,e)=>s+(e.alive?(e.status.burnStacks||0):0),0);
    const momGain = Math.round(totalBurn * 0.15);
    if(momGain > 0){ addMomentumStacks(momGain); log(`🔥💨 Thermal Draft: +${momGain} Momentum (${totalBurn} Burn).`,'status'); }
  }
  // ── Air: Tailwind Carry bonus action ──
  if(playerElement==='Air' && combat._tailwindBonusNextTurn){
    combat._tailwindBonusNextTurn = false;
    combat.actionsLeft++;
    combat._tailwindBonusActionPriority = combat._tailwindBonusPriority || 1;
    const _tcPri = combat._tailwindBonusActionPriority;
    log(`🌬️ Tailwind Carry: +1 action (first queued spell gets priority ${_tcPri > 0 ? '+' : ''}${_tcPri}).`, 'status');
  }
  if((status.player.nextTurnActionPenalty||0) > 0){
    const penalty = status.player.nextTurnActionPenalty;
    combat.actionsLeft = Math.max(0, combat.actionsLeft - penalty);
    log(`🧊 Freeze! −${penalty} action${penalty>1?'s':''} this turn.`, 'status');
    status.player.nextTurnActionPenalty = 0;
  }
  combat.plasmaChargeReserved = 0; // reset reserved charge each new round

  // ── Plasma: round-start charge management ──
  if(playerElement === 'Plasma'){
    // Stall regain
    if(status.player.stallActive){
      status.player.stallActive = false;
      const regain = status.player.stallCharge || 0;
      status.player.stallCharge = 0;
      status.player.plasmaCharge = (status.player.plasmaCharge||0) + regain;
      log(`🫧 Stall ends — regained ${regain} Charge (${status.player.plasmaCharge} total)`, 'status');
    }
    // Borrowed Power penalty
    if(status.player.borrowedCharge > 0){
      const penalty = status.player.borrowedCharge * 50;
      status.player.borrowedCharge = 0;
      applyEffectDamage('enemy','player', penalty, '⏳ Borrowed Power debt');
      if(combat.over) return;
    }
    // Stabilized Core: +3 charge per turn start — only if Plasma book is active
    if(hasPassive('plasma_stabilized_core')){
      const _pIdx = plasmaBookIdx();
      if(_pIdx >= 0 && player.activeBookIdx === _pIdx){
        status.player.plasmaCharge = (status.player.plasmaCharge||0) + 3;
        log(`🔋 Stabilized Core: +3 Charge → ${status.player.plasmaCharge}`, 'status');
      }
    }
    // Overcharge check: >= 20 at turn start
    combat.plasmaOvercharged = (status.player.plasmaCharge||0) >= 20;
    if(combat.plasmaOvercharged) log('✦ OVERCHARGE! Plasma abilities 1.5× this turn.', 'status');
    // (Plasma Shield reduction persists the whole battle — only reset in loadBattle)
    // Energy Feedback: power bonus from current charge
    if(hasPassive('plasma_energy_feedback')){
      // This is applied dynamically in attackPowerFor — just log it
      log(`⚡ Energy Feedback: +${status.player.plasmaCharge} Power from Charge`, 'status');
    }
    updateChargeUI();
  }
  // ── Book onTurnStart hook (e.g. Verdant Codex regen) ──
  const _abTurn = activeBook();
  if (_abTurn && _abTurn.catalogueId && typeof SPELLBOOK_CATALOGUE !== 'undefined') {
    const _abCat = SPELLBOOK_CATALOGUE[_abTurn.catalogueId];
    if (_abCat && _abCat.onTurnStart) {
      try { _abCat.onTurnStart(_abTurn.upgradeLevel || 0); } catch(e) {}
      if (combat.over) return;
    }
  }
  combat._echoReady = true;  // reset echo for this turn

  // Pre-build enemy queues now so intents are visible during player planning
  resetTurnChoices();
  combat.prebuiltEnemyQueues = combat.enemies.map((e, i) => {
    if (!e.alive) return [];
    if (takeHexedTurn(e)) { e.intentQueue = []; return []; }
    let actions = actionsPerTurnFor('enemy') + (e.bonusActions||0);
    const penalty = e.status.nextTurnActionPenalty || 0;
    if (penalty > 0) {
      actions = Math.max(0, actions - penalty);
      e.status.nextTurnActionPenalty = 0;
      log(`🧊 ${e.name} frozen! −${penalty} action${penalty>1?'s':''} this turn.`, 'status');
    }
    const queue = buildEnemyQueueFor(i, actions);
    // This turn is now planned without abilities, so it uses up one turn of Silence
    e._silencedNow = (e._silenced || 0) > 0;
    if (e._silencedNow) e._silenced--;
    return queue;
  });
  renderEnemyCards();
  renderQueue();
  updateActionUI();
  setPlayerTurnUI(true);
  battleRoundBanner();
}

// ── Air: extra priority added to each queued action ─────────────────────────
function _airQueuePriorityBonus(){
  if(playerElement !== 'Air') return 0;
  let bonus = 0;
  // Prevailing Wind: permanent +1 or -1 for all actions
  if(hasPassive('air_prevailing_wind')) bonus += (player._prevailingWindPriority || 0);
  // Tailwind Carry: first queued action next turn gets the pre-loaded priority
  if(combat._tailwindBonusActionPriority != null){
    bonus += combat._tailwindBonusActionPriority;
    combat._tailwindBonusActionPriority = null;
  }
  // Windfall Seed (Air+Nature duo): +1 priority while any Momentum Seed is germinating
  if((status.player.seeds||[]).some(s => s.type === 'momentum')) bonus += 1;
  return bonus;
}

// ===============================
// QUEUE-BASED SIMULTANEOUS SYSTEM
// ===============================
function queueAction(label, fn, opts){
  if(!combat.playerTurn||combat.over) return;
  const isFree = opts && opts.isFree;
  if(!isFree){
    const nonFreeCount = (combat.actionQueue||[]).filter(a=>!a.isFree).length;
    if(nonFreeCount >= combat.actionsLeft) return;
  }
  // Immediate effect at queue time (e.g. Storm Rush +3 actions)
  if(opts && opts.onQueue) opts.onQueue();
  const snapTarget = combat.targetIdx;
  const laterShift = (opts && opts.laterShift) || 0;
  const tailwindPriority = combat._tailwindBonusActionPriority;   // used up by the first action queued
  combat._queueSeq = (combat._queueSeq || 0) + 1;
  combat.actionQueue.push({label, fn, targetIdx:snapTarget, isPlasma:false, isFree:!!isFree,
    stormRushAction:    !!(opts && opts.stormRushAction),
    stormRushDependent: !!(opts && opts.stormRushDependent),
    undoOnQueue:        (opts && opts.undoOnQueue) || null,
    isSpellAction:      !!(opts && opts.isSpellAction),
    bookCatalogueId:    (opts && opts.bookCatalogueId) || null,
    spellObj:           (opts && opts.spellObj) || null,
    hintFn:             (opts && opts.hintFn) || null,
    priority:           ((opts && opts.priority) || 0) + (combat._aoPriorityShift || 0) + _airQueuePriorityBonus(),
    laterShift,
    tailwindPriority:   playerElement === 'Air' ? tailwindPriority : null,
    isBloodCast:        !!(opts && opts.isBloodCast),
    queueSeq:           combat._queueSeq,
  });
  // Wind Surge: the shift starts with the next action queued, not this one
  combat._aoPriorityShift = (combat._aoPriorityShift || 0) + laterShift;
  renderQueue();
  updateActionUI();
  renderSpellButtons();
}

// Plasma abilities: bypass action cap, only gate by charge reserved
function queuePlasmaAction(label, fn, chargeToReserve, spellId){
  if(!combat.playerTurn||combat.over) return;
  const avail = (status.player.plasmaCharge||0) - (combat.plasmaChargeReserved||0);
  if(chargeToReserve > 0 && avail < chargeToReserve) return;
  const snapTarget = combat.targetIdx;
  combat.plasmaChargeReserved = (combat.plasmaChargeReserved||0) + (chargeToReserve||0);
  combat.actionQueue.push({label, fn, targetIdx:snapTarget, isPlasma:true, chargeReserved: chargeToReserve||0, spellId: spellId||null});
  renderQueue();
  updateActionUI();
  renderSpellButtons();
}

// Total shift from queued spells that change the priority of what follows (Wind Surge)
function _queuedLaterShift(){
  return (combat.actionQueue||[]).reduce((sum, a) => sum + (a.laterShift||0), 0);
}

// Unqueueing such a spell takes its shift back from everything queued after it
function _undoLaterShift(removed){
  if(!removed || !removed.laterShift) return;
  combat._aoPriorityShift = (combat._aoPriorityShift||0) - removed.laterShift;
  combat.actionQueue.forEach(a => {
    if((a.queueSeq||0) > removed.queueSeq) a.priority = (a.priority||0) - removed.laterShift;
  });
}

// Unqueueing the action that took the Tailwind Carry priority gives it to the next one queued
function _returnTailwind(removed){
  if(removed && removed.tailwindPriority != null) combat._tailwindBonusActionPriority = removed.tailwindPriority;
}

// Gives back everything an action used up when it was queued
function _undoQueued(a){
  if(!a) return;
  if(a.undoCD) a.undoCD();
  if(a.undoOnQueue) a.undoOnQueue();
  _undoLaterShift(a);
  _returnTailwind(a);
}

function removeFromQueue(idx){
  if(!combat.playerTurn||combat.over) return;
  const a = combat.actionQueue[idx];
  _undoQueued(a);
  // Refund reserved Plasma charge
  if(a && a.isPlasma && a.chargeReserved > 0){
    combat.plasmaChargeReserved = Math.max(0, (combat.plasmaChargeReserved||0) - a.chargeReserved);
    updateChargeUI();
  }
  combat.actionQueue.splice(idx,1);
  // Storm Rush removed — cascade-remove any spells that were only queueable due to its CD preview
  if(a && a.stormRushAction){
    for(let i = combat.actionQueue.length-1; i >= 0; i--){
      if(combat.actionQueue[i].stormRushDependent){
        _undoQueued(combat.actionQueue[i]);
        combat.actionQueue.splice(i,1);
      }
    }
    // Its extra actions are gone as well: take back the last ones queued that no longer fit
    for(let i = combat.actionQueue.length-1; i >= 0; i--){
      if(combat.actionQueue.filter(x=>!x.isFree && !x.isPlasma).length <= combat.actionsLeft) break;
      const extra = combat.actionQueue[i];
      if(extra.isFree || extra.isPlasma) continue;
      _undoQueued(extra);
      combat.actionQueue.splice(i,1);
    }
  }
  renderQueue();
  updateActionUI();
  renderSpellButtons();
}

function renderQueue(){
  const slots=document.getElementById("queue-slots");
  const endBtn=document.getElementById("end-turn-btn");
  if(!slots) return;

  // ── Render played cards in #played-card-row ──────────────────────────────
  {
    const playedRow = document.getElementById('played-card-row');
    slots.innerHTML = '';
    if(playedRow) {
      playedRow.innerHTML = '';
      // ── Build interleaved preview (same logic as commitEndTurn) ────────────
      const _previewFlat = (() => {
        const all = combat.actionQueue;
        const twice = bindBloodCast(all);
        const pq = all.filter(a => !a.isBloodCast);   // not an action of its own, so it changes no order
        const withBloodCast = flat => {
          const bi = all.findIndex(a => a.isBloodCast);
          if (bi < 0) return flat;
          const at = twice ? flat.findIndex(x => x.action === twice) : 0;
          return [...flat.slice(0, at), { isPlayer:true, action:all[bi], qIdx:bi, eab:0 }, ...flat.slice(at)];
        };
        const eq = combat.prebuiltEnemyQueues;
        if (!eq || pq.length === 0 && !eq.some(q => q && q.length)) {
          return withBloodCast(pq.map(a => ({ isPlayer:true, action:a, qIdx:all.indexOf(a), eab:0 })));
        }
        const participants = [];
        if (pq.length > 0) participants.push({ id:'player', queue:pq });
        combat.enemies.forEach((e, i) => {
          if (!e.alive) return;
          const q = (eq[i] || []);
          if (q.length > 0) participants.push({ id:'enemy_'+i, idx:i, queue:q });
        });
        participants.sort((a, b) => {
          if (b.queue.length !== a.queue.length) return b.queue.length - a.queue.length;
          if (a.id==='player') return -1;
          if (b.id==='player') return 1;
          return 0;
        });
        const flat = [];
        const maxLen = Math.max(...participants.map(p => p.queue.length), 0);
        for (let slot = 0; slot < maxLen; slot++) {
          participants.forEach(p => {
            if (slot < p.queue.length)
              flat.push({ isPlayer: p.id==='player', p, action: p.queue[slot], qIdx: p.id==='player' ? all.indexOf(p.queue[slot]) : slot, eab:0 });
          });
        }
        flat.forEach((e, i) => { e._nat = i; });
        flat.sort((a, b) => {
          const pa = (a.action && a.action.priority) || 0;
          const pb = (b.action && b.action.priority) || 0;
          if (pb !== pa) return pb - pa;
          return a._nat - b._nat;
        });
        flat.forEach((entry, i) => {
          if (entry.isPlayer)
            entry.eab = flat.slice(0, i).filter(e => !e.isPlayer).length;
        });
        return withBloodCast(flat);
      })();

      let _dragSrcQIdx = null;
      let _order = 0;
      _previewFlat.forEach(entry => {
        const { isPlayer, action, qIdx } = entry;
        const pc = turnCard(isPlayer, action, isPlayer ? null : combat.enemies[entry.p.idx], ++_order, false);

        if (isPlayer) {
          pc.draggable = true;
          pc.title = 'Drag to reorder · Click to unqueue';
          pc.onclick = () => removeFromQueue(qIdx);
          pc.addEventListener('dragstart', e => {
            _dragSrcQIdx = qIdx;
            pc.style.opacity = '0.5';
            e.dataTransfer.effectAllowed = 'move';
          });
          pc.addEventListener('dragend', () => { pc.style.opacity = ''; });
          pc.addEventListener('dragover', e => { e.preventDefault(); pc.classList.add('drag-over'); e.dataTransfer.dropEffect = 'move'; });
          pc.addEventListener('dragleave', () => pc.classList.remove('drag-over'));
          pc.addEventListener('drop', e => {
            e.preventDefault(); pc.classList.remove('drag-over');
            if (_dragSrcQIdx === null || _dragSrcQIdx === qIdx) return;
            const moved = combat.actionQueue.splice(_dragSrcQIdx, 1)[0];
            combat.actionQueue.splice(qIdx, 0, moved);
            _dragSrcQIdx = null;
            renderQueue(); renderSpellButtons();
          });
        }

        playedRow.appendChild(pc);
      });
      // Drop zone on card-hand-area to drag a played card back to hand (unqueue)
      const handArea = document.getElementById('card-hand-area');
      if(handArea) {
        handArea.ondragover = e => { e.preventDefault(); e.dataTransfer.dropEffect = 'move'; };
        handArea.ondrop = e => {
          e.preventDefault();
          if(_dragSrcQIdx !== null) { removeFromQueue(_dragSrcQIdx); _dragSrcQIdx = null; }
        };
      }
    }
    if(typeof renderEnemyCards === 'function') renderEnemyCards();
    renderBattleTip();
    // Sync the arena end-turn panel (deck mode)
    if(typeof _renderArenaEndTurn === 'function') _renderArenaEndTurn(combat.playerTurn && !combat.over);
    // Keep the hidden #end-turn-btn in sync (other code reads its state)
    if(endBtn){
      const hasActions = combat.actionQueue && combat.actionQueue.length > 0;
      endBtn.disabled = !combat.playerTurn || combat.over;
      endBtn.className = hasActions ? 'end-turn-btn ready' : 'end-turn-btn';
    }
    return;
  }

  // ── Spellbook mode: classic queue list ──────────────────────────────────
  slots.innerHTML="";
  if(!combat.actionQueue||combat.actionQueue.length===0){
    slots.innerHTML='<span class="queue-empty">No actions queued — select actions below</span>';
  } else {
    combat.actionQueue.forEach((a,i)=>{
      const s=document.createElement("div"); s.className="queue-slot";
      const tname = combat.enemies[a.targetIdx]?` → ${combat.enemies[a.targetIdx].name}`:'';
      const dmgHint = a.hintFn ? a.hintFn() : '';
      s.innerHTML=`${a.label}${tname}${dmgHint?`<div style="font-size:.63rem;color:#8aaa88;opacity:.85;margin-top:1px;">${dmgHint}</div>`:''} <span class="qs-x">✕</span>`;
      s.onclick=()=>removeFromQueue(i);
      slots.appendChild(s);
    });
  }
  if(typeof renderEnemyCards === 'function') renderEnemyCards();
  if(endBtn){
    const hasActions=combat.actionQueue&&combat.actionQueue.length>0;
    endBtn.disabled=!combat.playerTurn||combat.over;
    endBtn.className=hasActions?'end-turn-btn ready':'end-turn-btn';
    const totalQ = combat.actionQueue.length;
    endBtn.textContent=hasActions
      ?`⚔ End Turn — Resolve ${totalQ} Action${totalQ>1?'s':''}`
      :'⚔ End Turn';
  }
}

function updateActionUI(){
  const el=document.getElementById("turn-indicator");
  const slotsTxt=document.getElementById("queue-slots-left");
  if(!el) return;
  if(combat.playerTurn){
    const queued=(combat.actionQueue||[]).filter(a=>!a.isFree && !a.isPlasma).length;
    const total=combat.actionsLeft||0;
    const alive=aliveEnemies();
    const tgt=combat.enemies[combat.targetIdx];
    el.textContent=`Planning — Target: ${tgt?tgt.name:'?'} (${alive.length} alive)`;
    if(slotsTxt) slotsTxt.textContent=`(${queued}/${total} queued)`;
  } else {
    el.textContent=`Resolving...`;
    if(slotsTxt) slotsTxt.textContent='';
  }
}

// Player hits End Turn — build all enemy queues then resolve
function queueSwitchBook(bookIdx) {
  if (!combat.playerTurn || combat.over) return;
  const book = player.spellbooks[bookIdx];
  if (!book || bookIdx === player.activeBookIdx) return;

  // Check freeSwitch on target book
  const targetCat = (book.catalogueId && typeof SPELLBOOK_CATALOGUE !== 'undefined')
    ? SPELLBOOK_CATALOGUE[book.catalogueId] : null;
  const isFreeSwitch = !!(targetCat && targetCat.freeSwitch);

  // Check stickySwitch on current book (costs extra action to leave)
  const curBook = activeBook();
  const curCat = (curBook && curBook.catalogueId && typeof SPELLBOOK_CATALOGUE !== 'undefined')
    ? SPELLBOOK_CATALOGUE[curBook.catalogueId] : null;
  const isSticky = !!(curCat && curCat.stickySwitch);

  const nonFreeCount = (combat.actionQueue||[]).filter(a=>!a.isFree).length;
  if (!isFreeSwitch) {
    const needed = isSticky ? 2 : 1;
    if (nonFreeCount + needed > (combat.actionsLeft||0)) return;
  }

  const prevIdx = player.activeBookIdx;

  // Immediately switch the display so the player can see the target book's spells
  switchBook(bookIdx);
  renderSpellButtons();
  updateActionUI();

  queueAction('📖 ' + book.name, () => {
    if (player.activeBookIdx !== bookIdx) switchBook(bookIdx);
    renderSpellButtons();
    updateActionUI();
  }, {
    isFree: isFreeSwitch,
    undoOnQueue: () => {
      switchBook(prevIdx);
      renderSpellButtons();
      updateActionUI();
    }
  });

  // Sticky: consume an extra action slot when leaving the Tome of Time
  if (isSticky && !isFreeSwitch) {
    queueAction('⏳ Time Toll', () => {
      log('⏳ Tome of Time: extra action spent leaving the book.', 'status');
    }, {});
  }
}

function commitEndTurn(){
  if(!combat.playerTurn||combat.over) return;
  setPlayerTurnUI(false);

  // Split player queue: non-Plasma first, Plasma last
  const allPlayerActions = commitBloodCast([...combat.actionQueue]);
  combat.actionQueue = [];
  renderQueue();

  const normalPlayerActions = allPlayerActions.filter(a => !a.isPlasma);
  const plasmaPlayerActions = allPlayerActions.filter(a => a.isPlasma);
  combat._playerActionsTotal      = normalPlayerActions.length;
  combat._playerActionIdx         = 0;
  combat._queueAbsPrioritySum     = 0;
  combat._turnTotalAbsPrioritySum = normalPlayerActions.reduce((s, a) => s + Math.abs(a.priority || 0), 0);

  // Use pre-built enemy queues (built at round start so intents were visible during planning)
  const allEnemyQueues = combat.prebuiltEnemyQueues ||
    combat.enemies.map((e,i) => e.alive ? buildEnemyQueueFor(i, actionsPerTurnFor('enemy') + (e.bonusActions||0)) : []);
  combat.prebuiltEnemyQueues = null;

  // Show enemy intents before resolution
  renderEnemyCards();

  // Priority sort among non-Plasma participants
  const participants = [];
  if(normalPlayerActions.length > 0)
    participants.push({ id:'player', queue:normalPlayerActions, hp:player.hp, power:player.attackPower });
  combat.enemies.forEach((e,i) => {
    if(!e.alive) return;
    participants.push({ id:'enemy_'+i, idx:i, queue:allEnemyQueues[i]||[], hp:e.hp, power:e.statPow||0 });
  });

  participants.sort((a,b) => {
    if(b.queue.length !== a.queue.length) return b.queue.length - a.queue.length;
    // Equal queue length: player always goes first
    if(a.id==='player') return -1;
    if(b.id==='player') return 1;
    return 0;
  });

  // Log initiative order
  const names = participants.map(p => {
    const name = p.id==='player' ? playerName : combat.enemies[p.idx].name;
    return (p.id==='player'?'🟢':'🔴') + name + '(' + p.queue.length + ')';
  });
  if(plasmaPlayerActions.length > 0) names.push('🔮Plasma('+plasmaPlayerActions.length+')');
  log('Initiative: ' + names.join(' → '), 'system');

  // Weave non-Plasma into flat interleaved list
  const flatActions = [];
  const maxLen = Math.max(...participants.map(p=>p.queue.length), 0);
  for(let slot=0; slot<maxLen; slot++){
    participants.forEach(p => {
      if(slot < p.queue.length) flatActions.push({p, action:p.queue[slot]});
    });
  }

  // Priority sort: stable sort by priority descending, preserving round-robin tiebreak
  flatActions.forEach((entry, i) => { entry._nat = i; });
  flatActions.sort((a, b) => {
    const pa = (a.action && a.action.priority) || 0;
    const pb = (b.action && b.action.priority) || 0;
    if (pb !== pa) return pb - pa;
    return a._nat - b._nat;
  });
  // Compute EAB (enemy actions before) for each player action
  flatActions.forEach((entry, i) => {
    if (entry.p.id === 'player') {
      entry.enemyActionsBefore = flatActions.slice(0, i).filter(e => e.p.id !== 'player').length;
    }
  });
  // Tailwind Carry: track if all player actions resolved first (EAB=0)
  combat._tailwindAllFirst = flatActions.some(e => e.p.id === 'player');
  flatActions.forEach(e => {
    if(e.p.id === 'player' && (e.enemyActionsBefore||0) > 0) combat._tailwindAllFirst = false;
  });

  // Plasma actions go at the very end
  plasmaPlayerActions.forEach(a => {
    flatActions.push({p:{id:'player'}, action:a, isPlasmaFinal:true});
  });

  // Afterburn: burn ticks before actions resolve
  if(combat._afterburnActive) _tickAfterburn('before');

  combat._gen = (combat._gen||0) + 1;
  showTurnOrder(flatActions);
  resolveFlat(flatActions, 0, combat._gen);
}

function _tickAfterburn(phase){
  combat.enemies.forEach((e, i) => {
    if(!e.alive || !(e.status.burnStacks > 0)) return;
    setActiveEnemy(i);
    const bdmg = Math.ceil(e.status.burnStacks * burnDmgPerStack('player', effectPowerFor('player','enemy')));
    if(bdmg > 0) applyEffectDamage('player','enemy', bdmg, `🔥💨 Afterburn (${phase})`);
  });
  if(!combat.over) setActiveEnemy(combat.targetIdx);
}

function resolveFlat(flatActions, idx, chainGen){
  // Stale chain guard: abort if a newer chain has started (e.g. post-revive)
  if(combat._gen !== chainGen) return;
  if(idx >= flatActions.length){
    // Afterburn: burn ticks after all actions resolve
    if(!combat.over && combat._afterburnActive){
      _tickAfterburn('after');
      combat._afterburnActive = false;
    }
    // Tailwind Carry: all player actions went first → bonus action next turn
    if(!combat.over && hasPassive('air_tailwind_carry') && playerElement==='Air' && combat._tailwindAllFirst){
      const _tcChoice = player._tailwindCarryChoice || 'fast';
      combat._tailwindBonusPriority = _tcChoice === 'slow' ? -1 : 1;
      combat._tailwindBonusNextTurn = true;
      log('🌬️ Tailwind Carry! Bonus action next turn (priority ' + (combat._tailwindBonusPriority > 0 ? '+' : '') + combat._tailwindBonusPriority + ').', 'status');
    }
    // All actions done — now check deferred death
    if(player.hp <= 0 && !combat.over){
      endBattle(false);   // an extra life lets the battle go on
    }
    if(combat.over) return;
    settleTurnChoices();
    _tickPlayerCDs(); // round fully resolved — tick CDs now
    if(!combat.enemies[combat.targetIdx]||!combat.enemies[combat.targetIdx].alive)
      combat.targetIdx=firstAliveIdx();
    setActiveEnemy(combat.targetIdx);
    setTimeout(startRound, 650);
    return;
  }

  const {p, action, isPlasmaFinal} = flatActions[idx];
  stepTurnOrder(idx);
  if(p.id === 'player' || (combat.enemies[p.idx] && combat.enemies[p.idx].alive && !(combat.enemies[p.idx].status.stunned > 0)))
    battleFxLunge(p.id === 'player' ? 'player' : 'enemy', p.idx || 0);
  const next = ()=>{ if(!combat.over) setTimeout(()=>resolveFlat(flatActions, idx+1, chainGen), 320); };

  if(p.id === 'player'){
    const snapTgt = action.targetIdx != null ? action.targetIdx : combat.targetIdx;
    combat.targetIdx = snapTgt;
    setActiveEnemy(snapTgt);
    combat._playerActionIdx = (combat._playerActionIdx || 0) + 1;
    combat.currentQueuePosition = flatActions[idx].enemyActionsBefore != null ? flatActions[idx].enemyActionsBefore : 0;
    // Vortex Strike: consecutive player actions, first in each run
    const _prevWasPlayer = idx > 0 && flatActions[idx - 1].p.id === 'player';
    if(!_prevWasPlayer) combat._vortexUsedThisSequence = false;
    combat._vortexStrikeActive = hasPassive('air_vortex_strike') && playerElement==='Air' && _prevWasPlayer && !combat._vortexUsedThisSequence;
    if(combat._vortexStrikeActive){ combat._vortexUsedThisSequence = true; log('🌀 Vortex Strike! +50% damage.', 'status'); }
    combat._castTwice = !!action.castTwice;
    clearStoppedHits();
    action.fn();
    combat._castTwice = false;
    clearStoppedHits();
    combat.currentQueuePosition = 0;
    combat._vortexStrikeActive = false;
    combat._queueAbsPrioritySum = (combat._queueAbsPrioritySum || 0) + Math.abs(action.priority || 0);
    // Headwind: bonus hit when acting first (EAB=0)
    if(!combat.over && playerElement==='Air' && hasPassive('air_headwind') &&
       (flatActions[idx].enemyActionsBefore||0) === 0 && !isPlasmaFinal){
      const _hwDmg = Math.round(10 + attackPowerFor('player','enemy') * 0.5);
      applyDirectDamage('player','enemy', _hwDmg, '💨 Headwind');
    }
    // Turbulence: momentum from enemy actions before
    if(!combat.over && playerElement==='Air' && hasPassive('air_turbulence') && !isPlasmaFinal){
      const _turbGain = Math.min(2, flatActions[idx].enemyActionsBefore||0) * 2;
      if(_turbGain > 0) addMomentumStacks(_turbGain);
    }
    if(!combat.over && action.isSpellAction) _applyBookSpellEffect(action);
    settleCounters();
    updateHPBars(); renderStatusTags();
    if(!isPlasmaFinal && player.hp <= 0 && !combat.over){
      log('💀 You dropped to 0 HP — Plasma heals may save you!', 'status');
    }
    next();
  } else {
    const eIdx = p.idx;
    if(!combat.enemies[eIdx]||!combat.enemies[eIdx].alive){ next(); return; }
    setActiveEnemy(eIdx);
    // Remove the fired intent from the queue so remaining ones stay visible
    const enemy = combat.enemies[eIdx];
    if(enemy.intentQueue && enemy.intentQueue.length > 0) enemy.intentQueue.shift();
    if(enemy.status.stunned > 0){
      enemy.status.stunned--;
      log(enemy.emoji + ' ' + enemy.name + ' is stunned!', 'status');
      renderStatusTags();
    } else {
      combat._leaderActionMult = _leaderQueueMult(flatActions, idx);
      clearStoppedHits();
      action.fn();
      combat._leaderActionMult = 1;
      settleCounters();
      updateHPBars(); renderStatusTags();
    }
    renderEnemyCards();
    next();
  }
}

const GYM_DEFAULT_ENRAGE_MULT = 1.25;   // bosses without their own phase 2 damage

// Vortex Strike and Backdraft for the Air leader, by where the action sits in the turn order
function _leaderQueueMult(flatActions, idx){
  if(!isLeaderOf('Air')) return 1;
  let mult = 1;
  const who = flatActions[idx].p.id;
  const follows = i => i > 0 && flatActions[i-1].p.id === who;
  if(leaderHasPassive('air_vortex_strike') && follows(idx) && !follows(idx-1)){
    mult *= 1.5;
    log('🌀 Vortex Strike! +50% damage.', 'status');
  }
  if(leaderHasPassive('air_backdraft')){
    const before = flatActions.slice(0, idx).filter(a => a.p.id === 'player').length;
    mult *= 1 + Math.min(2, before) * 0.15;
  }
  return mult;
}

// Returns true if this intent should be hidden by the Hidden Intentions mist modifier
function _intentHidden(){
  const tier = getMistTier('hidden_intentions');
  if(!tier) return false;
  const chance = [0.25, 0.50, 0.75, 1.00][tier - 1];
  return Math.random() < chance;
}

function _liveAttackHint(idx, baseDmg, el){
  if(player._mistBlindDamage) return '';
  const e = combat.enemies[idx];
  if(!e || !e.alive) return '';
  const es = e.status || {};
  const ps = status.player || {};
  // Read AP with this enemy as active so attackPowerFor uses its status
  const prevIdx = combat.activeEnemyIdx;
  combat.activeEnemyIdx = idx;
  const ap = attackPowerFor('enemy', 'player');
  combat.activeEnemyIdx = prevIdx;
  let dmg = Math.max(0, Math.round(baseDmg + ap));
  // Zone bonus
  if(combat.activeZoneElement && dmg > 0 && primaryElement(e.element||'') === combat.activeZoneElement){
    dmg = Math.round(dmg * 1.20);
  }
  // Enemy shock reduces their outgoing damage
  const shockStacks = es.shockStacks || 0;
  if(shockStacks > 0 && dmg > 0){
    dmg = Math.max(0, Math.round(dmg * (1 - shockReductionFor('enemy', shockStacks))));
  }
  // Player block absorbs
  const block = ps.block || 0;
  const afterBlock = Math.max(0, dmg - block);
  const procs = {
    Fire:'· +3 🔥 Burn', Ice:'· +2 ❄️ Frost', Water:'· +1 🫧 Foam',
    Earth:'· cracks Armor', Lightning:'· +⚡ Shock', Nature:'· +1 🌿 Root',
  };
  let hint = `~${afterBlock} dmg`;
  if(block > 0 && afterBlock !== dmg) hint += ` (${dmg}−${block} blk)`;
  if(shockStacks > 0) hint += ` [⚡×${shockStacks} reduces]`;
  if(procs[el]) hint += ' ' + procs[el];
  return hint.trim();
}

function buildEnemyQueueFor(idx, count){
  const e=combat.enemies[idx];
  const q=[];

  // Clear previous intent
  e.intentQueue = [];
  e._plan = null;

  // Target dummy: never attacks, just stands still
  if(e.isTargetDummy){
    for(let j=0;j<count;j++){
      q.push({label:'Stand Still', intentIdx:j, fn:()=>{ log('🎯 '+e.name+' stands still.','enemy'); }});
      e.intentQueue.push({label:'Stand Still', hidden:false});
    }
    return q;
  }

  // A Hex, a Barrier or another battle move takes one action
  const choice = pickEnemyChoice(e, count);
  if(choice) count--;

  const cdPenalty=enemyCooldownPenaltyFor(idx);
  let cd=e.basicCD;
  for(let j=0;j<count;j++){
    if(cd<=0){
      const snapIdx=idx;

      // Try to use an item first (one-time consumable, fires on conditions)
      const item = pickEnemyItem(e);
      if(item){
        e.items = e.items.filter(it=>it.id!==item.id);
        const snapItem = item;
        const snapHint = snapItem.id==='enemy_healing_draught'?'Heals 20% max HP':'+15 Block';
        const intentEntry = {label:snapItem.emoji+' '+snapItem.name, hidden:false, hint:snapHint};
        e.intentQueue.push(intentEntry);
        q.push({label:snapItem.emoji+' '+snapItem.name, intentIdx:e.intentQueue.length-1, _intentEntry:intentEntry, fn:()=>{
          if(combat.over||!combat.enemies[snapIdx].alive) return;
          snapItem.fn(snapIdx);
          updateHPBars(); renderStatusTags(); updateStatsUI();
        }});
        cd=cdPenalty;
        continue;
      }

      const isGymEnemy = !!combat.enemies[idx].isGym;
      if(isGymEnemy){
        const gymE = combat.enemies[idx];
        if(!gymE.gymPhase2 && gymE.hp <= gymE.enemyMaxHP * 0.5){
          gymE.gymPhase2 = true;
          gymE.enemyDmg = Math.round(gymE.enemyDmg * (gymE.gymEnrageMult || GYM_DEFAULT_ENRAGE_MULT));
          scaleLeaderSpells(gymE);
          const intentEntry = {label:'💢 Enrage', hidden:false};
          e.intentQueue.push(intentEntry);
          q.push({label:'💢 Enrage', intentIdx:e.intentQueue.length-1, fn:()=>{
            log('💢 ' + gymE.name + ' ENRAGES! Damage surges!', 'enemy');
            gymE.hp = Math.min(gymE.enemyMaxHP, (gymE.hp||0)+40);
            wakePhase2Passive(gymE);
            renderEnemyCards();
          }});
          cd=1+cdPenalty;
          continue;
        }
        gymE.gymHitCounter = (gymE.gymHitCounter||0) + 1;
        const isCharge = gymE.gymChargeInterval && (gymE.gymHitCounter % gymE.gymChargeInterval === 0);
        const spell = (isCharge || e._silenced > 0) ? null : pickEnemyAbility(gymE, currentGymIdx, true, count-1-j);
        if(spell){
          spell.cd = spell.baseCd;
          const spellLabel = spell.emoji+' '+spell.name;
          const spellIntent = {label:spellLabel, hidden:_intentHidden(), id:spell.id,
            hintFn: spell.hintFn ? ()=>spell.hintFn() : null,
            hint: spell.hintFn ? null : (ENEMY_ABILITY_HINTS[spell.id]||'')};
          e.intentQueue.push(spellIntent);
          q.push({label:spellLabel, intentIdx:e.intentQueue.length-1, _intentEntry:spellIntent, fn:()=>{
            if(combat.over || !combat.enemies[snapIdx].alive) return;
            setActiveEnemy(snapIdx);
            spell.fn(snapIdx);
            updateHPBars(); renderStatusTags(); updateStatsUI();
          }});
          cd=cdPenalty;
          continue;
        }
        const chargeLabel = isCharge ? '⚡ Charge' : '⚔ Attack';
        const _gymEl = primaryElement(gymE.element||'');
        const _gymDmg = isCharge ? Math.round(gymE.enemyDmg * 2.5) : gymE.enemyDmg;
        const _snapGymDmg = _gymDmg; const _snapGymEl = _gymEl;
        const intentEntry = {label:chargeLabel, hidden:_intentHidden(), hintFn:()=>_liveAttackHint(snapIdx, _snapGymDmg, _snapGymEl)};
        e.intentQueue.push(intentEntry);
        q.push({label:chargeLabel, intentIdx:e.intentQueue.length-1, _intentEntry:intentEntry, fn:()=>{
          setActiveEnemy(snapIdx);
          const gem = combat.enemies[snapIdx];
          const dmg = isCharge ? Math.round(gem.enemyDmg * 2.5) : gem.enemyDmg;
          if(isCharge) log('💥 ' + gem.name + ' winds up a CHARGE ATTACK!', 'enemy');
          const gemEl = primaryElement(gem.element||'');
          performHit('enemy','player',{baseDamage:dmg, effects:enemyElementalEffects(gemEl), isBasic:true, isEnemyAttack:true, abilityElement:gemEl});
          if(!combat.over) applyEnemyElementalProc(gemEl, snapIdx);
        }});
      } else {
        // Try to use an ability this action (blocked if silenced)
        const ability = (e._silenced > 0) ? null : pickEnemyAbility(e, currentGymIdx, true, count-1-j);
        if(ability){
          ability.cd = ability.baseCd;
          const snapAbility = ability;
          const abilLabel = snapAbility.emoji+' '+snapAbility.name;
          const intentEntry = {label:abilLabel, hidden:_intentHidden(), id:snapAbility.id,
            hintFn: snapAbility.hintFn ? ()=>snapAbility.hintFn() : null,
            hint: snapAbility.hintFn ? null : (ENEMY_ABILITY_HINTS[snapAbility.id]||'')};
          e.intentQueue.push(intentEntry);
          q.push({label:abilLabel, intentIdx:e.intentQueue.length-1, _intentEntry:intentEntry, fn:()=>{
            if(combat.over) return;
            if(!combat.enemies[snapIdx].alive) return;
            setActiveEnemy(snapIdx);
            snapAbility.fn(snapIdx);
            updateHPBars(); renderStatusTags(); updateStatsUI();
          }});
        } else {
          // Basic attack — 1-turn CD so it can't fire twice in one turn
          const _el2 = primaryElement(e.element||'');
          const _snapDmg2 = e.enemyDmg; const _snapEl2 = _el2;
          const intentEntry = {label:'⚔ Attack', hidden:_intentHidden(), hintFn:()=>_liveAttackHint(snapIdx, _snapDmg2, _snapEl2)};
          e.intentQueue.push(intentEntry);
          q.push({label:'⚔ Attack', intentIdx:e.intentQueue.length-1, _intentEntry:intentEntry, fn:()=>{
            setActiveEnemy(snapIdx);
            const e2 = combat.enemies[snapIdx];
            const el = primaryElement(e2.element||'');
            performHit('enemy','player',{baseDamage:e2.enemyDmg, effects:enemyElementalEffects(el), isBasic:true, isEnemyAttack:true, abilityElement:el});
            if(e2.treantRoots && !combat.over) applyRoot('enemy','player',1); // Verdant Legion
            if(!combat.over) applyEnemyElementalProc(el, snapIdx);
            if(combat.activeZoneElement && !combat.over){
              const zfx = ZONE_EFFECTS[combat.activeZoneElement];
              if(zfx && !status.player.hitStopped) zfx.apply('player', snapIdx);
              updateHPBars(); renderStatusTags();
            }
          }});
          cd = 1 + cdPenalty; // basic attack puts itself on CD — second slot uses ability or waits
          continue;
        }
      }
      cd=cdPenalty;
    } else {
      // Basic attack on cooldown — try to use an ability instead of waiting
      const snapIdx=idx;
      const ability2 = (e._silenced > 0) ? null : pickEnemyAbility(e, currentGymIdx, false, count-1-j);
      if(ability2){
        ability2.cd = ability2.baseCd;
        const snapAbility2 = ability2;
        const abilLabel2 = snapAbility2.emoji+' '+snapAbility2.name;
        const intentEntry2 = {label:abilLabel2, hidden:_intentHidden(), id:snapAbility2.id,
          hintFn: snapAbility2.hintFn ? ()=>snapAbility2.hintFn() : null,
          hint: snapAbility2.hintFn ? null : (ENEMY_ABILITY_HINTS[snapAbility2.id]||'')};
        e.intentQueue.push(intentEntry2);
        q.push({label:abilLabel2, intentIdx:e.intentQueue.length-1, _intentEntry:intentEntry2, fn:()=>{
          if(combat.over) return;
          if(!combat.enemies[snapIdx].alive) return;
          setActiveEnemy(snapIdx);
          snapAbility2.fn(snapIdx);
          updateHPBars(); renderStatusTags(); updateStatsUI();
        }});
      }
      // else: no action available — slot consumed silently (no "Wait" shown)
      cd--;
    }
  }
  if(choice) queueEnemyChoice(idx, choice, q);
  e.basicCD=Math.max(0,cd);
  return q;
}

function executeOneEnemyAction(idx){
  if(combat.over) return;
  const e=combat.enemies[idx];
  if(!e||!e.alive) return;
  setActiveEnemy(idx);
  if(takeHexedTurn(e)) return;
  if(e.status.stunned>0){
    e.status.stunned--;
    log(`${e.emoji} ${e.name} is stunned!`,'status');
    renderStatusTags();
    return;
  }
  if(e.basicCD<=0){
    clearStoppedHits();
    e.basicCD=1+enemyCooldownPenalty();
    const el = primaryElement(e.element||'');
    performHit('enemy','player',{baseDamage:e.enemyDmg, effects:enemyElementalEffects(el), isBasic:true, isEnemyAttack:true, abilityElement:el});
    if(!combat.over) applyEnemyElementalProc(el, combat.enemies.indexOf(e));
  }
}

function resolveSummonAttacks(){
  if(!combat.summons||combat.summons.length===0) return;
  const alive=aliveEnemies();
  if(alive.length===0) return;
  combat.summons.forEach(s=>{
    if(s.hp<=0) return;
    if(s.cd>0){ s.cd--; return; }
    const target=alive[Math.floor(Math.random()*alive.length)];
    const tIdx=combat.enemies.indexOf(target);
    setActiveEnemy(tIdx);
    log(`🌳 ${s.name} strikes ${target.name}!`, 'player');
    performHit('player','enemy',{baseDamage:s.dmg, effects:[], isBasic:false, abilityElement:'Nature', isSummon:true});
    if(!combat.over && Math.random()<(s.rootChance||0.5)){
      applyRoot('player','enemy', 1);
    }
  });
  // Remove dead summons
  combat.summons=combat.summons.filter(s=>s.hp>0);
  renderSummonsRow();
}


function toggleInventory(){
  if(!combat.playerTurn||combat.over) return;
  document.getElementById("inv-panel").classList.toggle("open");
}

function useItemInCombat(idx){
  if(!combat.playerTurn||combat.over) return;
  const item=player.inventory[idx]; if(!item) return;
  if((combat.actionQueue||[]).length>=combat.actionsLeft) return;
  document.getElementById("inv-panel").classList.remove("open");
  // snapshot item, remove from inv immediately to prevent double-queue
  const snapItem={...item};
  removeItemAt(idx);
  renderCombatInventory();
  queueAction(`${snapItem.emoji} ${snapItem.name}`, ()=>{
    const result=snapItem.use();
    if(result) log(`${snapItem.emoji} ${result}`,"item");
    updateHPBars(); updateStatsUI();
  }, {
    // Unqueued: the item goes back where it was
    undoOnQueue: ()=>{
      player.inventory.splice(Math.min(idx, player.inventory.length), 0, item);
      renderCombatInventory();
    },
  });
}

function renderCombatInventory(){
  const panel=document.getElementById("inv-panel");
  const count=player.inventory.length;
  document.getElementById("inv-count-label").textContent=`${count} item${count===1?"":"s"}`;
  panel.innerHTML="";
  if(count===0){ panel.innerHTML='<div class="inv-empty">No items</div>'; }
  else {
    player.inventory.forEach((item,idx)=>{
      const b=document.createElement("button"); b.className="inv-item-btn";
      b.innerHTML=`<span>${item.emoji} ${item.name} <span style="color:#878787;font-size:.67rem;">— ${item.desc}</span></span><span style="color:#838383;font-size:.67rem;">USE (1)</span>`;
      b.onclick=()=>useItemInCombat(idx);
      panel.appendChild(b);
    });
  }
}




function endBattle(won){
  if(combat.over) return;
  const wasPlanning = combat.playerTurn;
  combat.over=true; setPlayerTurnUI(false);
  hidePartMeeting();
  combat.summons=[];
  if(won){
    const isGym=combat.enemies.some(e=>e.isGym);
    log(`⚔ Victory!`,"win");
    battleBanner('Victory', '', 'win');
    setTimeout(stopBattleLoop, 880);  // the last blow still plays out
    if(player._ktRecoveryPct) applyHeal('player', Math.floor(maxHPFor('player') * player._ktRecoveryPct), '💊 Recovery');
    staffWinRewards();
    const goldBase=combat.totalGold||0;
    const gold=Math.round(goldBase*(1+(player._goldBonus||0)));
    player.gold+=gold;
    if(gold>0) log(`✦ Gained ${gold} gold${player._goldBonus>0?' ('+Math.round(player._goldBonus*100)+'% bonus)':''}.`,"item");
    let _lootItemId=null;
    const staffLoot={ won:null, offer:[], reward:'', news:[] };  // staff parts for the loot screen
    if(Math.random()<ITEM_DROP_CHANCE + fittedValue('scavenger')){
      _lootItemId=ITEM_DROP_POOL[Math.floor(Math.random()*ITEM_DROP_POOL.length)];
      addItem(_lootItemId); log(`✦ Item dropped: ${ITEM_CATALOGUE[_lootItemId].emoji} ${ITEM_CATALOGUE[_lootItemId].name}!`,"item");
    }
    updateHPBars(); updateStatsUI();
    const isRival = !!(combat._isRival);
    if(isGym){
      // Full heal + PP restore on gym clear
      player.hp = maxHPFor('player');
      restoreAllPP();
      updateHPBars(); updateStatsUI();
      log('✦ Badge Trial won — full HP and PP restored!', 'win');
      const beatenGym = currentGymDef();
      const gymIdx = currentGymIdx;
      if(beatenGym) log('🏆 Badge Trial '+(currentGymIdx+1)+' — '+beatenGym.name+' defeated!','win');
      staffLoot.news = onGymDefeated(gymIdx);
      const _beatenGymIdx = currentGymIdx; // capture before advancing

      // Gauntlet boss victory — not a zone gym
      if (combat._isGauntletBoss) {
        _gauntletBossIdx++;
        battleNumber++;
        if (_gauntletBossIdx >= GAUNTLET_ROSTER.length) {
          // All 3 gauntlet bosses defeated — run victory
          if (typeof showRunVictory === 'function') runLater(showRunVictory, 1200);
        } else {
          // Next gauntlet boss
          runLater(_loadGauntletBoss, 1400);
        }
        return;
      }

      staffLoot.reward = 'gym'+gymIdx;
      if(!sandboxMode && !staffRewardTaken(staffLoot.reward)) staffLoot.offer = gymPartOffer();
      advanceToNextGym(); // resets zoneBattleCount and gymSkips
      if(!gymDefeated) staffZoneStart();
      // After the final zone gym — arm the gauntlet sequence.
      // showMap() will detect gymDefeated and redirect into the gauntlet after rewards.
      // Non-sandbox: 3 released-element gyms (indices 0-2) → Game Master (GAUNTLET_ROSTER index 2).
      // Sandbox: 8 gyms (indices 0-7) → full gauntlet from Skar (index 0).
      const lastGymIdx = GYM_ROSTER.length - 1;
      if (_beatenGymIdx === lastGymIdx) {
        _gauntletBossIdx = sandboxMode ? 0 : 2; // sandbox: full gauntlet; non-sandbox: Game Master only
        battleNumber++;
        // Fall through to showPostBattleLoot — showMap() will load gauntlet after rewards
      }
    } else if(isRival){
      log('⚔ Rival '+RIVAL.name+' defeated! Passive reward incoming...','win');
      _zoneRivalDefeated = true;
      battleNumber++;
      _runRoomsCompleted++;
      zoneBattleCount++; // rival counts as a zone room
      if(typeof checkBattleRecord === 'function') checkBattleRecord();
    } else {
      battleNumber++;
      _runRoomsCompleted++;
      zoneBattleCount++; // track progress through this gym's zone
      if(typeof checkBattleRecord === 'function') checkBattleRecord();
    }
    // Beating a wizard who carries a staff wins their part
    if(combat._staffPart){
      staffLoot.won = takeStaffReward('zone'+currentGymIdx, combat._staffPart);
      if(staffLoot.won) log(`🪄 Staff part won: ${STAFF_PARTS[combat._staffPart].name}!`, 'item');
    }
    const showLoot=()=>{ showPostBattleLoot(isGym, combat._isSpellBattle||false, isRival, gold, _lootItemId, staffLoot); };
    const beatenEl=isGym ? combat.enemies.find(e=>e.isGym).element : null;
    runLater(()=>{ if(beatenEl) playLeaderMoment(beatenEl, showLoot); else showLoot(); }, 900);
  } else {
    if(player.revives > 0){
      player.revives--;
      const revivePct = Math.min(1.0, 0.75 + (player._talentReviveBonus||0));
      const reviveHP = Math.floor(maxHPFor('player') * revivePct);
      player.hp = reviveHP + staffReviveHeal();
      player.hp = Math.min(player.hp, maxHPFor('player'));
      // Clear all negative debuffs on revive
      status.player.burnStacks = 0;
      status.player.foamStacks = 0;
      status.player.frostStacks = 0;
      status.player.frozen = false;
      status.player.shockStacks = 0;
      status.player.rootStacks = 0;
      status.player.stunned = 0;
      status.player.frozenGroundTurns = 0;
      combat.over = false;
      log(`💀 Fatal blow! ❤️ Life lost — reviving to ${player.hp} HP. (${player.revives} lives left)`, "win");
      updateHPBars(); updateStatsUI();
      // The turn that dealt the blow carries on by itself. Starting another round here made two run at once.
      if(wasPlanning) setPlayerTurnUI(true);
    } else {
      log("💀 All lives lost. Your run ends here.", "lose");
      battleBanner('Defeated', '', 'lose');
      setTimeout(stopBattleLoop, 1180);
      runLater(showGameOver, 1200);
    }
  }
}

// ── ZONE TICK ─────────────────────────────────────────────────────────────────
// Called once per round at startRound. Applies small passive zone pressure.
function applyZoneTick(){
  if(!combat.activeZoneElement || combat.over) return;
  const el = combat.activeZoneElement;
  switch(el){
    case 'Fire':
      // +2 burn on player from the scorched environment
      status.player.burnStacks = (status.player.burnStacks||0) + 2;
      status.player.burnSourcePower = Math.max(status.player.burnSourcePower||0, Math.floor(battleNumber*1.5));
      log('🔥 Zone: searing heat applies +2 Burn.','status');
      break;
    case 'Ice':
      // +2 frost on player from the frozen air
      applyFrost('enemy','player', 2);
      log('❄️ Zone: biting cold applies +2 Frost.','status');
      break;
    case 'Lightning':
      // +1 shock on player from static in the air
      status.player.shockStacks = (status.player.shockStacks||0) + 1;
      log('⚡ Zone: static charge applies +1 Shock.','status');
      break;
    case 'Earth':
      // All alive enemies gain +1 stone stack — they're on home turf
      aliveEnemies().forEach(e=>{
        e.status.stoneStacks = (e.status.stoneStacks||0) + 1;
      });
      log('🪨 Zone: earthen power grants enemies +1 Stone.','status');
      break;
    case 'Nature':
      // 40% chance to root player — vines creep in
      if(Math.random() < 0.40){
        applyRoot('enemy','player', 1);
        log('🌿 Zone: creeping vines apply 1 Root.','status');
      }
      break;
    case 'Water':
      // +1 foam on player — drenched environment blunts defences
      applyFoam('enemy','player',1);
      log('🫧 Zone: sea spray applies +1 Foam (reduces your Block).','status');
      break;
    case 'Plasma':
      // All alive enemies gain +3% dodge this round from phasing reality
      aliveEnemies().forEach(e=>{
        e.status.battleDodgeBonus = Math.min(0.30, (e.status.battleDodgeBonus||0) + 0.03);
      });
      log('🔮 Zone: reality flickers — enemies +3% dodge.','status');
      break;
    case 'Air':
      // 25% chance to stun player 1t from battering winds
      if(Math.random() < 0.25){
        status.player.stunned = Math.max(status.player.stunned||0, 1);
        log('🌀 Zone: battering winds stun you for 1 turn!','status');
      }
      break;
  }
  renderStatusTags();
  renderEnemyCards();
}


