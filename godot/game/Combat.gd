# Combat — generated from js/logic/combat.js by tools/js2gd.js
extends Node

# Steps after a battle that belong to the run (loot, game over, the next boss). Abandoning the
# run cancels the ones still waiting, so they can't pull the player back out of the lobby.
var _runStep = 0
var GYM_DEFAULT_ENRAGE_MULT = 1.25

func _boot():
	pass

# ===== combat.js =====
# ─── COMBAT LOOP ──────────────────────────────────────────────────────────────
# startRound, queue system, endBattle, summon attacks.
# Calls into hit.js for damage resolution.
# ===============================
# QUEUE-BASED SIMULTANEOUS SYSTEM
# ===============================
# Player queues up to N actions, then presses End Turn.
# Enemy simultaneously queues its actions.
# Both sides resolve action-by-action with a short delay between each pair.
# Tick player CDs once per round (called at end of round, not start).
func _tickPlayerCDs():
	if State.combat.get("basicCD") > 0:
		State.combat.basicCD -= 1
	if JS.un(State.combat.get("hexCD")) > 0:
		State.combat.hexCD -= 1
	if JS.un(State.combat.get("barrierCD")) > 0:
		State.combat.barrierCD -= 1
	for id in JS.iter(BattleMoves.BATTLE_MOVE_IDS):
		if JS.un(JS.idx(State.combat.get("moveCD"), id)) > 0:
			State.combat.get("moveCD")[id] -= 1
	# Tick all books' spells so CDs advance regardless of which book is active
	for book in JS.iter(JS.or_(State.player.get("spellbooks"), [])):
		for s in JS.iter(book.get("spells")):
			if s.get("currentCD") > 0:
				s.currentCD -= 1

# Apply catalogue book effects after a spell action resolves
func _applyBookSpellEffect(action = null):
	if ((not JS.t(action) or not JS.t(action.get("isSpellAction"))) or not JS.t(action.get("bookCatalogueId"))):
		return
	var cat = JS.idx(Spellbooks.SPELLBOOK_CATALOGUE, action.get("bookCatalogueId"))
	if not JS.t(cat):
		return
	var book = JS.find(JS.or_(State.player.get("spellbooks"), []), func(b = null): return JS.eq(b.get("catalogueId"), action.get("bookCatalogueId")))
	var lvl = (JS.or_(book.get("upgradeLevel"), 0) if JS.t(book) else 0)
	var spell = action.get("spellObj")
	if JS.t(State.combat.get("over")):
		return
	# onSpellExecute hook
	if (JS.t(cat.get("onSpellExecute")) and JS.t(spell)):
		JS.callm(cat, "onSpellExecute", [spell, lvl])
	if JS.t(State.combat.get("over")):
		return
	# Echo Grimoire: first non-builtin spell each turn gets bonus damage
	var aura = (JS.callm(cat, "aura", [lvl]) if JS.t(cat.get("aura")) else {})
	if (((JS.t(aura.get("echoBonus")) and JS.t(State.combat.get("_echoReady"))) and JS.t(spell)) and not JS.t(spell.get("isBuiltin"))):
		State.combat._echoReady = false
		var echoDmg = JS.round((JS.or_(State.player.get("attackPower"), 0)) * aura.get("echoBonus"))
		if (echoDmg > 0 and not JS.t(State.combat.get("over"))):
			var anyEnemy = (JS.idx(Helpers.aliveEnemies(), 0) if JS.t(Helpers.aliveEnemies) else null)
			if JS.t(anyEnemy):
				State.setActiveEnemy(JS.indexOf(State.combat.get("enemies"), anyEnemy))
				Hit.applyDirectDamage("player", "enemy", echoDmg, "🌀 Echo")
				UI.log_("🌀 Echo Grimoire: +" + JS.s(echoDmg) + " echo damage!", "player")

func runLater(fn = null, ms = null):
	var step_ = _runStep
	var _fn1 = func():
		if JS.eq(step_, _runStep):
			fn.call()
	JS.setTimeout(_fn1, ms)

func cancelRunSteps():
	_runStep += 1
	State.combat._gen = (JS.or_(State.combat.get("_gen"), 0)) + 1
	# stops a turn that is still playing out
	State.combat.over = true

func startRound():
	if JS.t(State.combat.get("over")):
		return
	# Reset per-turn flags
	State.combat.meltDoubleTurn = false
	State.combat._seedSurgePending = false
	# Seed Surge expires if unused
	State.combat._surgeTriggeredThisTurn = false
	State.combat._residualCurrentPending = false
	State.combat._residualCurrentValue = 0
	# ── Apply pending 1-turn power bonuses (Overcharge/Feedback) ──
	# Clear last round's bonus first, then promote pending to this-turn bonus.
	State.status.get("player").nextTurnPowerBonus = 0
	if State.status.get("player").get("overchargePowerPending") > 0:
		State.status.get("player").nextTurnPowerBonus = State.status.get("player").get("overchargePowerPending")
		UI.log_("⚡ +" + JS.s(State.status.get("player").get("overchargePowerPending")) + " Power this turn (Overcharge/Feedback)", "status")
		State.status.get("player").overchargePowerPending = 0
	# Note: player.power is NOT mutated — this bonus expires at next round start
	# ── Charge Shot auto-fire ──
	if JS.t(State.status.get("player").get("chargeShotCharging")):
		State.status.get("player").chargeShotCharging = false
		var csDmg = (50 + Helpers.attackPowerFor("player", "enemy")) + (JS.or_(State.status.get("player").get("chargeShotDmgBonus"), 0))
		State.status.get("player").chargeShotDmgBonus = 0
		for e in JS.iter(Helpers.aliveEnemies()):
			State.setActiveEnemy(JS.indexOf(State.combat.get("enemies"), e))
			Hit.applyDirectDamage("player", "enemy", csDmg, "🎯⚡ Charge Shot")
		BattleChoices.clearStoppedHits()
		UI.log_("🎯⚡ Charge Shot FIRES! " + JS.s(csDmg) + " dmg to all", "player")
		if JS.t(State.combat.get("over")):
			return
	# ── Seed System: Verdant Patience check, then tick ──
	Seeds._checkVerdantPatience()
	if not JS.t(State.combat.get("over")):
		Seeds._tickSeeds()
	if JS.t(State.combat.get("over")):
		return
	# ── Surge System: Static Build + Conductivity tick ──
	Surge._tickSurgeBuilds()
	if JS.t(State.combat.get("over")):
		return
	# ── Duo passive ticks (Scorched Earth etc.) ──
	Duos._tickDuoEffects()
	if JS.t(State.combat.get("over")):
		return
	# ── Surge and Seeds a gym leader has put on the player ──
	Surge._tickLeaderSurge()
	Seeds._tickLeaderSeeds()
	if JS.t(State.combat.get("over")):
		return
	# ── Per-enemy round ticks ──
	var _arr2 = JS.iter(State.combat.get("enemies"))
	for i in range(len(_arr2)):
		var e = _arr2[i]
		if not JS.t(e.get("alive")):
			continue
		State.setActiveEnemy(i)
		if e.get("basicCD") > 0:
			e.basicCD -= 1
		if Helpers.leaderHasPassive("lightning_overload"):
			e.get("status").lightningMult = 2.0
		# recovers each turn
		# Tick ability cooldowns
		if JS.t(e.get("abilities")):
			for a in JS.iter(e.get("abilities")):
				if a.get("cd") > 0:
					a.cd -= 1
		# Tick static field
		if JS.un(e.get("_staticFieldTurns")) > 0:
			e._staticFieldTurns -= 1
			if (JS.un(e.get("_staticFieldTurns")) <= 0 and JS.t(e.get("_staticPowerBonus"))):
				e.statPow = max(0, (JS.or_(e.get("statPow"), 0)) - JS.un(e.get("_staticPowerBonus")))
				e._staticPowerBonus = 0
				UI.log_("🌩️ " + JS.s(e.get("name")) + "'s Static Field fades.", "status")
		# Shock: decay 25% each round
		e.get("status").shockStacks = floori((JS.or_(e.get("status").get("shockStacks"), 0)) * 0.75)
		# Foam expires
		if e.get("status").get("foamStacks") > 0:
			e.get("status").foamStacks -= 1
		# Gale Bind (Air+Nature duo): temporary root expires before normal decay
		if JS.un(e.get("status").get("_galeBind")) > 0:
			e.get("status").rootStacks = max(0, e.get("status").get("rootStacks") - JS.un(e.get("status").get("_galeBind")))
			e.get("status")._galeBind = 0
		# Root decay
		if e.get("status").get("rootStacks") > 0:
			e.get("status").rootStacks -= 1
			Seeds._rootedBloomDecay("enemy")
		# Stone stance reset + decay (25%, skip if Living Mountain enemy)
		e.get("status").stoneStanceThisTurn = false
		if e.get("status").get("stoneStacks") > 0:
			var decay = max(1, floori(e.get("status").get("stoneStacks") * 0.25))
			e.get("status").stoneStacks = max(0, e.get("status").get("stoneStacks") - decay)
		# Wildfire: 33% chance to double enemy burn
		if ((Main.hasPassive("fire_wildfire") and e.get("status").get("burnStacks") > 0) and JS.random() < 0.33):
			e.get("status").burnStacks *= 2
			UI.log_("🌪️ Wildfire! " + JS.s(e.get("name")) + " burn ×2 (×" + JS.s(e.get("status").get("burnStacks")) + ")", "status")
		# Burn tick (1 or 1.5 per stack; Grease Fire doubles once)
		if e.get("status").get("burnStacks") > 0:
			var grease = State.status.get("player").get("greasefirePending")
			var mult = (2 if JS.t(grease) else 1)
			if JS.t(grease):
				State.status.get("player").greasefirePending = false
				UI.log_("🛢️ Grease Fire: burn tick doubled!", "status")
			var bdmg = ceili((e.get("status").get("burnStacks") * Helpers.burnDmgPerStack("player", Helpers.effectPowerFor("player"))) * mult)
			if bdmg > 0:
				Hit.applyEffectDamage("player", "enemy", bdmg, "🔥 Burn")
			if JS.t(State.combat.get("over")):
				continue
		# Frost tick (1 or 3 per stack; skip while frozen)
		if (e.get("status").get("frostStacks") > 0 and not JS.t(e.get("status").get("frozen"))):
			var frostPer = (3 if Main.hasPassive("ice_permafrost_core") else 1)
			var fdmg = floori(e.get("status").get("frostStacks")) * frostPer
			if fdmg > 0:
				Hit.applyEffectDamage("player", "enemy", fdmg, "❄️ Frost (×" + JS.toFixed(e.get("status").get("frostStacks"), 1) + ")")
			if JS.t(State.combat.get("over")):
				continue
		# Frost decay: 1 stack per round regardless of frozen state
		if e.get("status").get("frostStacks") > 0:
			e.get("status").frostStacks = max(0, e.get("status").get("frostStacks") - 1)
			if (JS.t(e.get("status").get("frozen")) and e.get("status").get("frostStacks") <= 0):
				e.get("status").frozen = false
				UI.log_("🧊 " + JS.s(e.get("name")) + " thaws out.", "status")
		# Frozen Ground: apply 2 Frost to all enemies for N rounds
		if State.status.get("player").get("frozenGroundTurns") > 0:
			Helpers.applyFrost("player", "enemy", 2)
	if JS.t(State.combat.get("over")):
		return
	# Frozen Ground countdown
	if State.status.get("player").get("frozenGroundTurns") > 0:
		State.status.get("player").frozenGroundTurns -= 1
		if JS.eq(State.status.get("player").get("frozenGroundTurns"), 0):
			UI.log_("❄️ Frozen Ground fades.", "status")
	# Spreading Vines: 1 root to all enemies + 1 armor for N rounds
	if State.status.get("player").get("spreadingVinesTurns") > 0:
		for e in JS.iter(Helpers.aliveEnemies()):
			State.setActiveEnemy(JS.indexOf(State.combat.get("enemies"), e))
			Helpers.applyRoot("player", "enemy", 1)
		Helpers.gainBlock("player", 1)
		State.status.get("player").spreadingVinesTurns -= 1
		if JS.eq(State.status.get("player").get("spreadingVinesTurns"), 0):
			UI.log_("🌿 Spreading Vines fades.", "status")
	# ── Player per-round ticks ──
	# Shock: decay 25% each round
	State.status.get("player").shockStacks = floori((JS.or_(State.status.get("player").get("shockStacks"), 0)) * 0.75)
	if State.status.get("player").get("foamStacks") > 0:
		State.status.get("player").foamStacks -= 1
	if State.status.get("player").get("rootStacks") > 0:
		State.status.get("player").rootStacks -= 1
		Seeds._rootedBloomDecay("player")
	State.status.get("player").stoneStanceThisTurn = false
	if Main.hasPassive("lightning_overload"):
		State.status.get("player").lightningMult = 2.0
	# recovers each turn
	if (State.status.get("player").get("stoneStacks") > 0 and not Main.hasPassive("earth_living_mountain")):
		var decay = max(1, floori(State.status.get("player").get("stoneStacks") * 0.25))
		State.status.get("player").stoneStacks = max(0, State.status.get("player").get("stoneStacks") - decay)
	if State.status.get("player").get("debuffImmune") > 0:
		State.status.get("player").debuffImmune -= 1
	if State.status.get("player").get("rageBoostTurns") > 0:
		State.status.get("player").rageBoostTurns -= 1
		if JS.eq(State.status.get("player").get("rageBoostTurns"), 0):
			State.status.get("player").rageBoostPow = 0
	# Fortify: convert pending armor into Stone stacks (1 stack per 5 armor)
	if State.status.get("player").get("fortifyPending") > 0:
		var armorLeft = min(State.status.get("player").get("fortifyPending"), JS.or_(State.status.get("player").get("block"), 0))
		var stacks = max(1, floori(armorLeft / 5.0))
		State.status.get("player").block = max(0, (JS.or_(State.status.get("player").get("block"), 0)) - armorLeft)
		State.status.get("player").fortifyPending = 0
		Helpers.addStoneStacks("player", stacks)
		UI.log_("🏰 Fortify breaks — " + JS.s(armorLeft) + " Armor → " + JS.s(stacks) + " Stone stacks", "status")
	# Player burn tick
	if State.status.get("player").get("burnStacks") > 0:
		var anyEnemy = JS.find(State.combat.get("enemies"), func(e = null): return JS.t(e.get("alive")))
		if JS.t(anyEnemy):
			State.setActiveEnemy(JS.indexOf(State.combat.get("enemies"), anyEnemy))
		var bdmg = ceili(State.status.get("player").get("burnStacks") * Helpers.burnDmgPerStack("enemy", JS.or_(State.status.get("player").get("burnSourcePower"), 0)))
		if bdmg > 0:
			Hit.applyEffectDamage("enemy", "player", bdmg, "🔥 Burn")
			if JS.t(State.combat.get("over")):
				return
	# Player frost tick
	if (State.status.get("player").get("frostStacks") > 0 and not JS.t(State.status.get("player").get("frozen"))):
		var frostPer = (3 if Main.enemyHasPassive("ice_permafrost_core") else 1)
		var fdmg = floori(State.status.get("player").get("frostStacks")) * frostPer
		if fdmg > 0:
			Hit.applyEffectDamage("enemy", "player", fdmg, "❄️ Frost (×" + JS.toFixed(State.status.get("player").get("frostStacks"), 1) + ")")
			if JS.t(State.combat.get("over")):
				return
	# Frost decay: 1 stack per round regardless of frozen state
	if State.status.get("player").get("frostStacks") > 0:
		State.status.get("player").frostStacks = max(0, State.status.get("player").get("frostStacks") - 1)
		if (JS.t(State.status.get("player").get("frozen")) and State.status.get("player").get("frostStacks") <= 0):
			State.status.get("player").frozen = false
			UI.log_("🧊 You thaw out.", "status")
	# Restore target reference
	if (not JS.t(JS.idx(State.combat.get("enemies"), State.combat.get("targetIdx"))) or not JS.t(JS.idx(State.combat.get("enemies"), State.combat.get("targetIdx")).get("alive"))):
		State.combat.targetIdx = Helpers.firstAliveIdx()
	State.setActiveEnemy(State.combat.get("targetIdx"))
	# ── Zone passive tick ──
	applyZoneTick()
	if JS.t(State.combat.get("over")):
		return
	# Summon auto-attacks
	resolveSummonAttacks()
	if JS.t(State.combat.get("over")):
		return
	# Player stunned: skip planning, all enemies act
	if State.status.get("player").get("stunned") > 0:
		var delay = [null]
		State.status.get("player").stunned -= 1
		UI.log_(JS.s(State.playerEmoji) + " You cannot act this turn!", "status")
		UI.renderStatusTags()
		UI.setPlayerTurnUI(false)
		_tickPlayerCDs()
		# stun = lost turn, still tick CDs
		delay[0] = 400
		var _arr3 = JS.iter(State.combat.get("enemies"))
		for i in range(len(_arr3)):
			var e = _arr3[i]
			if not JS.t(e.get("alive")):
				continue
			var _fn4 = func():
				if JS.t(State.combat.get("over")):
					return
				State.setActiveEnemy(i)
				executeOneEnemyAction(i)
			JS.setTimeout(_fn4, delay[0])
			delay[0] += 300
		JS.setTimeout(startRound, delay[0] + 200)
		return
	# ── Air: Wind Wall delayed damage fires at round start ──
	if ((JS.eq(State.playerElement, "Air") and (JS.or_(State.status.get("player").get("windWallPending"), 0)) > 0) and not JS.t(State.combat.get("over"))):
		var wpDmg = State.status.get("player").get("windWallPending")
		State.status.get("player").windWallPending = 0
		var anyEnemy = JS.find(State.combat.get("enemies"), func(e = null): return JS.t(e.get("alive")))
		if JS.t(anyEnemy):
			State.setActiveEnemy(JS.indexOf(State.combat.get("enemies"), anyEnemy))
		Hit.applyEffectDamage("enemy", "player", wpDmg, "🌬️ Wind Wall — delayed damage arrives")
		if JS.t(State.combat.get("over")):
			return
		State.setActiveEnemy(State.combat.get("targetIdx"))
	State.combat.turnInBattle += 1
	State.combat.actionQueue = []
	State.combat._aoPriorityShift = 0
	State.combat.actionsLeft = Helpers.actionsPerTurnFor("player") + Staffs.staffExtraActions()
	# ── Air: Slipstream talent — bonus action every N turns ──
	if ((JS.eq(State.playerElement, "Air") and JS.t(State.player.get("_slipstreamInterval"))) and (JS.mod(State.combat.get("turnInBattle"), State.player.get("_slipstreamInterval"))) == 0):
		State.combat.actionsLeft += 1
		UI.log_("💨 Slipstream: +1 bonus action! (turn " + JS.s(State.combat.get("turnInBattle")) + ")", "status")
	# ── Air: Sleeper Gust bonus actions ──
	if (JS.eq(State.playerElement, "Air") and (JS.or_(State.status.get("player").get("nextTurnBonusActions"), 0)) > 0):
		var bonus = State.status.get("player").get("nextTurnBonusActions")
		State.combat.actionsLeft += bonus
		UI.log_("💨 +" + JS.s(bonus) + " bonus action" + ("s" if bonus > 1 else "") + " from Sleeper Gust!", "status")
		State.status.get("player").nextTurnBonusActions = 0
	# ── Duo: Thermal Draft (Air+Fire) — Momentum from total enemy Burn ──
	if (Main.hasPassive("duo_thermal_draft") and JS.eq(State.playerElement, "Air")):
		var totalBurn = JS.reduce(State.combat.get("enemies"), func(s = null, e = null): return s + (JS.or_(e.get("status").get("burnStacks"), 0) if JS.t(e.get("alive")) else 0), 0)
		var momGain = JS.round(totalBurn * 0.15)
		if momGain > 0:
			Helpers.addMomentumStacks(momGain)
			UI.log_("🔥💨 Thermal Draft: +" + JS.s(momGain) + " Momentum (" + JS.s(totalBurn) + " Burn).", "status")
	# ── Air: Tailwind Carry bonus action ──
	if (JS.eq(State.playerElement, "Air") and JS.t(State.combat.get("_tailwindBonusNextTurn"))):
		State.combat._tailwindBonusNextTurn = false
		State.combat.actionsLeft += 1
		State.combat._tailwindBonusActionPriority = JS.or_(State.combat.get("_tailwindBonusPriority"), 1)
		var _tcPri = State.combat.get("_tailwindBonusActionPriority")
		UI.log_("🌬️ Tailwind Carry: +1 action (first queued spell gets priority " + ("+" if _tcPri > 0 else "") + JS.s(_tcPri) + ").", "status")
	if (JS.or_(State.status.get("player").get("nextTurnActionPenalty"), 0)) > 0:
		var penalty = State.status.get("player").get("nextTurnActionPenalty")
		State.combat.actionsLeft = max(0, State.combat.get("actionsLeft") - penalty)
		UI.log_("🧊 Freeze! −" + JS.s(penalty) + " action" + ("s" if penalty > 1 else "") + " this turn.", "status")
		State.status.get("player").nextTurnActionPenalty = 0
	State.combat.plasmaChargeReserved = 0
	# reset reserved charge each new round
	# ── Plasma: round-start charge management ──
	if JS.eq(State.playerElement, "Plasma"):
		# Stall regain
		if JS.t(State.status.get("player").get("stallActive")):
			State.status.get("player").stallActive = false
			var regain = JS.or_(State.status.get("player").get("stallCharge"), 0)
			State.status.get("player").stallCharge = 0
			State.status.get("player").plasmaCharge = (JS.or_(State.status.get("player").get("plasmaCharge"), 0)) + regain
			UI.log_("🫧 Stall ends — regained " + JS.s(regain) + " Charge (" + JS.s(State.status.get("player").get("plasmaCharge")) + " total)", "status")
		# Borrowed Power penalty
		if State.status.get("player").get("borrowedCharge") > 0:
			var penalty = State.status.get("player").get("borrowedCharge") * 50
			State.status.get("player").borrowedCharge = 0
			Hit.applyEffectDamage("enemy", "player", penalty, "⏳ Borrowed Power debt")
			if JS.t(State.combat.get("over")):
				return
		# Stabilized Core: +3 charge per turn start — only if Plasma book is active
		if Main.hasPassive("plasma_stabilized_core"):
			var _pIdx = State.plasmaBookIdx()
			if (_pIdx >= 0 and State.player.get("activeBookIdx") == _pIdx):
				State.status.get("player").plasmaCharge = (JS.or_(State.status.get("player").get("plasmaCharge"), 0)) + 3
				UI.log_("🔋 Stabilized Core: +3 Charge → " + JS.s(State.status.get("player").get("plasmaCharge")), "status")
		# Overcharge check: >= 20 at turn start
		State.combat.plasmaOvercharged = (JS.or_(State.status.get("player").get("plasmaCharge"), 0)) >= 20
		if JS.t(State.combat.get("plasmaOvercharged")):
			UI.log_("✦ OVERCHARGE! Plasma abilities 1.5× this turn.", "status")
		# (Plasma Shield reduction persists the whole battle — only reset in loadBattle)
		# Energy Feedback: power bonus from current charge
		if Main.hasPassive("plasma_energy_feedback"):
			# This is applied dynamically in attackPowerFor — just log it
			UI.log_("⚡ Energy Feedback: +" + JS.s(State.status.get("player").get("plasmaCharge")) + " Power from Charge", "status")
		Spells.updateChargeUI()
	# ── Book onTurnStart hook (e.g. Verdant Codex regen) ──
	var _abTurn = State.activeBook()
	if (JS.t(_abTurn) and JS.t(_abTurn.get("catalogueId"))):
		var _abCat = JS.idx(Spellbooks.SPELLBOOK_CATALOGUE, _abTurn.get("catalogueId"))
		if (JS.t(_abCat) and JS.t(_abCat.get("onTurnStart"))):
			JS.callm(_abCat, "onTurnStart", [JS.or_(_abTurn.get("upgradeLevel"), 0)])
			if JS.t(State.combat.get("over")):
				return
	State.combat._echoReady = true
	# reset echo for this turn
	# Pre-build enemy queues now so intents are visible during player planning
	BattleChoices.resetTurnChoices()
	var _fn5 = func(e = null, i = null):
		if not JS.t(e.get("alive")):
			return []
		if JS.t(BattleChoices.takeHexedTurn(e)):
			e.intentQueue = []
			return []
		var actions = Helpers.actionsPerTurnFor("enemy") + (JS.or_(e.get("bonusActions"), 0))
		var penalty = JS.or_(e.get("status").get("nextTurnActionPenalty"), 0)
		if penalty > 0:
			actions = max(0, actions - penalty)
			e.get("status").nextTurnActionPenalty = 0
			UI.log_("🧊 " + JS.s(e.get("name")) + " frozen! −" + JS.s(penalty) + " action" + ("s" if penalty > 1 else "") + " this turn.", "status")
		var queue = buildEnemyQueueFor(i, actions)
		# This turn is now planned without abilities, so it uses up one turn of Silence
		e._silencedNow = (JS.or_(e.get("_silenced"), 0)) > 0
		if JS.t(e.get("_silencedNow")):
			e._silenced -= 1
		return queue
	State.combat.prebuiltEnemyQueues = JS.map(State.combat.get("enemies"), _fn5)
	UI.renderEnemyCards()
	renderQueue()
	updateActionUI()
	UI.setPlayerTurnUI(true)
	BattleHud.battleRoundBanner()

# ── Air: extra priority added to each queued action ─────────────────────────
func _airQueuePriorityBonus():
	if not JS.eq(State.playerElement, "Air"):
		return 0
	var bonus = 0
	# Prevailing Wind: permanent +1 or -1 for all actions
	if Main.hasPassive("air_prevailing_wind"):
		bonus += JS.or_(State.player.get("_prevailingWindPriority"), 0)
	# Tailwind Carry: first queued action next turn gets the pre-loaded priority
	if State.combat.get("_tailwindBonusActionPriority") != null:
		bonus += State.combat.get("_tailwindBonusActionPriority")
		State.combat._tailwindBonusActionPriority = null
	# Windfall Seed (Air+Nature duo): +1 priority while any Momentum Seed is germinating
	if JS.some(JS.or_(State.status.get("player").get("seeds"), []), func(s = null): return s.get("type") == "momentum"):
		bonus += 1
	return bonus

# ===============================
# QUEUE-BASED SIMULTANEOUS SYSTEM
# ===============================
func queueAction(label = null, fn = null, opts = null):
	if (not JS.t(State.combat.get("playerTurn")) or JS.t(State.combat.get("over"))):
		return
	var isFree = (opts.get("isFree") if JS.t(opts) else opts)
	if not JS.t(isFree):
		var nonFreeCount = len(JS.arr(JS.or_(State.combat.get("actionQueue"), [])).filter(func(a = null): return not JS.t(a.get("isFree"))))
		if nonFreeCount >= State.combat.get("actionsLeft"):
			return
	# Immediate effect at queue time (e.g. Storm Rush +3 actions)
	if (JS.t(opts) and JS.t(opts.get("onQueue"))):
		JS.callm(opts, "onQueue", [])
	var snapTarget = State.combat.get("targetIdx")
	var laterShift = JS.or_((opts.get("laterShift") if JS.t(opts) else opts), 0)
	var tailwindPriority = State.combat.get("_tailwindBonusActionPriority")
	# used up by the first action queued
	State.combat._queueSeq = (JS.or_(State.combat.get("_queueSeq"), 0)) + 1
	State.combat.get("actionQueue").append({
		"label": label,
		"fn": fn,
		"targetIdx": snapTarget,
		"isPlasma": false,
		"isFree": (not (not JS.t(isFree))),
		"stormRushAction": (not (not (JS.t(opts) and JS.t(opts.get("stormRushAction"))))),
		"stormRushDependent": (not (not (JS.t(opts) and JS.t(opts.get("stormRushDependent"))))),
		"undoOnQueue": JS.or_((opts.get("undoOnQueue") if JS.t(opts) else opts), null),
		"isSpellAction": (not (not (JS.t(opts) and JS.t(opts.get("isSpellAction"))))),
		"bookCatalogueId": JS.or_((opts.get("bookCatalogueId") if JS.t(opts) else opts), null),
		"spellObj": JS.or_((opts.get("spellObj") if JS.t(opts) else opts), null),
		"hintFn": JS.or_((opts.get("hintFn") if JS.t(opts) else opts), null),
		"priority": ((JS.or_((opts.get("priority") if JS.t(opts) else opts), 0)) + (JS.or_(State.combat.get("_aoPriorityShift"), 0))) + _airQueuePriorityBonus(),
		"laterShift": laterShift,
		"tailwindPriority": (tailwindPriority if JS.eq(State.playerElement, "Air") else null),
		"isBloodCast": (not (not (JS.t(opts) and JS.t(opts.get("isBloodCast"))))),
		"queueSeq": State.combat.get("_queueSeq"),
	})
	# Wind Surge: the shift starts with the next action queued, not this one
	State.combat._aoPriorityShift = (JS.or_(State.combat.get("_aoPriorityShift"), 0)) + laterShift
	renderQueue()
	updateActionUI()
	UI.renderSpellButtons()

# Plasma abilities: bypass action cap, only gate by charge reserved
func queuePlasmaAction(label = null, fn = null, chargeToReserve = null, spellId = null):
	if (not JS.t(State.combat.get("playerTurn")) or JS.t(State.combat.get("over"))):
		return
	var avail = (JS.or_(State.status.get("player").get("plasmaCharge"), 0)) - (JS.or_(State.combat.get("plasmaChargeReserved"), 0))
	if (chargeToReserve > 0 and avail < chargeToReserve):
		return
	var snapTarget = State.combat.get("targetIdx")
	State.combat.plasmaChargeReserved = (JS.or_(State.combat.get("plasmaChargeReserved"), 0)) + (JS.or_(chargeToReserve, 0))
	State.combat.get("actionQueue").append({
		"label": label,
		"fn": fn,
		"targetIdx": snapTarget,
		"isPlasma": true,
		"chargeReserved": JS.or_(chargeToReserve, 0),
		"spellId": JS.or_(spellId, null),
	})
	renderQueue()
	updateActionUI()
	UI.renderSpellButtons()

# Total shift from queued spells that change the priority of what follows (Wind Surge)
func _queuedLaterShift():
	return JS.reduce(JS.or_(State.combat.get("actionQueue"), []), func(sum = null, a = null): return sum + (JS.or_(a.get("laterShift"), 0)), 0)

# Unqueueing such a spell takes its shift back from everything queued after it
func _undoLaterShift(removed = null):
	if (not JS.t(removed) or not JS.t(removed.get("laterShift"))):
		return
	State.combat._aoPriorityShift = (JS.or_(State.combat.get("_aoPriorityShift"), 0)) - removed.get("laterShift")
	for a in JS.iter(State.combat.get("actionQueue")):
		if (JS.or_(a.get("queueSeq"), 0)) > removed.get("queueSeq"):
			a.priority = (JS.or_(a.get("priority"), 0)) - removed.get("laterShift")

# Unqueueing the action that took the Tailwind Carry priority gives it to the next one queued
func _returnTailwind(removed = null):
	if (JS.t(removed) and removed.get("tailwindPriority") != null):
		State.combat._tailwindBonusActionPriority = removed.get("tailwindPriority")

# Gives back everything an action used up when it was queued
func _undoQueued(a = null):
	if not JS.t(a):
		return
	if JS.t(a.get("undoCD")):
		JS.callm(a, "undoCD", [])
	if JS.t(a.get("undoOnQueue")):
		JS.callm(a, "undoOnQueue", [])
	_undoLaterShift(a)
	_returnTailwind(a)

func removeFromQueue(idx = null):
	if (not JS.t(State.combat.get("playerTurn")) or JS.t(State.combat.get("over"))):
		return
	var a = JS.idx(State.combat.get("actionQueue"), idx)
	_undoQueued(a)
	# Refund reserved Plasma charge
	if ((JS.t(a) and JS.t(a.get("isPlasma"))) and a.get("chargeReserved") > 0):
		State.combat.plasmaChargeReserved = max(0, (JS.or_(State.combat.get("plasmaChargeReserved"), 0)) - a.get("chargeReserved"))
		Spells.updateChargeUI()
	JS.splice(State.combat.get("actionQueue"), idx, 1)
	# Storm Rush removed — cascade-remove any spells that were only queueable due to its CD preview
	if (JS.t(a) and JS.t(a.get("stormRushAction"))):
		for i in range(len(State.combat.get("actionQueue")) - 1, 0 - 1, -1):
			if JS.t(State.combat.get("actionQueue")[i].get("stormRushDependent")):
				_undoQueued(State.combat.get("actionQueue")[i])
				JS.splice(State.combat.get("actionQueue"), i, 1)
		# Its extra actions are gone as well: take back the last ones queued that no longer fit
		for i in range(len(State.combat.get("actionQueue")) - 1, 0 - 1, -1):
			if len(JS.arr(State.combat.get("actionQueue")).filter(func(x = null): return (not JS.t(x.get("isFree")) and not JS.t(x.get("isPlasma"))))) <= State.combat.get("actionsLeft"):
				break
			var extra = State.combat.get("actionQueue")[i]
			if (JS.t(extra.get("isFree")) or JS.t(extra.get("isPlasma"))):
				continue
			_undoQueued(extra)
			JS.splice(State.combat.get("actionQueue"), i, 1)
	renderQueue()
	updateActionUI()
	UI.renderSpellButtons()

func renderQueue():
	var slots = document.getElementById("queue-slots")
	var endBtn = document.getElementById("end-turn-btn")
	if not JS.t(slots):
		return
	# ── Render played cards in #played-card-row ──────────────────────────────
	if true:
		var playedRow = document.getElementById("played-card-row")
		slots.innerHTML = ""
		if JS.t(playedRow):
			var _dragSrcQIdx = [null]
			var _order = [null]
			playedRow.innerHTML = ""
			# ── Build interleaved preview (same logic as commitEndTurn) ────────────
			var _fn12 = func():
				var all = State.combat.get("actionQueue")
				var twice = BattleMoves.bindBloodCast(all)
				var pq = JS.arr(all).filter(func(a = null): return not JS.t(a.get("isBloodCast")))
				# not an action of its own, so it changes no order
				var _fn6 = func(flat = null):
					var bi = JS.findIndex(all, func(a = null): return JS.t(a.get("isBloodCast")))
					if bi < 0:
						return flat
					var at = (JS.findIndex(flat, func(x = null): return JS.eq(x.get("action"), twice)) if JS.t(twice) else 0)
					return JS.arr(JS.slice(flat, 0, at)) + [{"isPlayer": true, "action": JS.idx(all, bi), "qIdx": bi, "eab": 0}] + JS.arr(JS.slice(flat, at))
				var withBloodCast = _fn6
				var eq = State.combat.get("prebuiltEnemyQueues")
				if (not JS.t(eq) or (len(pq) == 0 and not JS.some(eq, func(q = null): return (JS.t(q) and JS.t(len(q)))))):
					return withBloodCast.call(JS.arr(pq).map(func(a = null): return {"isPlayer": true, "action": a, "qIdx": JS.indexOf(all, a), "eab": 0}))
				var participants = []
				if len(pq) > 0:
					participants.append({"id": "player", "queue": pq})
				var _arr7 = JS.iter(State.combat.get("enemies"))
				for i in range(len(_arr7)):
					var e = _arr7[i]
					if not JS.t(e.get("alive")):
						continue
					var q = JS.or_(JS.idx(eq, i), [])
					if len(q) > 0:
						participants.append({"id": "enemy_" + JS.s(i), "idx": i, "queue": q})
				var _fn8 = func(a = null, b = null):
					if len(b.get("queue")) != len(a.get("queue")):
						return len(b.get("queue")) - len(a.get("queue"))
					if a.get("id") == "player":
						return -1
					if b.get("id") == "player":
						return 1
					return 0
				JS.sort(participants, _fn8)
				var flat = []
				var maxLen = JS.arrMax(JS.arr(JS.arr(participants).map(func(p = null): return len(p.get("queue")))) + [0])
				for slot in range(ceili(maxLen)):
					for p in JS.iter(participants):
						if slot < len(p.get("queue")):
							flat.append({
								"isPlayer": p.get("id") == "player",
								"p": p,
								"action": p.get("queue")[slot],
								"qIdx": (JS.indexOf(all, p.get("queue")[slot]) if p.get("id") == "player" else slot),
								"eab": 0,
							})
				var _arr9 = JS.iter(flat)
				for i in range(len(_arr9)):
					var e = _arr9[i]
					e._nat = i
				var _fn10 = func(a = null, b = null):
					var pa = JS.or_((a.get("action").get("priority") if JS.t(a.get("action")) else a.get("action")), 0)
					var pb = JS.or_((b.get("action").get("priority") if JS.t(b.get("action")) else b.get("action")), 0)
					if pb != pa:
						return pb - pa
					return JS.un(a.get("_nat")) - JS.un(b.get("_nat"))
				JS.sort(flat, _fn10)
				var _arr11 = JS.iter(flat)
				for i in range(len(_arr11)):
					var entry = _arr11[i]
					if JS.t(entry.get("isPlayer")):
						entry.eab = len(JS.arr(JS.slice(flat, 0, i)).filter(func(e = null): return not JS.t(e.get("isPlayer"))))
				return withBloodCast.call(flat)
			var _previewFlat = (_fn12).call()
			_dragSrcQIdx[0] = null
			_order[0] = 0
			for entry in JS.iter(_previewFlat):
				var isPlayer = JS.idx(entry, "isPlayer")
				var action = JS.idx(entry, "action")
				var qIdx = JS.idx(entry, "qIdx")
				_order[0] += 1
				var pc = BattleHud.turnCard(isPlayer, action, (null if JS.t(isPlayer) else JS.idx(State.combat.get("enemies"), entry.get("p").get("idx"))), _order[0], false)
				if JS.t(isPlayer):
					pc.draggable = true
					pc.title = "Drag to reorder · Click to unqueue"
					pc.onclick = func(): return removeFromQueue(qIdx)
					var _fn13 = func(e = null):
						_dragSrcQIdx[0] = qIdx
						pc.style.opacity = "0.5"
						e.dataTransfer.effectAllowed = "move"
					pc.addEventListener("dragstart", _fn13)
					var _fn14 = func():
						pc.style.opacity = ""
					pc.addEventListener("dragend", _fn14)
					var _fn15 = func(e = null):
						e.preventDefault()
						pc.classList.add("drag-over")
						e.dataTransfer.dropEffect = "move"
					pc.addEventListener("dragover", _fn15)
					pc.addEventListener("dragleave", func(): return pc.classList.remove("drag-over"))
					var _fn16 = func(e = null):
						e.preventDefault()
						pc.classList.remove("drag-over")
						if (_dragSrcQIdx[0] == null or JS.eq(_dragSrcQIdx[0], qIdx)):
							return
						var moved = JS.idx(JS.splice(State.combat.get("actionQueue"), _dragSrcQIdx[0], 1), 0)
						JS.splice(State.combat.get("actionQueue"), qIdx, 0, [moved])
						_dragSrcQIdx[0] = null
						renderQueue()
						UI.renderSpellButtons()
					pc.addEventListener("drop", _fn16)
				playedRow.appendChild(pc)
			# Drop zone on card-hand-area to drag a played card back to hand (unqueue)
			var handArea = document.getElementById("card-hand-area")
			if JS.t(handArea):
				var _fn17 = func(e = null):
					e.preventDefault()
					e.dataTransfer.dropEffect = "move"
				handArea.ondragover = _fn17
				var _fn18 = func(e = null):
					e.preventDefault()
					if _dragSrcQIdx[0] != null:
						removeFromQueue(_dragSrcQIdx[0])
						_dragSrcQIdx[0] = null
				handArea.ondrop = _fn18
		UI.renderEnemyCards()
		BattleChoices.renderBattleTip()
		# Sync the arena end-turn panel (deck mode)
		UI._renderArenaEndTurn(((not JS.t(State.combat.get("over"))) if JS.t(State.combat.get("playerTurn")) else State.combat.get("playerTurn")))
		# Keep the hidden #end-turn-btn in sync (other code reads its state)
		if JS.t(endBtn):
			var hasActions = (len(State.combat.get("actionQueue")) > 0 if JS.t(State.combat.get("actionQueue")) else State.combat.get("actionQueue"))
			endBtn.disabled = JS.or_((not JS.t(State.combat.get("playerTurn"))), State.combat.get("over"))
			endBtn.className = ("end-turn-btn ready" if JS.t(hasActions) else "end-turn-btn")
		return
	# ── Spellbook mode: classic queue list ──────────────────────────────────
	slots.innerHTML = ""
	if (not JS.t(State.combat.get("actionQueue")) or len(State.combat.get("actionQueue")) == 0):
		slots.innerHTML = "<span class=\"queue-empty\">No actions queued — select actions below</span>"
	else:
		var _arr19 = JS.iter(State.combat.get("actionQueue"))
		for i in range(len(_arr19)):
			var a = _arr19[i]
			var s = document.createElement("div")
			s.className = "queue-slot"
			var tname = (" → " + JS.s(JS.idx(State.combat.get("enemies"), a.get("targetIdx")).get("name")) if JS.t(JS.idx(State.combat.get("enemies"), a.get("targetIdx"))) else "")
			var dmgHint = (JS.callm(a, "hintFn", []) if JS.t(a.get("hintFn")) else "")
			s.innerHTML = JS.s(a.get("label")) + tname + ("<div style=\"font-size:.63rem;color:#8aaa88;opacity:.85;margin-top:1px;\">" + JS.s(dmgHint) + "</div>" if JS.t(dmgHint) else "") + " <span class=\"qs-x\">✕</span>"
			s.onclick = func(): return removeFromQueue(i)
			slots.appendChild(s)
	UI.renderEnemyCards()
	if JS.t(endBtn):
		var hasActions = (len(State.combat.get("actionQueue")) > 0 if JS.t(State.combat.get("actionQueue")) else State.combat.get("actionQueue"))
		endBtn.disabled = JS.or_((not JS.t(State.combat.get("playerTurn"))), State.combat.get("over"))
		endBtn.className = ("end-turn-btn ready" if JS.t(hasActions) else "end-turn-btn")
		var totalQ = len(State.combat.get("actionQueue"))
		endBtn.textContent = ("⚔ End Turn — Resolve " + JS.s(totalQ) + " Action" + ("s" if totalQ > 1 else "") if JS.t(hasActions) else "⚔ End Turn")

func updateActionUI():
	if JS.hooks.has("updateActionUI"):
		return JS.run_hook("updateActionUI", [])
	var el = document.getElementById("turn-indicator")
	var slotsTxt = document.getElementById("queue-slots-left")
	if not JS.t(el):
		return
	if JS.t(State.combat.get("playerTurn")):
		var queued = len(JS.arr(JS.or_(State.combat.get("actionQueue"), [])).filter(func(a = null): return (not JS.t(a.get("isFree")) and not JS.t(a.get("isPlasma")))))
		var total = JS.or_(State.combat.get("actionsLeft"), 0)
		var alive = Helpers.aliveEnemies()
		var tgt = JS.idx(State.combat.get("enemies"), State.combat.get("targetIdx"))
		el.textContent = "Planning — Target: " + JS.s((tgt.get("name") if JS.t(tgt) else "?")) + " (" + JS.s(len(alive)) + " alive)"
		if JS.t(slotsTxt):
			slotsTxt.textContent = "(" + JS.s(queued) + "/" + JS.s(total) + " queued)"
	else:
		el.textContent = "Resolving..."
		if JS.t(slotsTxt):
			slotsTxt.textContent = ""

# Player hits End Turn — build all enemy queues then resolve
func queueSwitchBook(bookIdx = null):
	if (not JS.t(State.combat.get("playerTurn")) or JS.t(State.combat.get("over"))):
		return
	var book = JS.idx(State.player.get("spellbooks"), bookIdx)
	if (not JS.t(book) or JS.eq(bookIdx, State.player.get("activeBookIdx"))):
		return
	# Check freeSwitch on target book
	var targetCat = (JS.idx(Spellbooks.SPELLBOOK_CATALOGUE, book.get("catalogueId")) if (JS.t(book.get("catalogueId")) and true) else null)
	var isFreeSwitch = (not (not (JS.t(targetCat) and JS.t(targetCat.get("freeSwitch")))))
	# Check stickySwitch on current book (costs extra action to leave)
	var curBook = State.activeBook()
	var curCat = (JS.idx(Spellbooks.SPELLBOOK_CATALOGUE, curBook.get("catalogueId")) if ((JS.t(curBook) and JS.t(curBook.get("catalogueId"))) and true) else null)
	var isSticky = (not (not (JS.t(curCat) and JS.t(curCat.get("stickySwitch")))))
	var nonFreeCount = len(JS.arr(JS.or_(State.combat.get("actionQueue"), [])).filter(func(a = null): return not JS.t(a.get("isFree"))))
	if not isFreeSwitch:
		var needed = (2 if isSticky else 1)
		if (nonFreeCount + needed) > (JS.or_(State.combat.get("actionsLeft"), 0)):
			return
	var prevIdx = State.player.get("activeBookIdx")
	# Immediately switch the display so the player can see the target book's spells
	State.switchBook(bookIdx)
	UI.renderSpellButtons()
	updateActionUI()
	var _fn20 = func():
		if not JS.eq(State.player.get("activeBookIdx"), bookIdx):
			State.switchBook(bookIdx)
		UI.renderSpellButtons()
		updateActionUI()
	var _fn21 = func():
		State.switchBook(prevIdx)
		UI.renderSpellButtons()
		updateActionUI()
	queueAction("📖 " + JS.s(book.get("name")), _fn20, {"isFree": isFreeSwitch, "undoOnQueue": _fn21})
	# Sticky: consume an extra action slot when leaving the Tome of Time
	if (isSticky and not isFreeSwitch):
		var _fn22 = func():
			UI.log_("⏳ Tome of Time: extra action spent leaving the book.", "status")
		queueAction("⏳ Time Toll", _fn22, {})

func commitEndTurn():
	if (not JS.t(State.combat.get("playerTurn")) or JS.t(State.combat.get("over"))):
		return
	UI.setPlayerTurnUI(false)
	# Split player queue: non-Plasma first, Plasma last
	var allPlayerActions = BattleMoves.commitBloodCast(JS.arr(State.combat.get("actionQueue")))
	State.combat.actionQueue = []
	renderQueue()
	var normalPlayerActions = JS.arr(allPlayerActions).filter(func(a = null): return not JS.t(a.get("isPlasma")))
	var plasmaPlayerActions = JS.arr(allPlayerActions).filter(func(a = null): return JS.t(a.get("isPlasma")))
	State.combat._playerActionsTotal = len(normalPlayerActions)
	State.combat._playerActionIdx = 0
	State.combat._queueAbsPrioritySum = 0
	State.combat._turnTotalAbsPrioritySum = JS.reduce(normalPlayerActions, func(s = null, a = null): return s + abs(JS.or_(a.get("priority"), 0)), 0)
	# Use pre-built enemy queues (built at round start so intents were visible during planning)
	var allEnemyQueues = (State.combat.get("prebuiltEnemyQueues") if JS.t(State.combat.get("prebuiltEnemyQueues")) else JS.map(State.combat.get("enemies"), func(e = null, i = null): return (buildEnemyQueueFor(i, Helpers.actionsPerTurnFor("enemy") + (JS.or_(e.get("bonusActions"), 0))) if JS.t(e.get("alive")) else [])))
	State.combat.prebuiltEnemyQueues = null
	# Show enemy intents before resolution
	UI.renderEnemyCards()
	# Priority sort among non-Plasma participants
	var participants = []
	if len(normalPlayerActions) > 0:
		participants.append({
			"id": "player",
			"queue": normalPlayerActions,
			"hp": State.player.get("hp"),
			"power": State.player.get("attackPower"),
		})
	var _arr23 = JS.iter(State.combat.get("enemies"))
	for i in range(len(_arr23)):
		var e = _arr23[i]
		if not JS.t(e.get("alive")):
			continue
		participants.append({
			"id": "enemy_" + JS.s(i),
			"idx": i,
			"queue": JS.or_(JS.idx(allEnemyQueues, i), []),
			"hp": e.get("hp"),
			"power": JS.or_(e.get("statPow"), 0),
		})
	var _fn24 = func(a = null, b = null):
		if len(b.get("queue")) != len(a.get("queue")):
			return len(b.get("queue")) - len(a.get("queue"))
		# Equal queue length: player always goes first
		if a.get("id") == "player":
			return -1
		if b.get("id") == "player":
			return 1
		return 0
	JS.sort(participants, _fn24)
	# Log initiative order
	var _fn25 = func(p = null):
		var name_ = (State.playerName if p.get("id") == "player" else JS.idx(State.combat.get("enemies"), p.get("idx")).get("name"))
		return ("🟢" if p.get("id") == "player" else "🔴") + JS.s(name_) + "(" + JS.s(len(p.get("queue"))) + ")"
	var names = JS.arr(participants).map(_fn25)
	if len(plasmaPlayerActions) > 0:
		names.append("🔮Plasma(" + JS.s(len(plasmaPlayerActions)) + ")")
	UI.log_("Initiative: " + JS.join(names, " → "), "system")
	# Weave non-Plasma into flat interleaved list
	var flatActions = []
	var maxLen = JS.arrMax(JS.arr(JS.arr(participants).map(func(p = null): return len(p.get("queue")))) + [0])
	for slot in range(ceili(maxLen)):
		for p in JS.iter(participants):
			if slot < len(p.get("queue")):
				flatActions.append({"p": p, "action": p.get("queue")[slot]})
	# Priority sort: stable sort by priority descending, preserving round-robin tiebreak
	var _arr26 = JS.iter(flatActions)
	for i in range(len(_arr26)):
		var entry = _arr26[i]
		entry._nat = i
	var _fn27 = func(a = null, b = null):
		var pa = JS.or_((a.get("action").get("priority") if JS.t(a.get("action")) else a.get("action")), 0)
		var pb = JS.or_((b.get("action").get("priority") if JS.t(b.get("action")) else b.get("action")), 0)
		if pb != pa:
			return pb - pa
		return JS.un(a.get("_nat")) - JS.un(b.get("_nat"))
	JS.sort(flatActions, _fn27)
	# Compute EAB (enemy actions before) for each player action
	var _arr28 = JS.iter(flatActions)
	for i in range(len(_arr28)):
		var entry = _arr28[i]
		if entry.get("p").get("id") == "player":
			entry.enemyActionsBefore = len(JS.arr(JS.slice(flatActions, 0, i)).filter(func(e = null): return e.get("p").get("id") != "player"))
	# Tailwind Carry: track if all player actions resolved first (EAB=0)
	State.combat._tailwindAllFirst = JS.some(flatActions, func(e = null): return e.get("p").get("id") == "player")
	for e in JS.iter(flatActions):
		if (e.get("p").get("id") == "player" and (JS.or_(e.get("enemyActionsBefore"), 0)) > 0):
			State.combat._tailwindAllFirst = false
	# Plasma actions go at the very end
	for a in JS.iter(plasmaPlayerActions):
		flatActions.append({"p": {"id": "player"}, "action": a, "isPlasmaFinal": true})
	# Afterburn: burn ticks before actions resolve
	if JS.t(State.combat.get("_afterburnActive")):
		_tickAfterburn("before")
	State.combat._gen = (JS.or_(State.combat.get("_gen"), 0)) + 1
	BattleHud.showTurnOrder(flatActions)
	resolveFlat(flatActions, 0, State.combat.get("_gen"))

func _tickAfterburn(phase = null):
	var _arr29 = JS.iter(State.combat.get("enemies"))
	for i in range(len(_arr29)):
		var e = _arr29[i]
		if (not JS.t(e.get("alive")) or not (e.get("status").get("burnStacks") > 0)):
			continue
		State.setActiveEnemy(i)
		var bdmg = ceili(e.get("status").get("burnStacks") * Helpers.burnDmgPerStack("player", Helpers.effectPowerFor("player")))
		if bdmg > 0:
			Hit.applyEffectDamage("player", "enemy", bdmg, "🔥💨 Afterburn (" + JS.s(phase) + ")")
	if not JS.t(State.combat.get("over")):
		State.setActiveEnemy(State.combat.get("targetIdx"))

func resolveFlat(flatActions = null, idx = null, chainGen = null):
	# Stale chain guard: abort if a newer chain has started (e.g. post-revive)
	if not JS.eq(State.combat.get("_gen"), chainGen):
		return
	if idx >= len(flatActions):
		# Afterburn: burn ticks after all actions resolve
		if (not JS.t(State.combat.get("over")) and JS.t(State.combat.get("_afterburnActive"))):
			_tickAfterburn("after")
			State.combat._afterburnActive = false
		# Tailwind Carry: all player actions went first → bonus action next turn
		if (((not JS.t(State.combat.get("over")) and Main.hasPassive("air_tailwind_carry")) and JS.eq(State.playerElement, "Air")) and JS.t(State.combat.get("_tailwindAllFirst"))):
			var _tcChoice = JS.or_(State.player.get("_tailwindCarryChoice"), "fast")
			State.combat._tailwindBonusPriority = (-1 if _tcChoice == "slow" else 1)
			State.combat._tailwindBonusNextTurn = true
			UI.log_("🌬️ Tailwind Carry! Bonus action next turn (priority " + ("+" if JS.un(State.combat.get("_tailwindBonusPriority")) > 0 else "") + JS.s(State.combat.get("_tailwindBonusPriority")) + ").", "status")
		# All actions done — now check deferred death
		if (State.player.get("hp") <= 0 and not JS.t(State.combat.get("over"))):
			endBattle(false)
		# an extra life lets the battle go on
		if JS.t(State.combat.get("over")):
			return
		BattleChoices.settleTurnChoices()
		_tickPlayerCDs()
		# round fully resolved — tick CDs now
		if (not JS.t(JS.idx(State.combat.get("enemies"), State.combat.get("targetIdx"))) or not JS.t(JS.idx(State.combat.get("enemies"), State.combat.get("targetIdx")).get("alive"))):
			State.combat.targetIdx = Helpers.firstAliveIdx()
		State.setActiveEnemy(State.combat.get("targetIdx"))
		JS.setTimeout(startRound, 650)
		return
	var _d30 = JS.idx(flatActions, idx)
	var p = JS.idx(_d30, "p")
	var action = JS.idx(_d30, "action")
	var isPlasmaFinal = JS.idx(_d30, "isPlasmaFinal")
	BattleHud.stepTurnOrder(idx)
	if (p.get("id") == "player" or ((JS.t(JS.idx(State.combat.get("enemies"), p.get("idx"))) and JS.t(JS.idx(State.combat.get("enemies"), p.get("idx")).get("alive"))) and not (JS.idx(State.combat.get("enemies"), p.get("idx")).get("status").get("stunned") > 0))):
		BattleFx.battleFxLunge(("player" if p.get("id") == "player" else "enemy"), JS.or_(p.get("idx"), 0))
	var _fn31 = func():
		if not JS.t(State.combat.get("over")):
			JS.setTimeout(func(): return resolveFlat(flatActions, idx + 1, chainGen), 320)
	var next = _fn31
	if p.get("id") == "player":
		var snapTgt = (action.get("targetIdx") if action.get("targetIdx") != null else State.combat.get("targetIdx"))
		State.combat.targetIdx = snapTgt
		State.setActiveEnemy(snapTgt)
		State.combat._playerActionIdx = (JS.or_(State.combat.get("_playerActionIdx"), 0)) + 1
		State.combat.currentQueuePosition = (JS.idx(flatActions, idx).get("enemyActionsBefore") if JS.idx(flatActions, idx).get("enemyActionsBefore") != null else 0)
		# Vortex Strike: consecutive player actions, first in each run
		var _prevWasPlayer = (idx > 0 and JS.idx(flatActions, idx - 1).get("p").get("id") == "player")
		if not _prevWasPlayer:
			State.combat._vortexUsedThisSequence = false
		State.combat._vortexStrikeActive = (((Main.hasPassive("air_vortex_strike") and JS.eq(State.playerElement, "Air")) and _prevWasPlayer) and not JS.t(State.combat.get("_vortexUsedThisSequence")))
		if JS.t(State.combat.get("_vortexStrikeActive")):
			State.combat._vortexUsedThisSequence = true
			UI.log_("🌀 Vortex Strike! +50% damage.", "status")
		State.combat._castTwice = (not (not JS.t(action.get("castTwice"))))
		BattleChoices.clearStoppedHits()
		JS.callm(action, "fn", [])
		State.combat._castTwice = false
		BattleChoices.clearStoppedHits()
		State.combat.currentQueuePosition = 0
		State.combat._vortexStrikeActive = false
		State.combat._queueAbsPrioritySum = (JS.or_(State.combat.get("_queueAbsPrioritySum"), 0)) + abs(JS.or_(action.get("priority"), 0))
		# Headwind: bonus hit when acting first (EAB=0)
		if ((((not JS.t(State.combat.get("over")) and JS.eq(State.playerElement, "Air")) and Main.hasPassive("air_headwind")) and (JS.or_(JS.idx(flatActions, idx).get("enemyActionsBefore"), 0)) == 0) and not JS.t(isPlasmaFinal)):
			var _hwDmg = JS.round(10 + (Helpers.attackPowerFor("player", "enemy") * 0.5))
			Hit.applyDirectDamage("player", "enemy", _hwDmg, "💨 Headwind")
		# Turbulence: momentum from enemy actions before
		if (((not JS.t(State.combat.get("over")) and JS.eq(State.playerElement, "Air")) and Main.hasPassive("air_turbulence")) and not JS.t(isPlasmaFinal)):
			var _turbGain = min(2, JS.or_(JS.idx(flatActions, idx).get("enemyActionsBefore"), 0)) * 2
			if _turbGain > 0:
				Helpers.addMomentumStacks(_turbGain)
		if (not JS.t(State.combat.get("over")) and JS.t(action.get("isSpellAction"))):
			_applyBookSpellEffect(action)
		BattleMoves.settleCounters()
		UI.updateHPBars()
		UI.renderStatusTags()
		if ((not JS.t(isPlasmaFinal) and State.player.get("hp") <= 0) and not JS.t(State.combat.get("over"))):
			UI.log_("💀 You dropped to 0 HP — Plasma heals may save you!", "status")
		next.call()
	else:
		var eIdx = p.get("idx")
		if (not JS.t(JS.idx(State.combat.get("enemies"), eIdx)) or not JS.t(JS.idx(State.combat.get("enemies"), eIdx).get("alive"))):
			next.call()
			return
		State.setActiveEnemy(eIdx)
		# Remove the fired intent from the queue so remaining ones stay visible
		var enemy = JS.idx(State.combat.get("enemies"), eIdx)
		if (JS.t(enemy.get("intentQueue")) and len(enemy.get("intentQueue")) > 0):
			enemy.get("intentQueue").pop_front()
		if enemy.get("status").get("stunned") > 0:
			enemy.get("status").stunned -= 1
			UI.log_(JS.s(enemy.get("emoji")) + " " + JS.s(enemy.get("name")) + " is stunned!", "status")
			UI.renderStatusTags()
		else:
			State.combat._leaderActionMult = _leaderQueueMult(flatActions, idx)
			BattleChoices.clearStoppedHits()
			JS.callm(action, "fn", [])
			State.combat._leaderActionMult = 1
			BattleMoves.settleCounters()
			UI.updateHPBars()
			UI.renderStatusTags()
		UI.renderEnemyCards()
		next.call()

# bosses without their own phase 2 damage
# Vortex Strike and Backdraft for the Air leader, by where the action sits in the turn order
func _leaderQueueMult(flatActions = null, idx = null):
	if not Helpers.isLeaderOf("Air"):
		return 1
	var mult = 1
	var who = JS.idx(flatActions, idx).get("p").id
	var follows = func(i = null): return (i > 0 and JS.eq(JS.idx(flatActions, i - 1).get("p").id, who))
	if ((Helpers.leaderHasPassive("air_vortex_strike") and JS.t(follows.call(idx))) and not JS.t(follows.call(idx - 1))):
		mult *= 1.5
		UI.log_("🌀 Vortex Strike! +50% damage.", "status")
	if Helpers.leaderHasPassive("air_backdraft"):
		var before = len(JS.arr(JS.slice(flatActions, 0, idx)).filter(func(a = null): return a.get("p").get("id") == "player"))
		mult *= 1 + (min(2, before) * 0.15)
	return mult

# Returns true if this intent should be hidden by the Hidden Intentions mist modifier
func _intentHidden():
	var tier = Mist.getMistTier("hidden_intentions")
	if not JS.t(tier):
		return false
	var chance = JS.idx([0.25, 0.5, 0.75, 1.0], tier - 1)
	return JS.random() < chance

func _liveAttackHint(idx = null, baseDmg = null, el = null):
	if JS.t(State.player.get("_mistBlindDamage")):
		return ""
	var e = JS.idx(State.combat.get("enemies"), idx)
	if (not JS.t(e) or not JS.t(e.get("alive"))):
		return ""
	var es = JS.or_(e.get("status"), {})
	var ps = JS.or_(State.status.get("player"), {})
	# Read AP with this enemy as active so attackPowerFor uses its status
	var prevIdx = State.combat.get("activeEnemyIdx")
	State.combat.activeEnemyIdx = idx
	var ap = Helpers.attackPowerFor("enemy", "player")
	State.combat.activeEnemyIdx = prevIdx
	var dmg = max(0, JS.round(baseDmg + ap))
	# Zone bonus
	if ((JS.t(State.combat.get("activeZoneElement")) and dmg > 0) and JS.eq(Helpers.primaryElement(JS.or_(e.get("element"), "")), State.combat.get("activeZoneElement"))):
		dmg = JS.round(dmg * 1.2)
	# Enemy shock reduces their outgoing damage
	var shockStacks = JS.or_(es.get("shockStacks"), 0)
	if (shockStacks > 0 and dmg > 0):
		dmg = max(0, JS.round(dmg * (1 - Helpers.shockReductionFor("enemy", shockStacks))))
	# Player block absorbs
	var block = JS.or_(ps.get("block"), 0)
	var afterBlock = max(0, dmg - block)
	var procs = {
		"Fire": "· +3 🔥 Burn",
		"Ice": "· +2 ❄️ Frost",
		"Water": "· +1 🫧 Foam",
		"Earth": "· cracks Armor",
		"Lightning": "· +⚡ Shock",
		"Nature": "· +1 🌿 Root",
	}
	var hint = "~" + JS.s(afterBlock) + " dmg"
	if (block > 0 and afterBlock != dmg):
		hint += " (" + JS.s(dmg) + "−" + JS.s(block) + " blk)"
	if shockStacks > 0:
		hint += " [⚡×" + JS.s(shockStacks) + " reduces]"
	if JS.t(JS.idx(procs, el)):
		hint += " " + JS.s(JS.idx(procs, el))
	return hint.strip_edges()

func buildEnemyQueueFor(idx = null, count = null):
	var e = JS.idx(State.combat.get("enemies"), idx)
	var q = []
	# Clear previous intent
	e.intentQueue = []
	e._plan = null
	# Target dummy: never attacks, just stands still
	if JS.t(e.get("isTargetDummy")):
		for j in range(ceili(count)):
			var _fn32 = func():
				UI.log_("🎯 " + JS.s(e.get("name")) + " stands still.", "enemy")
			q.append({"label": "Stand Still", "intentIdx": j, "fn": _fn32})
			e.get("intentQueue").append({"label": "Stand Still", "hidden": false})
		return q
	# A Hex, a Barrier or another battle move takes one action
	var choice = BattleChoices.pickEnemyChoice(e, count)
	if JS.t(choice):
		count -= 1
	var cdPenalty = Helpers.enemyCooldownPenaltyFor(idx)
	var cd = e.get("basicCD")
	for j in range(ceili(count)):
		if cd <= 0:
			var snapIdx = idx
			# Try to use an item first (one-time consumable, fires on conditions)
			var item = EnemyAbilities.pickEnemyItem(e)
			if JS.t(item):
				e.items = JS.arr(e.get("items")).filter(func(it = null): return not JS.eq(it.id, item.id))
				var snapItem = item
				var snapHint = ("Heals 20% max HP" if snapItem.get("id") == "enemy_healing_draught" else "+15 Block")
				var intentEntry = {"label": JS.s(snapItem.get("emoji")) + " " + JS.s(snapItem.get("name")), "hidden": false, "hint": snapHint}
				e.get("intentQueue").append(intentEntry)
				var _fn33 = func():
					if (JS.t(State.combat.get("over")) or not JS.t(JS.idx(State.combat.get("enemies"), snapIdx).get("alive"))):
						return
					JS.callm(snapItem, "fn", [snapIdx])
					UI.updateHPBars()
					UI.renderStatusTags()
					UI.updateStatsUI()
				q.append({
					"label": JS.s(snapItem.get("emoji")) + " " + JS.s(snapItem.get("name")),
					"intentIdx": len(e.get("intentQueue")) - 1,
					"_intentEntry": intentEntry,
					"fn": _fn33,
				})
				cd = cdPenalty
				continue
			var isGymEnemy = (not (not JS.t(JS.idx(State.combat.get("enemies"), idx).get("isGym"))))
			if isGymEnemy:
				var gymE = JS.idx(State.combat.get("enemies"), idx)
				if (not JS.t(gymE.get("gymPhase2")) and gymE.get("hp") <= (gymE.get("enemyMaxHP") * 0.5)):
					gymE.gymPhase2 = true
					gymE.enemyDmg = JS.round(gymE.get("enemyDmg") * (JS.or_(gymE.get("gymEnrageMult"), GYM_DEFAULT_ENRAGE_MULT)))
					EnemyAbilities.scaleLeaderSpells(gymE)
					var intentEntry = {"label": "💢 Enrage", "hidden": false}
					e.get("intentQueue").append(intentEntry)
					var _fn34 = func():
						UI.log_("💢 " + JS.s(gymE.get("name")) + " ENRAGES! Damage surges!", "enemy")
						gymE.hp = min(gymE.get("enemyMaxHP"), (JS.or_(gymE.get("hp"), 0)) + 40)
						EnemyAbilities.wakePhase2Passive(gymE)
						UI.renderEnemyCards()
					q.append({"label": "💢 Enrage", "intentIdx": len(e.get("intentQueue")) - 1, "fn": _fn34})
					cd = 1 + cdPenalty
					continue
				gymE.gymHitCounter = (JS.or_(gymE.get("gymHitCounter"), 0)) + 1
				var isCharge = ((JS.mod(gymE.get("gymHitCounter"), gymE.get("gymChargeInterval"))) == 0 if JS.t(gymE.get("gymChargeInterval")) else gymE.get("gymChargeInterval"))
				var spell = (null if (JS.t(isCharge) or JS.un(e.get("_silenced")) > 0) else EnemyAbilities.pickEnemyAbility(gymE, State.currentGymIdx, true, (count - 1) - j))
				if JS.t(spell):
					spell.cd = spell.get("baseCd")
					var spellLabel = JS.s(spell.get("emoji")) + " " + JS.s(spell.get("name"))
					var spellIntent = {
						"label": spellLabel,
						"hidden": _intentHidden(),
						"id": spell.id,
						"hintFn": (func(): return JS.callm(spell, "hintFn", []) if JS.t(spell.get("hintFn")) else null),
						"hint": (null if JS.t(spell.get("hintFn")) else JS.or_(JS.idx(EnemyAbilities.ENEMY_ABILITY_HINTS, spell.id), "")),
					}
					e.get("intentQueue").append(spellIntent)
					var _fn35 = func():
						if (JS.t(State.combat.get("over")) or not JS.t(JS.idx(State.combat.get("enemies"), snapIdx).get("alive"))):
							return
						State.setActiveEnemy(snapIdx)
						JS.callm(spell, "fn", [snapIdx])
						UI.updateHPBars()
						UI.renderStatusTags()
						UI.updateStatsUI()
					q.append({"label": spellLabel, "intentIdx": len(e.get("intentQueue")) - 1, "_intentEntry": spellIntent, "fn": _fn35})
					cd = cdPenalty
					continue
				var chargeLabel = ("⚡ Charge" if JS.t(isCharge) else "⚔ Attack")
				var _gymEl = Helpers.primaryElement(JS.or_(gymE.get("element"), ""))
				var _gymDmg = (JS.round(gymE.get("enemyDmg") * 2.5) if JS.t(isCharge) else gymE.get("enemyDmg"))
				var _snapGymDmg = _gymDmg
				var _snapGymEl = _gymEl
				var intentEntry = {
					"label": chargeLabel,
					"hidden": _intentHidden(),
					"hintFn": func(): return _liveAttackHint(snapIdx, _snapGymDmg, _snapGymEl),
				}
				e.get("intentQueue").append(intentEntry)
				var _fn36 = func():
					State.setActiveEnemy(snapIdx)
					var gem = JS.idx(State.combat.get("enemies"), snapIdx)
					var dmg = (JS.round(gem.get("enemyDmg") * 2.5) if JS.t(isCharge) else gem.get("enemyDmg"))
					if JS.t(isCharge):
						UI.log_("💥 " + JS.s(gem.get("name")) + " winds up a CHARGE ATTACK!", "enemy")
					var gemEl = Helpers.primaryElement(JS.or_(gem.get("element"), ""))
					Hit.performHit("enemy", "player", {
						"baseDamage": dmg,
						"effects": Helpers.enemyElementalEffects(gemEl),
						"isBasic": true,
						"isEnemyAttack": true,
						"abilityElement": gemEl,
					})
					if not JS.t(State.combat.get("over")):
						Helpers.applyEnemyElementalProc(gemEl, snapIdx)
				q.append({"label": chargeLabel, "intentIdx": len(e.get("intentQueue")) - 1, "_intentEntry": intentEntry, "fn": _fn36})
			else:
				# Try to use an ability this action (blocked if silenced)
				var ability = (null if JS.un(e.get("_silenced")) > 0 else EnemyAbilities.pickEnemyAbility(e, State.currentGymIdx, true, (count - 1) - j))
				if JS.t(ability):
					ability.cd = ability.get("baseCd")
					var snapAbility = ability
					var abilLabel = JS.s(snapAbility.get("emoji")) + " " + JS.s(snapAbility.get("name"))
					var intentEntry = {
						"label": abilLabel,
						"hidden": _intentHidden(),
						"id": snapAbility.id,
						"hintFn": (func(): return JS.callm(snapAbility, "hintFn", []) if JS.t(snapAbility.get("hintFn")) else null),
						"hint": (null if JS.t(snapAbility.get("hintFn")) else JS.or_(JS.idx(EnemyAbilities.ENEMY_ABILITY_HINTS, snapAbility.id), "")),
					}
					e.get("intentQueue").append(intentEntry)
					var _fn37 = func():
						if JS.t(State.combat.get("over")):
							return
						if not JS.t(JS.idx(State.combat.get("enemies"), snapIdx).get("alive")):
							return
						State.setActiveEnemy(snapIdx)
						JS.callm(snapAbility, "fn", [snapIdx])
						UI.updateHPBars()
						UI.renderStatusTags()
						UI.updateStatsUI()
					q.append({"label": abilLabel, "intentIdx": len(e.get("intentQueue")) - 1, "_intentEntry": intentEntry, "fn": _fn37})
				else:
					# Basic attack — 1-turn CD so it can't fire twice in one turn
					var _el2 = Helpers.primaryElement(JS.or_(e.get("element"), ""))
					var _snapDmg2 = e.get("enemyDmg")
					var _snapEl2 = _el2
					var intentEntry = {
						"label": "⚔ Attack",
						"hidden": _intentHidden(),
						"hintFn": func(): return _liveAttackHint(snapIdx, _snapDmg2, _snapEl2),
					}
					e.get("intentQueue").append(intentEntry)
					var _fn38 = func():
						State.setActiveEnemy(snapIdx)
						var e2 = JS.idx(State.combat.get("enemies"), snapIdx)
						var el = Helpers.primaryElement(JS.or_(e2.get("element"), ""))
						Hit.performHit("enemy", "player", {
							"baseDamage": e2.get("enemyDmg"),
							"effects": Helpers.enemyElementalEffects(el),
							"isBasic": true,
							"isEnemyAttack": true,
							"abilityElement": el,
						})
						if (JS.t(e2.get("treantRoots")) and not JS.t(State.combat.get("over"))):
							Helpers.applyRoot("enemy", "player", 1)
						# Verdant Legion
						if not JS.t(State.combat.get("over")):
							Helpers.applyEnemyElementalProc(el, snapIdx)
						if (JS.t(State.combat.get("activeZoneElement")) and not JS.t(State.combat.get("over"))):
							var zfx = JS.idx(Encounters.ZONE_EFFECTS, State.combat.get("activeZoneElement"))
							if (JS.t(zfx) and not JS.t(State.status.get("player").get("hitStopped"))):
								JS.callm(zfx, "apply", ["player", snapIdx])
							UI.updateHPBars()
							UI.renderStatusTags()
					q.append({"label": "⚔ Attack", "intentIdx": len(e.get("intentQueue")) - 1, "_intentEntry": intentEntry, "fn": _fn38})
					cd = 1 + cdPenalty
					# basic attack puts itself on CD — second slot uses ability or waits
					continue
			cd = cdPenalty
		else:
			# Basic attack on cooldown — try to use an ability instead of waiting
			var snapIdx = idx
			var ability2 = (null if JS.un(e.get("_silenced")) > 0 else EnemyAbilities.pickEnemyAbility(e, State.currentGymIdx, false, (count - 1) - j))
			if JS.t(ability2):
				ability2.cd = ability2.get("baseCd")
				var snapAbility2 = ability2
				var abilLabel2 = JS.s(snapAbility2.get("emoji")) + " " + JS.s(snapAbility2.get("name"))
				var intentEntry2 = {
					"label": abilLabel2,
					"hidden": _intentHidden(),
					"id": snapAbility2.id,
					"hintFn": (func(): return JS.callm(snapAbility2, "hintFn", []) if JS.t(snapAbility2.get("hintFn")) else null),
					"hint": (null if JS.t(snapAbility2.get("hintFn")) else JS.or_(JS.idx(EnemyAbilities.ENEMY_ABILITY_HINTS, snapAbility2.id), "")),
				}
				e.get("intentQueue").append(intentEntry2)
				var _fn39 = func():
					if JS.t(State.combat.get("over")):
						return
					if not JS.t(JS.idx(State.combat.get("enemies"), snapIdx).get("alive")):
						return
					State.setActiveEnemy(snapIdx)
					JS.callm(snapAbility2, "fn", [snapIdx])
					UI.updateHPBars()
					UI.renderStatusTags()
					UI.updateStatsUI()
				q.append({"label": abilLabel2, "intentIdx": len(e.get("intentQueue")) - 1, "_intentEntry": intentEntry2, "fn": _fn39})
			# else: no action available — slot consumed silently (no "Wait" shown)
			cd -= 1
	if JS.t(choice):
		BattleChoices.queueEnemyChoice(idx, choice, q)
	e.basicCD = max(0, cd)
	return q

func executeOneEnemyAction(idx = null):
	if JS.t(State.combat.get("over")):
		return
	var e = JS.idx(State.combat.get("enemies"), idx)
	if (not JS.t(e) or not JS.t(e.get("alive"))):
		return
	State.setActiveEnemy(idx)
	if JS.t(BattleChoices.takeHexedTurn(e)):
		return
	if e.get("status").get("stunned") > 0:
		e.get("status").stunned -= 1
		UI.log_(JS.s(e.get("emoji")) + " " + JS.s(e.get("name")) + " is stunned!", "status")
		UI.renderStatusTags()
		return
	if e.get("basicCD") <= 0:
		BattleChoices.clearStoppedHits()
		e.basicCD = 1 + Helpers.enemyCooldownPenalty()
		var el = Helpers.primaryElement(JS.or_(e.get("element"), ""))
		Hit.performHit("enemy", "player", {
			"baseDamage": e.get("enemyDmg"),
			"effects": Helpers.enemyElementalEffects(el),
			"isBasic": true,
			"isEnemyAttack": true,
			"abilityElement": el,
		})
		if not JS.t(State.combat.get("over")):
			Helpers.applyEnemyElementalProc(el, JS.indexOf(State.combat.get("enemies"), e))

func resolveSummonAttacks():
	if (not JS.t(State.combat.get("summons")) or len(State.combat.get("summons")) == 0):
		return
	var alive = Helpers.aliveEnemies()
	if len(alive) == 0:
		return
	for s in JS.iter(State.combat.get("summons")):
		if s.get("hp") <= 0:
			continue
		if s.get("cd") > 0:
			s.cd -= 1
			continue
		var target = JS.idx(alive, floori(JS.random() * len(alive)))
		var tIdx = JS.indexOf(State.combat.get("enemies"), target)
		State.setActiveEnemy(tIdx)
		UI.log_("🌳 " + JS.s(s.get("name")) + " strikes " + JS.s(target.get("name")) + "!", "player")
		Hit.performHit("player", "enemy", {"baseDamage": s.get("dmg"), "effects": [], "isBasic": false, "abilityElement": "Nature", "isSummon": true})
		if (not JS.t(State.combat.get("over")) and JS.random() < (JS.or_(s.get("rootChance"), 0.5))):
			Helpers.applyRoot("player", "enemy", 1)
	# Remove dead summons
	State.combat.summons = JS.arr(State.combat.get("summons")).filter(func(s = null): return s.get("hp") > 0)
	UI.renderSummonsRow()

func toggleInventory():
	if (not JS.t(State.combat.get("playerTurn")) or JS.t(State.combat.get("over"))):
		return
	document.getElementById("inv-panel").classList.toggle("open")

func useItemInCombat(idx = null):
	if (not JS.t(State.combat.get("playerTurn")) or JS.t(State.combat.get("over"))):
		return
	var item = JS.idx(State.player.get("inventory"), idx)
	if not JS.t(item):
		return
	if len(JS.or_(State.combat.get("actionQueue"), [])) >= State.combat.get("actionsLeft"):
		return
	document.getElementById("inv-panel").classList.remove("open")
	# snapshot item, remove from inv immediately to prevent double-queue
	var snapItem = JS.merge([item])
	Spells.removeItemAt(idx)
	renderCombatInventory()
	var _fn40 = func():
		var result = JS.callm(snapItem, "use", [])
		if JS.t(result):
			UI.log_(JS.s(snapItem.get("emoji")) + " " + JS.s(result), "item")
		UI.updateHPBars()
		UI.updateStatsUI()
	var _fn41 = func():
		# Unqueued: the item goes back where it was
		JS.splice(State.player.get("inventory"), min(idx, len(State.player.get("inventory"))), 0, [item])
		renderCombatInventory()
	queueAction(JS.s(snapItem.get("emoji")) + " " + JS.s(snapItem.get("name")), _fn40, {"undoOnQueue": _fn41})

func renderCombatInventory():
	var panel = document.getElementById("inv-panel")
	var count = len(State.player.get("inventory"))
	document.getElementById("inv-count-label").textContent = JS.s(count) + " item" + ("" if count == 1 else "s")
	panel.innerHTML = ""
	if count == 0:
		panel.innerHTML = "<div class=\"inv-empty\">No items</div>"
	else:
		var _arr42 = JS.iter(State.player.get("inventory"))
		for idx in range(len(_arr42)):
			var item = _arr42[idx]
			var b = document.createElement("button")
			b.className = "inv-item-btn"
			b.innerHTML = "<span>" + JS.s(item.get("emoji")) + " " + JS.s(item.get("name")) + " <span style=\"color:#878787;font-size:.67rem;\">— " + JS.s(item.get("desc")) + "</span></span><span style=\"color:#838383;font-size:.67rem;\">USE (1)</span>"
			b.onclick = func(): return useItemInCombat(idx)
			panel.appendChild(b)

func endBattle(won = null):
	if JS.t(State.combat.get("over")):
		return
	var wasPlanning = State.combat.get("playerTurn")
	State.combat.over = true
	UI.setPlayerTurnUI(false)
	PartDiscovery.hidePartMeeting()
	State.combat.summons = []
	if JS.t(won):
		var _lootItemId = [null]
		var isGym = JS.some(State.combat.get("enemies"), func(e = null): return JS.t(e.get("isGym")))
		UI.log_("⚔ Victory!", "win")
		BattleHud.battleBanner("Victory", "", "win")
		JS.setTimeout(Sprites.stopBattleLoop, 880)
		# the last blow still plays out
		if JS.t(State.player.get("_ktRecoveryPct")):
			Helpers.applyHeal("player", floori(Helpers.maxHPFor("player") * State.player.get("_ktRecoveryPct")), "💊 Recovery")
		Staffs.staffWinRewards()
		var goldBase = JS.or_(State.combat.get("totalGold"), 0)
		var gold = JS.round(goldBase * (1 + (JS.or_(State.player.get("_goldBonus"), 0))))
		State.player.gold += gold
		if gold > 0:
			UI.log_("✦ Gained " + JS.s(gold) + " gold" + (" (" + JS.s(JS.round(State.player.get("_goldBonus") * 100)) + "% bonus)" if State.player.get("_goldBonus") > 0 else "") + ".", "item")
		_lootItemId[0] = null
		var staffLoot = {"won": null, "offer": [], "reward": "", "news": []}
		# staff parts for the loot screen
		if JS.random() < (Constants.ITEM_DROP_CHANCE + Staffs.fittedValue("scavenger")):
			_lootItemId[0] = JS.idx(Items.ITEM_DROP_POOL, floori(JS.random() * len(Items.ITEM_DROP_POOL)))
			Spells.addItem(_lootItemId[0])
			UI.log_("✦ Item dropped: " + JS.s(JS.idx(Items.ITEM_CATALOGUE, _lootItemId[0]).get("emoji")) + " " + JS.s(JS.idx(Items.ITEM_CATALOGUE, _lootItemId[0]).get("name")) + "!", "item")
		UI.updateHPBars()
		UI.updateStatsUI()
		var isRival = (not (not JS.t(State.combat.get("_isRival"))))
		if isGym:
			# Full heal + PP restore on gym clear
			State.player.hp = Helpers.maxHPFor("player")
			BattleLoad.restoreAllPP()
			UI.updateHPBars()
			UI.updateStatsUI()
			UI.log_("✦ Badge Trial won — full HP and PP restored!", "win")
			var beatenGym = Encounters.currentGymDef()
			var gymIdx = State.currentGymIdx
			if JS.t(beatenGym):
				UI.log_("🏆 Badge Trial " + JS.s(JS.add(State.currentGymIdx, 1)) + " — " + JS.s(beatenGym.get("name")) + " defeated!", "win")
			staffLoot.news = Artifacts.onGymDefeated(gymIdx)
			var _beatenGymIdx = State.currentGymIdx
			# capture before advancing
			# Gauntlet boss victory — not a zone gym
			if JS.t(State.combat.get("_isGauntletBoss")):
				Encounters._gauntletBossIdx += 1
				State.battleNumber += 1
				if Encounters._gauntletBossIdx >= len(Encounters.GAUNTLET_ROSTER):
					# All 3 gauntlet bosses defeated — run victory
					runLater(MapLogic.showRunVictory, 1200)
				else:
					# Next gauntlet boss
					runLater(BattleLoad._loadGauntletBoss, 1400)
				return
			staffLoot.reward = "gym" + JS.s(gymIdx)
			if (not JS.t(Constants.sandboxMode) and not Staffs.staffRewardTaken(staffLoot.get("reward"))):
				staffLoot.offer = Staffs.gymPartOffer()
			Helpers.advanceToNextGym()
			# resets zoneBattleCount and gymSkips
			if not JS.t(State.gymDefeated):
				Staffs.staffZoneStart()
			# After the final zone gym — arm the gauntlet sequence.
			# showMap() will detect gymDefeated and redirect into the gauntlet after rewards.
			# Non-sandbox: 3 released-element gyms (indices 0-2) → Game Master (GAUNTLET_ROSTER index 2).
			# Sandbox: 8 gyms (indices 0-7) → full gauntlet from Skar (index 0).
			var lastGymIdx = len(Encounters.GYM_ROSTER) - 1
			if _beatenGymIdx == lastGymIdx:
				Encounters._gauntletBossIdx = (0 if JS.t(Constants.sandboxMode) else 2)
				# sandbox: full gauntlet; non-sandbox: Game Master only
				State.battleNumber += 1
		elif isRival:
			# Fall through to showPostBattleLoot — showMap() will load gauntlet after rewards
			UI.log_("⚔ Rival " + JS.s(Encounters.RIVAL.get("name")) + " defeated! Passive reward incoming...", "win")
			State._zoneRivalDefeated = true
			State.battleNumber += 1
			State._runRoomsCompleted += 1
			State.zoneBattleCount += 1
			# rival counts as a zone room
			Artifacts.checkBattleRecord()
		else:
			State.battleNumber += 1
			State._runRoomsCompleted += 1
			State.zoneBattleCount += 1
			# track progress through this gym's zone
			Artifacts.checkBattleRecord()
		# Beating a wizard who carries a staff wins their part
		if JS.t(State.combat.get("_staffPart")):
			staffLoot.won = Staffs.takeStaffReward("zone" + JS.s(State.currentGymIdx), State.combat.get("_staffPart"))
			if JS.t(staffLoot.get("won")):
				UI.log_("🪄 Staff part won: " + JS.s(JS.idx(Staffs.STAFF_PARTS, State.combat.get("_staffPart")).get("name")) + "!", "item")
		var _fn43 = func():
			BattleReward.showPostBattleLoot(isGym, JS.or_(State.combat.get("_isSpellBattle"), false), isRival, gold, _lootItemId[0], staffLoot)
		var showLoot = _fn43
		var beatenEl = (JS.find(State.combat.get("enemies"), func(e = null): return JS.t(e.get("isGym"))).get("element") if isGym else null)
		var _fn44 = func():
			if JS.t(beatenEl):
				LeaderMoments.playLeaderMoment(beatenEl, showLoot)
			else:
				showLoot.call()
		runLater(_fn44, 900)
	else:
		if State.player.get("revives") > 0:
			State.player.revives -= 1
			var revivePct = min(1.0, 0.75 + (JS.or_(State.player.get("_talentReviveBonus"), 0)))
			var reviveHP = floori(Helpers.maxHPFor("player") * revivePct)
			State.player.hp = reviveHP + Staffs.staffReviveHeal()
			State.player.hp = min(State.player.get("hp"), Helpers.maxHPFor("player"))
			# Clear all negative debuffs on revive
			State.status.get("player").burnStacks = 0
			State.status.get("player").foamStacks = 0
			State.status.get("player").frostStacks = 0
			State.status.get("player").frozen = false
			State.status.get("player").shockStacks = 0
			State.status.get("player").rootStacks = 0
			State.status.get("player").stunned = 0
			State.status.get("player").frozenGroundTurns = 0
			State.combat.over = false
			UI.log_("💀 Fatal blow! ❤️ Life lost — reviving to " + JS.s(State.player.get("hp")) + " HP. (" + JS.s(State.player.get("revives")) + " lives left)", "win")
			UI.updateHPBars()
			UI.updateStatsUI()
			# The turn that dealt the blow carries on by itself. Starting another round here made two run at once.
			if JS.t(wasPlanning):
				UI.setPlayerTurnUI(true)
		else:
			UI.log_("💀 All lives lost. Your run ends here.", "lose")
			BattleHud.battleBanner("Defeated", "", "lose")
			JS.setTimeout(Sprites.stopBattleLoop, 1180)
			runLater(MapLogic.showGameOver, 1200)

# ── ZONE TICK ─────────────────────────────────────────────────────────────────
# Called once per round at startRound. Applies small passive zone pressure.
func applyZoneTick():
	if (not JS.t(State.combat.get("activeZoneElement")) or JS.t(State.combat.get("over"))):
		return
	var el = State.combat.get("activeZoneElement")
	match el:
		"Fire":
			# +2 burn on player from the scorched environment
			State.status.get("player").burnStacks = (JS.or_(State.status.get("player").get("burnStacks"), 0)) + 2
			State.status.get("player").burnSourcePower = max(JS.or_(State.status.get("player").get("burnSourcePower"), 0), floori(State.battleNumber * 1.5))
			UI.log_("🔥 Zone: searing heat applies +2 Burn.", "status")
		"Ice":
			# +2 frost on player from the frozen air
			Helpers.applyFrost("enemy", "player", 2)
			UI.log_("❄️ Zone: biting cold applies +2 Frost.", "status")
		"Lightning":
			# +1 shock on player from static in the air
			State.status.get("player").shockStacks = (JS.or_(State.status.get("player").get("shockStacks"), 0)) + 1
			UI.log_("⚡ Zone: static charge applies +1 Shock.", "status")
		"Earth":
			# All alive enemies gain +1 stone stack — they're on home turf
			for e in JS.iter(Helpers.aliveEnemies()):
				e.get("status").stoneStacks = (JS.or_(e.get("status").get("stoneStacks"), 0)) + 1
			UI.log_("🪨 Zone: earthen power grants enemies +1 Stone.", "status")
		"Nature":
			# 40% chance to root player — vines creep in
			if JS.random() < 0.4:
				Helpers.applyRoot("enemy", "player", 1)
				UI.log_("🌿 Zone: creeping vines apply 1 Root.", "status")
		"Water":
			# +1 foam on player — drenched environment blunts defences
			Helpers.applyFoam("enemy", "player", 1)
			UI.log_("🫧 Zone: sea spray applies +1 Foam (reduces your Block).", "status")
		"Plasma":
			# All alive enemies gain +3% dodge this round from phasing reality
			for e in JS.iter(Helpers.aliveEnemies()):
				e.get("status").battleDodgeBonus = min(0.3, (JS.or_(e.get("status").get("battleDodgeBonus"), 0)) + 0.03)
			UI.log_("🔮 Zone: reality flickers — enemies +3% dodge.", "status")
		"Air":
			# 25% chance to stun player 1t from battering winds
			if JS.random() < 0.25:
				State.status.get("player").stunned = max(JS.or_(State.status.get("player").get("stunned"), 0), 1)
				UI.log_("🌀 Zone: battering winds stun you for 1 turn!", "status")
	UI.renderStatusTags()
	UI.renderEnemyCards()
