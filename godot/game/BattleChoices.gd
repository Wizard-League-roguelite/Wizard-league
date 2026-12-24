# BattleChoices — generated from js/logic/battleChoices.js by tools/js2gd.js
extends Node

# ===== battleChoices.js =====
# ─── BATTLE CHOICES — Hex and Barrier ────────────────────────────────────────
# Two rules that make a turn a decision instead of "cast everything that is ready":
# Hex       Cast it, take no attack damage that turn, and the target loses its next turn.
# From zone 2 on, enemies cast it too: hit the caster past its Armor to break it.
# Barrier   Stops one hit completely, however big, and stays until something hits it. Strong
# against one big hit, weak against many small ones, and it keeps a Hex safe.
# From zone 2 on, enemies raise them too.
# "Attack damage" is damage from hits and spells that got past Armor. Burn, Frost, zone effects
# and anything else that ticks between turns do not count (they pass noSurge to applyDirectDamage).
var HEX_COOLDOWN = 3
# turns from one Hex to the next, for the player
var BARRIER_COOLDOWN = 3
var ENEMY_CHOICE_FROM_TURN = 2
# never on the first turn of a battle
var ENEMY_CHOICE_REST = 3
# turns an enemy waits after any move but Barrier
var ENEMY_BARRIER_REST = 1
# shorter, so a Hex can follow behind the Barrier
var ENEMY_CHOICE_CHANCE = 0.35
# of using any move, then one of the moves that fit is picked
var ENEMY_STEAL_MIN_ARMOR = 15
var ENEMY_MAGIC_FROM_ZONE = 1

func _boot():
	pass

# Hex, Barrier and the moves in battleMoves.js. Index: 1 is the second zone
func resetBattleChoices():
	State.combat.hexCD = 0
	State.combat.barrierCD = 0
	State.combat.moveCD = {"_counter": 0, "_blood_cast": 0, "_steal": 0}
	resetTurnChoices()

# At the start of planning, once Burn and the like have dealt their damage
func resetTurnChoices():
	State.combat.hexTarget = -1
	# enemy the player hexed this turn
	State.combat.attackDmgTaken = 0
	# by the player, this turn
	State.combat._enemyChoiceMade = false
	State.combat._castTwice = false
	State.combat._secondCast = false
	clearStoppedHits()
	BattleMoves.resetCounters()
	for e in JS.iter(JS.or_(State.combat.get("enemies"), [])):
		e._attackDmgTaken = 0
		e._hexing = false
		e._bloodPaid = false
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
# status.hitStopped stays true until that side is hit again or the next cast starts, so that nothing
# the hit was carrying lands either (see applyFrost, applyRoot, applyFoam, applyBurn, _applySurge).
func barrierStops(side = null):
	JS.idx(State.status, side).hitStopped = false
	if ((JS.eq(side, "player") and JS.eq(State.playerElement, "Plasma")) and JS.t(State.status.get("player").get("stallActive"))):
		return false
	# Stall takes the hit already
	if not JS.t(JS.idx(State.status, side).get("barrier")):
		return false
	JS.idx(State.status, side).barrier = false
	JS.idx(State.status, side).hitStopped = true
	var name_ = ("Your" if JS.eq(side, "player") else JS.s(JS.idx(State.combat.get("enemies"), State.combat.get("activeEnemyIdx")).get("name")) + "'s")
	UI.log_("🔷 " + name_ + " Barrier stops the hit and shatters!", "status")
	BattleFx._fxPop(side, (0 if JS.eq(side, "player") else State.combat.get("activeEnemyIdx")), "Blocked!", "#8fd0ff", 24)
	UI.renderStatusTags()
	return true

func clearStoppedHits():
	State.status.get("player").hitStopped = false
	for e in JS.iter(State.combat.get("enemies")):
		e.get("status").hitStopped = false

# ── The enemy's side ─────────────────────────────────────────────────────────
# Returns the move for an enemy that is about to plan its turn, or ''
func pickEnemyChoice(e = null, actions = null):
	if ((actions < 1 or JS.t(e.get("isTreant"))) or JS.un(e.get("_silenced")) > 0):
		return ""
	if ((JS.t(State.combat.get("_enemyChoiceMade")) or State.combat.get("turnInBattle") < ENEMY_CHOICE_FROM_TURN) or JS.un(e.get("_choiceRest")) > 0):
		return ""
	if State.currentGymIdx < ENEMY_MAGIC_FROM_ZONE:
		return ""
	if JS.random() >= ENEMY_CHOICE_CHANCE:
		return ""
	var options = ["hex"]
	if not JS.t(e.get("status").get("barrier")):
		options.append("barrier")
	if actions > 1:
		options.append("counter")
	if ((actions > 1 and e.get("hp") > (e.get("enemyMaxHP") * 0.3)) and JS.some(JS.or_(e.get("abilities"), []), func(a = null): return (a.get("cd") <= 0 and _isDamageAbility(a.id)))):
		options.append("blood_cast")
	if ((JS.t(State.status.get("player").get("barrier")) or (JS.or_(State.status.get("player").get("stoneStacks"), 0)) >= 1) or (JS.or_(State.status.get("player").get("block"), 0)) >= ENEMY_STEAL_MIN_ARMOR):
		options.append("steal")
	var choice = JS.idx(options, floori(JS.random() * len(options)))
	State.combat._enemyChoiceMade = true
	# one enemy at a time
	e._choiceRest = (ENEMY_BARRIER_REST if JS.eq(choice, "barrier") else ENEMY_CHOICE_REST)
	return choice

func _isDamageAbility(id = null):
	var v = JS.idx(EnemyAbilities.ENEMY_SPELL_VALUES, id)
	return (not (not JS.t(v)) and v.get("baseDmg") > 0)

# Adds the move to the enemy's turn. Hex and Barrier come last, the others only work if they come first.
func queueEnemyChoice(idx = null, choice = null, queue = null):
	choice = [choice]
	var e = JS.idx(State.combat.get("enemies"), idx)
	if choice[0] == "blood_cast":
		# The enemy planned its spells without knowing about this. Without one to double, it raises a Barrier.
		var spell = JS.find(queue, func(a = null): return (JS.t(a.get("_intentEntry")) and _isDamageAbility(JS.or_(a.get("_intentEntry").get("id"), ""))))
		if JS.t(spell):
			_doubleEnemySpell(idx, spell)
		elif JS.t(e.get("status").get("barrier")):
			return
		else:
			choice[0] = "barrier"
	e._choicePlanned = choice[0]
	var text = JS.idx({
		"hex": [
			"🕸️ Hex",
			"hex",
			"If " + JS.s(e.get("name")) + " takes no attack damage this turn, you lose your next turn. Get a hit past its Armor to break it.",
		],
		"barrier": [
			"🔷 Barrier",
			"barrier",
			"The next hit on " + JS.s(e.get("name")) + " after this will do nothing. Open with something small.",
		],
		"counter": [
			"↩️ Counter",
			"counter",
			"After this, half the damage of your next attack on " + JS.s(e.get("name")) + " this turn comes back to you.",
		],
		"blood_cast": [
			"🩸 Blood Cast",
			"bloodcast",
			JS.s(e.get("name")) + " pays health to cast " + JS.s(e.get("_bloodSpell")) + " twice this turn.",
		],
		"steal": [
			"🫳 Steal",
			"steal",
			JS.s(e.get("name")) + " takes your Barrier. If you have none, it takes your Stone or Armor.",
		],
	}, choice[0])
	var intent = {
		"label": JS.idx(text, 0),
		"id": choice[0],
		"hidden": false,
		"hint": "",
		"lines": [[JS.idx(text, 1), JS.idx(text, 2)]],
	}
	var action = {
		"label": intent.get("label"),
		"intentIdx": 0,
		"_intentEntry": intent,
		"fn": func(): return _enemyChoiceAct(idx, choice[0]),
	}
	if (choice[0] == "hex" or choice[0] == "barrier"):
		e.get("intentQueue").append(intent)
		queue.append(action)
	else:
		e.get("intentQueue").push_front(intent)
		queue.push_front(action)

func _doubleEnemySpell(idx = null, action = null):
	var e = JS.idx(State.combat.get("enemies"), idx)
	var once = action.get("fn")
	e._bloodSpell = JS.replace(action.get("label"), JS.re("^[^\\sA-Za-z]+\\s*", ""), "")
	action.castTwice = true
	var _fn1 = func():
		once.call()
		if ((not JS.t(e.get("_bloodPaid")) or not JS.t(e.get("alive"))) or JS.t(State.combat.get("over"))):
			return
		UI.log_("🩸 " + JS.s(e.get("name")) + " casts it again!", "enemy")
		clearStoppedHits()
		State.combat._secondCast = true
		once.call()
		State.combat._secondCast = false
	action.fn = _fn1

func _enemyChoiceAct(idx = null, choice = null):
	var e = JS.idx(State.combat.get("enemies"), idx)
	if (JS.t(State.combat.get("over")) or not JS.t(e.get("alive"))):
		return
	if JS.eq(choice, "barrier"):
		e.get("status").barrier = true
		UI.log_("🔷 " + JS.s(e.get("name")) + " raises a Barrier!", "enemy")
	elif JS.eq(choice, "hex"):
		e._hexing = true
		UI.log_(("🕸️ " + JS.s(e.get("name")) + "'s Hex on you fails." if JS.t(e.get("_attackDmgTaken")) else "🕸️ " + JS.s(e.get("name")) + " casts Hex on you!"), "enemy")
	elif JS.eq(choice, "counter"):
		e._counterOn = true
		UI.log_("↩️ " + JS.s(e.get("name")) + " gets ready to counter you.", "enemy")
	elif JS.eq(choice, "steal"):
		BattleMoves.enemySteal(e, idx)
	else:
		var cost = BattleMoves.bloodCastCost(e.get("enemyMaxHP"))
		if e.get("hp") <= cost:
			UI.log_("🩸 " + JS.s(e.get("name")) + " is too weak for its Blood Cast.", "enemy")
			return
		e.hp -= cost
		e._bloodPaid = true
		UI.log_("🩸 " + JS.s(e.get("name")) + " pays " + JS.s(cost) + " HP. Its spell will be cast twice!", "enemy")
	UI.renderStatusTags()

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
		if (JS.t(e.get("_hexing")) and not JS.t(e.get("_attackDmgTaken"))):
			State.status.get("player").stunned = max(JS.or_(State.status.get("player").get("stunned"), 0), 1)
			UI.log_("🕸️ " + JS.s(e.get("name")) + "'s Hex takes hold. You lose your next turn!", "enemy")
			BattleFx._fxPop("player", 0, "Hexed!", "#d79cff", 28)
		e._hexing = false
		e._choicePlanned = ""
	State.combat.hexTarget = -1
	if JS.un(State.combat.get("counterOn")) >= 0:
		UI.log_("↩️ Nothing to counter. Your Counter is wasted.", "status")
	BattleMoves.resetCounters()
	UI.renderStatusTags()
	renderBattleTip()

# Spends a Hex on this enemy. True if it loses the turn that is starting.
func takeHexedTurn(e = null):
	e._hexedNow = (not (not JS.t(e.get("_hexed"))))
	e._hexed = false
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
		if JS.eq(e.get("_choicePlanned"), "hex"):
			lines.append(({"good": true, "text": JS.s(e.get("name")) + "'s Hex is broken."} if taken > 0 else {
				"good": false,
				"text": JS.s(e.get("name")) + " is casting Hex. Get a hit past its " + ("Barrier and Armor" if JS.t(e.get("status").get("barrier")) else "Armor") + ", or you lose your next turn.",
			}))
		if JS.eq(e.get("_choicePlanned"), "counter"):
			lines.append({
				"good": false,
				"text": JS.s(e.get("name")) + " will counter: half of your next attack on it comes back. Lead with something small.",
			})
		if JS.eq(e.get("_choicePlanned"), "blood_cast"):
			lines.append({"good": false, "text": JS.s(e.get("name")) + " will cast " + JS.s(e.get("_bloodSpell")) + " twice."})
		if JS.eq(e.get("_choicePlanned"), "steal"):
			lines.append({"good": false, "text": JS.s(e.get("name")) + " is about to steal your Barrier, Stone or Armor."})
	var queued = JS.or_(State.combat.get("actionQueue"), [])
	if JS.some(queued, func(a = null): return JS.t(a.get("isBloodCast"))):
		var twice = BattleMoves.bindBloodCast(queued)
		lines.append(({
			"good": true,
			"text": JS.s(twice.get("spellObj").get("name")) + " will be cast twice, for " + JS.s(BattleMoves.bloodCastCost(Helpers.maxHPFor("player"))) + " HP.",
		} if JS.t(twice) else {"good": false, "text": "Blood Cast needs a spell it can double this turn."}))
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
