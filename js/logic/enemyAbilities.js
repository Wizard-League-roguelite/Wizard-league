// ===== enemyAbilities.js =====
// ============================================================
// ENEMY ABILITY SYSTEM
// Each ability: { id, name, cd, baseCd, tier, fn(enemyIdx) }
// tier: 0=basic, 1=secondary, 2=legendary
// Enemies get abilities based on element + currentGymIdx (zone depth)
// Spell-based abilities use ENEMY_SPELL_PARAMS at 60% baseDmg scaling.
// ============================================================

// ── Spell numeric params — name/emoji/element/tier come from SPELL_CATALOGUE ──
// Only baseDmg is scaled to 60%; hits, effect stacks, heal, armor are unchanged.
const ENEMY_SPELL_VALUES = {
  // ─── Fire ─────────────────────────────────────────────────────────────────
  ignite:        { baseDmg:5,  hits:1, effects:[{type:'burn',stacks:15}], baseCd:2 },
  ember_storm:   { baseDmg:5,  hits:3, effects:[{type:'burn',stacks:3}],  baseCd:3 },
  flame_wave:    { baseDmg:12, hits:1, effects:[{type:'burn',stacks:7}],  baseCd:3 },
  forge_blast:   { baseDmg:8,  hits:1, effects:[{type:'burn',stacks:8}],  baseCd:3 },
  white_heat:    { baseDmg:40, hits:1, effects:[], crackArmor:15, baseCd:5 },
  // Only used by gym leaders (GYM_BUILDS)
  melt_strike:   { baseDmg:0,  hits:0, effects:[], melt:11, baseCd:2 },
  slag:          { baseDmg:0,  hits:0, effects:[], melt:6, burn:6, baseCd:2 },
  crucible_burst:{ baseDmg:0,  hits:0, effects:[], melt:20, baseCd:4 },
  // ─── Water ────────────────────────────────────────────────────────────────
  tidal_surge:   { baseDmg:20, hits:1, effects:[], heal:10, baseCd:2 },
  riptide:       { baseDmg:8,  hits:3, effects:[], baseCd:3 },
  whirlpool:     { baseDmg:18, hits:1, effects:[], foam:3, baseCd:3 },
  healing_tide:  { baseDmg:0,  hits:0, effects:[], heal:40, baseCd:4 },
  tsunami:       { baseDmg:28, hits:1, effects:[], foam:5, baseCd:5 },
  // ─── Ice ──────────────────────────────────────────────────────────────────
  frost_bolt:    { baseDmg:12, hits:1, effects:[], frost:2, baseCd:2 },
  glacial_spike: { baseDmg:25, hits:1, effects:[], frost:1, baseCd:3 },
  snowstorm:     { baseDmg:8,  hits:1, effects:[], frost:2, baseCd:2 },
  flash_freeze:  { baseDmg:0,  hits:0, effects:[], frost:5, baseCd:3 },
  ice_age:       { baseDmg:10, hits:1, effects:[{type:'stun',turns:1}], frost:5, baseCd:5 },
  // ─── Lightning ────────────────────────────────────────────────────────────
  zap:              { baseDmg:25, hits:1, effects:[], shock:2, baseCd:1 },
  chain_lightning:  { baseDmg:11, hits:4, effects:[], shock:1, baseCd:3 },
  thunder_strike:   { baseDmg:35, hits:1, effects:[], shock:2, baseCd:3 },
  megavolt:         { baseDmg:50, hits:1, effects:[], baseCd:4 },
  thunderclap:      { baseDmg:35, hits:1, effects:[{type:'stun',turns:1}], shock:3, baseCd:5 },
  // Only used by gym leaders (GYM_BUILDS)
  feedback:         { baseDmg:14, hits:1, effects:[], shock:2, selfDmg:8, baseCd:2 },
  static_charge:    { baseDmg:0,  hits:0, effects:[], surge:30, baseCd:3 },
  ball_lightning:   { baseDmg:10, hits:1, effects:[], surge:15, baseCd:2 },
  // ─── Earth ────────────────────────────────────────────────────────────────
  seismic_wave:  { baseDmg:20, hits:1, effects:[], crackArmor:8, baseCd:2 },
  echo_slam:     { baseDmg:15, hits:1, effects:[], baseCd:3 },
  earthshaker:   { baseDmg:40, hits:1, effects:[], baseCd:3 },
  cataclysm:     { baseDmg:60, hits:1, effects:[{type:'stun',turns:1}], baseCd:6 },
  // ─── Nature ───────────────────────────────────────────────────────────────
  vine_strike:   { baseDmg:5,  hits:3, effects:[], root:1, baseCd:2 },
  bramble_burst: { baseDmg:12, hits:1, effects:[], root:3, baseCd:3 },
  wild_growth:   { baseDmg:0,  hits:0, effects:[], heal:25, armor:20, baseCd:4 },
  natures_wrath: { baseDmg:45, hits:1, effects:[], root:3, baseCd:5 },
  // Only used by gym leaders (GYM_BUILDS)
  damage_seed:   { baseDmg:0,  hits:0, effects:[], seed:'damage', seedPower:45, baseCd:2 },
  root_seed:     { baseDmg:0,  hits:0, effects:[], seed:'root', baseCd:3 },
  natures_call:  { baseDmg:0,  hits:0, effects:[], treant:true, baseCd:5 },
  // ─── Air ──────────────────────────────────────────────────────────────────
  quintuple_hit: { baseDmg:3,  hits:5, effects:[], baseCd:1 },
  tornado:       { baseDmg:10, hits:1, effects:[], baseCd:3 },
  windy_takedown:{ baseDmg:25, hits:1, effects:[{type:'stun',turns:1}], baseCd:3 },
  slipcut:       { baseDmg:20, hits:1, effects:[], baseCd:2 },
  storm_rush:    { baseDmg:15, hits:4, effects:[], baseCd:5 },
  break_momentum:{ baseDmg:0,  hits:0, effects:[], perMomentum:5, baseCd:3 },   // gym leaders only
};

// Build a live ability object from player SPELL_CATALOGUE + ENEMY_SPELL_VALUES.
// _scaleMult starts at 0.6; incantation boosts it on the priority ability.
function _buildEnemyAbilityFromSpell(id) {
  const spell  = SPELL_CATALOGUE[id] || {};
  const vals   = ENEMY_SPELL_VALUES[id] || {};
  const _tierMap = { primary:0, secondary:1, legendary:2 };
  const params = {
    name:    spell.name    || id,
    emoji:   spell.emoji   || '⚔',
    element: spell.element || 'Fire',
    tier:    _tierMap[spell.tier] ?? 0,
    baseCd:  vals.baseCd   || 2,
    baseDmg: vals.baseDmg  || 0,
    hits:    vals.hits,
    effects: vals.effects,
    foam:    vals.foam,
    frost:   vals.frost,
    root:    vals.root,
    shock:   vals.shock,
    heal:    vals.heal,
    armor:   vals.armor,
    crackArmor: vals.crackArmor,
    melt: vals.melt, burn: vals.burn, selfDmg: vals.selfDmg, surge: vals.surge,
    seed: vals.seed, seedPower: vals.seedPower, treant: vals.treant, perMomentum: vals.perMomentum,
  };
  const ab = {
    id,
    name:       params.name,
    emoji:      params.emoji,
    tier:       params.tier,
    baseCd:     params.baseCd,
    cd:         0,
    _scaleMult: 0.6,
    hintFn() {
      const scaled = Math.round((params.baseDmg || 0) * ab._scaleMult);
      const parts  = [];
      if (scaled > 0) parts.push(`~${scaled} dmg${(params.hits||1) > 1 ? ' ×' + params.hits : ''}`);
      if (params.foam)       parts.push(`+${params.foam} 🫧 Foam`);
      if (params.frost)      parts.push(`+${params.frost} ❄️ Frost`);
      if (params.root)       parts.push(`+${params.root} 🌿 Root`);
      if (params.shock)      parts.push(`+${params.shock} ⚡ Shock`);
      if (params.crackArmor) parts.push(`cracks ${params.crackArmor} Armor`);
      if (params.heal)       parts.push(`Heals ${params.heal}`);
      if (params.melt)       parts.push(`~${Math.round(params.melt * ab._scaleMult)} Melt`);
      if (params.burn)       parts.push(`+${params.burn} 🔥 Burn`);
      if (params.surge)      parts.push(`loads a ${Math.round(params.surge * ab._scaleMult)} Surge`);
      if (params.seed === 'damage') parts.push(`~${Math.round(params.seedPower * ab._scaleMult)} dmg in ${LEADER_SEED_TURNS} turns`);
      if (params.seed === 'root')   parts.push(`+2 🌿 Root in ${LEADER_SEED_TURNS} turns`);
      if (params.treant)      parts.push('Summons a Treant');
      if (params.perMomentum) parts.push('Spends all 💨 Momentum');
      if (params.armor)      parts.push(`+${params.armor} Block`);
      (params.effects || []).forEach(ef => {
        if (ef.type === 'burn')  parts.push(`+${ef.stacks} 🔥 Burn`);
        if (ef.type === 'stun')  parts.push(`Stun ${ef.turns}t`);
      });
      return parts.join(' · ');
    },
    fn(enemyIdx) {
      const e = combat.enemies[enemyIdx];
      setActiveEnemy(enemyIdx);
      log(`${params.emoji} ${e.name} casts ${params.name}!`, 'enemy');
      const baseDmg = Math.round((params.baseDmg || 0) * ab._scaleMult);
      if (!combat.over && (baseDmg > 0 || (params.effects && params.effects.length > 0))) {
        performHit('enemy', 'player', {
          baseDamage:     baseDmg,
          hits:           params.hits || 1,
          effects:        params.effects ? [...params.effects] : [],
          abilityElement: params.element,
          isEnemyAttack:  true,
        });
      }
      if (!combat.over && params.foam)       applyFoam('enemy', 'player', params.foam);
      if (!combat.over && params.frost)      applyFrost('enemy', 'player', params.frost);
      if (!combat.over && params.root)       applyRoot('enemy', 'player', params.root);
      if (!combat.over && params.shock && !status.player.hitStopped) {
        status.player.shockStacks = (status.player.shockStacks||0) + params.shock;
        log(`⚡ Shock +${params.shock} (×${status.player.shockStacks})`, 'status');
      }
      if (!combat.over && params.crackArmor && !status.player.hitStopped) {
        const crack = Math.min(status.player.block || 0, params.crackArmor);
        if (crack > 0) { status.player.block -= crack; log(`🪨 Armor cracked by ${crack}!`, 'status'); }
      }
      if (!combat.over && params.heal) {
        const h = Math.round(params.heal);
        e.hp = Math.min(e.enemyMaxHP, e.hp + h);
        log(`💚 ${e.name} heals ${h} HP!`, 'enemy');
        updateHPBars();
      }
      if (!combat.over && params.armor) {
        e.status.block = (e.status.block || 0) + Math.round(params.armor);
        log(`🛡️ ${e.name} gains ${Math.round(params.armor)} Block!`, 'enemy');
      }
      if (e.isGym) _leaderSpellExtras(e, enemyIdx, params, ab._scaleMult);
      if (params.foam || params.frost || params.root || params.crackArmor || params.armor) renderStatusTags();
    },
  };
  return ab;
}

// ── GYM LEADER SPELLS ────────────────────────────────────────────────────────
// The parts of a spell only leaders use: Melt, Surge, Seeds, Treants, Momentum, self damage
function _leaderSpellExtras(e, idx, params, scale){
  if(combat.over) return;
  setActiveEnemy(idx);
  if(params.melt){
    applyMelt('enemy', 'player', Math.round(params.melt * scale + attackPowerFor('enemy','player') * 0.5), `${params.emoji} ${params.name}`);
    if(combat.over) return;
  }
  if(params.burn) applyBurn('player', params.burn + Math.floor(effectPowerFor('enemy') * 0.2), effectPowerFor('enemy'));
  if(params.perMomentum){
    const stacks = Math.floor(e.status.momentumStacks||0);
    e.status.momentumStacks = 0;
    performHit('enemy', 'player', { baseDamage:Math.round(stacks * params.perMomentum * scale), effects:[], abilityElement:'Air', isEnemyAttack:true });
    if(combat.over) return;
  }
  if(params.selfDmg){
    const self = Math.round(params.selfDmg * scale);
    if(leaderHasPassive('lightning_superconductor')){
      log(`🔋 Superconductor sends ${self * 3} damage to you instead!`, 'enemy');
      applyDirectDamage('enemy', 'player', self * 3, '🔋 Superconductor');
      if(combat.over) return;
    } else {
      e.hp = Math.max(1, e.hp - self);
      log(`${e.name} takes ${self} damage from the backlash.`, 'status');
    }
  }
  if(params.surge) _loadLeaderSurge(Math.round(params.surge * scale + attackPowerFor('enemy','player') * 0.5));
  if(params.seed)  _plantLeaderSeed(params.seed, 1, Math.round((params.seedPower||0) * scale + effectPowerFor('enemy') * 0.5));
  if(params.treant) summonLeaderTreant(e);
  if(params.armor) _leaderGainedBlock();
}

function _leaderGainedBlock(){
  if(leaderHasPassive('nature_bramble_guard')) applyRoot('enemy', 'player', 1);
}

// Leader spells are sized from the leader's own damage, so they keep up with the basic attack
const LEADER_SPELL_BASE = 22;   // a leader hitting for this much casts spells at the values listed above
function scaleLeaderSpells(e){
  (e.abilities||[]).forEach(ab => { ab._scaleMult = e.enemyDmg / LEADER_SPELL_BASE; });
}
function buildLeaderAbilities(spellIds, dmg){
  const abilities = spellIds.map(id => id === 'brace' ? { ...ENEMY_ABILITY_CATALOGUE['brace'], cd:0 } : _buildEnemyAbilityFromSpell(id));
  scaleLeaderSpells({ abilities, enemyDmg:dmg });
  return abilities;
}

// At the enrage, the held-back passive starts working
function wakePhase2Passive(e){
  const id = e.gymPhase2Passive;
  if(!id || e.passive === id || (e.extraPassives||[]).includes(id)) return;
  e.extraPassives = [...(e.extraPassives||[]), id];
  if(id === 'air_tailwind') e.statPow = (e.statPow||0) + 15;
  const def = _lookupPassiveDef(id);
  if(def) log(`${def.emoji} ${e.name} awakens ${def.title}!`, 'enemy');
}

// Treants fight as separate enemies. They fall when their leader does.
const LEADER_MAX_TREANTS = 2;
function _leaderTreants(){ return combat.enemies.filter(e => e.isTreant && e.alive); }
function summonLeaderTreant(leader){
  if(_leaderTreants().length >= LEADER_MAX_TREANTS) return;
  const legion = leaderHasPassive('nature_verdant_legion');
  const hp = Math.round(leader.enemyMaxHP * 0.08) + (legion ? 25 : 0);
  // A fallen Treant's place is reused, so the row of enemies never grows past the limit
  const treant = {
    name:'Treant', emoji:'🌳', element:'Nature', color:leader.color, type:'wizard', isTreant:true,
    enemyMaxHP:hp, hp, alive:true, basicCD:1, gold:0,
    enemyDmg:Math.max(1, Math.round(leader.enemyDmg * 0.35)) + (legion ? 10 : 0),
    passive:null, extraPassives:[], statPow:Math.round((leader.statPow||0)/2), statEfx:0, statDef:0,
    status:freshEnemyStatus(), abilities:[], items:[], bonusActions:-1, incantLvl:0, treantRoots:legion,
    intentQueue:[],
  };
  const free = combat.enemies.findIndex(e => e.isTreant && !e.alive);
  if(free >= 0) combat.enemies[free] = treant; else combat.enemies.push(treant);
  log(`🌳 ${leader.name} raises a Treant! (${hp} HP)`, 'enemy');
  renderEnemyCards();
}
function dismissTreants(fallen){
  if(!fallen.isGym) return;
  _leaderTreants().forEach(t => { t.hp = 0; t.alive = false; });
}

// How many abilities an enemy gets, by zone depth (0-indexed gym)
function abilityCountForZone(gymIdx, difficulty, bonusActions){
  return Math.min(Math.max(2, 1 + (bonusActions||0) + Math.floor(gymIdx/2)), 8);
}

// Max tier unlocked per zone depth
function maxAbilityTierForZone(gymIdx){
  if(gymIdx <= 1) return 0;   // zones 1-2: primary only
  if(gymIdx <= 3) return 1;   // zones 3-4: up to secondary
  return 2;                   // zones 5-8: legendaries available
}

function enemyBraceBlock(e){
  return Math.round((5 + Math.floor((e.statDef||0)/5)) * 1.625);
}

// ── ABILITY CATALOGUE ─────────────────────────────────────────────────────────
// Each fn receives (enemyIdx) and should call log/performHit/applyDirectDamage etc.
// Uses combat.enemies[enemyIdx] for the enemy, status.player for player status.

const ENEMY_ABILITY_CATALOGUE = {

  // ═══ UNIVERSAL ═══
  brace: { id:'brace', name:'Brace', emoji:'🛡️', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i];
      const armor = enemyBraceBlock(e);
      e.status.block = (e.status.block||0) + armor;
      log(`🛡️ ${e.name} braces! (+${armor} Block)`, 'enemy');
      setActiveEnemy(i); _leaderGainedBlock();
      renderStatusTags();
    }},


  fire_ignite: { id:'fire_ignite', name:'Ignite', emoji:'🔥', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🔥 ${e.name} ignites you! (+6 Burn)`, 'enemy');
      performHit('enemy','player',{baseDamage:8,effects:[{type:'burn',stacks:6}],abilityElement:'Fire',isEnemyAttack:true});
    }},
  fire_flame_burst: { id:'fire_flame_burst', name:'Flame Burst', emoji:'💥', tier:0, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`💥 ${e.name} erupts in flames!`, 'enemy');
      performHit('enemy','player',{baseDamage:18,effects:[{type:'burn',stacks:4}],abilityElement:'Fire',isEnemyAttack:true});
    }},
  fire_combustion_strike: { id:'fire_combustion_strike', name:'Combustion Strike', emoji:'🔥', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const extra = (status.player.burnStacks||0) > 0 ? Math.floor(status.player.burnStacks * 1.5) : 0;
      log(`🔥 ${e.name} Combustion Strike! ${extra>0?`(+${extra} burn dmg)`:''}`, 'enemy');
      performHit('enemy','player',{baseDamage:14+extra,effects:[{type:'burn',stacks:3}],abilityElement:'Fire',isEnemyAttack:true});
    }},
  fire_wildfire: { id:'fire_wildfire', name:'Wildfire', emoji:'🌋', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const stacks = status.player.burnStacks||0;
      if(stacks > 0){
        status.player.burnStacks = Math.min(stacks * 2, 60);
        log(`🌋 ${e.name} Wildfire! Burn doubled (×${status.player.burnStacks})`, 'enemy');
      } else {
        status.player.burnStacks = 8;
        log(`🌋 ${e.name} Wildfire! Sets you ablaze (×8 Burn)`, 'enemy');
      }
      renderStatusTags();
    }},
  fire_magma_armor: { id:'fire_magma_armor', name:'Magma Armor', emoji:'🛡️', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round((20 + Math.floor((e.statDef||0)/5)) * 1.625);
      e.status.block = (e.status.block||0) + armor;
      log(`🛡️ ${e.name} hardens with Magma Armor! (+${armor} Block)`, 'enemy');
      renderStatusTags();
    }},
  fire_inferno: { id:'fire_inferno', name:'Inferno', emoji:'☄️', tier:2, baseCd:5,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`☄️ ${e.name} unleashes INFERNO!`, 'enemy');
      performHit('enemy','player',{baseDamage:30,effects:[{type:'burn',stacks:12}],abilityElement:'Fire',isEnemyAttack:true});
      status.player.burnStacks = Math.min((status.player.burnStacks||0) + 9, 80);
      renderStatusTags();
    }},

  // ═══ WATER ═══
  water_foam_burst: { id:'water_foam_burst', name:'Foam Burst', emoji:'🫧', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🫧 ${e.name} Foam Burst! (+3 Foam on you)`, 'enemy');
      performHit('enemy','player',{baseDamage:10,effects:[],abilityElement:'Water',isEnemyAttack:true});
      applyFoam('enemy','player',3);
      renderStatusTags();
    }},
  water_tidal_shield: { id:'water_tidal_shield', name:'Tidal Shield', emoji:'💧', tier:0, baseCd:3,
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round((20 + Math.floor((e.statDef||0)/4)) * 1.625);
      e.status.block = (e.status.block||0) + armor;
      log(`💧 ${e.name} raises a Tidal Shield! (+${armor} Block)`, 'enemy');
      renderStatusTags();
    }},
  water_riptide: { id:'water_riptide', name:'Riptide', emoji:'🌊', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌊 ${e.name} Riptide! Multiple hits + Foam`, 'enemy');
      for(let h=0;h<3;h++){
        if(combat.over) return;
        performHit('enemy','player',{baseDamage:8,effects:[],abilityElement:'Water',isEnemyAttack:true,hits:1});
        applyFoam('enemy','player',1);
      }
      renderStatusTags();
    }},
  water_healing_surge: { id:'water_healing_surge', name:'Healing Surge', emoji:'💚', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i];
      const heal = 25 + Math.floor((e.statEfx||0)/3);
      const prev = e.hp;
      e.hp = Math.min(e.enemyMaxHP, e.hp + heal);
      log(`💚 ${e.name} Healing Surge! (+${e.hp-prev} HP → ${e.hp}/${e.enemyMaxHP})`, 'enemy');
      updateHPBars();
    }},
  water_drown: { id:'water_drown', name:'Drown', emoji:'🌀', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const foam = status.player.foamStacks||0;
      if(foam >= 4){
        status.player.foamStacks = 0;
        status.player.stunned = (status.player.stunned||0) + 1;
        log(`🌀 ${e.name} DROWNS you! (${foam} Foam consumed — Stunned 1t)`, 'enemy');
      } else {
        applyFoam('enemy','player',2);
        performHit('enemy','player',{baseDamage:12,effects:[],abilityElement:'Water',isEnemyAttack:true});
        log(`🌀 ${e.name} Drown — not enough Foam yet (+2 Foam)`, 'enemy');
      }
      renderStatusTags();
    }},
  water_tsunami: { id:'water_tsunami', name:'Tsunami', emoji:'🌊', tier:2, baseCd:6,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const foam = status.player.foamStacks||0;
      log(`🌊 ${e.name} calls a TSUNAMI! (${foam} Foam stacks)`, 'enemy');
      const hits = Math.max(1, foam);
      for(let h=0;h<hits;h++){
        if(combat.over) return;
        performHit('enemy','player',{baseDamage:10,effects:[],abilityElement:'Water',isEnemyAttack:true});
      }
      status.player.foamStacks = 0;
      renderStatusTags();
    }},

  // ═══ ICE ═══
  ice_frost_bolt: { id:'ice_frost_bolt', name:'Frost Bolt', emoji:'❄️', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`❄️ ${e.name} Frost Bolt!`, 'enemy');
      performHit('enemy','player',{baseDamage:12,effects:[{type:'stun',turns:1}],abilityElement:'Ice',isEnemyAttack:true});
      if(!combat.over) applyFrost('enemy','player',1);
    }},
  ice_glacial_armor: { id:'ice_glacial_armor', name:'Glacial Armor', emoji:'🧊', tier:0, baseCd:3,
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round((25 + Math.floor((e.statDef||0)/4)) * 1.625);
      e.status.block = (e.status.block||0)+armor;
      log(`🧊 ${e.name} encases itself in Glacial Armor! (+${armor} Block)`, 'enemy');
      renderStatusTags();
    }},
  ice_flash_freeze: { id:'ice_flash_freeze', name:'Flash Freeze', emoji:'🌨️', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌨️ ${e.name} Flash Freeze!`, 'enemy');
      applyFrost('enemy','player',6);
      renderStatusTags();
    }},
  ice_shatter_strike: { id:'ice_shatter_strike', name:'Shatter Strike', emoji:'💎', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const frost = status.player.frostStacks||0;
      const dmg = frost >= 10 ? 40+(e.statPow||0)*2 : frost*4;
      log(`💎 ${e.name} Shatter! ${frost>=10?'FROZEN — massive hit':'('+frost+' Frost × 4)'}`, 'enemy');
      performHit('enemy','player',{baseDamage:Math.max(8,dmg),effects:[],abilityElement:'Ice',isEnemyAttack:true});
      if(!combat.over && frost<10) applyFrost('enemy','player',1);
      if(frost>=10){ status.player.frostStacks=0; status.player.frozen=0; }
      renderStatusTags();
    }},
  ice_cryostasis: { id:'ice_cryostasis', name:'Cryostasis', emoji:'🧊', tier:2, baseCd:5,
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round(35 * 1.625); const heal = 30;
      e.status.block = (e.status.block||0)+armor;
      e.hp = Math.min(e.enemyMaxHP, e.hp+heal);
      e.status.stunned = Math.max(e.status.stunned||0, 1); // stuns SELF for 1t (charges up)
      log(`🧊 ${e.name} enters Cryostasis! (+${armor} Armor, +${heal} HP, charges 1t)`, 'enemy');
      updateHPBars(); renderStatusTags();
    }},

  // ═══ LIGHTNING ═══
  lightning_zap: { id:'lightning_zap', name:'Zap', emoji:'⚡', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`⚡ ${e.name} Zap!`, 'enemy');
      performHit('enemy','player',{baseDamage:12,effects:[],abilityElement:'Lightning',isEnemyAttack:true});
    }},
  lightning_chain: { id:'lightning_chain', name:'Chain Lightning', emoji:'⚡', tier:0, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`⚡ ${e.name} Chain Lightning! (×4 hits)`, 'enemy');
      for(let h=0;h<4;h++){
        if(combat.over) return;
        performHit('enemy','player',{baseDamage:6,effects:[],abilityElement:'Lightning',isEnemyAttack:true});
      }
    }},
  lightning_overcharge: { id:'lightning_overcharge', name:'Overcharge', emoji:'💥', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const shock = status.player.shockStacks||0;
      status.player.shockStacks = (status.player.shockStacks||0)+3;
      log(`💥 ${e.name} Overcharge! +3 Shock (×${status.player.shockStacks})`, 'enemy');
      performHit('enemy','player',{baseDamage:20,effects:[],abilityElement:'Lightning',isEnemyAttack:true});
    }},
  lightning_blitz: { id:'lightning_blitz', name:'Blitz', emoji:'💫', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const shock = status.player.shockStacks||0;
      if(shock > 0){
        const dmg = shock * Math.max(1, Math.floor((e.statPow||0)/2));
        log(`💫 ${e.name} BLITZ! Detonates ${shock} Shock stacks (${dmg} dmg)`, 'enemy');
        applyDirectDamage('enemy','player', dmg, '💫 Blitz');
        status.player.shockStacks = 0;
      } else {
        performHit('enemy','player',{baseDamage:18,effects:[],abilityElement:'Lightning',isEnemyAttack:true});
        log(`💫 ${e.name} Blitz — no stacks, raw hit`, 'enemy');
      }
      renderStatusTags();
    }},
  lightning_static_field: { id:'lightning_static_field', name:'Static Field', emoji:'🌩️', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i];
      // Self-buff: enemy deals 15% more dmg for 2 turns via temp power
      e._staticFieldTurns = 2;
      const bonus = Math.floor((e.statPow||0) * 0.3);
      e._staticPowerBonus = bonus;
      e.statPow = (e.statPow||0) + bonus;
      log(`🌩️ ${e.name} Static Field! (+${bonus} Power for 2t)`, 'enemy');
    }},
  lightning_charge_shot: { id:'lightning_charge_shot', name:'Charge Shot', emoji:'⚡', tier:2, baseCd:5,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`⚡ ${e.name} winds up a CHARGE SHOT — next turn massive lightning!`, 'enemy');
      e._chargeShot = true; // resolved next action
      e.status.block = (e.status.block||0)+13; // defensive while charging
      renderStatusTags();
    }},

  // ═══ EARTH ═══
  earth_fortify: { id:'earth_fortify', name:'Fortify', emoji:'🛡️', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round((20 + Math.floor((e.statDef||0)/4)) * 1.625);
      e.status.block = (e.status.block||0)+armor;
      log(`🛡️ ${e.name} Fortifies! (+${armor} Block)`, 'enemy');
      renderStatusTags();
    }},
  earth_boulder: { id:'earth_boulder', name:'Boulder Toss', emoji:'🗿', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🗿 ${e.name} Boulder Toss!`, 'enemy');
      performHit('enemy','player',{baseDamage:22,effects:[],abilityElement:'Earth',isEnemyAttack:true});
    }},
  earth_seismic: { id:'earth_seismic', name:'Seismic Wave', emoji:'🌍', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌍 ${e.name} Seismic Wave! Cracks your armor`, 'enemy');
      performHit('enemy','player',{baseDamage:16,effects:[],abilityElement:'Earth',isEnemyAttack:true});
      const crack = Math.min(status.player.block||0, 15);
      if(crack>0){ status.player.block-=crack; log(`🪨 Armor cracked by ${crack}!`,'status'); }
      renderStatusTags();
    }},
  earth_stone_stance: { id:'earth_stone_stance', name:'Stone Stance', emoji:'🧱', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round((30 + Math.floor((e.statDef||0)/3)) * 1.625);
      e.status.block = (e.status.block||0)+armor;
      // Gain stone stacks
      e.status.stoneStacks = (e.status.stoneStacks||0)+3;
      log(`🧱 ${e.name} Stone Stance! (+${armor} Block, +3 Stone stacks)`, 'enemy');
      renderStatusTags();
    }},
  earth_petrify: { id:'earth_petrify', name:'Petrify', emoji:'🗿', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🗿 ${e.name} Petrify!`, 'enemy');
      performHit('enemy','player',{baseDamage:18,effects:[{type:'stun',turns:2}],abilityElement:'Earth',isEnemyAttack:true});
    }},
  earth_cataclysm: { id:'earth_cataclysm', name:'Cataclysm', emoji:'💥', tier:2, baseCd:6,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const stone = e.status.stoneStacks||0;
      const dmg = stone>0 ? stone*25 : 50+(e.statPow||0)*2;
      log(`💥 ${e.name} CATACLYSM! ${stone>0?`(${stone} Stone×25)`:'Raw devastation'}`, 'enemy');
      performHit('enemy','player',{baseDamage:dmg,effects:[],abilityElement:'Earth',isEnemyAttack:true});
      e.status.stoneStacks=0;
      renderStatusTags();
    }},

  // ═══ NATURE ═══
  nature_entangle: { id:'nature_entangle', name:'Entangle', emoji:'🌿', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌿 ${e.name} Entangle!`, 'enemy');
      performHit('enemy','player',{baseDamage:10,effects:[],abilityElement:'Nature',isEnemyAttack:true});
      status.player.rootStacks = (status.player.rootStacks||0)+2;
      renderStatusTags();
    }},
  nature_thornwall: { id:'nature_thornwall', name:'Thornwall', emoji:'🌵', tier:0, baseCd:3,
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round((25 + Math.floor((e.statDef||0)/4)) * 1.625);
      e.status.block = (e.status.block||0)+armor;
      e.status.thornArmor = true; // flag: thorns on hit
      log(`🌵 ${e.name} Thornwall! (+${armor} Block + Thorns)`, 'enemy');
      renderStatusTags();
    }},
  nature_wild_growth: { id:'nature_wild_growth', name:'Wild Growth', emoji:'🌱', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i];
      const heal = 20 + Math.floor((e.statEfx||0)/3);
      e.hp = Math.min(e.enemyMaxHP, e.hp+heal);
      const armor = Math.round(15 * 2.1125);
      e.status.block = (e.status.block||0)+armor;
      log(`🌱 ${e.name} Wild Growth! (+${heal} HP, +${armor} Block)`, 'enemy');
      updateHPBars(); renderStatusTags();
    }},
  nature_vine_lash: { id:'nature_vine_lash', name:'Vine Lash', emoji:'🌿', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌿 ${e.name} Vine Lash! (×3 hits + Root)`, 'enemy');
      for(let h=0;h<3;h++){
        if(combat.over) return;
        performHit('enemy','player',{baseDamage:8,effects:[],abilityElement:'Nature',isEnemyAttack:true});
        if(!combat.over){ status.player.rootStacks=(status.player.rootStacks||0)+1; }
      }
      renderStatusTags();
    }},
  nature_spore_cloud: { id:'nature_spore_cloud', name:'Spore Cloud', emoji:'🍄', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🍄 ${e.name} Spore Cloud! Weakens and roots you`, 'enemy');
      status.player.rootStacks = (status.player.rootStacks||0)+3;
      // Temp power debuff on player tracked via foamStacks as proxy (visual only)
      performHit('enemy','player',{baseDamage:8,effects:[{type:'stun',turns:1}],abilityElement:'Nature',isEnemyAttack:true});
      renderStatusTags();
    }},
  nature_wrath: { id:'nature_wrath', name:"Nature's Wrath", emoji:'🌳', tier:2, baseCd:5,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      const root = status.player.rootStacks||0;
      const dmg = Math.max(20, root*20);
      log(`🌳 ${e.name} NATURE'S WRATH! (${root} Root × 20 = ${dmg} dmg)`, 'enemy');
      performHit('enemy','player',{baseDamage:dmg,effects:[],abilityElement:'Nature',isEnemyAttack:true});
      status.player.rootStacks = 0;
      renderStatusTags();
    }},

  // ═══ PLASMA ═══
  plasma_phase_strike: { id:'plasma_phase_strike', name:'Phase Strike', emoji:'🔮', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🔮 ${e.name} Phase Strike!`, 'enemy');
      performHit('enemy','player',{baseDamage:14,effects:[],abilityElement:'Plasma',isEnemyAttack:true});
    }},
  plasma_phase_shift: { id:'plasma_phase_shift', name:'Phase Shift', emoji:'✨', tier:0, baseCd:3,
    fn(i){ const e=combat.enemies[i];
      e.status.phaseTurns = 1;
      log(`✨ ${e.name} phases out! (dodges next hit)`, 'enemy');
      renderStatusTags();
    }},
  plasma_void_pulse: { id:'plasma_void_pulse', name:'Void Pulse', emoji:'🌀', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌀 ${e.name} Void Pulse!`, 'enemy');
      performHit('enemy','player',{baseDamage:20,effects:[],abilityElement:'Plasma',isEnemyAttack:true});
      // Phase self after attacking
      e.status.phaseTurns = 1;
      renderStatusTags();
    }},
  plasma_evasion_boost: { id:'plasma_evasion_boost', name:'Evasion Boost', emoji:'💜', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i];
      e.status.battleDodgeBonus = (e.status.battleDodgeBonus||0)+0.15;
      e.status.phaseTurns = 1;
      log(`💜 ${e.name} Evasion Boost! (+15% dodge + Phase)`, 'enemy');
      renderStatusTags();
    }},
  plasma_singularity: { id:'plasma_singularity', name:'Singularity', emoji:'⚫', tier:2, baseCd:6,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`⚫ ${e.name} opens a SINGULARITY!`, 'enemy');
      performHit('enemy','player',{baseDamage:35,effects:[{type:'stun',turns:1}],abilityElement:'Plasma',isEnemyAttack:true});
      e.status.phaseTurns=1; e.status.battleDodgeBonus=(e.status.battleDodgeBonus||0)+0.2;
      renderStatusTags();
    }},

  // ═══ AIR ═══
  air_twin_gust: { id:'air_twin_gust', name:'Twin Gust', emoji:'🌀', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌀 ${e.name} Twin Gust! (×2)`, 'enemy');
      performHit('enemy','player',{baseDamage:10,effects:[],abilityElement:'Air',isEnemyAttack:true,hits:2});
    }},
  air_gale_force: { id:'air_gale_force', name:'Gale Force', emoji:'💨', tier:0, baseCd:2,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`💨 ${e.name} Gale Force!`, 'enemy');
      performHit('enemy','player',{baseDamage:22,effects:[],abilityElement:'Air',isEnemyAttack:true});
    }},
  air_cyclone: { id:'air_cyclone', name:'Cyclone', emoji:'🌪️', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌪️ ${e.name} Cyclone! (×3 hits)`, 'enemy');
      performHit('enemy','player',{baseDamage:10,effects:[],abilityElement:'Air',isEnemyAttack:true,hits:3});
    }},
  air_wind_shield: { id:'air_wind_shield', name:'Wind Shield', emoji:'🌬️', tier:1, baseCd:3,
    fn(i){ const e=combat.enemies[i];
      e.status.battleDodgeBonus = (e.status.battleDodgeBonus||0)+0.2;
      const armor = Math.round(15 * 2.1125);
      e.status.block=(e.status.block||0)+armor;
      log(`🌬️ ${e.name} Wind Shield! (+20% dodge, +${armor} Block)`, 'enemy');
      renderStatusTags();
    }},
  air_sky_slam: { id:'air_sky_slam', name:'Sky Slam', emoji:'🌩️', tier:1, baseCd:4,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`🌩️ ${e.name} Sky Slam!`, 'enemy');
      performHit('enemy','player',{baseDamage:20,effects:[{type:'stun',turns:1}],abilityElement:'Air',isEnemyAttack:true});
    }},
  air_tempest: { id:'air_tempest', name:'Tempest', emoji:'⛈️', tier:2, baseCd:5,
    fn(i){ const e=combat.enemies[i]; setActiveEnemy(i);
      log(`⛈️ ${e.name} TEMPEST! (×5 rapid hits)`, 'enemy');
      performHit('enemy','player',{baseDamage:10,effects:[],abilityElement:'Air',isEnemyAttack:true,hits:5});
      e.status.battleDodgeBonus=(e.status.battleDodgeBonus||0)+0.1;
      renderStatusTags();
    }},
};

// ── ELEMENT → SPELL POOL MAPPING (uses ENEMY_SPELL_PARAMS ids) ───────────────
const ENEMY_ABILITY_POOL = {
  Fire:      { 0:['fire_ignite','fire_flame_burst'], 1:['fire_combustion_strike','fire_wildfire','fire_magma_armor'], 2:['fire_inferno'] },
  Water:     { 0:['water_foam_burst','water_tidal_shield'], 1:['water_riptide','water_healing_surge','water_drown'], 2:['water_tsunami'] },
  Ice:       { 0:['ice_frost_bolt','ice_glacial_armor'], 1:['ice_flash_freeze','ice_shatter_strike'], 2:['ice_cryostasis'] },
  Lightning: { 0:['lightning_zap','lightning_chain'], 1:['lightning_overcharge','lightning_blitz','lightning_static_field'], 2:['lightning_charge_shot'] },
  Earth:     { 0:['earth_fortify','earth_boulder'], 1:['earth_seismic','earth_stone_stance','earth_petrify'], 2:['earth_cataclysm'] },
  Nature:    { 0:['nature_entangle','nature_thornwall'], 1:['nature_wild_growth','nature_vine_lash','nature_spore_cloud'], 2:['nature_wrath'] },
  Plasma:    { 0:['plasma_phase_strike','plasma_phase_shift'], 1:['plasma_void_pulse','plasma_evasion_boost'], 2:['plasma_singularity'] },
  Air:       { 0:['air_twin_gust','air_gale_force'], 1:['air_cyclone','air_wind_shield','air_sky_slam'], 2:['air_tempest'] },
};

const ENEMY_SPELL_POOL_BY_ELEMENT = {
  Fire:      { 0:['ignite','ember_storm'],                  1:['flame_wave','forge_blast'],              2:['white_heat'] },
  Water:     { 0:['tidal_surge','riptide'],                 1:['whirlpool','healing_tide'],              2:['tsunami'] },
  Ice:       { 0:['frost_bolt','glacial_spike','snowstorm'],1:['flash_freeze'],                          2:['ice_age'] },
  Lightning: { 0:['zap','chain_lightning'],                 1:['thunder_strike','megavolt'],             2:['thunderclap'] },
  Earth:     { 0:['seismic_wave','echo_slam'],              1:['earthshaker'],                           2:['cataclysm'] },
  Nature:    { 0:['vine_strike','bramble_burst'],            1:['wild_growth'],                          2:['natures_wrath'] },
  Plasma:    { 0:[], 1:[], 2:[] },
  Air:       { 0:['quintuple_hit','tornado'],               1:['windy_takedown','slipcut'],              2:['storm_rush'] },
};

const RIVAL_LEGENDARY_FROM_ZONE_IDX = 3;

// Build ability list for an enemy based on element + zone depth
// incantLvl: number of failed bonus-action rolls — boosts the priority ability's _scaleMult
function buildEnemyAbilities(element, gymIdx, difficulty, bonusActions, incantLvl, isRival){
  const pool = ENEMY_SPELL_POOL_BY_ELEMENT[element];
  if(!pool) return [];

  const maxTier = maxAbilityTierForZone(gymIdx);
  const count   = abilityCountForZone(gymIdx, difficulty||'easy', bonusActions||0);

  // Collect eligible spell ids by tier
  const candidates = [];
  for(let t=0; t<=maxTier; t++){
    (pool[t]||[]).forEach(id=>candidates.push({id, tier:t}));
  }

  // Pick `count` spells, biased toward higher tiers in later zones
  const chosen = [];
  const shuffled = [...candidates].sort(()=>Math.random()-0.5);

  // Always include at least one tier-0 to anchor
  const tier0 = shuffled.filter(c=>c.tier===0);
  if(tier0.length) chosen.push(tier0[Math.floor(Math.random()*tier0.length)]);

  // Fill remainder preferring higher tiers
  const remaining = shuffled.filter(c=>!chosen.find(x=>x.id===c.id));
  remaining.sort((a,b)=>b.tier-a.tier);
  while(chosen.length < count && remaining.length){
    chosen.push(remaining.shift());
  }

  // From zone 4 the rival always brings one legendary spell
  if(isRival && gymIdx >= RIVAL_LEGENDARY_FROM_ZONE_IDX && !chosen.some(c=>c.tier===2)){
    const legendary = pickRandom(pool[2]||[], 1);
    if(legendary.length) chosen.push({id:legendary[0], tier:2});
  }

  // Build live ability objects from SPELL_CATALOGUE + ENEMY_SPELL_VALUES
  const built = chosen.map(c => _buildEnemyAbilityFromSpell(c.id));

  // Apply incantation boost to the highest-tier ability
  if((incantLvl||0) > 0 && built.length > 0){
    const priority = built.reduce((best, ab) => ab.tier > best.tier ? ab : best, built[0]);
    priority._scaleMult = Math.min(1.0, 0.6 + (incantLvl||0) * 0.12);
  }

  // Every enemy always gets Brace — universal armor ability
  built.unshift({ ...ENEMY_ABILITY_CATALOGUE['brace'], cd:0 });

  return built;
}

// Called each round start to tick enemy ability cooldowns
function tickEnemyAbilityCDs(){
  combat.enemies.forEach(e=>{
    if(!e.alive || !e.abilities) return;
    e.abilities.forEach(a=>{ if(a.cd>0) a.cd--; });
    // Tick static field duration
    if(e._staticFieldTurns > 0){
      e._staticFieldTurns--;
      if(e._staticFieldTurns <= 0 && e._staticPowerBonus){
        e.statPow = Math.max(0, (e.statPow||0) - e._staticPowerBonus);
        e._staticPowerBonus = 0;
        log(`🌩️ ${e.name}'s Static Field fades.`, 'status');
      }
    }
  });
}

// ── MOVE CHOICE ──────────────────────────────────────────────────────────────
// Enemies plan a whole turn at round start. For each action they either look for the best move
// (chance below, by zone) or pick with _pickRandomAbility, which lands on the best move about
// 30% of the time. Together that is roughly 40 / 55 / 70 / 85% best moves in zones 1 to 4+.
// Move values are in rough HP: damage dealt, damage prevented, or HP restored.
const ENEMY_SMART_CHANCE_BY_ZONE = [0.15, 0.35, 0.55, 0.80];

const ENEMY_AI_STATUS_ROUNDS = 3;     // how many rounds a lasting status is expected to matter
const ENEMY_AI_FOLLOW_UP     = 0.9;   // weight of the best follow-up move (this is what sets up combos)
const ENEMY_AI_LETHAL        = 1000;  // bonus for a move that should defeat the player

// Leaders make fewer mistakes than the enemies of their zone
const LEADER_SMART_BONUS = 0.25;
function leaderSmartChance(gymIdx){ return Math.min(0.95, enemySmartChance(gymIdx) + LEADER_SMART_BONUS); }

function enemySmartChance(gymIdx){
  const last = ENEMY_SMART_CHANCE_BY_ZONE.length - 1;
  return ENEMY_SMART_CHANCE_BY_ZONE[Math.max(0, Math.min(last, gymIdx||0))];
}

// Snapshot of the fight as this enemy sees it. Updated move by move while it plans its turn.
function _enemyPlanState(e){
  const prevIdx = combat.activeEnemyIdx;
  combat.activeEnemyIdx = combat.enemies.indexOf(e);
  const p   = status.player;
  const el  = primaryElement(e.element||'');
  const efx = effectPowerFor('enemy');
  const conduction = enemyHasPassive('lightning_conduction') ? 0.02 : 0;
  const playerEfx  = effectPowerFor('player');
  const shockCut   = Math.min(0.75, (e.status.shockStacks||0) * ((3 + playerEfx/10)/100 + conduction));
  const st = {
    element: el,
    efx: efx,
    pow: attackPowerFor('enemy', 'player'),
    def: defenseFor('player'),
    dmgMult: (combat.activeZoneElement === el ? 1.2 : 1) * (1 - shockCut),
    hitChance: 1 - Math.min(1, dodgeChanceFor('player')),
    doubleChance: enemyHasPassive('lightning_double') ? Math.min(1, (30 + Math.floor(efx/2))/100) : 0,
    burnPerStack: burnDmgPerStack('enemy', efx),
    combustion: enemyHasPassive('fire_combustion'),
    pyromaniac: enemyHasPassive('fire_pyromaniac'),
    seaFoam: enemyHasPassive('water_sea_foam'),
    thorns: enemyHasPassive('nature_thorned_strikes'),
    // rough damage the player can deal in a turn
    threat: (BASE_DMG + attackPowerFor('player', 'enemy')) * (BASE_ACTIONS_PER_TURN + (player.bonusActions||0)),
    playerHP: player.hp,
    block: effectiveArmor('player'),
    barrier: !!p.barrier,
    burn: p.burnStacks||0,
    frost: p.frostStacks||0,
    frozen: !!p.frozen,
    root: p.rootStacks||0,
    growth: p.overgrowthStacks||0,
    immune: (p.debuffImmune||0) > 0,
    stunned: (p.stunned||0) > 0,
    hp: e.hp,
    maxHP: e.enemyMaxHP,
    selfBlock: e.status.block||0,
    surged: (p.leaderSurge||0) > 0,
    momentum: e.status.momentumStacks||0,
    treants: e.isGym ? _leaderTreants().length : 0,
    forge: leaderHasPassive('fire_forge_master'),
    superconductor: leaderHasPassive('lightning_superconductor'),
  };
  combat.activeEnemyIdx = prevIdx;
  return st;
}

// What a move does, in one shape for spells, Brace and the basic attack
function _enemyMoveSpec(e, ability){
  if(!ability){
    const el = primaryElement(e.element||'');
    return { base:e.enemyDmg, hits:1, effects:enemyElementalEffects(el), frost:el==='Ice'?2:0, foam:el==='Water'?1:0,
      root:0, shock:0, heal:0, armor:0, crack:el==='Earth'?5:0 };
  }
  if(ability.id === 'brace'){
    return { base:0, hits:0, effects:[], frost:0, foam:0, root:0, shock:0, heal:0, armor:enemyBraceBlock(e), crack:0 };
  }
  const v = ENEMY_SPELL_VALUES[ability.id] || {};
  return { base:Math.round((v.baseDmg||0) * (ability._scaleMult||0.6)), hits:v.hits||0, effects:v.effects||[],
    frost:v.frost||0, foam:v.foam||0, root:v.root||0, shock:v.shock||0, heal:v.heal||0, armor:v.armor||0, crack:v.crackArmor||0,
    leader:e.isGym ? v : null, scale:ability._scaleMult||0.6 };
}

// Returns the value of a move and changes st to what the fight should look like afterwards
function _enemyApplyMove(st, m){
  let value = 0;
  let damage = 0;
  const rootBonus = ROOT_POWER_PER_STACK + Math.floor(st.efx/10);

  const swings = (m.base > 0 || m.effects.length > 0) ? Math.max(1, m.hits) * (1 + st.doubleChance) * st.hitChance : 0;
  for(let left = swings; left > 0; left--){
    const part = Math.min(1, left);
    if(st.barrier){ st.barrier = false; continue; }   // the first hit only breaks it
    if(m.base > 0){
      let dmg = Math.max(0, (m.base + st.pow) * st.dmgMult - Math.max(0, st.def));
      if(st.frozen && st.element === 'Ice'){ dmg *= 1.5; st.frozen = false; st.frost = Math.max(0, st.frost - 10); }
      const absorbed = Math.min(st.block, dmg);   // negative block means extra damage
      dmg -= absorbed;
      if(st.block > 0) st.block = Math.max(0, st.block - absorbed * part);
      if(st.thorns) dmg += (st.root + st.growth) * 5;
      damage += dmg * part;
    }
    if(!st.immune){
      m.effects.forEach(eff => {
        if(st.root > 0){ st.root--; st.pow = Math.max(0, st.pow - rootBonus); return; }  // Root soaks one effect
        if(eff.type === 'burn'){
          let stacks = eff.stacks + Math.floor(st.efx * 0.2) + (st.pyromaniac ? 3 : 0);
          if(st.combustion && st.burn > 0) stacks += 1 + Math.floor(st.burn / 5);
          st.burn += stacks * part;
          value += stacks * part * st.burnPerStack * ENEMY_AI_STATUS_ROUNDS;
        } else if(eff.type === 'stun' && !st.stunned){
          st.stunned = true;
          value += st.threat * 0.6;
        }
      });
    }
    if(st.element === 'Nature' && m.base > 0){
      st.root += ROOT_PROC_CHANCE * part;
      st.pow  += rootBonus * ROOT_PROC_CHANCE * part;
      value   += rootBonus * ROOT_PROC_CHANCE * part;
    }
  }

  const statusScale = 1 + st.efx/50;
  const foam = (m.foam + (st.seaFoam ? swings : 0)) * statusScale;
  if(foam > 0){
    st.def -= foam * 1.5;
    st.pow += foam * 1.5;
    value  += foam * 1.5 * ENEMY_AI_STATUS_ROUNDS;
  }
  if(m.frost > 0){
    const frost = m.frost * statusScale;
    const before = st.frost;
    st.frost += frost;
    st.block -= frost;
    value += frost * ENEMY_AI_STATUS_ROUNDS;
    if(before < 10 && st.frost >= 10 && !st.frozen){ st.frozen = true; value += st.threat * 0.4; }
  }
  if(m.root > 0){
    st.root += m.root;
    st.pow  += m.root * rootBonus;
    value   += m.root * rootBonus * 2;
  }
  if(m.shock > 0) value += Math.min(0.75, m.shock * (3 + st.efx/10)/100) * st.threat * 2;
  if(m.crack > 0 && st.block > 0){
    const crack = Math.min(st.block, m.crack);
    st.block -= crack;
    value += crack;
  }
  if(m.heal > 0){
    const healed = Math.min(m.heal, st.maxHP - st.hp);
    st.hp += healed;
    value += healed * (st.hp < st.maxHP * 0.5 ? 1.4 : 1);
  }
  if(m.armor > 0){
    // Block only helps up to what the player can deal in a turn
    const useful = Math.min(m.armor, Math.max(0, st.threat - st.selfBlock));
    st.selfBlock += m.armor;
    value += useful * (st.hp < st.maxHP * 0.5 ? 1.3 : 0.8);
  }

  if(m.leader){
    const res = _leaderMoveValue(st, m.leader, m.scale);
    damage += res.damage;
    value  += res.later;
  }

  value += Math.min(damage, st.playerHP);
  if(damage > 0 && damage >= st.playerHP) value += ENEMY_AI_LETHAL;
  st.playerHP = Math.max(0, st.playerHP - damage);
  return value;
}

// What the leader-only parts of a spell are worth: damage now, and value that comes later
function _leaderMoveValue(st, v, scale){
  let damage = 0;
  let later = 0;
  if(v.melt){
    let pts = (v.melt * scale + st.pow * 0.5) * (st.forge ? 1.3 : 1);
    if(st.block > 0){
      const cost = Math.min(pts, Math.ceil(st.block / 3));
      st.block = Math.max(0, st.block - cost * 3);
      pts -= cost;
      later += cost;
    }
    damage += pts * 1.5;
  }
  if(v.burn){
    st.burn += v.burn;
    later += v.burn * st.burnPerStack * ENEMY_AI_STATUS_ROUNDS;
  }
  if(v.perMomentum){
    const stacks = Math.floor(st.momentum);
    if(stacks > 0) damage += Math.max(0, stacks * v.perMomentum * scale + st.pow - Math.max(0, st.def)) * st.hitChance;
    later -= stacks * 0.8 * 2;   // attack power given up
    st.momentum = 0;
  }
  if(v.selfDmg){
    if(st.superconductor) damage += v.selfDmg * scale * 3;
    else later -= v.selfDmg * scale;
  }
  if(v.surge && !st.surged){ later += (v.surge * scale + st.pow * 0.5) * 0.8; st.surged = true; }
  if(v.seed === 'damage') later += (v.seedPower * scale + st.efx * 0.5) * 0.9;
  if(v.seed === 'root')   later += 2 * (ROOT_POWER_PER_STACK + Math.floor(st.efx/10)) * 2;
  if(v.treant && st.treants < LEADER_MAX_TREANTS){ later += st.threat * 0.8; st.treants++; }
  return { damage, later };
}

// Best move now, counting the best follow-up if another action is left. null means basic attack.
function _pickBestAbility(e, ready, st, canBasic, slotsLeft){
  const moves = canBasic ? [null, ...ready] : [...ready];
  let best = null;
  let bestScore = -1;
  moves.forEach(move => {
    const after = { ...st };
    let score = _enemyApplyMove(after, _enemyMoveSpec(e, move));
    if(slotsLeft > 0){
      let follow = 0;
      const nextMoves = move ? [null, ...ready] : [...ready];
      nextMoves.forEach(next => {
        if(next && move && next.id === move.id) return;
        follow = Math.max(follow, _enemyApplyMove({ ...after }, _enemyMoveSpec(e, next)));
      });
      score += follow * ENEMY_AI_FOLLOW_UP;
    }
    if(score > bestScore){ bestScore = score; best = move; }
  });
  return best;
}

// Pick an ability for this enemy to use. Returns null for a basic attack
// (or for no action, when canBasic is false because the basic attack is on cooldown).
function pickEnemyAbility(e, gymIdx, canBasic, slotsLeft){
  const ready = (e.abilities||[]).filter(a=>a.cd<=0);
  if(!ready.length) return null;
  if(!e._plan) e._plan = _enemyPlanState(e);

  const choice = Math.random() < (e.isGym ? leaderSmartChance(gymIdx) : enemySmartChance(gymIdx))
    ? _pickBestAbility(e, ready, e._plan, canBasic, slotsLeft)
    : _pickRandomAbility(e, ready);
  if(choice || canBasic) _enemyApplyMove(e._plan, _enemyMoveSpec(e, choice));
  return choice;
}

// The "mistake" pick: reacts to its own health and Block, otherwise random
function _pickRandomAbility(e, ready){
  const hpPct = e.hp / e.enemyMaxHP;
  const hasNoBlock = (e.status.block||0) === 0;

  // Brace: use proactively when undefended
  const brace = ready.find(a=>a.id==='brace');
  if(brace){
    const braceChance = (hpPct < 0.5 && hasNoBlock) ? 0.65 : hasNoBlock ? 0.35 : 0.15;
    if(Math.random() < braceChance) return brace;
  }

  // Below 40% HP: strongly prefer any defensive / healing ability
  if(hpPct < 0.4){
    const defensive = ready.find(a=>
      a.id === 'brace' ||
      (ENEMY_SPELL_VALUES[a.id] && ((ENEMY_SPELL_VALUES[a.id].heal||0) > 0 || (ENEMY_SPELL_VALUES[a.id].armor||0) > 0))
    );
    if(defensive && Math.random()<0.65) return defensive;
  }

  // Use high-tier abilities when available
  if(ready.find(a=>a.tier>=1) && Math.random()<0.55){
    const powerful = ready.filter(a=>a.tier>=1);
    return powerful[Math.floor(Math.random()*powerful.length)];
  }

  // Random ability with 50% overall chance
  if(Math.random()<0.5) return ready[Math.floor(Math.random()*ready.length)];
  return null;
}

// ── ENEMY ITEM CATALOGUE ──────────────────────────────────────────────────────
const ENEMY_ITEM_CATALOGUE = [
  { id:'enemy_healing_draught', name:'Healing Draught', emoji:'🧪',
    fn(i){ const e=combat.enemies[i];
      const heal = Math.round(e.enemyMaxHP * 0.20);
      e.hp = Math.min(e.enemyMaxHP, e.hp + heal);
      log(`🧪 ${e.name} drinks a Healing Draught! (+${heal} HP)`, 'enemy');
      updateHPBars();
    }},
  { id:'enemy_iron_flask', name:'Iron Flask', emoji:'⚗️',
    fn(i){ const e=combat.enemies[i];
      const armor = Math.round(15 * 2.1125);
      e.status.block = (e.status.block||0) + armor;
      log(`⚗️ ${e.name} uses an Iron Flask! (+${armor} Block)`, 'enemy');
      renderStatusTags();
    }},
];

// Hint strings shown under each intent label
const ENEMY_ABILITY_HINTS = {
  brace:                  '6+ Block',
  fire_ignite:            '8 dmg · +6 🔥 Burn',
  fire_flame_burst:       '18 dmg · +4 🔥 Burn',
  fire_combustion_strike: '14+ dmg · +3 🔥 Burn',
  fire_wildfire:          'Doubles Burn stacks',
  fire_magma_armor:       '26+ Block',
  fire_inferno:           '30 dmg · +21 🔥 Burn',
  water_foam_burst:       '10 dmg · +3 🫧 Foam',
  water_tidal_shield:     '26+ Block',
  water_riptide:          '8 dmg ×3 · +1 Foam each',
  water_healing_surge:    'Heals 25+ HP',
  water_drown:            'Stuns if ≥4 Foam · else +2 Foam',
  water_tsunami:          '10 dmg × Foam stacks',
  ice_frost_bolt:         '12 dmg · Stun 1t · +1 ❄️ Frost',
  ice_glacial_armor:      '33+ Block',
  ice_flash_freeze:       '+6 ❄️ Frost',
  ice_shatter_strike:     'Up to 40+ dmg (scales with Frost)',
  ice_cryostasis:         '+46 Block · Heals 30 · self Stun 1t',
  lightning_zap:          '12 dmg',
  lightning_chain:        '6 dmg ×4',
  lightning_overcharge:   '20 dmg · +3 ⚡ Shock',
  lightning_blitz:        'Detonates Shock stacks for big dmg',
  lightning_static_field: '+Power for 2 turns',
  lightning_charge_shot:  'Charges — massive hit next action',
  earth_fortify:          '26+ Block',
  earth_boulder:          '22 dmg',
  earth_seismic:          '16 dmg · cracks 15 Armor',
  earth_stone_stance:     '39+ Block · +3 Stone stacks',
  earth_petrify:          '18 dmg · Stun 2t',
  earth_cataclysm:        '50+ dmg or Stone ×25',
  nature_entangle:        '10 dmg · +2 🌿 Root',
  nature_thornwall:       '33+ Block · Thorns on hit',
  nature_wild_growth:     'Heals 20+ HP · +20 Block',
  nature_vine_lash:       '8 dmg ×3 · +1 Root each',
  nature_spore_cloud:     '8 dmg · Stun 1t · +3 🌿 Root',
  nature_wrath:           'Root stacks × 20 dmg',
  plasma_phase_strike:    '14 dmg',
  plasma_phase_shift:     'Dodges next hit',
  plasma_void_pulse:      '20 dmg · gains Phase',
  plasma_evasion_boost:   '+15% dodge · gains Phase',
  plasma_singularity:     '35 dmg · Stun 1t · +20% dodge',
  air_twin_gust:          '10 dmg ×2',
  air_gale_force:         '22 dmg',
  air_cyclone:            '10 dmg ×3',
  air_wind_shield:        '+20% dodge · +20 Block',
  air_sky_slam:           '20 dmg · Stun 1t',
  air_tempest:            '10 dmg ×5',
};

// Pick an item for the enemy to use (returns item or null)
function pickEnemyItem(e){
  if(!e.items || e.items.length===0) return null;
  const hpPct = e.hp / e.enemyMaxHP;
  const heal = e.items.find(it=>it.id==='enemy_healing_draught');
  if(heal && hpPct < 0.40 && Math.random() < 0.75) return heal;
  const flask = e.items.find(it=>it.id==='enemy_iron_flask');
  if(flask && (e.status.block||0)===0 && Math.random() < 0.59) return flask;
  return null;
}

// Scale enemy base stats by zone depth (applied in makeEnemyObj)
function scaleEnemyForZone(enc, gymIdx){
  // HP and damage scale per zone — roughly +25% HP and +20% dmg per zone
  const hpMult  = 1 + gymIdx * 0.336;
  const dmgMult = 1 + gymIdx * 0.22;
  return {
    enemyMaxHP: Math.round(enc.enemyMaxHP * hpMult),
    enemyDmg:   Math.round(enc.enemyDmg   * dmgMult),
  };
}


