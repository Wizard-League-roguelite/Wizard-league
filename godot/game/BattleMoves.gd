# BattleMoves — generated from js/logic/battleMoves.js by tools/js2gd.js
extends Node

# ===== battleMoves.js =====
# ─── BATTLE MOVES — Counter, Blood Cast and Steal ────────────────────────────
# Hex and Barrier (battleChoices.js) are always in hand. These three are won during a run, from
# "New Move" stops on the map and from shops, and only the equipped ones are in hand.
# Counter     Pick an enemy. Its next hit that gets past Armor this turn deals half, and the
# other half goes back to it. Wasted if it doesn't hit.
# Blood Cast  The next spell queued after it is cast twice, for some health. The health is paid
# when the second cast happens. Paying it is not attack damage.
# Steal       Take the target's Barrier, or else its Stone, or else its Armor.
# From zone 2 on, enemies use them too (pickEnemyChoice in battleChoices.js).
var MOVE_SLOTS = 2
var MOVE_SLOTS_MAX = 3
var COUNTER_COOLDOWN = 3
var BLOOD_CAST_COOLDOWN = 3
var STEAL_COOLDOWN = 3
var BLOOD_CAST_COST = 0.1
var BATTLE_MOVE_IDS = null
var BATTLE_MOVES = null
var BLOOD_CAST_SKIPS = null
var BLOOD_CAST_KEEPS = null

func _boot():
	# share of max HP, for both sides
	BATTLE_MOVE_IDS = ["_counter", "_blood_cast", "_steal"]
	BATTLE_MOVES = {
		"_counter": {
			"id": "_counter",
			"emoji": "↩️",
			"name": "Counter",
			"element": "Neutral",
			"baseCooldown": COUNTER_COOLDOWN,
			"desc": "Pick the enemy you expect to hit you. You take half, and it takes the rest",
			"effectLines": [
				[
					"counter",
					"Works on the next attack from that enemy that hurts you this turn, so play it before the attack. If none comes, it is wasted.",
				],
			],
		},
		"_blood_cast": {
			"id": "_blood_cast",
			"emoji": "🩸",
			"name": "Blood Cast",
			"element": "Neutral",
			"baseCooldown": BLOOD_CAST_COOLDOWN,
			"desc": "Pay health to cast your next spell twice. It takes no action",
			"effectLines": [
				[
					"bloodcast",
					"Costs 10% of your max HP, paid when the second cast happens. Paying it does not break your Hex. It passes over Basic Attack, Armor and spells that a second cast would not improve.",
				],
			],
		},
		"_steal": {
			"id": "_steal",
			"emoji": "🫳",
			"name": "Steal",
			"element": "Neutral",
			"baseCooldown": STEAL_COOLDOWN,
			"desc": "Take an enemy's Barrier or boost for yourself",
			"effectLines": [
				[
					"steal",
					"Takes the first of these it finds: Barrier, Stone, Armor. If the target has none of them, it is wasted.",
				],
			],
		},
	}
	# Spells that gain nothing from a second cast. Blood Cast passes them over for the next one.
	BLOOD_CAST_SKIPS = [
		"molten_surge",
		"temper",
		"deep_current",
		"recharge",
		"residual_current",
		"stone_stance",
		"seed_surge",
		"wind_wall",
		"storm_rush",
	]
	# What a spell uses up, on the caster and on the enemies. Blood Cast puts it back for the second
	# cast, so both casts count the full amount.
	BLOOD_CAST_KEEPS = {
		"melt_down": {"me": [], "them": ["block"]},
		"overheat": {"me": ["burnStacks"], "them": []},
		"char_bloom": {"me": [], "them": ["burnStacks"]},
		"tsunami": {"me": [], "them": ["foamStacks"]},
		"cleanse_current": {
			"me": ["burnStacks", "frostStacks", "frozen", "stunned", "rootStacks", "shockStacks", "foamStacks"],
			"them": [],
		},
		"shatter": {"me": [], "them": ["frostStacks", "frozen"]},
		"blitz": {"me": [], "them": ["shockStacks"]},
		"static_cleanse": {
			"me": [
				"burnStacks",
				"frostStacks",
				"frozen",
				"stunned",
				"rootStacks",
				"shockStacks",
				"foamStacks",
				"block",
				"stoneStacks",
				"firewallStacks",
			],
			"them": [],
		},
		"grounded": {
			"me": ["burnStacks", "frostStacks", "frozen", "stunned", "rootStacks", "shockStacks", "foamStacks"],
			"them": [],
		},
		"detonator": {"me": [], "them": ["surgeActive", "surgeValue"]},
		"superheated": {"me": [], "them": ["surgeActive", "surgeValue"]},
		"cataclysm": {"me": ["stoneStacks"], "them": []},
		"natures_wrath": {"me": [], "them": ["rootStacks", "overgrowthStacks"]},
		"reap": {"me": ["seeds"], "them": ["seeds"]},
		"bloom_storm": {"me": [], "them": ["seeds"]},
		"static_bloom": {"me": [], "them": ["seeds"]},
		"break_momentum": {"me": ["momentumStacks"], "them": []},
		"quintuple_hit": {"me": ["tornadoAoENext"], "them": []},
		"twin_strike": {"me": ["tornadoAoENext"], "them": []},
		"windy_takedown": {"me": ["tornadoAoENext"], "them": []},
		"sleeper_gust": {"me": ["tornadoAoENext"], "them": []},
	}

# ── Owned and equipped ───────────────────────────────────────────────────────
func resetRunMoves():
	State.player.moves = []
	State.player.equippedMoves = []
	State.player.moveSlots = MOVE_SLOTS

func moveSlots():
	return JS.or_(State.player.get("moveSlots"), MOVE_SLOTS)

func unownedMoves():
	return JS.arr(BATTLE_MOVE_IDS).filter(func(id = null): return not JS.includes(JS.or_(State.player.get("moves"), []), id))

func movesInHand():
	return (BATTLE_MOVE_IDS if JS.t(Constants.sandboxMode) else JS.or_(State.player.get("equippedMoves"), []))

# Adds a move to the run. True if it could be equipped right away.
func gainMove(id = null):
	if not JS.t(State.player.get("moves")):
		resetRunMoves()
	if not JS.includes(State.player.get("moves"), id):
		State.player.get("moves").append(id)
	UI.log_("✦ New move: " + JS.s(JS.idx(BATTLE_MOVES, id).get("emoji")) + " " + JS.s(JS.idx(BATTLE_MOVES, id).get("name")) + "!", "win")
	return equipMove(id)

func equipMove(id = null):
	if JS.includes(State.player.get("equippedMoves"), id):
		return true
	if len(State.player.get("equippedMoves")) >= moveSlots():
		return false
	State.player.get("equippedMoves").append(id)
	return true

func unequipMove(id = null):
	State.player.equippedMoves = JS.arr(State.player.get("equippedMoves")).filter(func(m = null): return not JS.eq(m, id))

func addMoveSlot():
	State.player.moveSlots = moveSlots() + 1
	# A move that was waiting for room goes straight in
	var waiting = JS.arr(JS.or_(State.player.get("moves"), [])).filter(func(id = null): return not JS.includes(State.player.get("equippedMoves"), id))
	if len(waiting) > 0:
		equipMove(JS.idx(waiting, 0))

# ── Counter ──────────────────────────────────────────────────────────────────
func resetCounters():
	State.combat.counterOn = -1
	# enemy the player is waiting for
	State.combat.counterDue = 0
	# damage on its way back to that enemy
	for e in JS.iter(JS.or_(State.combat.get("enemies"), [])):
		e._counterOn = false
		e._counterDue = 0

func castCounter(enemyIdx = null):
	var e = JS.idx(State.combat.get("enemies"), enemyIdx)
	State.combat.get("moveCD")._counter = COUNTER_COOLDOWN
	if (not JS.t(e) or not JS.t(e.get("alive"))):
		UI.log_("↩️ Your Counter finds no one.", "status")
		return
	State.combat.counterOn = enemyIdx
	UI.log_("↩️ You get ready to counter " + JS.s(e.get("name")) + ".", "player")
	UI.renderStatusTags()

# Called for every attack that is about to take HP. Returns the damage that is left.
# The rest is paid back once the whole action is over, so a spell with several hits is countered whole.
func counterTakes(side = null, dmg = null, opts = null):
	if (JS.t(opts) and JS.t(opts.get("isCounter"))):
		return dmg
	var e = JS.idx(State.combat.get("enemies"), State.combat.get("activeEnemyIdx"))
	if (not JS.t(e) or not JS.t(e.get("alive"))):
		return dmg
	var back = floori(dmg / 2.0)
	if JS.eq(side, "player"):
		if not JS.eq(State.combat.get("counterOn"), State.combat.get("activeEnemyIdx")):
			return dmg
		State.combat.counterDue += back
	else:
		if not JS.t(e.get("_counterOn")):
			return dmg
		e._counterDue += back
	return dmg - back

# After each action: pays back what was countered in it, and uses up that Counter
func settleCounters():
	if JS.t(State.combat.get("over")):
		return
	if JS.un(State.combat.get("counterDue")) > 0:
		var idx = State.combat.get("counterOn")
		var due = State.combat.get("counterDue")
		State.combat.counterOn = -1
		State.combat.counterDue = 0
		if JS.t(JS.idx(State.combat.get("enemies"), idx).get("alive")):
			State.setActiveEnemy(idx)
			BattleFx._fxPop("player", 0, "Countered!", "#ffd27a", 24)
			Hit.applyDirectDamage("player", "enemy", due, "↩️ Your Counter", {"isCounter": true})
	var _arr1 = JS.iter(State.combat.get("enemies"))
	for i in range(len(_arr1)):
		var e = _arr1[i]
		if (JS.t(State.combat.get("over")) or not (JS.un(e.get("_counterDue")) > 0)):
			continue
		var due = e.get("_counterDue")
		e._counterOn = false
		e._counterDue = 0
		if not JS.t(e.get("alive")):
			continue
		State.setActiveEnemy(i)
		BattleFx._fxPop("enemy", i, "Countered!", "#ffd27a", 24)
		Hit.applyDirectDamage("enemy", "player", due, "↩️ " + JS.s(e.get("name")) + "'s Counter", {"isCounter": true})

# ── Blood Cast ───────────────────────────────────────────────────────────────
func bloodCastCost(maxHP = null):
	return max(1, JS.round(maxHP * BLOOD_CAST_COST))

# Marks the queued spell that a queued Blood Cast doubles: the first one after it, or else the
# last one before it. Returns that action, or null.
func bindBloodCast(queue = null):
	for a in JS.iter(queue):
		a.castTwice = false
	var at = JS.findIndex(queue, func(a = null): return JS.t(a.get("isBloodCast")))
	if at < 0:
		return null
	var isSpell = func(a = null): return JS.andf(((not JS.t(a.get("isPlasma"))) if JS.t(a.get("isSpellAction")) else a.get("isSpellAction")), func(): return (not JS.includes(BLOOD_CAST_SKIPS, a.get("spellObj").id)))
	var before = JS.filter(JS.slice(queue, 0, at), isSpell)
	var found = JS.orf(JS.find(JS.slice(queue, at + 1), isSpell), func(): return (JS.idx(before, len(before) - 1) if len(before) > 0 else null))
	if not JS.t(found):
		return null
	found.castTwice = true
	return found

# Called when the turn is committed. Blood Cast isn't an action of its own, so it leaves the queue.
func commitBloodCast(queue = null):
	if not JS.some(queue, func(a = null): return JS.t(a.get("isBloodCast"))):
		return queue
	if JS.t(bindBloodCast(queue)):
		State.combat.get("moveCD")._blood_cast = BLOOD_CAST_COOLDOWN
	else:
		UI.log_("🩸 No spell your Blood Cast can double, so it costs nothing.", "status")
	return JS.arr(queue).filter(func(a = null): return not JS.t(a.get("isBloodCast")))

# True if the spell that was just cast is cast again. Pays for it.
func payBloodCast():
	if not JS.t(State.combat.get("_castTwice")):
		return false
	State.combat._castTwice = false
	var cost = bloodCastCost(Helpers.maxHPFor("player"))
	if State.player.get("hp") <= cost:
		UI.log_("🩸 You do not have enough health left for your Blood Cast.", "status")
		return false
	State.player.hp -= cost
	State._runDmgTaken += cost
	UI.log_("🩸 You pay " + JS.s(cost) + " HP and cast it again! (" + JS.s(State.player.get("hp")) + "/" + JS.s(Helpers.maxHPFor("player")) + ")", "player")
	UI.updateHPBars()
	return true

# What the spell is about to use up, noted before the first cast. Null if it uses up nothing.
func noteBloodKeeps(spellId = null):
	var keeps = JS.idx(BLOOD_CAST_KEEPS, spellId)
	if (not JS.t(State.combat.get("_castTwice")) or not JS.t(keeps)):
		return null
	var copy = func(st = null, keys = null): return JS.arr(keys).map(func(k = null): return (JS.arr(JS.or_(st.get("seeds"), [])).map(func(seed_ = null): return JS.merge([seed_])) if JS.eq(k, "seeds") else JS.idx(st, k)))
	return {
		"keeps": keeps,
		"me": copy.call(State.status.get("player"), keeps.get("me")),
		"them": JS.arr(State.combat.get("enemies")).map(func(e = null): return copy.call(e.get("status"), keeps.get("them"))),
	}

func restoreBloodKeeps(noted = null):
	if not JS.t(noted):
		return
	var _arr2 = JS.iter(noted.get("keeps").get("me"))
	for i in range(len(_arr2)):
		var k = _arr2[i]
		State.status.get("player")[k] = JS.idx(noted.get("me"), i)
	var _arr3 = JS.iter(State.combat.get("enemies"))
	for n in range(len(_arr3)):
		var e = _arr3[n]
		if (not JS.t(e.get("alive")) or n >= len(noted.get("them"))):
			continue
		var _arr4 = JS.iter(noted.get("keeps").get("them"))
		for i in range(len(_arr4)):
			var k = _arr4[i]
			e.get("status")[k] = JS.idx(JS.idx(noted.get("them"), n), i)

# ── Steal ────────────────────────────────────────────────────────────────────
# What Steal would take from an enemy, or from the player if e is null
func stealableFrom(e = null):
	var st = (e.get("status") if JS.t(e) else State.status.get("player"))
	if JS.t(st.get("barrier")):
		return "Barrier"
	if floori(JS.or_(st.get("stoneStacks"), 0)) > 0:
		return "Stone"
	if floori(JS.or_(st.get("block"), 0)) > 0:
		return "Armor"
	return ""

func castSteal(enemyIdx = null):
	var e = JS.idx(State.combat.get("enemies"), enemyIdx)
	State.combat.get("moveCD")._steal = STEAL_COOLDOWN
	var what = (stealableFrom(e) if (JS.t(e) and JS.t(e.get("alive"))) else "")
	if not JS.t(what):
		UI.log_("🫳 There is nothing to steal.", "status")
		return
	var me = State.status.get("player")
	var text = "a Barrier"
	if what == "Barrier":
		e.get("status").barrier = false
		me.barrier = true
	else:
		text = _moveStacks(what, e.get("status"), me)
	UI.log_("🫳 You steal " + text + " from " + JS.s(e.get("name")) + "!", "player")
	BattleFx._fxPop("enemy", enemyIdx, "Stolen!", "#9fe0b0", 24)
	UI.renderStatusTags()

func _moveStacks(what = null, from = null, to = null):
	if JS.eq(what, "Stone"):
		var n = floori(from.get("stoneStacks"))
		from.stoneStacks = 0
		to.stoneStacks = (JS.or_(to.get("stoneStacks"), 0)) + n
		return JS.s(n) + " Stone"
	var n = floori(from.get("block"))
	from.block = 0
	to.block = (JS.or_(to.get("block"), 0)) + n
	return JS.s(n) + " Armor"

func enemySteal(e = null, enemyIdx = null):
	var what = stealableFrom(null)
	if not JS.t(what):
		UI.log_("🫳 " + JS.s(e.get("name")) + " finds nothing to steal.", "enemy")
		return
	var text = "Barrier"
	if what == "Barrier":
		State.status.get("player").barrier = false
		e.get("status").barrier = true
	else:
		text = _moveStacks(what, State.status.get("player"), e.get("status"))
	UI.log_("🫳 " + JS.s(e.get("name")) + " steals your " + text + "!", "enemy")
	BattleFx._fxPop("player", 0, "Stolen!", "#ff9a7a", 24)
	UI.renderStatusTags()

# ── Cards in hand ────────────────────────────────────────────────────────────
func moveCardHint(id = null):
	if JS.eq(id, "_blood_cast"):
		return "−" + JS.s(bloodCastCost(Helpers.maxHPFor("player"))) + " HP · Next spell ×2"
	if JS.eq(id, "_counter"):
		return "Halves a hit and returns it"
	var e = JS.idx(State.combat.get("enemies"), State.combat.get("targetIdx"))
	var what = (stealableFrom(e) if (JS.t(e) and JS.t(e.get("alive"))) else "")
	return ("Takes its " + what if JS.t(what) else "Nothing to take yet")

func queueMove(id = null):
	var def = JS.idx(BATTLE_MOVES, id)
	var snapTgt = State.combat.get("targetIdx")
	var label = JS.s(def.get("emoji")) + " " + JS.s(def.get("name"))
	if JS.eq(id, "_counter"):
		Combat.queueAction(label, func(): return castCounter(snapTgt), {"spellObj": def})
	elif JS.eq(id, "_steal"):
		Combat.queueAction(label, func(): return castSteal(snapTgt), {"spellObj": def})
	else:
		var _fn5 = func():
			pass
		Combat.queueAction(label, _fn5, {"spellObj": def, "isFree": true, "isBloodCast": true})

# Returns how many equipped moves are not in hand because they are cooling down or queued
func addMoveCards(handEl = null, isMyTurn = null, queueFull = null):
	var away = [null]
	away[0] = 0
	for id in JS.iter(movesInHand()):
		var def = JS.idx(BATTLE_MOVES, id)
		var queued = JS.some(JS.or_(State.combat.get("actionQueue"), []), func(a = null): return a.get("label") == (JS.s(def.get("emoji")) + " " + JS.s(def.get("name"))))
		if ((JS.or_(JS.idx(State.combat.get("moveCD"), id), 0)) > 0 or queued):
			away[0] += 1
			continue
		var _fn6 = func():
			if (not JS.t(isMyTurn) or (JS.t(queueFull) and not JS.eq(id, "_blood_cast"))):
				return
			queueMove(id)
		handEl.appendChild(UI._makeSpellCard(def, _fn6, false, false, moveCardHint(id)))
	return away[0]

# ── Winning one ──────────────────────────────────────────────────────────────
func showMoveRewardScreen():
	var cont = document.getElementById("br-choices")
	var choices = unownedMoves()
	if (not JS.t(cont) or len(choices) == 0):
		BattleReward._currentRewardTier = "minor"
		BattleReward._renderUpgradeChoices("minor")
		UI.showScreen("battle-reward-screen")
		return
	document.getElementById("br-title").textContent = "✦ New Move ✦"
	document.getElementById("br-sub").textContent = "Choose one. You can have " + JS.s(moveSlots()) + " equipped at a time."
	document.getElementById("br-reroll-btn").style.display = "none"
	cont.innerHTML = ""
	for id in JS.iter(choices):
		var _fn7 = func():
			if gainMove(id):
				BattleReward._afterRewardChosen()
			else:
				_showMoveSwap(id)
		cont.appendChild(_moveChoiceRow(id, "Battle move", _fn7))
	UI.showScreen("battle-reward-screen")

# Every slot is taken: swap one out, or keep the new one for later
func _showMoveSwap(newId = null):
	var cont = document.getElementById("br-choices")
	document.getElementById("br-title").textContent = "✦ Slots Full ✦"
	document.getElementById("br-sub").textContent = "Take one off to equip " + JS.s(JS.idx(BATTLE_MOVES, newId).get("name")) + "? You can change this on the map, in the deck editor."
	cont.innerHTML = ""
	for id in JS.iter(State.player.get("equippedMoves")):
		var _fn8 = func():
			unequipMove(id)
			equipMove(newId)
			BattleReward._afterRewardChosen()
		cont.appendChild(_moveChoiceRow(id, "Take off", _fn8))
	var later = document.createElement("button")
	later.className = "prog-choice-btn"
	later.innerHTML = "<div class=\"pc-name\">Keep these</div><div class=\"pc-desc\">The new move waits in the deck editor.</div>"
	later.onclick = func(): return BattleReward._afterRewardChosen()
	cont.appendChild(later)

func _moveChoiceRow(id = null, tagText = null, onPick = null):
	var def = JS.idx(BATTLE_MOVES, id)
	var btn = document.createElement("button")
	btn.className = "prog-choice-btn"
	btn.innerHTML = ("<div class=\"pc-tag\">" + JS.s(tagText) + "</div>") + ("<div class=\"move-choice\">" + SpellIcons.spellIconSVG(def, 40) + "<div><div class=\"pc-name\">" + JS.s(def.get("name")) + "</div><div class=\"pc-desc\">" + JS.s(def.get("desc")) + ".</div></div></div>")
	btn.onclick = onPick
	var row = document.createElement("div")
	row.className = "spell-choice-row"
	row.appendChild(btn)
	row.appendChild(UI.makeSpellInfoBtn(def))
	return row

# ── Deck editor, on the map ──────────────────────────────────────────────────
func renderMovesEditor(cont = null):
	var owned = JS.or_(State.player.get("moves"), [])
	var on = JS.or_(State.player.get("equippedMoves"), [])
	cont.appendChild(BookEditor._beSectionHdr("✦ Moves — " + JS.s(len(on)) + " / " + JS.s(moveSlots()) + " equipped"))
	if len(owned) == 0:
		cont.appendChild(BookEditor._beEmpty("No moves yet. Win one at a New Move stop on the map."))
		return
	for id in JS.iter(owned):
		var def = JS.idx(BATTLE_MOVES, id)
		var isOn = JS.includes(on, id)
		var _fn9 = func():
			if isOn:
				unequipMove(id)
			else:
				equipMove(id)
			BookEditor._beRender()
		var row = BookEditor._beItemRow(JS.s(def.get("emoji")) + " " + JS.s(def.get("name")), def.get("desc"), _fn9, UI.makeSpellInfoBtn(def))
		var btn = row.lastChild
		btn.textContent = ("Take off" if isOn else ("Slots full" if len(on) >= moveSlots() else "Equip"))
		btn.disabled = (not isOn and len(on) >= moveSlots())
		cont.appendChild(row)
