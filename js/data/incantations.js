// ===== incantations.js =====
// ─── SPELL INCANTATION SYSTEM ─────────────────────────────────────────────────
// Incantations upgrade one specific stat on a spell with decaying returns.
// Formula: bonus = sum of (baseScale × decay^i) for i = 0 to level-2
// Level 1 = base value (no bonus). Level 2 = +baseScale. Level 3 = +baseScale + baseScale×decay. Etc.

const SPELL_RARITY = {
  dim:     { label: 'Dim',     color: null,      level: 1 },
  kindled: { label: 'Kindled', color: '#c06010',  level: 2 },
  blazing: { label: 'Blazing', color: '#bb1200',  level: 3 },
  radiant: { label: 'Radiant', color: '#d4aa20',  level: 4 },
};

// Compute cumulative bonus at a given incantation level.
// level 1 → 0 bonus. level 2 → baseScale. level 3 → baseScale + baseScale*decay. Etc.
function _incantationBonus(level, baseScale, decay) {
  if (!level || level <= 1) return 0;
  let bonus = 0;
  for (let i = 0; i < level - 1; i++) {
    bonus += baseScale * Math.pow(decay, i);
  }
  return bonus;
}

// Per-spell config — which stat scales, by how much, and with what decay.
// Only spells with their execute() wired to read incantationLevel should appear here.
const SPELL_INCANTATION_CONFIG = {
  // ── FIRE ────────────────────────────────────────────────────────────────────
  ignite:          { scaledStat: 'burnStacks',      baseScale: 3,    decay: 0.90 },
  ember_storm:     { scaledStat: 'hits',             baseScale: 1,    decay: 1.00 },
  flame_wave:      { scaledStat: 'burnStacks',      baseScale: 2,    decay: 0.90 },
  firewall:        { scaledStat: 'firewallStacks',  baseScale: 1,    decay: 0.90 },
  grease_fire:     { scaledStat: 'burnAdded',       baseScale: 2,    decay: 0.90 },
  fire_heal:       { scaledStat: 'healPerStack',    baseScale: 0.2,  decay: 0.95 },
  fire_rage:       { scaledStat: 'rageTurns',       baseScale: 1,    decay: 1.00 },
  // Melt spells
  melt_strike:     { scaledStat: 'meltPoints',      baseScale: 3,    decay: 0.90 },
  forge_blast:     { scaledStat: 'meltPoints',      baseScale: 2,    decay: 0.90 },
  crucible:        { scaledStat: 'multiplier',      baseScale: 0.5,  decay: 0.90 },
  scorch_through:  { scaledStat: 'meltPoints',      baseScale: 2,    decay: 0.90 },
  slag:            { scaledStat: 'meltPoints',      baseScale: 2,    decay: 0.90 },
  heat_surge:      { scaledStat: 'meltPoints',      baseScale: 3,    decay: 0.90 },
  smelt:           { scaledStat: 'meltPoints',      baseScale: 2,    decay: 0.90 },
  crucible_burst:  { scaledStat: 'meltPoints',      baseScale: 5,    decay: 0.90 },
  melt_down:       { scaledStat: 'multiplier',      baseScale: 0.2,  decay: 0.90 },

  // ── WATER ────────────────────────────────────────────────────────────────────
  tidal_surge:     { scaledStat: 'healBase',        baseScale: 3,    decay: 0.90 },
  riptide:         { scaledStat: 'hits',            baseScale: 1,    decay: 1.00 },
  healing_tide:    { scaledStat: 'healAmount',      baseScale: 8,    decay: 0.95 },
  whirlpool:       { scaledStat: 'foamPerHit',      baseScale: 1,    decay: 0.90 },
  tidal_shield:    { scaledStat: 'armorAmount',     baseScale: 4,    decay: 0.95 },
  cleanse_current: { scaledStat: 'healPerEffect',   baseScale: 4,    decay: 0.90 },

  // ── ICE ──────────────────────────────────────────────────────────────────────
  frost_bolt:      { scaledStat: 'frostStacks',     baseScale: 0.4,  decay: 0.90 },
  glacial_spike:   { scaledStat: 'baseDamage',      baseScale: 10,   decay: 0.95 },
  snowstorm:       { scaledStat: 'frostStacks',     baseScale: 0.4,  decay: 0.90 },
  flash_freeze:    { scaledStat: 'frostStacks',     baseScale: 1,    decay: 0.90 },
  shatter:         { scaledStat: 'multiplier',      baseScale: 0.5,  decay: 0.90 },
  frozen_ground:   { scaledStat: 'duration',        baseScale: 1,    decay: 1.00 },
  cryostasis:      { scaledStat: 'healAmount',      baseScale: 6,    decay: 0.95 },

  // ── LIGHTNING ────────────────────────────────────────────────────────────────
  zap:             { scaledStat: 'shockStacks',     baseScale: 0.4,  decay: 0.90 },
  chain_lightning: { scaledStat: 'bounces',         baseScale: 1,    decay: 1.00 },
  overcharge:      { scaledStat: 'shockStacks',     baseScale: 1,    decay: 0.90 },
  feedback:        { scaledStat: 'shockStacks',     baseScale: 1,    decay: 0.90 },
  short_circuit:   { scaledStat: 'shockApplied',    baseScale: 1,    decay: 1.00 },
  // Surge spells
  bolt:              { scaledStat: 'surgeValue',      baseScale: 5,    decay: 0.90 },
  thunder_strike:    { scaledStat: 'shockStacks',     baseScale: 0.5,  decay: 0.90 },
  ball_lightning:    { scaledStat: 'surgeValue',      baseScale: 4,    decay: 0.90 },
  static_charge:     { scaledStat: 'surgeValue',      baseScale: 10,   decay: 0.90 },
  megavolt:          { scaledStat: 'baseDamage',      baseScale: 8,    decay: 0.90 },
  supercharge:       { scaledStat: 'surgeBonus',      baseScale: 10,   decay: 0.90 },
  residual_current:  { scaledStat: 'surgeValue',      baseScale: 10,   decay: 0.90 },
  grounded:          { scaledStat: 'surgePerDebuff',  baseScale: 1,    decay: 0.90 },

  // ── EARTH ────────────────────────────────────────────────────────────────────
  seismic_wave:    { scaledStat: 'armorStrip',      baseScale: 1,    decay: 1.00 },
  fortify:         { scaledStat: 'armorAmount',     baseScale: 3,    decay: 0.95 },
  echo_slam:       { scaledStat: 'dmgPerEnemy',     baseScale: 1,    decay: 0.95 },
  earthshaker:     { scaledStat: 'multiplier',      baseScale: 0.5,  decay: 0.90 },
  dig:             { scaledStat: 'baseAmount',      baseScale: 2,    decay: 0.95 },
  cataclysm:       { scaledStat: 'dmgPerStack',     baseScale: 5,    decay: 0.90 },

  // ── NATURE ───────────────────────────────────────────────────────────────────
  vine_strike:     { scaledStat: 'hits',             baseScale: 1,    decay: 1.00 },
  // Seed spells
  damage_seed:     { scaledStat: 'dmgPerStack',     baseScale: 5,    decay: 0.90 },
  root_seed:       { scaledStat: 'rootPerStack',    baseScale: 1,    decay: 1.00 },
  silence_seed:    { scaledStat: 'silenceTurns',    baseScale: 1,    decay: 1.00 },
  armor_seed:      { scaledStat: 'armorPerStack',   baseScale: 8,    decay: 0.95 },
  deep_soil:       { scaledStat: 'bonusStacks',     baseScale: 1,    decay: 1.00 },
  world_tree:      { scaledStat: 'stacksPerType',   baseScale: 1,    decay: 1.00 },
  thornwall:       { scaledStat: 'rootStacks',      baseScale: 1,    decay: 1.00 },
  natures_call:    { scaledStat: 'treantHP',        baseScale: 5,    decay: 0.95 },
  bramble_burst:   { scaledStat: 'baseDamage',      baseScale: 8,    decay: 0.90 },
  nourish:         { scaledStat: 'healAmount',      baseScale: 3,    decay: 0.95 },

  // ── PLASMA ───────────────────────────────────────────────────────────────────
  plasma_lance:    { scaledStat: 'dmgPerCharge',    baseScale: 1,    decay: 0.90 },
  obliteration:    { scaledStat: 'baseDamage',      baseScale: 1,    decay: 0.90 },

  // ── AIR ──────────────────────────────────────────────────────────────────────
  quintuple_hit:   { scaledStat: 'hits',            baseScale: 1,    decay: 1.00 },
  become_wind:     { scaledStat: 'momentumGained',  baseScale: 2,    decay: 0.95 },
  tornado:         { scaledStat: 'baseDamage',      baseScale: 3,    decay: 0.95 },
  twin_strike:     { scaledStat: 'hits',            baseScale: 1,    decay: 1.00 },
  windy_takedown:  { scaledStat: 'baseDamage',      baseScale: 5,    decay: 0.95 },

  // ── DUO / MERGED ─────────────────────────────────────────────────────────────
  plasma_arc:    { scaledStat: 'meltPoints',    baseScale: 3,  decay: 0.90 },
  superheated:   { scaledStat: 'burnMult',      baseScale: 0,  decay: 1.00 },
  thunderroot:   { scaledStat: 'surgeValue',    baseScale: 4,  decay: 0.90 },
  static_bloom:  { scaledStat: 'shockPerStack', baseScale: 1,  decay: 1.00 },
  burning_grove: { scaledStat: 'burnAdded',     baseScale: 2,  decay: 0.90 },
  char_bloom:    { scaledStat: 'seedBonus',     baseScale: 1,  decay: 1.00 },

  // ── NEUTRAL ──────────────────────────────────────────────────────────────────
  power_strike:    { scaledStat: 'baseDamage',      baseScale: 10,   decay: 0.95 },
  double_tap:      { scaledStat: 'baseDamage',      baseScale: 5,    decay: 0.95 },
  shield_bash:     { scaledStat: 'armorAmount',     baseScale: 3,    decay: 0.95 },
  vampiric_strike: { scaledStat: 'lifeStealPct',    baseScale: 0.08, decay: 0.90 },
  war_cry:         { scaledStat: 'powerBonus',      baseScale: 3,    decay: 0.90 },

};

// Base values used for upgrade display calculations
const _INCANTATION_BASE_VALUES = {
  ignite:          15,
  ember_storm:     3,  // hits
  fire_heal:       1.0,
  fire_rage:       1,
  flame_wave:      5,
  firewall:        3,
  grease_fire:     4,
  tidal_surge:     10,
  riptide:         3,
  healing_tide:    40,
  whirlpool:       3,
  tidal_shield:    20,
  cleanse_current: 20,
  frost_bolt:      2.0,
  glacial_spike:   25,
  snowstorm:       2.0,
  flash_freeze:    5,
  shatter:         4.0,
  frozen_ground:   3,
  cryostasis:      30,
  zap:             2.0,
  chain_lightning: 4,
  overcharge:      3,
  feedback:        2,
  short_circuit:   1,
  seismic_wave:    5,
  fortify:         15,
  echo_slam:       5,
  earthshaker:     3.0,
  dig:             5,
  cataclysm:       25,
  vine_strike:     3,
  thornwall:       2,
  natures_call:    25,
  bramble_burst:   15,
  nourish:         15,
  silence_seed:    1,
  armor_seed:      30,
  deep_soil:       1,
  plasma_lance:    5,
  obliteration:    5,
  quintuple_hit:   5,
  become_wind:     10,
  tornado:         10,
  twin_strike:     2,
  windy_takedown:  25,

  // Duo / merged spells
  plasma_arc:    20,
  superheated:   2,
  thunderroot:   25,
  static_bloom:  1,
  burning_grove: 10,
  char_bloom:    1,

  // Lightning surge spells
  bolt:              25,
  thunder_strike:    2,
  ball_lightning:    20,
  static_charge:     60,
  megavolt:          50,
  supercharge:       80,  // large surge base
  residual_current:  30,
  grounded:          5,

  // Fire melt spells
  crucible:        2.0,  // armor multiplier
  crucible_burst:  30,   // big nuke base
  melt_down:       1.5,  // multiplier base

  power_strike:    30,
  double_tap:      15,
  shield_bash:     15,
  vampiric_strike: 0.40,
  war_cry:         10,
};

// Roll for spell rarity when a spell is awarded.
// Radiant checked first, then Blazing, then Kindled, else Dim.
// Chances stored on player by talent apply() functions.
function rollSpellRarity() {
  const r = Math.random();
  // Base chance per tier even without any talent investment
  // Kindled: 8% base → up to 48% at max talent
  // Blazing: 4% base → up to 24% at max talent
  // Radiant: 2% base → up to 12% at max talent
  const radiantChance  = (player._rarityChanceRadiant  || 0) + 0.02;
  const blazingChance  = (player._rarityChanceBlazing  || 0) + 0.04;
  const kindledChance  = (player._rarityChanceKindled  || 0) + 0.08 + fittedValue('keen_eye');
  if (r < radiantChance)                           return 'radiant';
  if (r < radiantChance + blazingChance)           return 'blazing';
  if (r < radiantChance + blazingChance + kindledChance) return 'kindled';
  return 'dim';
}

// Compute the scaled value for a spell's incantated stat given its current incantation level.
function incantatedValue(spellObj, baseValue) {
  const cfg = SPELL_INCANTATION_CONFIG[spellObj.id];
  if (!cfg) return baseValue;
  return baseValue + _incantationBonus(spellObj.incantationLevel || 1, cfg.baseScale, cfg.decay);
}

// Stat → short human-readable label (shared by combat button and upgrade popup)
const _STAT_LABELS = {
  baseDamage:'Damage',    burnStacks:'Burn',        burnPerHit:'Burn/Hit',    burnAdded:'Burn+',
  firewallStacks:'Firewall', healBase:'Heal',        healAmount:'Heal',        healPerEffect:'Heal/Effect',
  healPerStack:'Heal/Stack', foamPerHit:'Foam/Hit',  foamApplied:'Foam',       armorAmount:'Armor',
  armorStrip:'Armor Strip',  armorGained:'Armor',    armorBonus:'Armor',       frostStacks:'Frost',
  frostApplied:'Frost',      shockStacks:'Shock',    shockApplied:'Shock',     shockPerEffect:'Shock/Effect',
  hits:'Hits',               bounces:'Bounces',      multiplier:'Mult',        duration:'Duration',
  rootChance:'Root%',        rootStacks:'Root',      treantHP:'Treant HP',
  dmgPerStack:'Dmg/Stack',   dmgPerEnemy:'Dmg/Enemy',dmgPerFoam:'Dmg/Foam',   dmgPerCharge:'Dmg/Charge',
  silenceTurns:'Silence Turns', armorPerStack:'Armor/Stack',
  baseAmount:'Amount',       momentumGained:'Momentum', powerBonus:'Power',   lifeStealPct:'Life Steal',
  rageTurns:'Rage Turns',    immuneTurns:'Immunity',  resetBonus:'Overload',
  surgeValue:'Surge Dmg',   surgeBonus:'Surge+',     surgePerDebuff:'Surge/Debuff',
  shockPerStack:'Shock/Stack', seedBonus:'Seed Stacks', burnMult:'Burn×',
  powPerCharge:'Pow/Charge', pctPerCharge:'Shield%',  hitsPerCharge:'Hits/Charge',
  borrowAmount:'Charge',     powerGained:'Power',     bonusCharge:'Charge',
  actionsGained:'Actions',   attackCount:'Attacks',
  reduction:'Timer−',        bonusStacks:'Stacks+',
};

// Returns "Label: value" string showing the CURRENT incantated stat for display in spell buttons.
function incantationStatDisplay(spellObj) {
  const cfg = SPELL_INCANTATION_CONFIG[spellObj.id];
  if (!cfg) return null;
  const base = _INCANTATION_BASE_VALUES[spellObj.id];
  if (base == null) return null;
  const curLevel = spellObj.incantationLevel || 1;
  const val = base + _incantationBonus(curLevel, cfg.baseScale, cfg.decay);
  let fmt;
  if (cfg.scaledStat === 'rootChance' || cfg.scaledStat === 'lifeStealPct') fmt = Math.round(val * 100) + '%';
  else if (cfg.scaledStat === 'multiplier') fmt = '×' + val.toFixed(2);
  else if (cfg.scaledStat === 'frostStacks' || cfg.scaledStat === 'shockStacks' || cfg.scaledStat === 'frostApplied') fmt = val.toFixed(1);
  else if (typeof base === 'number' && !Number.isInteger(base)) fmt = val.toFixed(1);
  else fmt = Math.round(val).toString();
  return (_STAT_LABELS[cfg.scaledStat] || cfg.scaledStat) + ': ' + fmt;
}

// Returns { stat, prev, next } display strings for the upgrade popup.
function incantationUpgradeDisplay(spellObj) {
  const cfg = SPELL_INCANTATION_CONFIG[spellObj.id];
  if (!cfg) return null;
  const curLevel = spellObj.incantationLevel || 1;
  const base = _INCANTATION_BASE_VALUES[spellObj.id];
  if (base == null) return null;

  const prevBonus = _incantationBonus(curLevel, cfg.baseScale, cfg.decay);
  const nextBonus = _incantationBonus(curLevel + 1, cfg.baseScale, cfg.decay);
  const prevVal = base + prevBonus;
  const nextVal = base + nextBonus;

  const fmt = (v) => {
    if (cfg.scaledStat === 'rootChance' || cfg.scaledStat === 'lifeStealPct') return Math.round(v * 100) + '%';
    if (cfg.scaledStat === 'multiplier') return '×' + v.toFixed(2);
    if (cfg.scaledStat === 'frostStacks' || cfg.scaledStat === 'shockStacks') return v.toFixed(1);
    if (typeof base === 'number' && !Number.isInteger(base)) return v.toFixed(1);
    if (cfg.decay === 1.00) return Math.round(v).toString();
    return Math.round(v).toString();
  };

  return { stat: cfg.scaledStat, prev: fmt(prevVal), next: fmt(nextVal) };
}

// ─── SPELL EFFECT INFO (ℹ button on spell cards) ─────────────────────────────
// SPELL_EFFECT_GLOSSARY says what each effect does in general.
// SPELL_EFFECT_LINES says what one spell does with it, at a given incantation level.
// Each line is [glossary key, text]. Keep the numbers in step with the spell's execute().
const SPELL_EFFECT_GLOSSARY = {
  damage:   { icon:'⚔️', name:'Damage',      text:'Your Attack is added to every hit. The target\'s Defense and Armor reduce it.' },
  direct:   { icon:'🎯', name:'Direct damage', text:'Goes straight to HP. Armor and Defense do not reduce it.' },
  self:     { icon:'🩸', name:'Self damage', text:'You lose this much HP.' },
  heal:     { icon:'💚', name:'Heal',        text:'Restores your HP. Every 2 Defense adds 1 more.' },
  armor:    { icon:'🛡️', name:'Armor',       text:'Absorbs hits before they reach HP, and is used up as it does.' },
  attack:   { icon:'💪', name:'Attack',      text:'Added to the damage of each of your hits.' },
  burn:     { icon:'🔥', name:'Burn',        text:'Deals 1 damage per stack at the start of every turn, more with higher Effect. Ignores Armor and does not fade.' },
  melt:     { icon:'⚒️', name:'Melt',        text:'Each point strips 3 Armor. Points left over deal 1.5 damage each straight to HP.' },
  firewall: { icon:'🔥', name:'Firewall',    text:'Each stack absorbs up to 5 damage from a hit, then puts 2 Burn on the attacker.' },
  foam:     { icon:'🫧', name:'Foam',        text:'Lowers Defense by 1.5 per stack. Loses 1 stack each turn.' },
  frost:    { icon:'❄️', name:'Frost',       text:'Each stack deals 1 damage a turn and lowers Attack and Effect by 1. Loses 1 stack each turn. At 10 stacks the target freezes: it loses an action, and the next Ice hit on it deals 1.5× damage.' },
  shock:    { icon:'⚡', name:'Shock',       text:'The target deals 3% less damage per stack, more with higher Effect, up to 75% less. A quarter of the stacks fade each turn.' },
  surge:    { icon:'🌩️', name:'Surge',       text:'A stored blast. It goes off once the target has taken 60 damage from you, not counting Burn. A target holds one Surge at a time.' },
  root:     { icon:'🌿', name:'Root',        text:'You gain 5 Attack per stack against a rooted target. Loses 1 stack each turn, or when it blocks a Burn or Stun from a hit.' },
  stone:    { icon:'🪨', name:'Stone',       text:'Gives 3 Attack and 2 Armor per stack. A quarter of the stacks fade each turn.' },
  momentum: { icon:'💨', name:'Momentum',    text:'Gives 0.8 Attack and 2% dodge per stack, up to 80% dodge. Air wizards have a 50% chance to gain 1 with each hit. Dodging costs a quarter of your stacks.' },
  priority: { icon:'⏱️', name:'Priority',    text:'Higher priority acts earlier in the turn. Lower priority acts later.' },
  seed:     { icon:'🌱', name:'Seed',        text:'Waits a few turns, then blooms. Planting the same Seed again adds stacks without resetting its timer.' },
  charge:   { icon:'🔮', name:'Charge',      text:'Plasma abilities spend Charge instead of actions. You gain it when enemies damage you.' },
  treant:   { icon:'🌳', name:'Treant',      text:'An ally that attacks a random enemy every turn. You can have up to 4.' },
  stun:     { icon:'💫', name:'Stun',        text:'A stunned enemy skips its next action. If you are stunned, you skip your next turn.' },
  silence:  { icon:'🤫', name:'Silence',     text:'A silenced enemy cannot use abilities. It can still use basic attacks and items. Leaders can still charge and enrage.' },
  cleanse:  { icon:'✨', name:'Cleanse',     text:'Removes Burn, Frost, Stun, Root, Shock and Foam from you.' },
  protect:  { icon:'🌀', name:'Protection',  text:'' },
  actions:  { icon:'➕', name:'Actions',     text:'' },
  cooldown: { icon:'⏳', name:'Cooldown',    text:'' },
  hex:      { icon:'🕸️', name:'Hex',        text:'Attack damage is damage from hits and spells that gets past Armor. Burn, Frost and zone effects do not count, and neither does damage from your own spells.' },
  counter:  { icon:'↩️', name:'Counter',    text:'You still take half, so the attack breaks your Hex. Armor and Barrier work first, and a hit they stop does not use up the Counter. The returned half ignores Armor.' },
  bloodcast:{ icon:'🩸', name:'Blood Cast', text:'Everything the spell does happens twice. If it uses something up, such as Foam, Stone or Seeds, both casts count the full amount. It uses the spell and its cooldown only once.' },
  steal:    { icon:'🫳', name:'Steal',      text:'All of it moves from one wizard to the other.' },
  barrier:  { icon:'🔷', name:'Barrier',    text:'Stops one hit completely, with everything it brings, such as Burn, Frost, Root or Stun. A spell that only applies effects, with no hit, gets past it. Each strike of a spell with several hits counts as one hit. It stays until something hits it. Burn and Frost already on you go through it.' },
  special:  { icon:'✦',  name:'Special',     text:'' },
};

// Base value plus the incantation bonus, rounded the way the spells round it.
function _fxNum(level, base, scale, decay) {
  return Math.round(base + _incantationBonus(level, scale, decay));
}
// Same, but kept to `places` decimals for stats the spells do not round.
function _fxDec(level, base, scale, decay, places) {
  const p = Math.pow(10, places);
  return Math.round((base + _incantationBonus(level, scale, decay)) * p) / p;
}

const SPELL_EFFECT_LINES = {
  // ── FIRE ──
  ignite:         L => [['damage', '5 damage.'], ['burn', `Applies ${_fxNum(L,15,3,0.90)} Burn.`]],
  ember_storm:    L => [['damage', `${_fxNum(L,3,1,1.00)} hits of 5 damage.`], ['burn', 'Each hit applies 3 Burn.']],
  flame_wave:     L => [['damage', `${_fxNum(L,10,2,0.90)} damage to all enemies.`], ['burn', `Applies ${_fxNum(L,5,2,0.90)} Burn to all enemies.`]],
  firewall:       L => [['firewall', `Gives you ${_fxNum(L,3,1,0.90)} Firewall.`]],
  grease_fire:    L => [['burn', `Adds ${_fxNum(L,4,1,0.90)} Burn. The next time Burn deals damage, it deals double.`]],
  extinguish:     L => [['burn', 'Burn on the target deals its damage now. Then half the Burn on the target and on you is removed.'], ['direct', `${_fxNum(L,2,1,0.90)} damage per Burn removed, plus your Attack.`]],
  fire_heal:      L => [['heal', `${_fxDec(L,1,0.2,0.95,2)} HP for each Burn on all enemies and on you.`]],
  fire_rage:      L => [['attack', `+1 Attack for every 2 Burn on all enemies and on you. Lasts ${_fxNum(L,1,1,1.00)} turn${_fxNum(L,1,1,1.00) > 1 ? 's' : ''}.`]],
  brave_burn:     L => [['burn', 'You gain as much Burn as the most burned enemy has.'], ['protect', 'Hits cannot Burn or Stun you for the rest of this turn.']],
  melt_strike:    L => [['melt', `${_fxNum(L,12,3,0.90)} Melt, plus half your Attack.`]],
  forge_blast:    L => [['melt', `${_fxNum(L,8,2,0.90)} Melt, plus half your Attack.`], ['burn', `Then applies ${_fxNum(L,8,2,0.90)} Burn.`]],
  crucible:       L => [['armor', `Multiplies the target's Armor by ${_fxDec(L,2,0.5,0.90,2)}.`], ['melt', 'Melt equal to half of that new Armor, plus a quarter of your Attack.']],
  scorch_through: L => [['melt', `${_fxNum(L,8,2,0.90)} Melt to all enemies, plus half your Attack.`]],
  slag:           L => [['melt', `${_fxNum(L,6,2,0.90)} Melt, plus half your Attack.`], ['burn', 'Applies 1 Burn for each Armor melted.']],
  heat_surge:     L => [['melt', `${_fxNum(L,16,3,0.90)} Melt, plus half your Attack.`], ['heal', 'Heals you for half the HP damage dealt.']],
  smelt:          L => [['melt', `${_fxNum(L,8,2,0.90)} Melt, plus half your Attack.`], ['burn', 'Burn on the target is used up first: each 3 Burn costs 1 Melt.']],
  overheat:       L => [['burn', 'Removes all Burn from you.'], ['melt', `1 Melt per Burn removed${L > 1 ? ` plus ${_fxNum(L,0,2,0.90)}` : ''}, plus half your Attack.`]],
  crucible_burst: L => [['melt', `${_fxNum(L,30,5,0.90)} Melt if the target has 15 or more Armor, otherwise ${_fxNum(L,10,2,0.90)}. Half your Attack is added.`]],
  molten_surge:   L => [['melt', 'All your Melt is doubled for the rest of this turn.']],
  melt_down:      L => [['armor', 'Destroys all of the target\'s Armor.'], ['melt', `Melt equal to ${_fxDec(L,1.5,0.2,0.90,2)}× the Armor destroyed. With no Armor to destroy: 12 Melt plus half your Attack.`]],
  temper:         L => [['melt', 'Your next Melt this battle is doubled.']],
  white_heat:     L => [['melt', 'Melt equal to half your Attack.']],
  searing_verdict:L => [['melt', '15 Melt, plus 3 for every enemy you defeated this run, plus half your Attack.']],

  // ── WATER ──
  tidal_surge:    L => [['damage', '20 damage.'], ['heal', `Heals you for ${_fxNum(L,10,3,0.90)}, plus half your Defense.`]],
  whirlpool:      L => [['damage', '25 damage to all enemies, with 125% of your Attack.'], ['foam', `Applies ${_fxNum(L,3,1,0.90)} Foam to all enemies.`]],
  healing_tide:   L => [['heal', `Heals you for ${_fxNum(L,40,8,0.95)}.`]],
  riptide:        L => [['damage', `${_fxNum(L,3,1,1.00)} hits of 5 damage, each with 35% of your Attack.`]],
  drown:          L => [['stun', 'If the target has 6 or more Foam: Stuns it and removes the Foam.'], ['foam', `Otherwise applies ${_fxNum(L,2,1,1.00)} Foam.`]],
  tidal_shield:   L => [['armor', `Gives you ${_fxNum(L,20,4,0.95)} Armor, plus half your Defense.`], ['heal', 'The next time your Armor absorbs a hit, you heal for the amount absorbed.'], ['foam', 'That attacker gets 1 Foam.']],
  deep_current:   L => [['special', 'Your next Water spell fires twice.']].concat(L > 1 ? [['armor', `Gives you ${_fxNum(L,0,5,0.95)} Armor.`]] : []),
  cleanse_current:L => [['cleanse', 'Cleanses you.'], ['heal', `Heals you for ${_fxNum(L,20,4,0.90)} per effect removed.`]],
  tsunami:        L => [['foam', 'Uses up all Foam on every enemy.'], ['direct', `${_fxNum(L,10,2,0.95)} damage per Foam, plus your Attack.`]],

  // ── ICE ──
  frost_bolt:     L => [['damage', '12 damage.'], ['frost', `Applies ${_fxDec(L,2,0.4,0.90,1)} Frost.`]],
  ice_block:      L => [['protect', 'The next hit against you misses.'], ['frost', `Applies ${_fxDec(L,2,0.4,0.90,1)} Frost to all enemies.`]],
  glacial_spike:  L => [['damage', `${_fxNum(L,25,10,0.95)} damage.`], ['frost', 'Applies 1 Frost.']],
  snowstorm:      L => [['damage', '8 damage to all enemies.'], ['frost', `Applies ${_fxDec(L,2,0.4,0.90,1)} Frost to all enemies.`]],
  flash_freeze:   L => [['frost', `Applies ${_fxDec(L,5,1,0.90,1)} Frost.`]],
  shatter:        L => [['frost', 'Uses up all Frost on the target.'], ['damage', `${_fxDec(L,4,0.5,0.90,2)} damage per Frost used. Your Attack is not added to this one.`]],
  frozen_ground:  L => [['frost', `Applies 2 Frost to all enemies every turn for ${_fxNum(L,3,1,1.00)} turns.`]],
  cryostasis:     L => [['heal', `Heals you for ${_fxNum(L,30,6,0.95)}.`], ['armor', 'Gives you 20 Armor.'], ['frost', 'The next enemy whose hit your Armor absorbs gets 3 Frost.'], ['stun', 'You are Stunned.']],
  ice_age:        L => [['frost', `Applies ${_fxDec(L,5,1,0.90,1)} Frost to all enemies.`], ['stun', 'Frozen enemies are also Stunned for 2 actions.']],

  // ── LIGHTNING ──
  zap:            L => [['damage', `${_fxNum(L,25,2,0.90)} damage, plus 1 per 10 Attack.`], ['shock', `Applies ${_fxDec(L,2,0.4,0.90,1)} Shock.`]],
  chain_lightning:L => [['damage', `Bounces up to ${_fxNum(L,4,1,1.00)} times, hitting a new enemy each time for 11 damage with 125% of your Attack.`], ['shock', 'Each bounce with no new enemy to hit applies 1 Shock to the last one instead.']],
  overcharge:     L => [['shock', `Applies ${_fxNum(L,3,1,0.90)} Shock.`], ['attack', `+${_fxNum(L,30,3,0.90)} Attack next turn.`]],
  blitz:          L => [['shock', 'Uses up all Shock on the target.'], ['direct', 'Each Shock deals a third of your Attack, at least 1.']],
  recharge:       L => [['special', 'Resets your Overload damage to 200%. Only useful with the Overload passive.']],
  electrocute:    L => [['shock', 'Doubles the Shock on the target.'], ['self', '10 damage to you.']],
  feedback:       L => [['shock', `Applies ${_fxNum(L,2,1,0.90)} Shock.`], ['attack', `+${_fxNum(L,15,2,0.90)} Attack next turn.`], ['self', '5 damage to you.']],
  short_circuit:  L => [['special', 'Picks a random enemy, then one of three at random: you gain at least 10 Attack for the rest of this turn, the enemy takes its own attack damage, or the enemy is Stunned.'], ['shock', `Also applies ${_fxNum(L,1,1,1.00)} Shock to it.`]],
  static_cleanse: L => [['cleanse', 'Cleanses you, but also removes your Armor, Stone and Firewall.'], ['shock', 'Applies 2 Shock per effect removed.']],
  charge_shot:    L => [['direct', 'At the start of next turn: 50 damage to all enemies, plus your Attack.']],
  bolt:           L => [['damage', `${_fxNum(L,15,3,0.90)} damage.`], ['surge', `Loads a ${_fxNum(L,25,5,0.90)} damage Surge.`]],
  thunder_strike: L => [['damage', `${_fxNum(L,35,4,0.90)} damage.`], ['shock', `Applies ${_fxNum(L,2,0.5,0.90)} Shock.`]],
  ball_lightning: L => [['damage', `${_fxNum(L,10,5,0.90)} damage to all enemies.`], ['surge', `Loads a ${_fxNum(L,20,4,0.90)} damage Surge on each.`]],
  static_charge:  L => [['surge', `Loads a ${_fxNum(L,60,10,0.90)} damage Surge.`]],
  megavolt:       L => [['damage', `${_fxNum(L,50,8,0.90)} damage.`]],
  supercharge:    L => [['surge', `Loads a Surge of ${_fxNum(L,80,10,0.90)} damage. If the target already has one, adds ${_fxNum(L,40,5,0.90)} to it instead.`]],
  overclock:      L => [['surge', 'Doubles the damage of the Surge on the target.']],
  residual_current:L => [['surge', `When a Surge goes off this turn, loads a new ${_fxNum(L,30,10,0.90)} damage Surge. Works if one already went off this turn too.`]],
  detonator:      L => [['surge', 'Sets off the Surge on the target right away.']],
  grounded:       L => [['cleanse', 'Cleanses you.'], ['surge', `Adds ${_fxNum(L,5,1,0.90)} damage to the target's Surge per effect removed, or loads a new one.`]],
  thunderclap:    L => [['damage', '60 damage to all enemies.'], ['surge', 'Loads a 100 damage Surge on each.']],
  fulgurite:      L => [['damage', '30 damage.'], ['surge', 'For the rest of this battle, Surges need 5 less damage to go off.']],

  // ── EARTH ──
  seismic_wave:   L => [['damage', '20 damage.'], ['armor', `Removes up to ${_fxNum(L,5,1,1.00)} Armor from the target and gives you ${_fxNum(L,5,1,1.00)}.`]],
  fortify:        L => [['armor', `Gives you ${_fxNum(L,15,3,0.95)} Armor.`], ['stone', 'Next turn, what is left of it becomes Stone: 1 for every 5 Armor.']],
  echo_slam:      L => [['damage', `Hits all enemies for ${_fxNum(L,5,1,0.95)} damage times the number of enemies.`]],
  stone_stance:   L => [['stone', 'Your Stone counts double this turn.']].concat(L > 1 ? [['attack', `+${_fxNum(L,0,5,0.90)} Attack for this battle.`]] : []),
  stone_sanctuary:L => [['stone', `Multiplies your Stone by ${_fxDec(L,2,0.5,0.90,2)}.`]],
  earthshaker:    L => [['direct', `${_fxDec(L,3,0.5,0.90,2)}× your Attack as damage.`]],
  dig:            L => [['cleanse', 'Cleanses you.'], ['armor', `Gives you ${_fxNum(L,5,2,0.95)} Armor.`], ['stone', `Gives you ${_fxNum(L,5,2,0.95)} Stone.`]],
  cataclysm:      L => [['stone', 'Uses up all your Stone.'], ['direct', `${_fxNum(L,25,5,0.90)} damage per Stone to all enemies, plus your Attack.`]],

  // ── NATURE ──
  vine_strike:    L => [['damage', `${_fxNum(L,3,1,1.00)} hits of 5 damage, each with 75% of your Attack.`], ['root', 'Each hit has a 50% chance to apply 1 Root.']],
  thornwall:      L => [['armor', `Gives you ${_fxNum(L,30,5,0.90)} Armor.`], ['root', `Applies ${_fxNum(L,2,1,1.00)} Root.`]],
  natures_call:   L => [['treant', `Summons a Treant with ${_fxNum(L,25,5,0.95)} HP that hits for ${_fxNum(L,5,1,0.90)} damage.`], ['root', 'Its attacks have a 50% chance to apply 1 Root.']],
  bramble_burst:  L => [['damage', `${_fxNum(L,15,8,0.90)} damage to all enemies.`], ['root', '50% chance to apply 1 Root to each.']],
  wild_growth:    L => [['root', 'Doubles the Root on the target.']],
  living_forest:  L => [['treant', 'Each of your Treants attacks random enemies twice right now.']],
  spreading_vines:L => [['root', `Applies 1 Root to all enemies every turn for ${_fxNum(L,3,1,1.00)} turns.`], ['armor', 'Gives you 1 Armor on each of those turns.']],
  nourish:        L => [['treant', `Your Treants gain ${_fxNum(L,15,3,0.95)} HP and ${_fxNum(L,3,1,0.90)} damage.`], ['armor', 'Gives you 1 Armor.']],
  natures_wrath:  L => [['root', 'Uses up all Root on every enemy.'], ['direct', '20 damage per Root to each enemy, plus your Attack.']],
  damage_seed:    L => [['seed', 'Plants a Damage Seed that blooms in 3 turns.'], ['damage', `On bloom: ${_fxNum(L,30,5,0.90)} damage per stack, plus half your Effect. Your Attack is not added to this one.`]],
  root_seed:      L => [['seed', 'Plants a Root Seed that blooms in 3 turns.'], ['root', `On bloom: applies ${_fxNum(L,3,1,1.00)} Root per stack.`]],
  silence_seed:   L => [['seed', 'Plants a Silence Seed that blooms in 3 turns. Each one is separate and does not stack.'], ['silence', `On bloom: silences the target for ${_fxNum(L,1,1,1.00)} turn${_fxNum(L,1,1,1.00) > 1 ? 's' : ''}.`]],
  armor_seed:     L => [['seed', 'Plants an Armor Seed on you that blooms in 3 turns.'], ['armor', `On bloom: gives you ${_fxNum(L,30,8,0.95)} Armor per stack.`]],
  accelerate:     L => [['seed', 'All Seeds bloom 1 turn sooner. A Seed on its last turn blooms now.']],
  overgrow:       L => [['seed', 'Doubles the stacks of every Seed on the target.']],
  cross_pollinate:L => [['seed', 'Copies every Seed on the target to all other enemies, with the same timers.']],
  seed_surge:     L => [['seed', 'The next Seed you plant this turn gets 2 extra stacks and has no cooldown.']],
  deep_soil:      L => [['seed', `Sets every Seed's timer to 4 turns and adds ${_fxNum(L,1,1,1.00)} stack${_fxNum(L,1,1,1.00) > 1 ? 's' : ''} to each.`]],
  reap:           L => [['seed', 'Every Seed on the target and on you blooms now at half strength.']],
  bloom_storm:    L => [['seed', 'Every Seed on every enemy blooms now.']],
  world_tree:     L => [['seed', 'Plants 2 stacks each of Damage, Root and Silence Seeds on the target, and 2 Armor Seeds on you. They bloom in 5 turns.']],

  // ── PLASMA ──
  plasma_lance:   L => [['charge', 'Spends the Charge you choose. Heals you 3 HP per Charge.'], ['damage', `${_fxNum(L,5,1,0.90)} damage per Charge, plus your Attack and Effect once.`], ['self', '1 damage to you.']],
  energy_infusion:L => [['charge', 'Spends the Charge you choose. Heals you 3 HP per Charge.'], ['attack', `+${_fxDec(L,1,0.5,0.90,2)} Attack per Charge for this battle.`]],
  plasma_shield:  L => [['charge', 'Spends the Charge you choose. Heals you 3 HP per Charge.'], ['protect', `You take ${_fxDec(L,1,0.2,0.90,2)}% less damage per Charge for this battle, up to 75%.`]],
  self_sacrifice: L => [['charge', 'Spends the Charge you choose.'], ['self', `${_fxNum(L,2,1,1.00)} hits of 5 damage to you per Charge.`]],
  borrowed_power: L => [['charge', `Gives you ${_fxNum(L,10,2,1.00)} Charge now.`], ['self', 'Next turn you take 50 damage per Charge borrowed.']],
  plasma_stall:   L => [['protect', 'You take no damage for the rest of this turn.'], ['charge', 'Your Charge is stored and comes back next turn.']].concat(L > 1 ? [['attack', `+${_fxNum(L,0,3,0.90)} Attack for this battle.`]] : []),
  obliteration:   L => [['charge', 'Spends the Charge you choose. Heals you 3 HP per Charge.'], ['damage', `2 hits per Charge of ${_fxNum(L,5,1,0.90)} damage, plus your Attack and Effect.`]],
  singularity:    L => [['charge', `Your next Plasma ability that spends Charge spends up to double.${L > 1 ? ` Gives you ${_fxNum(L,0,3,0.90)} Charge.` : ''}`]],

  // ── AIR ──
  quintuple_hit:  L => [['damage', `${_fxNum(L,5,1,1.00)} hits of 3 damage, each with 30% of your Attack.`], ['momentum', 'Each hit can give you Momentum.']],
  become_wind:    L => [['momentum', `Gives you ${_fxNum(L,10,2,0.95)} Momentum. Your next dodge costs none.`]],
  wind_wall:      L => [['protect', 'Damage from the next hit against you is delayed to the start of next turn.']].concat(L > 1 ? [['armor', `Gives you ${_fxNum(L,0,8,0.95)} Armor.`]] : []),
  tornado:        L => [['damage', `${_fxNum(L,10,3,0.95)} damage to all enemies.`], ['special', 'Your next Quintuple Hit, Twin Strike, Windy Takedown or Sleeper Gust hits all enemies.']],
  dynamic_drift:  L => [['damage', `${_fxNum(L,10,2,0.95)} damage, plus 15 for each point this spell's priority is above or below 0.`], ['priority', 'After each cast its priority changes for this battle: +1 if cast in the first half of your actions, −1 if in the second half.']],
  gust_forward:   L => [['priority', 'Choose +2 or −2 priority for every spell you queue after this one this turn.'], ['actions', 'Works at once and does not use an action.']],
  twin_strike:    L => [['damage', `${_fxNum(L,2,1,1.00)} hits of 1 damage.`], ['momentum', 'Each hit can give you Momentum.'], ['actions', 'Does not use an action.']],
  windy_takedown: L => [['damage', `${_fxNum(L,25,5,0.95)} damage with 75% of your Attack.`], ['cooldown', 'No cooldown, so you can use it several times a turn.']],
  sleeper_gust:   L => [['damage', '2 hits of 1 damage, each with 150% of your Attack.'], ['actions', `+${_fxNum(L,2,1,1.00)} actions next turn.`]],
  queue_slash:    L => [['damage', `${_fxNum(L,12,2,0.95)} damage.`], ['priority', '+10 damage for each point of priority, above or below 0, on the spells you already cast this turn.']],
  slipcut:        L => [['damage', `${_fxNum(L,20,3,0.95)} damage.`], ['momentum', 'If no enemy has acted yet this turn, uses 1 Momentum for +15 damage.']],
  wind_surge:     L => [['damage', `${_fxNum(L,12,3,0.95)} damage to all enemies.`], ['priority', 'Choose +1 or −1 priority for every spell you queue after this one this turn.']],
  break_momentum: L => [['momentum', 'Uses up all your Momentum.'], ['direct', `${_fxNum(L,5,2,0.95)} damage per Momentum, plus your Attack.`]],
  winds_end:      L => [['damage', `${_fxNum(L,15,3,0.95)} damage to all enemies, plus 1.5 per Momentum.`], ['priority', '+12 damage for each point your Dynamic Drift\'s priority is above or below 0.']],
  absolute_zero:  L => [['damage', `Hits all enemies.${L > 1 ? ` ${_fxNum(L,0,4,0.95)} damage.` : ''} Your Attack is not added to this one.`], ['priority', '+20 damage for each point of priority, above or below 0, on every spell you queued this turn.']],
  storm_rush:     L => [['actions', '+3 actions this turn.'], ['momentum', `Gives you ${_fxNum(L,5,2,0.95)} Momentum.`], ['cooldown', 'All your cooldowns drop by 1.']],

  // ── NEUTRAL ──
  power_strike:   L => [['damage', `${_fxNum(L,30,10,0.95)} damage with 200% of your Attack.`]],
  double_tap:     L => [['damage', `2 hits of ${_fxNum(L,15,5,0.95)} damage, each with 75% of your Attack.`]],
  shield_bash:    L => [['armor', `Gives you ${_fxNum(L,15,3,0.95)} Armor, plus 2 per Defense.`], ['direct', 'Damage equal to the Armor gained.']],
  vampiric_strike:L => [['damage', '30 damage.'], ['heal', `Heals you for ${Math.round(_fxDec(L,0.40,0.08,0.90,4) * 100)}% of 30 plus your Attack.`]],
  war_cry:        L => [['attack', `+${_fxNum(L,10,3,0.90)} Attack for this battle.`]],

  // ── DUO / MERGED ──
  plasma_arc:     L => [['melt', `${_fxNum(L,20,3,0.90)} Melt.`], ['surge', `Loads a ${_fxNum(L,30,4,0.90)} damage Surge.`]],
  superheated:    L => [['burn', 'Doubles the Burn on the target.'], ['surge', 'Sets off the Surge on the target right away.']],
  thunderroot:    L => [['damage', '15 damage.'], ['surge', `Loads a ${_fxNum(L,25,4,0.90)} damage Surge.`], ['root', `Applies ${_fxNum(L,2,1,1.00)} Root.`]],
  static_bloom:   L => [['seed', 'Every Seed on the target blooms now.'], ['shock', `Applies 1 Shock per stack that bloomed${L > 1 ? `, plus ${_fxNum(L,0,1,1.00)}` : ''}.`]],
  burning_grove:  L => [['burn', `Applies ${_fxNum(L,10,2,0.90)} Burn.`], ['seed', `Plants 2 stacks of Damage Seed that bloom in 5 turns for ${_fxNum(L,30,5,0.90)} damage each, plus half your Effect.`]],
  char_bloom:     L => [['burn', 'Uses up all Burn on the target.'], ['seed', `Plants 1 Damage Seed stack per 10 Burn used, at least 1${L > 1 ? `, plus ${_fxNum(L,0,1,1.00)}` : ''}. They bloom in 5 turns for ${_fxNum(L,30,5,0.90)} damage each, plus half your Effect.`]],
  storm_window:   L => [['surge', `Cast as your second or later action, before any enemy acts: sets off the target's Surge. Otherwise loads a ${_fxNum(L,20,3,0.90)} damage Surge, plus 25 for each enemy action before it.`], ['actions', 'Does not use an action.']],
  arc_load:       L => [['damage', `${_fxNum(L,18,3,0.90)} damage.`], ['shock', 'Applies 1 Shock per Momentum you have.'], ['momentum', 'Your Momentum is not used up.']],
  windfall_seed:  L => [['seed', 'Plants a Momentum Seed on you that blooms in 3 turns.'], ['priority', 'Your actions have +1 priority until it blooms.'], ['momentum', 'On bloom: gives you 10 Momentum per stack.']],
  gale_bind:      L => [['momentum', 'Uses up half your Momentum.'], ['root', 'Applies 1 Root per Momentum used. This Root is gone next turn.'], ['actions', 'Does not use an action.']],
  afterburn:      L => [['burn', 'Burn on all enemies deals its damage twice more this turn: once before and once after all actions.'], ['actions', 'Works at once and does not use an action.']],
  ember_flurry:   L => [['damage', `3 hits of ${_fxNum(L,8,2,0.90)} damage, plus 2 per Momentum.`], ['burn', 'Each hit applies 2 Burn.'], ['momentum', 'Gives you 3 Momentum.']],
};

// Lines for the ℹ panel. Built-in cards (Basic Attack, Armor) carry their own in effectLines.
function spellEffectLines(spellObj) {
  if (!spellObj) return [];
  if (spellObj.effectLines) return spellObj.effectLines;
  const fn = SPELL_EFFECT_LINES[spellObj.id];
  const lines = fn ? fn(spellObj.incantationLevel || 1) : [];
  return BLOOD_CAST_SKIPS.includes(spellObj.id) ? lines.concat([['bloodcast', 'A second cast would add nothing, so Blood Cast passes this spell over.']]) : lines;
}
