# Incantations — generated from js/data/incantations.js by tools/js2gd.js
extends Node

var SPELL_RARITY = null
var SPELL_INCANTATION_CONFIG = null
var _INCANTATION_BASE_VALUES = null
var _STAT_LABELS = null
var SPELL_EFFECT_GLOSSARY = null
var SPELL_EFFECT_LINES = null

func _boot():
	# ===== incantations.js =====
	# ─── SPELL INCANTATION SYSTEM ─────────────────────────────────────────────────
	# Incantations upgrade one specific stat on a spell with decaying returns.
	# Formula: bonus = sum of (baseScale × decay^i) for i = 0 to level-2
	# Level 1 = base value (no bonus). Level 2 = +baseScale. Level 3 = +baseScale + baseScale×decay. Etc.
	SPELL_RARITY = {
		"dim": {"label": "Dim", "color": null, "level": 1},
		"kindled": {"label": "Kindled", "color": "#c06010", "level": 2},
		"blazing": {"label": "Blazing", "color": "#bb1200", "level": 3},
		"radiant": {"label": "Radiant", "color": "#d4aa20", "level": 4},
	}
	# Per-spell config — which stat scales, by how much, and with what decay.
	# Only spells with their execute() wired to read incantationLevel should appear here.
	SPELL_INCANTATION_CONFIG = {
		"ignite": {"scaledStat": "burnStacks", "baseScale": 3, "decay": 0.9},
		"ember_storm": {"scaledStat": "hits", "baseScale": 1, "decay": 1.0},
		"flame_wave": {"scaledStat": "burnStacks", "baseScale": 2, "decay": 0.9},
		"firewall": {"scaledStat": "firewallStacks", "baseScale": 1, "decay": 0.9},
		"grease_fire": {"scaledStat": "burnAdded", "baseScale": 2, "decay": 0.9},
		"fire_heal": {"scaledStat": "healPerStack", "baseScale": 0.2, "decay": 0.95},
		"fire_rage": {"scaledStat": "rageTurns", "baseScale": 1, "decay": 1.0},
		"melt_strike": {"scaledStat": "meltPoints", "baseScale": 3, "decay": 0.9},
		"forge_blast": {"scaledStat": "meltPoints", "baseScale": 2, "decay": 0.9},
		"crucible": {"scaledStat": "multiplier", "baseScale": 0.5, "decay": 0.9},
		"scorch_through": {"scaledStat": "meltPoints", "baseScale": 2, "decay": 0.9},
		"slag": {"scaledStat": "meltPoints", "baseScale": 2, "decay": 0.9},
		"heat_surge": {"scaledStat": "meltPoints", "baseScale": 3, "decay": 0.9},
		"smelt": {"scaledStat": "meltPoints", "baseScale": 2, "decay": 0.9},
		"crucible_burst": {"scaledStat": "meltPoints", "baseScale": 5, "decay": 0.9},
		"melt_down": {"scaledStat": "multiplier", "baseScale": 0.2, "decay": 0.9},
		"tidal_surge": {"scaledStat": "healBase", "baseScale": 3, "decay": 0.9},
		"riptide": {"scaledStat": "hits", "baseScale": 1, "decay": 1.0},
		"healing_tide": {"scaledStat": "healAmount", "baseScale": 8, "decay": 0.95},
		"whirlpool": {"scaledStat": "foamPerHit", "baseScale": 1, "decay": 0.9},
		"tidal_shield": {"scaledStat": "armorAmount", "baseScale": 4, "decay": 0.95},
		"cleanse_current": {"scaledStat": "healPerEffect", "baseScale": 4, "decay": 0.9},
		"frost_bolt": {"scaledStat": "frostStacks", "baseScale": 0.4, "decay": 0.9},
		"glacial_spike": {"scaledStat": "baseDamage", "baseScale": 10, "decay": 0.95},
		"snowstorm": {"scaledStat": "frostStacks", "baseScale": 0.4, "decay": 0.9},
		"flash_freeze": {"scaledStat": "frostStacks", "baseScale": 1, "decay": 0.9},
		"shatter": {"scaledStat": "multiplier", "baseScale": 0.5, "decay": 0.9},
		"frozen_ground": {"scaledStat": "duration", "baseScale": 1, "decay": 1.0},
		"cryostasis": {"scaledStat": "healAmount", "baseScale": 6, "decay": 0.95},
		"zap": {"scaledStat": "shockStacks", "baseScale": 0.4, "decay": 0.9},
		"chain_lightning": {"scaledStat": "bounces", "baseScale": 1, "decay": 1.0},
		"overcharge": {"scaledStat": "shockStacks", "baseScale": 1, "decay": 0.9},
		"feedback": {"scaledStat": "shockStacks", "baseScale": 1, "decay": 0.9},
		"short_circuit": {"scaledStat": "shockApplied", "baseScale": 1, "decay": 1.0},
		"bolt": {"scaledStat": "surgeValue", "baseScale": 5, "decay": 0.9},
		"thunder_strike": {"scaledStat": "shockStacks", "baseScale": 0.5, "decay": 0.9},
		"ball_lightning": {"scaledStat": "surgeValue", "baseScale": 4, "decay": 0.9},
		"static_charge": {"scaledStat": "surgeValue", "baseScale": 10, "decay": 0.9},
		"megavolt": {"scaledStat": "baseDamage", "baseScale": 8, "decay": 0.9},
		"supercharge": {"scaledStat": "surgeBonus", "baseScale": 10, "decay": 0.9},
		"residual_current": {"scaledStat": "surgeValue", "baseScale": 10, "decay": 0.9},
		"grounded": {"scaledStat": "surgePerDebuff", "baseScale": 1, "decay": 0.9},
		"seismic_wave": {"scaledStat": "armorStrip", "baseScale": 1, "decay": 1.0},
		"fortify": {"scaledStat": "armorAmount", "baseScale": 3, "decay": 0.95},
		"echo_slam": {"scaledStat": "dmgPerEnemy", "baseScale": 1, "decay": 0.95},
		"earthshaker": {"scaledStat": "multiplier", "baseScale": 0.5, "decay": 0.9},
		"dig": {"scaledStat": "baseAmount", "baseScale": 2, "decay": 0.95},
		"cataclysm": {"scaledStat": "dmgPerStack", "baseScale": 5, "decay": 0.9},
		"vine_strike": {"scaledStat": "hits", "baseScale": 1, "decay": 1.0},
		"damage_seed": {"scaledStat": "dmgPerStack", "baseScale": 5, "decay": 0.9},
		"root_seed": {"scaledStat": "rootPerStack", "baseScale": 1, "decay": 1.0},
		"silence_seed": {"scaledStat": "silenceTurns", "baseScale": 1, "decay": 1.0},
		"armor_seed": {"scaledStat": "armorPerStack", "baseScale": 8, "decay": 0.95},
		"deep_soil": {"scaledStat": "bonusStacks", "baseScale": 1, "decay": 1.0},
		"world_tree": {"scaledStat": "stacksPerType", "baseScale": 1, "decay": 1.0},
		"thornwall": {"scaledStat": "rootStacks", "baseScale": 1, "decay": 1.0},
		"natures_call": {"scaledStat": "treantHP", "baseScale": 5, "decay": 0.95},
		"bramble_burst": {"scaledStat": "baseDamage", "baseScale": 8, "decay": 0.9},
		"nourish": {"scaledStat": "healAmount", "baseScale": 3, "decay": 0.95},
		"plasma_lance": {"scaledStat": "dmgPerCharge", "baseScale": 1, "decay": 0.9},
		"obliteration": {"scaledStat": "baseDamage", "baseScale": 1, "decay": 0.9},
		"quintuple_hit": {"scaledStat": "hits", "baseScale": 1, "decay": 1.0},
		"become_wind": {"scaledStat": "momentumGained", "baseScale": 2, "decay": 0.95},
		"tornado": {"scaledStat": "baseDamage", "baseScale": 3, "decay": 0.95},
		"twin_strike": {"scaledStat": "hits", "baseScale": 1, "decay": 1.0},
		"windy_takedown": {"scaledStat": "baseDamage", "baseScale": 5, "decay": 0.95},
		"plasma_arc": {"scaledStat": "meltPoints", "baseScale": 3, "decay": 0.9},
		"superheated": {"scaledStat": "burnMult", "baseScale": 0, "decay": 1.0},
		"thunderroot": {"scaledStat": "surgeValue", "baseScale": 4, "decay": 0.9},
		"static_bloom": {"scaledStat": "shockPerStack", "baseScale": 1, "decay": 1.0},
		"burning_grove": {"scaledStat": "burnAdded", "baseScale": 2, "decay": 0.9},
		"char_bloom": {"scaledStat": "seedBonus", "baseScale": 1, "decay": 1.0},
		"power_strike": {"scaledStat": "baseDamage", "baseScale": 10, "decay": 0.95},
		"double_tap": {"scaledStat": "baseDamage", "baseScale": 5, "decay": 0.95},
		"shield_bash": {"scaledStat": "armorAmount", "baseScale": 3, "decay": 0.95},
		"vampiric_strike": {"scaledStat": "lifeStealPct", "baseScale": 0.08, "decay": 0.9},
		"war_cry": {"scaledStat": "powerBonus", "baseScale": 3, "decay": 0.9},
	}
	# Base values used for upgrade display calculations
	_INCANTATION_BASE_VALUES = {
		"ignite": 15,
		"ember_storm": 3,
		"fire_heal": 1.0,
		"fire_rage": 1,
		"flame_wave": 5,
		"firewall": 3,
		"grease_fire": 4,
		"tidal_surge": 10,
		"riptide": 3,
		"healing_tide": 40,
		"whirlpool": 3,
		"tidal_shield": 20,
		"cleanse_current": 20,
		"frost_bolt": 2.0,
		"glacial_spike": 25,
		"snowstorm": 2.0,
		"flash_freeze": 5,
		"shatter": 4.0,
		"frozen_ground": 3,
		"cryostasis": 30,
		"zap": 2.0,
		"chain_lightning": 4,
		"overcharge": 3,
		"feedback": 2,
		"short_circuit": 1,
		"seismic_wave": 5,
		"fortify": 15,
		"echo_slam": 5,
		"earthshaker": 3.0,
		"dig": 5,
		"cataclysm": 25,
		"vine_strike": 3,
		"thornwall": 2,
		"natures_call": 25,
		"bramble_burst": 15,
		"nourish": 15,
		"silence_seed": 1,
		"armor_seed": 30,
		"deep_soil": 1,
		"plasma_lance": 5,
		"obliteration": 5,
		"quintuple_hit": 5,
		"become_wind": 10,
		"tornado": 10,
		"twin_strike": 2,
		"windy_takedown": 25,
		"plasma_arc": 20,
		"superheated": 2,
		"thunderroot": 25,
		"static_bloom": 1,
		"burning_grove": 10,
		"char_bloom": 1,
		"bolt": 25,
		"thunder_strike": 2,
		"ball_lightning": 20,
		"static_charge": 60,
		"megavolt": 50,
		"supercharge": 80,
		"residual_current": 30,
		"grounded": 5,
		"crucible": 2.0,
		"crucible_burst": 30,
		"melt_down": 1.5,
		"power_strike": 30,
		"double_tap": 15,
		"shield_bash": 15,
		"vampiric_strike": 0.4,
		"war_cry": 10,
	}
	# Stat → short human-readable label (shared by combat button and upgrade popup)
	_STAT_LABELS = {
		"baseDamage": "Damage",
		"burnStacks": "Burn",
		"burnPerHit": "Burn/Hit",
		"burnAdded": "Burn+",
		"firewallStacks": "Firewall",
		"healBase": "Heal",
		"healAmount": "Heal",
		"healPerEffect": "Heal/Effect",
		"healPerStack": "Heal/Stack",
		"foamPerHit": "Foam/Hit",
		"foamApplied": "Foam",
		"armorAmount": "Armor",
		"armorStrip": "Armor Strip",
		"armorGained": "Armor",
		"armorBonus": "Armor",
		"frostStacks": "Frost",
		"frostApplied": "Frost",
		"shockStacks": "Shock",
		"shockApplied": "Shock",
		"shockPerEffect": "Shock/Effect",
		"hits": "Hits",
		"bounces": "Bounces",
		"multiplier": "Mult",
		"duration": "Duration",
		"rootChance": "Root%",
		"rootStacks": "Root",
		"treantHP": "Treant HP",
		"dmgPerStack": "Dmg/Stack",
		"dmgPerEnemy": "Dmg/Enemy",
		"dmgPerFoam": "Dmg/Foam",
		"dmgPerCharge": "Dmg/Charge",
		"silenceTurns": "Silence Turns",
		"armorPerStack": "Armor/Stack",
		"baseAmount": "Amount",
		"momentumGained": "Momentum",
		"powerBonus": "Power",
		"lifeStealPct": "Life Steal",
		"rageTurns": "Rage Turns",
		"immuneTurns": "Immunity",
		"resetBonus": "Overload",
		"surgeValue": "Surge Dmg",
		"surgeBonus": "Surge+",
		"surgePerDebuff": "Surge/Debuff",
		"shockPerStack": "Shock/Stack",
		"seedBonus": "Seed Stacks",
		"burnMult": "Burn×",
		"powPerCharge": "Pow/Charge",
		"pctPerCharge": "Shield%",
		"hitsPerCharge": "Hits/Charge",
		"borrowAmount": "Charge",
		"powerGained": "Power",
		"bonusCharge": "Charge",
		"actionsGained": "Actions",
		"attackCount": "Attacks",
		"reduction": "Timer−",
		"bonusStacks": "Stacks+",
	}
	# ─── SPELL EFFECT INFO (ℹ button on spell cards) ─────────────────────────────
	# SPELL_EFFECT_GLOSSARY says what each effect does in general.
	# SPELL_EFFECT_LINES says what one spell does with it, at a given incantation level.
	# Each line is [glossary key, text]. Keep the numbers in step with the spell's execute().
	SPELL_EFFECT_GLOSSARY = {
		"damage": {
			"icon": "⚔️",
			"name": "Damage",
			"text": "Your Attack is added to every hit. The target's Defense and Armor reduce it.",
		},
		"direct": {"icon": "🎯", "name": "Direct damage", "text": "Goes straight to HP. Armor and Defense do not reduce it."},
		"self": {"icon": "🩸", "name": "Self damage", "text": "You lose this much HP."},
		"heal": {"icon": "💚", "name": "Heal", "text": "Restores your HP. Every 2 Defense adds 1 more."},
		"armor": {"icon": "🛡️", "name": "Armor", "text": "Absorbs hits before they reach HP, and is used up as it does."},
		"attack": {"icon": "💪", "name": "Attack", "text": "Added to the damage of each of your hits."},
		"burn": {
			"icon": "🔥",
			"name": "Burn",
			"text": "Deals 1 damage per stack at the start of every turn, more with higher Effect. Ignores Armor and does not fade.",
		},
		"melt": {
			"icon": "⚒️",
			"name": "Melt",
			"text": "Each point strips 3 Armor. Points left over deal 1.5 damage each straight to HP.",
		},
		"firewall": {
			"icon": "🔥",
			"name": "Firewall",
			"text": "Each stack absorbs up to 5 damage from a hit, then puts 2 Burn on the attacker.",
		},
		"foam": {"icon": "🫧", "name": "Foam", "text": "Lowers Defense by 1.5 per stack. Loses 1 stack each turn."},
		"frost": {
			"icon": "❄️",
			"name": "Frost",
			"text": "Each stack deals 1 damage a turn and lowers Attack and Effect by 1. Loses 1 stack each turn. At 10 stacks the target freezes: it loses an action, and the next Ice hit on it deals 1.5× damage.",
		},
		"shock": {
			"icon": "⚡",
			"name": "Shock",
			"text": "The target deals 3% less damage per stack, more with higher Effect, up to 75% less. A quarter of the stacks fade each turn.",
		},
		"surge": {
			"icon": "🌩️",
			"name": "Surge",
			"text": "A stored blast. It goes off once the target has taken 60 damage from you, not counting Burn. A target holds one Surge at a time.",
		},
		"root": {
			"icon": "🌿",
			"name": "Root",
			"text": "You gain 5 Attack per stack against a rooted target. Loses 1 stack each turn, or when it blocks a Burn or Stun from a hit.",
		},
		"stone": {
			"icon": "🪨",
			"name": "Stone",
			"text": "Gives 3 Attack and 2 Armor per stack. A quarter of the stacks fade each turn.",
		},
		"momentum": {
			"icon": "💨",
			"name": "Momentum",
			"text": "Gives 0.8 Attack and 2% dodge per stack, up to 80% dodge. Air wizards have a 50% chance to gain 1 with each hit. Dodging costs a quarter of your stacks.",
		},
		"priority": {
			"icon": "⏱️",
			"name": "Priority",
			"text": "Higher priority acts earlier in the turn. Lower priority acts later.",
		},
		"seed": {
			"icon": "🌱",
			"name": "Seed",
			"text": "Waits a few turns, then blooms. Planting the same Seed again adds stacks without resetting its timer.",
		},
		"charge": {
			"icon": "🔮",
			"name": "Charge",
			"text": "Plasma abilities spend Charge instead of actions. You gain it when enemies damage you.",
		},
		"treant": {
			"icon": "🌳",
			"name": "Treant",
			"text": "An ally that attacks a random enemy every turn. You can have up to 4.",
		},
		"stun": {
			"icon": "💫",
			"name": "Stun",
			"text": "A stunned enemy skips its next action. If you are stunned, you skip your next turn.",
		},
		"silence": {
			"icon": "🤫",
			"name": "Silence",
			"text": "A silenced enemy cannot use abilities. It can still use basic attacks and items. Leaders can still charge and enrage.",
		},
		"cleanse": {"icon": "✨", "name": "Cleanse", "text": "Removes Burn, Frost, Stun, Root, Shock and Foam from you."},
		"protect": {"icon": "🌀", "name": "Protection", "text": ""},
		"actions": {"icon": "➕", "name": "Actions", "text": ""},
		"cooldown": {"icon": "⏳", "name": "Cooldown", "text": ""},
		"hex": {
			"icon": "🕸️",
			"name": "Hex",
			"text": "Attack damage is damage from hits and spells that gets past Armor. Burn, Frost and zone effects do not count, and neither does damage from your own spells.",
		},
		"counter": {
			"icon": "↩️",
			"name": "Counter",
			"text": "You still take half, so the attack breaks your Hex. Armor and Barrier work first, and a hit they stop does not use up the Counter. The returned half ignores Armor.",
		},
		"bloodcast": {
			"icon": "🩸",
			"name": "Blood Cast",
			"text": "Everything the spell does happens twice. If it uses something up, such as Foam, Stone or Seeds, both casts count the full amount. It uses the spell and its cooldown only once.",
		},
		"steal": {"icon": "🫳", "name": "Steal", "text": "All of it moves from one wizard to the other."},
		"barrier": {
			"icon": "🔷",
			"name": "Barrier",
			"text": "Stops one hit completely, with everything it brings, such as Burn, Frost, Root or Stun. A spell that only applies effects, with no hit, gets past it. Each strike of a spell with several hits counts as one hit. It stays until something hits it. Burn and Frost already on you go through it.",
		},
		"special": {"icon": "✦", "name": "Special", "text": ""},
	}
	SPELL_EFFECT_LINES = {
		"ignite": func(L = null): return [["damage", "5 damage."], ["burn", "Applies " + JS.s(_fxNum(L, 15, 3, 0.9)) + " Burn."]],
		"ember_storm": SPELL_EFFECT_LINES__ember_storm,
		"flame_wave": SPELL_EFFECT_LINES__flame_wave,
		"firewall": func(L = null): return [["firewall", "Gives you " + JS.s(_fxNum(L, 3, 1, 0.9)) + " Firewall."]],
		"grease_fire": SPELL_EFFECT_LINES__grease_fire,
		"extinguish": SPELL_EFFECT_LINES__extinguish,
		"fire_heal": SPELL_EFFECT_LINES__fire_heal,
		"fire_rage": SPELL_EFFECT_LINES__fire_rage,
		"brave_burn": SPELL_EFFECT_LINES__brave_burn,
		"melt_strike": func(L = null): return [["melt", JS.s(_fxNum(L, 12, 3, 0.9)) + " Melt, plus half your Attack."]],
		"forge_blast": SPELL_EFFECT_LINES__forge_blast,
		"crucible": SPELL_EFFECT_LINES__crucible,
		"scorch_through": func(L = null): return [["melt", JS.s(_fxNum(L, 8, 2, 0.9)) + " Melt to all enemies, plus half your Attack."]],
		"slag": SPELL_EFFECT_LINES__slag,
		"heat_surge": SPELL_EFFECT_LINES__heat_surge,
		"smelt": SPELL_EFFECT_LINES__smelt,
		"overheat": SPELL_EFFECT_LINES__overheat,
		"crucible_burst": SPELL_EFFECT_LINES__crucible_burst,
		"molten_surge": func(L = null): return [["melt", "All your Melt is doubled for the rest of this turn."]],
		"melt_down": SPELL_EFFECT_LINES__melt_down,
		"temper": func(L = null): return [["melt", "Your next Melt this battle is doubled."]],
		"white_heat": func(L = null): return [["melt", "Melt equal to half your Attack."]],
		"searing_verdict": SPELL_EFFECT_LINES__searing_verdict,
		"tidal_surge": SPELL_EFFECT_LINES__tidal_surge,
		"whirlpool": SPELL_EFFECT_LINES__whirlpool,
		"healing_tide": func(L = null): return [["heal", "Heals you for " + JS.s(_fxNum(L, 40, 8, 0.95)) + "."]],
		"riptide": SPELL_EFFECT_LINES__riptide,
		"drown": SPELL_EFFECT_LINES__drown,
		"tidal_shield": SPELL_EFFECT_LINES__tidal_shield,
		"deep_current": SPELL_EFFECT_LINES__deep_current,
		"cleanse_current": SPELL_EFFECT_LINES__cleanse_current,
		"tsunami": SPELL_EFFECT_LINES__tsunami,
		"frost_bolt": SPELL_EFFECT_LINES__frost_bolt,
		"ice_block": SPELL_EFFECT_LINES__ice_block,
		"glacial_spike": func(L = null): return [["damage", JS.s(_fxNum(L, 25, 10, 0.95)) + " damage."], ["frost", "Applies 1 Frost."]],
		"snowstorm": SPELL_EFFECT_LINES__snowstorm,
		"flash_freeze": func(L = null): return [["frost", "Applies " + JS.s(_fxDec(L, 5, 1, 0.9, 1)) + " Frost."]],
		"shatter": SPELL_EFFECT_LINES__shatter,
		"frozen_ground": SPELL_EFFECT_LINES__frozen_ground,
		"cryostasis": SPELL_EFFECT_LINES__cryostasis,
		"ice_age": SPELL_EFFECT_LINES__ice_age,
		"zap": SPELL_EFFECT_LINES__zap,
		"chain_lightning": SPELL_EFFECT_LINES__chain_lightning,
		"overcharge": SPELL_EFFECT_LINES__overcharge,
		"blitz": SPELL_EFFECT_LINES__blitz,
		"recharge": SPELL_EFFECT_LINES__recharge,
		"electrocute": func(L = null): return [["shock", "Doubles the Shock on the target."], ["self", "10 damage to you."]],
		"feedback": SPELL_EFFECT_LINES__feedback,
		"short_circuit": SPELL_EFFECT_LINES__short_circuit,
		"static_cleanse": SPELL_EFFECT_LINES__static_cleanse,
		"charge_shot": func(L = null): return [["direct", "At the start of next turn: 50 damage to all enemies, plus your Attack."]],
		"bolt": SPELL_EFFECT_LINES__bolt,
		"thunder_strike": SPELL_EFFECT_LINES__thunder_strike,
		"ball_lightning": SPELL_EFFECT_LINES__ball_lightning,
		"static_charge": func(L = null): return [["surge", "Loads a " + JS.s(_fxNum(L, 60, 10, 0.9)) + " damage Surge."]],
		"megavolt": func(L = null): return [["damage", JS.s(_fxNum(L, 50, 8, 0.9)) + " damage."]],
		"supercharge": SPELL_EFFECT_LINES__supercharge,
		"overclock": func(L = null): return [["surge", "Doubles the damage of the Surge on the target."]],
		"residual_current": SPELL_EFFECT_LINES__residual_current,
		"detonator": func(L = null): return [["surge", "Sets off the Surge on the target right away."]],
		"grounded": SPELL_EFFECT_LINES__grounded,
		"thunderclap": func(L = null): return [["damage", "60 damage to all enemies."], ["surge", "Loads a 100 damage Surge on each."]],
		"fulgurite": SPELL_EFFECT_LINES__fulgurite,
		"seismic_wave": SPELL_EFFECT_LINES__seismic_wave,
		"fortify": SPELL_EFFECT_LINES__fortify,
		"echo_slam": SPELL_EFFECT_LINES__echo_slam,
		"stone_stance": SPELL_EFFECT_LINES__stone_stance,
		"stone_sanctuary": func(L = null): return [["stone", "Multiplies your Stone by " + JS.s(_fxDec(L, 2, 0.5, 0.9, 2)) + "."]],
		"earthshaker": func(L = null): return [["direct", JS.s(_fxDec(L, 3, 0.5, 0.9, 2)) + "× your Attack as damage."]],
		"dig": SPELL_EFFECT_LINES__dig,
		"cataclysm": SPELL_EFFECT_LINES__cataclysm,
		"vine_strike": SPELL_EFFECT_LINES__vine_strike,
		"thornwall": SPELL_EFFECT_LINES__thornwall,
		"natures_call": SPELL_EFFECT_LINES__natures_call,
		"bramble_burst": SPELL_EFFECT_LINES__bramble_burst,
		"wild_growth": func(L = null): return [["root", "Doubles the Root on the target."]],
		"living_forest": func(L = null): return [["treant", "Each of your Treants attacks random enemies twice right now."]],
		"spreading_vines": SPELL_EFFECT_LINES__spreading_vines,
		"nourish": SPELL_EFFECT_LINES__nourish,
		"natures_wrath": SPELL_EFFECT_LINES__natures_wrath,
		"damage_seed": SPELL_EFFECT_LINES__damage_seed,
		"root_seed": SPELL_EFFECT_LINES__root_seed,
		"silence_seed": SPELL_EFFECT_LINES__silence_seed,
		"armor_seed": SPELL_EFFECT_LINES__armor_seed,
		"accelerate": func(L = null): return [["seed", "All Seeds bloom 1 turn sooner. A Seed on its last turn blooms now."]],
		"overgrow": func(L = null): return [["seed", "Doubles the stacks of every Seed on the target."]],
		"cross_pollinate": func(L = null): return [["seed", "Copies every Seed on the target to all other enemies, with the same timers."]],
		"seed_surge": func(L = null): return [["seed", "The next Seed you plant this turn gets 2 extra stacks and has no cooldown."]],
		"deep_soil": SPELL_EFFECT_LINES__deep_soil,
		"reap": func(L = null): return [["seed", "Every Seed on the target and on you blooms now at half strength."]],
		"bloom_storm": func(L = null): return [["seed", "Every Seed on every enemy blooms now."]],
		"world_tree": SPELL_EFFECT_LINES__world_tree,
		"plasma_lance": SPELL_EFFECT_LINES__plasma_lance,
		"energy_infusion": SPELL_EFFECT_LINES__energy_infusion,
		"plasma_shield": SPELL_EFFECT_LINES__plasma_shield,
		"self_sacrifice": SPELL_EFFECT_LINES__self_sacrifice,
		"borrowed_power": SPELL_EFFECT_LINES__borrowed_power,
		"plasma_stall": SPELL_EFFECT_LINES__plasma_stall,
		"obliteration": SPELL_EFFECT_LINES__obliteration,
		"singularity": SPELL_EFFECT_LINES__singularity,
		"quintuple_hit": SPELL_EFFECT_LINES__quintuple_hit,
		"become_wind": SPELL_EFFECT_LINES__become_wind,
		"wind_wall": SPELL_EFFECT_LINES__wind_wall,
		"tornado": SPELL_EFFECT_LINES__tornado,
		"dynamic_drift": SPELL_EFFECT_LINES__dynamic_drift,
		"gust_forward": SPELL_EFFECT_LINES__gust_forward,
		"twin_strike": SPELL_EFFECT_LINES__twin_strike,
		"windy_takedown": SPELL_EFFECT_LINES__windy_takedown,
		"sleeper_gust": SPELL_EFFECT_LINES__sleeper_gust,
		"queue_slash": SPELL_EFFECT_LINES__queue_slash,
		"slipcut": SPELL_EFFECT_LINES__slipcut,
		"wind_surge": SPELL_EFFECT_LINES__wind_surge,
		"break_momentum": SPELL_EFFECT_LINES__break_momentum,
		"winds_end": SPELL_EFFECT_LINES__winds_end,
		"absolute_zero": SPELL_EFFECT_LINES__absolute_zero,
		"storm_rush": SPELL_EFFECT_LINES__storm_rush,
		"power_strike": func(L = null): return [["damage", JS.s(_fxNum(L, 30, 10, 0.95)) + " damage with 200% of your Attack."]],
		"double_tap": SPELL_EFFECT_LINES__double_tap,
		"shield_bash": SPELL_EFFECT_LINES__shield_bash,
		"vampiric_strike": SPELL_EFFECT_LINES__vampiric_strike,
		"war_cry": func(L = null): return [["attack", "+" + JS.s(_fxNum(L, 10, 3, 0.9)) + " Attack for this battle."]],
		"plasma_arc": SPELL_EFFECT_LINES__plasma_arc,
		"superheated": SPELL_EFFECT_LINES__superheated,
		"thunderroot": SPELL_EFFECT_LINES__thunderroot,
		"static_bloom": SPELL_EFFECT_LINES__static_bloom,
		"burning_grove": SPELL_EFFECT_LINES__burning_grove,
		"char_bloom": SPELL_EFFECT_LINES__char_bloom,
		"storm_window": SPELL_EFFECT_LINES__storm_window,
		"arc_load": SPELL_EFFECT_LINES__arc_load,
		"windfall_seed": SPELL_EFFECT_LINES__windfall_seed,
		"gale_bind": SPELL_EFFECT_LINES__gale_bind,
		"afterburn": SPELL_EFFECT_LINES__afterburn,
		"ember_flurry": SPELL_EFFECT_LINES__ember_flurry,
	}

# Compute cumulative bonus at a given incantation level.
# level 1 → 0 bonus. level 2 → baseScale. level 3 → baseScale + baseScale*decay. Etc.
func _incantationBonus(level = null, baseScale = null, decay = null):
	if (not JS.t(level) or level <= 1):
		return 0
	var bonus = 0
	for i in range(ceili(level - 1)):
		bonus += baseScale * pow(decay, i)
	return bonus

# Roll for spell rarity when a spell is awarded.
# Radiant checked first, then Blazing, then Kindled, else Dim.
# Chances stored on player by talent apply() functions.
func rollSpellRarity():
	var r = JS.random()
	# Base chance per tier even without any talent investment
	# Kindled: 8% base → up to 48% at max talent
	# Blazing: 4% base → up to 24% at max talent
	# Radiant: 2% base → up to 12% at max talent
	var radiantChance = (JS.or_(State.player.get("_rarityChanceRadiant"), 0)) + 0.02
	var blazingChance = (JS.or_(State.player.get("_rarityChanceBlazing"), 0)) + 0.04
	var kindledChance = ((JS.or_(State.player.get("_rarityChanceKindled"), 0)) + 0.08) + Staffs.fittedValue("keen_eye")
	if r < radiantChance:
		return "radiant"
	if r < (radiantChance + blazingChance):
		return "blazing"
	if r < ((radiantChance + blazingChance) + kindledChance):
		return "kindled"
	return "dim"

# Compute the scaled value for a spell's incantated stat given its current incantation level.
func incantatedValue(spellObj = null, baseValue = null):
	var cfg = JS.idx(SPELL_INCANTATION_CONFIG, spellObj.id)
	if not JS.t(cfg):
		return baseValue
	return baseValue + _incantationBonus(JS.or_(spellObj.get("incantationLevel"), 1), cfg.get("baseScale"), cfg.get("decay"))

# Returns "Label: value" string showing the CURRENT incantated stat for display in spell buttons.
func incantationStatDisplay(spellObj = null):
	var cfg = JS.idx(SPELL_INCANTATION_CONFIG, spellObj.id)
	if not JS.t(cfg):
		return null
	var base = JS.idx(_INCANTATION_BASE_VALUES, spellObj.id)
	if base == null:
		return null
	var curLevel = JS.or_(spellObj.get("incantationLevel"), 1)
	var val = base + _incantationBonus(curLevel, cfg.get("baseScale"), cfg.get("decay"))
	var fmt = null
	if (JS.eq(cfg.get("scaledStat"), "rootChance") or JS.eq(cfg.get("scaledStat"), "lifeStealPct")):
		fmt = JS.s(JS.round(val * 100)) + "%"
	elif JS.eq(cfg.get("scaledStat"), "multiplier"):
		fmt = "×" + JS.toFixed(val, 2)
	elif ((JS.eq(cfg.get("scaledStat"), "frostStacks") or JS.eq(cfg.get("scaledStat"), "shockStacks")) or JS.eq(cfg.get("scaledStat"), "frostApplied")):
		fmt = JS.toFixed(val, 1)
	elif ((JS.typeof_(base)) == "number" and not JS.isInteger(base)):
		fmt = JS.toFixed(val, 1)
	else:
		fmt = JS.s(JS.round(val))
	return JS.s(JS.or_(JS.idx(_STAT_LABELS, cfg.get("scaledStat")), cfg.get("scaledStat"))) + ": " + fmt

# Returns { stat, prev, next } display strings for the upgrade popup.
func incantationUpgradeDisplay(spellObj = null):
	var cfg = JS.idx(SPELL_INCANTATION_CONFIG, spellObj.id)
	if not JS.t(cfg):
		return null
	var curLevel = JS.or_(spellObj.get("incantationLevel"), 1)
	var base = JS.idx(_INCANTATION_BASE_VALUES, spellObj.id)
	if base == null:
		return null
	var prevBonus = _incantationBonus(curLevel, cfg.get("baseScale"), cfg.get("decay"))
	var nextBonus = _incantationBonus(curLevel + 1, cfg.get("baseScale"), cfg.get("decay"))
	var prevVal = base + prevBonus
	var nextVal = base + nextBonus
	var _fn1 = func(v = null):
		if (JS.eq(cfg.get("scaledStat"), "rootChance") or JS.eq(cfg.get("scaledStat"), "lifeStealPct")):
			return JS.s(JS.round(v * 100)) + "%"
		if JS.eq(cfg.get("scaledStat"), "multiplier"):
			return "×" + JS.toFixed(v, 2)
		if (JS.eq(cfg.get("scaledStat"), "frostStacks") or JS.eq(cfg.get("scaledStat"), "shockStacks")):
			return JS.toFixed(v, 1)
		if ((JS.typeof_(base)) == "number" and not JS.isInteger(base)):
			return JS.toFixed(v, 1)
		if JS.eq(cfg.get("decay"), 1.0):
			return JS.s(JS.round(v))
		return JS.s(JS.round(v))
	var fmt = _fn1
	return {"stat": cfg.get("scaledStat"), "prev": fmt.call(prevVal), "next": fmt.call(nextVal)}

# Base value plus the incantation bonus, rounded the way the spells round it.
func _fxNum(level = null, base = null, scale_ = null, decay = null):
	return JS.round(base + _incantationBonus(level, scale_, decay))

# Same, but kept to `places` decimals for stats the spells do not round.
func _fxDec(level = null, base = null, scale_ = null, decay = null, places = null):
	var p = pow(10, places)
	return JS.round((base + _incantationBonus(level, scale_, decay)) * p) / float(p)

# Lines for the ℹ panel. Built-in cards (Basic Attack, Armor) carry their own in effectLines.
func spellEffectLines(spellObj = null):
	if not JS.t(spellObj):
		return []
	if JS.t(spellObj.get("effectLines")):
		return spellObj.get("effectLines")
	var fn = JS.idx(SPELL_EFFECT_LINES, spellObj.id)
	var lines = (fn.call(JS.or_(spellObj.get("incantationLevel"), 1)) if JS.t(fn) else [])
	return (JS.concat(lines, [[["bloodcast", "A second cast would add nothing, so Blood Cast passes this spell over."]]]) if JS.includes(BattleMoves.BLOOD_CAST_SKIPS, spellObj.id) else lines)

func SPELL_EFFECT_LINES__ember_storm(L = null):
	return [
		["damage", JS.s(_fxNum(L, 3, 1, 1.0)) + " hits of 5 damage."],
		["burn", "Each hit applies 3 Burn."],
	]

func SPELL_EFFECT_LINES__flame_wave(L = null):
	return [
		["damage", JS.s(_fxNum(L, 10, 2, 0.9)) + " damage to all enemies."],
		["burn", "Applies " + JS.s(_fxNum(L, 5, 2, 0.9)) + " Burn to all enemies."],
	]

func SPELL_EFFECT_LINES__grease_fire(L = null):
	return [
		[
			"burn",
			"Adds " + JS.s(_fxNum(L, 4, 1, 0.9)) + " Burn. The next time Burn deals damage, it deals double.",
		],
	]

func SPELL_EFFECT_LINES__extinguish(L = null):
	return [
		[
			"burn",
			"Burn on the target deals its damage now. Then half the Burn on the target and on you is removed.",
		],
		["direct", JS.s(_fxNum(L, 2, 1, 0.9)) + " damage per Burn removed, plus your Attack."],
	]

func SPELL_EFFECT_LINES__fire_heal(L = null):
	return [["heal", JS.s(_fxDec(L, 1, 0.2, 0.95, 2)) + " HP for each Burn on all enemies and on you."]]

func SPELL_EFFECT_LINES__fire_rage(L = null):
	return [
		[
			"attack",
			"+1 Attack for every 2 Burn on all enemies and on you. Lasts " + JS.s(_fxNum(L, 1, 1, 1.0)) + " turn" + ("s" if _fxNum(L, 1, 1, 1.0) > 1 else "") + ".",
		],
	]

func SPELL_EFFECT_LINES__brave_burn(L = null):
	return [
		["burn", "You gain as much Burn as the most burned enemy has."],
		["protect", "Hits cannot Burn or Stun you for the rest of this turn."],
	]

func SPELL_EFFECT_LINES__forge_blast(L = null):
	return [
		["melt", JS.s(_fxNum(L, 8, 2, 0.9)) + " Melt, plus half your Attack."],
		["burn", "Then applies " + JS.s(_fxNum(L, 8, 2, 0.9)) + " Burn."],
	]

func SPELL_EFFECT_LINES__crucible(L = null):
	return [
		["armor", "Multiplies the target's Armor by " + JS.s(_fxDec(L, 2, 0.5, 0.9, 2)) + "."],
		["melt", "Melt equal to half of that new Armor, plus a quarter of your Attack."],
	]

func SPELL_EFFECT_LINES__slag(L = null):
	return [
		["melt", JS.s(_fxNum(L, 6, 2, 0.9)) + " Melt, plus half your Attack."],
		["burn", "Applies 1 Burn for each Armor melted."],
	]

func SPELL_EFFECT_LINES__heat_surge(L = null):
	return [
		["melt", JS.s(_fxNum(L, 16, 3, 0.9)) + " Melt, plus half your Attack."],
		["heal", "Heals you for half the HP damage dealt."],
	]

func SPELL_EFFECT_LINES__smelt(L = null):
	return [
		["melt", JS.s(_fxNum(L, 8, 2, 0.9)) + " Melt, plus half your Attack."],
		["burn", "Burn on the target is used up first: each 3 Burn costs 1 Melt."],
	]

func SPELL_EFFECT_LINES__overheat(L = null):
	return [
		["burn", "Removes all Burn from you."],
		[
			"melt",
			"1 Melt per Burn removed" + (" plus " + JS.s(_fxNum(L, 0, 2, 0.9)) if L > 1 else "") + ", plus half your Attack.",
		],
	]

func SPELL_EFFECT_LINES__crucible_burst(L = null):
	return [
		[
			"melt",
			JS.s(_fxNum(L, 30, 5, 0.9)) + " Melt if the target has 15 or more Armor, otherwise " + JS.s(_fxNum(L, 10, 2, 0.9)) + ". Half your Attack is added.",
		],
	]

func SPELL_EFFECT_LINES__melt_down(L = null):
	return [
		["armor", "Destroys all of the target's Armor."],
		[
			"melt",
			"Melt equal to " + JS.s(_fxDec(L, 1.5, 0.2, 0.9, 2)) + "× the Armor destroyed. With no Armor to destroy: 12 Melt plus half your Attack.",
		],
	]

func SPELL_EFFECT_LINES__searing_verdict(L = null):
	return [["melt", "15 Melt, plus 3 for every enemy you defeated this run, plus half your Attack."]]

func SPELL_EFFECT_LINES__tidal_surge(L = null):
	return [
		["damage", "20 damage."],
		["heal", "Heals you for " + JS.s(_fxNum(L, 10, 3, 0.9)) + ", plus half your Defense."],
	]

func SPELL_EFFECT_LINES__whirlpool(L = null):
	return [
		["damage", "25 damage to all enemies, with 125% of your Attack."],
		["foam", "Applies " + JS.s(_fxNum(L, 3, 1, 0.9)) + " Foam to all enemies."],
	]

func SPELL_EFFECT_LINES__riptide(L = null):
	return [["damage", JS.s(_fxNum(L, 3, 1, 1.0)) + " hits of 5 damage, each with 35% of your Attack."]]

func SPELL_EFFECT_LINES__drown(L = null):
	return [
		["stun", "If the target has 6 or more Foam: Stuns it and removes the Foam."],
		["foam", "Otherwise applies " + JS.s(_fxNum(L, 2, 1, 1.0)) + " Foam."],
	]

func SPELL_EFFECT_LINES__tidal_shield(L = null):
	return [
		["armor", "Gives you " + JS.s(_fxNum(L, 20, 4, 0.95)) + " Armor, plus half your Defense."],
		["heal", "The next time your Armor absorbs a hit, you heal for the amount absorbed."],
		["foam", "That attacker gets 1 Foam."],
	]

func SPELL_EFFECT_LINES__deep_current(L = null):
	return JS.concat([["special", "Your next Water spell fires twice."]], [([["armor", "Gives you " + JS.s(_fxNum(L, 0, 5, 0.95)) + " Armor."]] if L > 1 else [])])

func SPELL_EFFECT_LINES__cleanse_current(L = null):
	return [
		["cleanse", "Cleanses you."],
		["heal", "Heals you for " + JS.s(_fxNum(L, 20, 4, 0.9)) + " per effect removed."],
	]

func SPELL_EFFECT_LINES__tsunami(L = null):
	return [
		["foam", "Uses up all Foam on every enemy."],
		["direct", JS.s(_fxNum(L, 10, 2, 0.95)) + " damage per Foam, plus your Attack."],
	]

func SPELL_EFFECT_LINES__frost_bolt(L = null):
	return [["damage", "12 damage."], ["frost", "Applies " + JS.s(_fxDec(L, 2, 0.4, 0.9, 1)) + " Frost."]]

func SPELL_EFFECT_LINES__ice_block(L = null):
	return [
		["protect", "The next hit against you misses."],
		["frost", "Applies " + JS.s(_fxDec(L, 2, 0.4, 0.9, 1)) + " Frost to all enemies."],
	]

func SPELL_EFFECT_LINES__snowstorm(L = null):
	return [
		["damage", "8 damage to all enemies."],
		["frost", "Applies " + JS.s(_fxDec(L, 2, 0.4, 0.9, 1)) + " Frost to all enemies."],
	]

func SPELL_EFFECT_LINES__shatter(L = null):
	return [
		["frost", "Uses up all Frost on the target."],
		[
			"damage",
			JS.s(_fxDec(L, 4, 0.5, 0.9, 2)) + " damage per Frost used. Your Attack is not added to this one.",
		],
	]

func SPELL_EFFECT_LINES__frozen_ground(L = null):
	return [
		["frost", "Applies 2 Frost to all enemies every turn for " + JS.s(_fxNum(L, 3, 1, 1.0)) + " turns."],
	]

func SPELL_EFFECT_LINES__cryostasis(L = null):
	return [
		["heal", "Heals you for " + JS.s(_fxNum(L, 30, 6, 0.95)) + "."],
		["armor", "Gives you 20 Armor."],
		["frost", "The next enemy whose hit your Armor absorbs gets 3 Frost."],
		["stun", "You are Stunned."],
	]

func SPELL_EFFECT_LINES__ice_age(L = null):
	return [
		["frost", "Applies " + JS.s(_fxDec(L, 5, 1, 0.9, 1)) + " Frost to all enemies."],
		["stun", "Frozen enemies are also Stunned for 2 actions."],
	]

func SPELL_EFFECT_LINES__zap(L = null):
	return [
		["damage", JS.s(_fxNum(L, 25, 2, 0.9)) + " damage, plus 1 per 10 Attack."],
		["shock", "Applies " + JS.s(_fxDec(L, 2, 0.4, 0.9, 1)) + " Shock."],
	]

func SPELL_EFFECT_LINES__chain_lightning(L = null):
	return [
		[
			"damage",
			"Bounces up to " + JS.s(_fxNum(L, 4, 1, 1.0)) + " times, hitting a new enemy each time for 11 damage with 125% of your Attack.",
		],
		["shock", "Each bounce with no new enemy to hit applies 1 Shock to the last one instead."],
	]

func SPELL_EFFECT_LINES__overcharge(L = null):
	return [
		["shock", "Applies " + JS.s(_fxNum(L, 3, 1, 0.9)) + " Shock."],
		["attack", "+" + JS.s(_fxNum(L, 30, 3, 0.9)) + " Attack next turn."],
	]

func SPELL_EFFECT_LINES__blitz(L = null):
	return [
		["shock", "Uses up all Shock on the target."],
		["direct", "Each Shock deals a third of your Attack, at least 1."],
	]

func SPELL_EFFECT_LINES__recharge(L = null):
	return [["special", "Resets your Overload damage to 200%. Only useful with the Overload passive."]]

func SPELL_EFFECT_LINES__feedback(L = null):
	return [
		["shock", "Applies " + JS.s(_fxNum(L, 2, 1, 0.9)) + " Shock."],
		["attack", "+" + JS.s(_fxNum(L, 15, 2, 0.9)) + " Attack next turn."],
		["self", "5 damage to you."],
	]

func SPELL_EFFECT_LINES__short_circuit(L = null):
	return [
		[
			"special",
			"Picks a random enemy, then one of three at random: you gain at least 10 Attack for the rest of this turn, the enemy takes its own attack damage, or the enemy is Stunned.",
		],
		["shock", "Also applies " + JS.s(_fxNum(L, 1, 1, 1.0)) + " Shock to it."],
	]

func SPELL_EFFECT_LINES__static_cleanse(L = null):
	return [
		["cleanse", "Cleanses you, but also removes your Armor, Stone and Firewall."],
		["shock", "Applies 2 Shock per effect removed."],
	]

func SPELL_EFFECT_LINES__bolt(L = null):
	return [
		["damage", JS.s(_fxNum(L, 15, 3, 0.9)) + " damage."],
		["surge", "Loads a " + JS.s(_fxNum(L, 25, 5, 0.9)) + " damage Surge."],
	]

func SPELL_EFFECT_LINES__thunder_strike(L = null):
	return [
		["damage", JS.s(_fxNum(L, 35, 4, 0.9)) + " damage."],
		["shock", "Applies " + JS.s(_fxNum(L, 2, 0.5, 0.9)) + " Shock."],
	]

func SPELL_EFFECT_LINES__ball_lightning(L = null):
	return [
		["damage", JS.s(_fxNum(L, 10, 5, 0.9)) + " damage to all enemies."],
		["surge", "Loads a " + JS.s(_fxNum(L, 20, 4, 0.9)) + " damage Surge on each."],
	]

func SPELL_EFFECT_LINES__supercharge(L = null):
	return [
		[
			"surge",
			"Loads a Surge of " + JS.s(_fxNum(L, 80, 10, 0.9)) + " damage. If the target already has one, adds " + JS.s(_fxNum(L, 40, 5, 0.9)) + " to it instead.",
		],
	]

func SPELL_EFFECT_LINES__residual_current(L = null):
	return [
		[
			"surge",
			"When a Surge goes off this turn, loads a new " + JS.s(_fxNum(L, 30, 10, 0.9)) + " damage Surge. Works if one already went off this turn too.",
		],
	]

func SPELL_EFFECT_LINES__grounded(L = null):
	return [
		["cleanse", "Cleanses you."],
		[
			"surge",
			"Adds " + JS.s(_fxNum(L, 5, 1, 0.9)) + " damage to the target's Surge per effect removed, or loads a new one.",
		],
	]

func SPELL_EFFECT_LINES__fulgurite(L = null):
	return [
		["damage", "30 damage."],
		["surge", "For the rest of this battle, Surges need 5 less damage to go off."],
	]

func SPELL_EFFECT_LINES__seismic_wave(L = null):
	return [
		["damage", "20 damage."],
		[
			"armor",
			"Removes up to " + JS.s(_fxNum(L, 5, 1, 1.0)) + " Armor from the target and gives you " + JS.s(_fxNum(L, 5, 1, 1.0)) + ".",
		],
	]

func SPELL_EFFECT_LINES__fortify(L = null):
	return [
		["armor", "Gives you " + JS.s(_fxNum(L, 15, 3, 0.95)) + " Armor."],
		["stone", "Next turn, what is left of it becomes Stone: 1 for every 5 Armor."],
	]

func SPELL_EFFECT_LINES__echo_slam(L = null):
	return [
		[
			"damage",
			"Hits all enemies for " + JS.s(_fxNum(L, 5, 1, 0.95)) + " damage times the number of enemies.",
		],
	]

func SPELL_EFFECT_LINES__stone_stance(L = null):
	return JS.concat([["stone", "Your Stone counts double this turn."]], [([["attack", "+" + JS.s(_fxNum(L, 0, 5, 0.9)) + " Attack for this battle."]] if L > 1 else [])])

func SPELL_EFFECT_LINES__dig(L = null):
	return [
		["cleanse", "Cleanses you."],
		["armor", "Gives you " + JS.s(_fxNum(L, 5, 2, 0.95)) + " Armor."],
		["stone", "Gives you " + JS.s(_fxNum(L, 5, 2, 0.95)) + " Stone."],
	]

func SPELL_EFFECT_LINES__cataclysm(L = null):
	return [
		["stone", "Uses up all your Stone."],
		["direct", JS.s(_fxNum(L, 25, 5, 0.9)) + " damage per Stone to all enemies, plus your Attack."],
	]

func SPELL_EFFECT_LINES__vine_strike(L = null):
	return [
		["damage", JS.s(_fxNum(L, 3, 1, 1.0)) + " hits of 5 damage, each with 75% of your Attack."],
		["root", "Each hit has a 50% chance to apply 1 Root."],
	]

func SPELL_EFFECT_LINES__thornwall(L = null):
	return [
		["armor", "Gives you " + JS.s(_fxNum(L, 30, 5, 0.9)) + " Armor."],
		["root", "Applies " + JS.s(_fxNum(L, 2, 1, 1.0)) + " Root."],
	]

func SPELL_EFFECT_LINES__natures_call(L = null):
	return [
		[
			"treant",
			"Summons a Treant with " + JS.s(_fxNum(L, 25, 5, 0.95)) + " HP that hits for " + JS.s(_fxNum(L, 5, 1, 0.9)) + " damage.",
		],
		["root", "Its attacks have a 50% chance to apply 1 Root."],
	]

func SPELL_EFFECT_LINES__bramble_burst(L = null):
	return [
		["damage", JS.s(_fxNum(L, 15, 8, 0.9)) + " damage to all enemies."],
		["root", "50% chance to apply 1 Root to each."],
	]

func SPELL_EFFECT_LINES__spreading_vines(L = null):
	return [
		["root", "Applies 1 Root to all enemies every turn for " + JS.s(_fxNum(L, 3, 1, 1.0)) + " turns."],
		["armor", "Gives you 1 Armor on each of those turns."],
	]

func SPELL_EFFECT_LINES__nourish(L = null):
	return [
		[
			"treant",
			"Your Treants gain " + JS.s(_fxNum(L, 15, 3, 0.95)) + " HP and " + JS.s(_fxNum(L, 3, 1, 0.9)) + " damage.",
		],
		["armor", "Gives you 1 Armor."],
	]

func SPELL_EFFECT_LINES__natures_wrath(L = null):
	return [
		["root", "Uses up all Root on every enemy."],
		["direct", "20 damage per Root to each enemy, plus your Attack."],
	]

func SPELL_EFFECT_LINES__damage_seed(L = null):
	return [
		["seed", "Plants a Damage Seed that blooms in 3 turns."],
		[
			"damage",
			"On bloom: " + JS.s(_fxNum(L, 30, 5, 0.9)) + " damage per stack, plus half your Effect. Your Attack is not added to this one.",
		],
	]

func SPELL_EFFECT_LINES__root_seed(L = null):
	return [
		["seed", "Plants a Root Seed that blooms in 3 turns."],
		["root", "On bloom: applies " + JS.s(_fxNum(L, 3, 1, 1.0)) + " Root per stack."],
	]

func SPELL_EFFECT_LINES__silence_seed(L = null):
	return [
		["seed", "Plants a Silence Seed that blooms in 3 turns. Each one is separate and does not stack."],
		[
			"silence",
			"On bloom: silences the target for " + JS.s(_fxNum(L, 1, 1, 1.0)) + " turn" + ("s" if _fxNum(L, 1, 1, 1.0) > 1 else "") + ".",
		],
	]

func SPELL_EFFECT_LINES__armor_seed(L = null):
	return [
		["seed", "Plants an Armor Seed on you that blooms in 3 turns."],
		["armor", "On bloom: gives you " + JS.s(_fxNum(L, 30, 8, 0.95)) + " Armor per stack."],
	]

func SPELL_EFFECT_LINES__deep_soil(L = null):
	return [
		[
			"seed",
			"Sets every Seed's timer to 4 turns and adds " + JS.s(_fxNum(L, 1, 1, 1.0)) + " stack" + ("s" if _fxNum(L, 1, 1, 1.0) > 1 else "") + " to each.",
		],
	]

func SPELL_EFFECT_LINES__world_tree(L = null):
	return [
		[
			"seed",
			"Plants 2 stacks each of Damage, Root and Silence Seeds on the target, and 2 Armor Seeds on you. They bloom in 5 turns.",
		],
	]

func SPELL_EFFECT_LINES__plasma_lance(L = null):
	return [
		["charge", "Spends the Charge you choose. Heals you 3 HP per Charge."],
		["damage", JS.s(_fxNum(L, 5, 1, 0.9)) + " damage per Charge, plus your Attack and Effect once."],
		["self", "1 damage to you."],
	]

func SPELL_EFFECT_LINES__energy_infusion(L = null):
	return [
		["charge", "Spends the Charge you choose. Heals you 3 HP per Charge."],
		["attack", "+" + JS.s(_fxDec(L, 1, 0.5, 0.9, 2)) + " Attack per Charge for this battle."],
	]

func SPELL_EFFECT_LINES__plasma_shield(L = null):
	return [
		["charge", "Spends the Charge you choose. Heals you 3 HP per Charge."],
		[
			"protect",
			"You take " + JS.s(_fxDec(L, 1, 0.2, 0.9, 2)) + "% less damage per Charge for this battle, up to 75%.",
		],
	]

func SPELL_EFFECT_LINES__self_sacrifice(L = null):
	return [
		["charge", "Spends the Charge you choose."],
		["self", JS.s(_fxNum(L, 2, 1, 1.0)) + " hits of 5 damage to you per Charge."],
	]

func SPELL_EFFECT_LINES__borrowed_power(L = null):
	return [
		["charge", "Gives you " + JS.s(_fxNum(L, 10, 2, 1.0)) + " Charge now."],
		["self", "Next turn you take 50 damage per Charge borrowed."],
	]

func SPELL_EFFECT_LINES__plasma_stall(L = null):
	return JS.concat([
		["protect", "You take no damage for the rest of this turn."],
		["charge", "Your Charge is stored and comes back next turn."],
	], [([["attack", "+" + JS.s(_fxNum(L, 0, 3, 0.9)) + " Attack for this battle."]] if L > 1 else [])])

func SPELL_EFFECT_LINES__obliteration(L = null):
	return [
		["charge", "Spends the Charge you choose. Heals you 3 HP per Charge."],
		[
			"damage",
			"2 hits per Charge of " + JS.s(_fxNum(L, 5, 1, 0.9)) + " damage, plus your Attack and Effect.",
		],
	]

func SPELL_EFFECT_LINES__singularity(L = null):
	return [
		[
			"charge",
			"Your next Plasma ability that spends Charge spends up to double." + (" Gives you " + JS.s(_fxNum(L, 0, 3, 0.9)) + " Charge." if L > 1 else ""),
		],
	]

func SPELL_EFFECT_LINES__quintuple_hit(L = null):
	return [
		["damage", JS.s(_fxNum(L, 5, 1, 1.0)) + " hits of 3 damage, each with 30% of your Attack."],
		["momentum", "Each hit can give you Momentum."],
	]

func SPELL_EFFECT_LINES__become_wind(L = null):
	return [
		["momentum", "Gives you " + JS.s(_fxNum(L, 10, 2, 0.95)) + " Momentum. Your next dodge costs none."],
	]

func SPELL_EFFECT_LINES__wind_wall(L = null):
	return JS.concat([["protect", "Damage from the next hit against you is delayed to the start of next turn."]], [([["armor", "Gives you " + JS.s(_fxNum(L, 0, 8, 0.95)) + " Armor."]] if L > 1 else [])])

func SPELL_EFFECT_LINES__tornado(L = null):
	return [
		["damage", JS.s(_fxNum(L, 10, 3, 0.95)) + " damage to all enemies."],
		[
			"special",
			"Your next Quintuple Hit, Twin Strike, Windy Takedown or Sleeper Gust hits all enemies.",
		],
	]

func SPELL_EFFECT_LINES__dynamic_drift(L = null):
	return [
		[
			"damage",
			JS.s(_fxNum(L, 10, 2, 0.95)) + " damage, plus 15 for each point this spell's priority is above or below 0.",
		],
		[
			"priority",
			"After each cast its priority changes for this battle: +1 if cast in the first half of your actions, −1 if in the second half.",
		],
	]

func SPELL_EFFECT_LINES__gust_forward(L = null):
	return [
		["priority", "Choose +2 or −2 priority for every spell you queue after this one this turn."],
		["actions", "Works at once and does not use an action."],
	]

func SPELL_EFFECT_LINES__twin_strike(L = null):
	return [
		["damage", JS.s(_fxNum(L, 2, 1, 1.0)) + " hits of 1 damage."],
		["momentum", "Each hit can give you Momentum."],
		["actions", "Does not use an action."],
	]

func SPELL_EFFECT_LINES__windy_takedown(L = null):
	return [
		["damage", JS.s(_fxNum(L, 25, 5, 0.95)) + " damage with 75% of your Attack."],
		["cooldown", "No cooldown, so you can use it several times a turn."],
	]

func SPELL_EFFECT_LINES__sleeper_gust(L = null):
	return [
		["damage", "2 hits of 1 damage, each with 150% of your Attack."],
		["actions", "+" + JS.s(_fxNum(L, 2, 1, 1.0)) + " actions next turn."],
	]

func SPELL_EFFECT_LINES__queue_slash(L = null):
	return [
		["damage", JS.s(_fxNum(L, 12, 2, 0.95)) + " damage."],
		[
			"priority",
			"+10 damage for each point of priority, above or below 0, on the spells you already cast this turn.",
		],
	]

func SPELL_EFFECT_LINES__slipcut(L = null):
	return [
		["damage", JS.s(_fxNum(L, 20, 3, 0.95)) + " damage."],
		["momentum", "If no enemy has acted yet this turn, uses 1 Momentum for +15 damage."],
	]

func SPELL_EFFECT_LINES__wind_surge(L = null):
	return [
		["damage", JS.s(_fxNum(L, 12, 3, 0.95)) + " damage to all enemies."],
		["priority", "Choose +1 or −1 priority for every spell you queue after this one this turn."],
	]

func SPELL_EFFECT_LINES__break_momentum(L = null):
	return [
		["momentum", "Uses up all your Momentum."],
		["direct", JS.s(_fxNum(L, 5, 2, 0.95)) + " damage per Momentum, plus your Attack."],
	]

func SPELL_EFFECT_LINES__winds_end(L = null):
	return [
		["damage", JS.s(_fxNum(L, 15, 3, 0.95)) + " damage to all enemies, plus 1.5 per Momentum."],
		["priority", "+12 damage for each point your Dynamic Drift's priority is above or below 0."],
	]

func SPELL_EFFECT_LINES__absolute_zero(L = null):
	return [
		[
			"damage",
			"Hits all enemies." + (" " + JS.s(_fxNum(L, 0, 4, 0.95)) + " damage." if L > 1 else "") + " Your Attack is not added to this one.",
		],
		[
			"priority",
			"+20 damage for each point of priority, above or below 0, on every spell you queued this turn.",
		],
	]

func SPELL_EFFECT_LINES__storm_rush(L = null):
	return [
		["actions", "+3 actions this turn."],
		["momentum", "Gives you " + JS.s(_fxNum(L, 5, 2, 0.95)) + " Momentum."],
		["cooldown", "All your cooldowns drop by 1."],
	]

func SPELL_EFFECT_LINES__double_tap(L = null):
	return [["damage", "2 hits of " + JS.s(_fxNum(L, 15, 5, 0.95)) + " damage, each with 75% of your Attack."]]

func SPELL_EFFECT_LINES__shield_bash(L = null):
	return [
		["armor", "Gives you " + JS.s(_fxNum(L, 15, 3, 0.95)) + " Armor, plus 2 per Defense."],
		["direct", "Damage equal to the Armor gained."],
	]

func SPELL_EFFECT_LINES__vampiric_strike(L = null):
	return [
		["damage", "30 damage."],
		[
			"heal",
			"Heals you for " + JS.s(JS.round(_fxDec(L, 0.4, 0.08, 0.9, 4) * 100)) + "% of 30 plus your Attack.",
		],
	]

func SPELL_EFFECT_LINES__plasma_arc(L = null):
	return [
		["melt", JS.s(_fxNum(L, 20, 3, 0.9)) + " Melt."],
		["surge", "Loads a " + JS.s(_fxNum(L, 30, 4, 0.9)) + " damage Surge."],
	]

func SPELL_EFFECT_LINES__superheated(L = null):
	return [
		["burn", "Doubles the Burn on the target."],
		["surge", "Sets off the Surge on the target right away."],
	]

func SPELL_EFFECT_LINES__thunderroot(L = null):
	return [
		["damage", "15 damage."],
		["surge", "Loads a " + JS.s(_fxNum(L, 25, 4, 0.9)) + " damage Surge."],
		["root", "Applies " + JS.s(_fxNum(L, 2, 1, 1.0)) + " Root."],
	]

func SPELL_EFFECT_LINES__static_bloom(L = null):
	return [
		["seed", "Every Seed on the target blooms now."],
		[
			"shock",
			"Applies 1 Shock per stack that bloomed" + (", plus " + JS.s(_fxNum(L, 0, 1, 1.0)) if L > 1 else "") + ".",
		],
	]

func SPELL_EFFECT_LINES__burning_grove(L = null):
	return [
		["burn", "Applies " + JS.s(_fxNum(L, 10, 2, 0.9)) + " Burn."],
		[
			"seed",
			"Plants 2 stacks of Damage Seed that bloom in 5 turns for " + JS.s(_fxNum(L, 30, 5, 0.9)) + " damage each, plus half your Effect.",
		],
	]

func SPELL_EFFECT_LINES__char_bloom(L = null):
	return [
		["burn", "Uses up all Burn on the target."],
		[
			"seed",
			"Plants 1 Damage Seed stack per 10 Burn used, at least 1" + (", plus " + JS.s(_fxNum(L, 0, 1, 1.0)) if L > 1 else "") + ". They bloom in 5 turns for " + JS.s(_fxNum(L, 30, 5, 0.9)) + " damage each, plus half your Effect.",
		],
	]

func SPELL_EFFECT_LINES__storm_window(L = null):
	return [
		[
			"surge",
			"Cast as your second or later action, before any enemy acts: sets off the target's Surge. Otherwise loads a " + JS.s(_fxNum(L, 20, 3, 0.9)) + " damage Surge, plus 25 for each enemy action before it.",
		],
		["actions", "Does not use an action."],
	]

func SPELL_EFFECT_LINES__arc_load(L = null):
	return [
		["damage", JS.s(_fxNum(L, 18, 3, 0.9)) + " damage."],
		["shock", "Applies 1 Shock per Momentum you have."],
		["momentum", "Your Momentum is not used up."],
	]

func SPELL_EFFECT_LINES__windfall_seed(L = null):
	return [
		["seed", "Plants a Momentum Seed on you that blooms in 3 turns."],
		["priority", "Your actions have +1 priority until it blooms."],
		["momentum", "On bloom: gives you 10 Momentum per stack."],
	]

func SPELL_EFFECT_LINES__gale_bind(L = null):
	return [
		["momentum", "Uses up half your Momentum."],
		["root", "Applies 1 Root per Momentum used. This Root is gone next turn."],
		["actions", "Does not use an action."],
	]

func SPELL_EFFECT_LINES__afterburn(L = null):
	return [
		[
			"burn",
			"Burn on all enemies deals its damage twice more this turn: once before and once after all actions.",
		],
		["actions", "Works at once and does not use an action."],
	]

func SPELL_EFFECT_LINES__ember_flurry(L = null):
	return [
		["damage", "3 hits of " + JS.s(_fxNum(L, 8, 2, 0.9)) + " damage, plus 2 per Momentum."],
		["burn", "Each hit applies 2 Burn."],
		["momentum", "Gives you 3 Momentum."],
	]
