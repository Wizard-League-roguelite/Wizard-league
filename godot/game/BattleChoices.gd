# BattleChoices — generated from js/logic/battleChoices.js by tools/js2gd.js
extends Node

# ===== battleChoices.js =====
# ─── BATTLE CHOICES — Hex, Barrier and wind-ups ──────────────────────────────
# Three rules that make a turn a decision instead of "cast everything that is ready":
# Hex       Cast it, take no attack damage that turn, and the target loses its next turn.
# From zone 2 on, enemies cast it too: hit the caster past its Armor to break it.
# Barrier   Stops one hit completely, however big, and stays until something hits it. Strong
# against one big hit, weak against many small ones, and it keeps a Hex safe.
# From zone 2 on, enemies raise them too.
# Wind-up   An enemy gives up an action to gather power. Deal enough attack damage that turn
# or it unleashes a far bigger hit next turn.
# "Attack damage" is damage from hits and spells that got past Armor. Burn, Frost, zone effects
# and anything else that ticks between turns do not count (they pass noSurge to applyDirectDamage).
var HEX_COOLDOWN = 3
# turns from one Hex to the next, for the player
var BARRIER_COOLDOWN = 3
var ENEMY_CHOICE_FROM_TURN = 2
# never on the first turn of a battle
var ENEMY_CHOICE_REST = 3
# turns an enemy waits after a wind-up or a Hex
var ENEMY_BARRIER_REST = 1
# shorter, so a Hex can follow behind the Barrier
var WIND_UP_CHANCE = 0.25
var ENEMY_HEX_CHANCE = 0.15
var ENEMY_BARRIER_CHANCE = 0.15
var ENEMY_MAGIC_FROM_ZONE = 1
# Hex and Barrier. Index: 1 is the second zone
var UNLEASH_MULT = 2.5
# times the enemy's basic attack damage
var WIND_UP_BREAK_HITS = 1.4
# damage that breaks a wind-up, in the player's basic attacks
var WIND_UP_BREAK_MAX_HP = 0.4

func _boot():
	pass

# but never more than this share of the enemy's max HP
func resetBattleChoices():
	State.combat.hexCD = 0
	State.combat.barrierCD = 0
	resetTurnChoices()

# At the start of planning, once Burn and the like have dealt their damage
func resetTurnChoices():
	State.combat.hexTarget = -1
	# enemy the player hexed this turn
	State.combat.attackDmgTaken = 0
	# by the player, this turn
	State.combat._enemyChoiceMade = false
	for e in JS.iter(JS.or_(State.combat.get("enemies"), [])):
		e._attackDmgTaken = 0
		e._gathering = false
		e._hexing = false
		e._choicePlanned = ""
		if (JS.or_(e.get("_choiceRest"), 0)) > 0:
			e._choiceRest -= 1

# ── Attack damage, reported by applyDirectDamage ─────────────────────────────
func noteAttackOnPlayer(dmg = null):
	var first = (not JS.t(State.combat.get("attackDmgTaken")))
	State.combat.attackDmgTaken = (JS.or_(State.combat.get("attackDmgTaken"), 0)) + dmg
	if (first and JS.un(State.combat.get("hexTarget")) >= 0):
		UI.log_("🕸️ The hit breaks your Hex!", "status")
		BattleFx._fxPop("player", 0, "Hex broken", "#d79cff", 22)
	renderBattleTip()

func noteAttackOnEnemy(e = null, dmg = null):
	var before = JS.or_(e.get("_attackDmgTaken"), 0)
	e._attackDmgTaken = before + dmg
	var idx = JS.indexOf(State.combat.get("enemies"), e)
	if (JS.eq(e.get("_choicePlanned"), "hex") and before == 0):
		UI.log_("🕸️ " + JS.s(e.get("name")) + "'s Hex is broken!", "win")
		BattleFx._fxPop("enemy", idx, "Hex broken", "#d79cff", 22)
	if ((JS.eq(e.get("_choicePlanned"), "gather") and before < JS.un(e.get("_breakAt"))) and JS.un(e.get("_attackDmgTaken")) >= JS.un(e.get("_breakAt"))):
		UI.log_("🌀 " + JS.s(e.get("name")) + " loses hold of the power!", "win")
		BattleFx._fxPop("enemy", idx, "Broken!", "#ffd070", 26)
	renderBattleTip()

# ── Hex: the player's side ───────────────────────────────────────────────────
func castHex(enemyIdx = null):
	var e = JS.idx(State.combat.get("enemies"), enemyIdx)
	State.combat.hexCD = HEX_COOLDOWN
	if (not JS.t(e) or not JS.t(e.get("alive"))):
		UI.log_("🕸️ Your Hex finds no one.", "status")
		return
	State.combat.hexTarget = enemyIdx
	if JS.un(State.combat.get("attackDmgTaken")) > 0:
		UI.log_("🕸️ You were hit this turn, so your Hex fails.", "status")
		BattleFx._fxPop("player", 0, "Hex broken", "#d79cff", 22)
		return
	UI.log_("🕸️ You cast Hex on " + JS.s(e.get("name")) + ". It holds if no attack hurts you this turn.", "player")

# ── Barrier ──────────────────────────────────────────────────────────────────
func castBarrier():
	State.combat.barrierCD = BARRIER_COOLDOWN
	State.status.get("player").barrier = true
	UI.log_("🔷 You raise a Barrier. It stops the next hit completely.", "player")

# Spends the Barrier of that side, if there is one. True if the hit was stopped.
func barrierStops(side = null):
	if not JS.t(JS.idx(State.status, side).get("barrier")):
		return false
	JS.idx(State.status, side).barrier = false
	var name_ = ("Your" if JS.eq(side, "player") else JS.s(JS.idx(State.combat.get("enemies"), State.combat.get("activeEnemyIdx")).get("name")) + "'s")
	UI.log_("🔷 " + name_ + " Barrier stops the hit and shatters!", "status")
	BattleFx._fxPop(side, (0 if JS.eq(side, "player") else State.combat.get("activeEnemyIdx")), "Blocked!", "#8fd0ff", 24)
	UI.renderStatusTags()
	return true

# ── The enemy's side ─────────────────────────────────────────────────────────
# Returns 'gather', 'hex', 'barrier' or '' for an enemy that is about to plan its turn
func pickEnemyChoice(e = null, actions = null):
	if (((actions < 1 or JS.t(e.get("isTreant"))) or JS.un(e.get("_silenced")) > 0) or JS.t(e.get("_charged"))):
		return ""
	if ((JS.t(State.combat.get("_enemyChoiceMade")) or State.combat.get("turnInBattle") < ENEMY_CHOICE_FROM_TURN) or JS.un(e.get("_choiceRest")) > 0):
		return ""
	var roll = JS.random()
	var choice = ""
	var magic = State.currentGymIdx >= ENEMY_MAGIC_FROM_ZONE
	if (magic and roll < ENEMY_HEX_CHANCE):
		choice = "hex"
	elif (magic and roll < (ENEMY_HEX_CHANCE + ENEMY_BARRIER_CHANCE)):
		choice = ("" if JS.t(e.get("status").get("barrier")) else "barrier")
	elif (not JS.t(e.get("isGym")) and roll > (1 - WIND_UP_CHANCE)):
		choice = "gather"
	# leaders have their own Charge
	if not JS.t(choice):
		return ""
	State.combat._enemyChoiceMade = true
	# one enemy at a time
	e._choiceRest = (ENEMY_BARRIER_REST if choice == "barrier" else ENEMY_CHOICE_REST)
	return choice

func windUpBreakDamage(e = null):
	var byHits = (Constants.BASE_DMG + Helpers.attackPowerFor("player")) * WIND_UP_BREAK_HITS
	return max(1, JS.round(min(byHits, e.get("enemyMaxHP") * WIND_UP_BREAK_MAX_HP)))

func unleashDamage(e = null):
	return JS.round(e.get("enemyDmg") * UNLEASH_MULT)

# Adds the wind-up, Hex or Barrier as the last action of the enemy's turn
func queueEnemyChoice(idx = null, choice = null, queue = null):
	var e = JS.idx(State.combat.get("enemies"), idx)
	e._choicePlanned = choice
	var intent = null
	if JS.eq(choice, "gather"):
		e._breakAt = windUpBreakDamage(e)
		intent = {
			"label": "🌀 Wind-up",
			"id": "gather_power",
			"hidden": false,
			"hint": "",
			"lines": [
				[
					"windup",
					"Deal " + JS.s(e.get("_breakAt")) + " attack damage to " + JS.s(e.get("name")) + " this turn to break it. Otherwise it unleashes a hit of about " + JS.s(unleashDamage(e)) + " next turn.",
				],
			],
		}
	elif JS.eq(choice, "barrier"):
		intent = {
			"label": "🔷 Barrier",
			"id": "barrier",
			"hidden": false,
			"hint": "",
			"lines": [
				[
					"barrier",
					"The next hit on " + JS.s(e.get("name")) + " after this will do nothing. Open with something small.",
				],
			],
		}
	else:
		intent = {
			"label": "🕸️ Hex",
			"id": "hex",
			"hidden": false,
			"hint": "",
			"lines": [
				[
					"hex",
					"If " + JS.s(e.get("name")) + " takes no attack damage this turn, you lose your next turn. Get a hit past its Armor to break it.",
				],
			],
		}
	e.get("intentQueue").append(intent)
	var _fn1 = func():
		var me = JS.idx(State.combat.get("enemies"), idx)
		if (JS.t(State.combat.get("over")) or not JS.t(me.get("alive"))):
			return
		if JS.eq(choice, "gather"):
			me._gathering = true
			UI.log_(("🌀 " + JS.s(me.get("name")) + " is too shaken to gather power." if JS.un(me.get("_attackDmgTaken")) >= JS.un(me.get("_breakAt")) else "🌀 " + JS.s(me.get("name")) + " gathers power..."), "enemy")
		elif JS.eq(choice, "barrier"):
			me.get("status").barrier = true
			UI.log_("🔷 " + JS.s(me.get("name")) + " raises a Barrier!", "enemy")
			UI.renderStatusTags()
		else:
			me._hexing = true
			UI.log_(("🕸️ " + JS.s(me.get("name")) + "'s Hex on you fails." if JS.t(me.get("_attackDmgTaken")) else "🕸️ " + JS.s(me.get("name")) + " casts Hex on you!"), "enemy")
	queue.append({"label": intent.get("label"), "intentIdx": len(e.get("intentQueue")) - 1, "_intentEntry": intent, "fn": _fn1})

# First action of the turn after a wind-up that was not broken
func queueUnleash(idx = null, queue = null):
	var e = JS.idx(State.combat.get("enemies"), idx)
	e._charged = false
	var intent = {
		"label": "☄️ Unleash",
		"id": "unleash",
		"hidden": false,
		"hintFn": func(): return Combat._liveAttackHint(idx, unleashDamage(e), ""),
		"lines": [["unleash", JS.s(e.get("name")) + " hits you with everything it gathered."]],
	}
	e.get("intentQueue").append(intent)
	queue.append({
		"label": intent.get("label"),
		"intentIdx": len(e.get("intentQueue")) - 1,
		"_intentEntry": intent,
		"fn": func(): return unleash(idx),
	})

func unleash(idx = null):
	var e = JS.idx(State.combat.get("enemies"), idx)
	if (JS.t(State.combat.get("over")) or not JS.t(e.get("alive"))):
		return
	e._charged = false
	State.setActiveEnemy(idx)
	UI.log_("☄️ " + JS.s(e.get("name")) + " unleashes its power!", "enemy")
	Hit.performHit("enemy", "player", {
		"baseDamage": unleashDamage(e),
		"effects": [],
		"isEnemyAttack": true,
		"abilityElement": Helpers.primaryElement(JS.or_(e.get("element"), "")),
	})

# ── End of the turn: what held and what was broken ───────────────────────────
func settleTurnChoices():
	var target = JS.idx(State.combat.get("enemies"), State.combat.get("hexTarget"))
	var held = JS.andf((target.get("alive") if JS.t((not (not JS.t(target)))) else (not (not JS.t(target)))), func(): return (not JS.t(State.combat.get("attackDmgTaken"))))
	if JS.t(held):
		target._hexed = true
		UI.log_("🕸️ Your Hex takes hold. " + JS.s(target.get("name")) + " loses its next turn!", "win")
		BattleFx._fxPop("enemy", State.combat.get("hexTarget"), "Hexed!", "#d79cff", 28)
	var _arr2 = JS.iter(State.combat.get("enemies"))
	for i in range(len(_arr2)):
		var e = _arr2[i]
		if not JS.t(e.get("alive")):
			continue
		if (JS.t(e.get("_gathering")) and JS.un(e.get("_attackDmgTaken")) < JS.un(e.get("_breakAt"))):
			if JS.t(e.get("_hexed")):
				UI.log_("🌀 The power " + JS.s(e.get("name")) + " gathered is lost.", "win")
			else:
				e._charged = true
				UI.log_("🌀 " + JS.s(e.get("name")) + " is ready to unleash its power!", "enemy")
				BattleFx._fxPop("enemy", i, "Charged!", "#ff9a5a", 24)
		if (JS.t(e.get("_hexing")) and not JS.t(e.get("_attackDmgTaken"))):
			State.status.get("player").stunned = max(JS.or_(State.status.get("player").get("stunned"), 0), 1)
			UI.log_("🕸️ " + JS.s(e.get("name")) + "'s Hex takes hold. You lose your next turn!", "enemy")
			BattleFx._fxPop("player", 0, "Hexed!", "#d79cff", 28)
		e._gathering = false
		e._hexing = false
		e._choicePlanned = ""
	State.combat.hexTarget = -1
	renderBattleTip()

# Spends a Hex on this enemy. True if it loses the turn that is starting.
func takeHexedTurn(e = null):
	e._hexedNow = (not (not JS.t(e.get("_hexed"))))
	e._hexed = false
	if JS.t(e.get("_hexedNow")):
		e._charged = false
	if JS.t(e.get("_hexedNow")):
		UI.log_("🕸️ " + JS.s(e.get("name")) + " is hexed and cannot act this turn.", "status")
	return e.get("_hexedNow")

# ── The line under the turn order ────────────────────────────────────────────
# Says what is at stake this turn, and keeps count while the turn plays out.
func battleTipLines():
	var lines = []
	if JS.t(State.combat.get("over")):
		return lines
	for e in JS.iter(JS.or_(State.combat.get("enemies"), [])):
		if not JS.t(e.get("alive")):
			continue
		var taken = JS.or_(e.get("_attackDmgTaken"), 0)
		if JS.t(e.get("_hexedNow")):
			lines.append({"good": true, "text": JS.s(e.get("name")) + " is hexed and does nothing this turn."})
		if JS.eq(e.get("_choicePlanned"), "gather"):
			var wall = (" Its Barrier stops the first hit." if JS.t(e.get("status").get("barrier")) else "")
			lines.append(({"good": true, "text": JS.s(e.get("name")) + "'s wind-up is broken."} if taken >= JS.un(e.get("_breakAt")) else {
				"good": false,
				"text": JS.s(e.get("name")) + " is gathering power. Deal " + JS.s(JS.un(e.get("_breakAt")) - taken) + " attack damage this turn to break it." + wall,
			}))
		if JS.eq(e.get("_choicePlanned"), "hex"):
			lines.append(({"good": true, "text": JS.s(e.get("name")) + "'s Hex is broken."} if taken > 0 else {
				"good": false,
				"text": JS.s(e.get("name")) + " is casting Hex. Get a hit past its " + ("Barrier and Armor" if JS.t(e.get("status").get("barrier")) else "Armor") + ", or you lose your next turn.",
			}))
	var hexPlanned = (JS.un(State.combat.get("hexTarget")) >= 0 or JS.some(JS.or_(State.combat.get("actionQueue"), []), func(a = null): return (JS.t(a.get("spellObj")) and a.get("spellObj").get("id") == "_hex")))
	if hexPlanned:
		lines.append(({"good": false, "text": "An attack broke your Hex."} if JS.un(State.combat.get("attackDmgTaken")) > 0 else {"good": true, "text": "Your Hex holds if no attack gets past your Armor or Barrier this turn."}))
	return lines

func renderBattleTip():
	var box = document.getElementById("battle-tip")
	if not JS.t(box):
		return
	var lines = battleTipLines()
	box.innerHTML = JS.join(JS.arr(lines).map(func(l = null): return "<div class=\"bt-line" + (" good" if JS.t(l.get("good")) else "") + "\">" + JS.s(l.get("text")) + "</div>"), "")
	box.style.display = ("" if JS.t(len(lines)) else "none")
