# BattleHud — generated from js/ui/battleHud.js by tools/js2gd.js
extends Node

# ── Banners ───────────────────────────────────────────────────────────────────
var _bannerTimer = 0
var _bannerFirst = true

func _boot():
	pass

# ===== battleHud.js =====
# ─── BATTLE HUD — turn order cards, banners, the player's portrait, hand fitting ──
# ── Turn order ────────────────────────────────────────────────────────────────
# One card in the row at the top of the battle. enemy is null for the player's own actions.
func turnCard(isPlayer = null, action = null, enemy = null, order = null, revealed = null):
	var card = document.createElement("div")
	var label = JS.or_(action.get("label"), "Attack")
	var intent = action.get("_intentEntry")
	var hidden = (((not JS.t(isPlayer) and not (not JS.t(intent))) and not (not JS.t(intent.get("hidden")))) and not JS.t(revealed))
	var hint = ("" if ((JS.t(isPlayer) or not JS.t(intent)) or hidden) else (JS.callm(intent, "hintFn", []) if JS.t(intent.get("hintFn")) else JS.or_(intent.get("hint"), "")))
	var dmg = JS.match_(hint, JS.re("~(\\d+) dmg", ""))
	var pri = JS.or_(action.get("priority"), 0)
	var icon = "<span>" + JS.s(JS.idx(JS.split(label, " "), 0)) + "</span>"
	if hidden:
		icon = "<span>?</span>"
	elif (JS.t(isPlayer) and JS.t(action.get("spellObj"))):
		icon = SpellIcons.spellIconSVG(action.get("spellObj"), 26)
	elif ((not JS.t(isPlayer) and JS.t(intent)) and JS.t(intent.get("id"))):
		var plain = JS.replace(intent.id, JS.re("^(fire|water|ice|lightning|earth|nature|plasma|air)_", ""), "")
		var id = (intent.id if JS.t(JS.idx(SpellIcons.SPELL_ICON_DATA, intent.id)) else (plain if JS.t(JS.idx(SpellIcons.SPELL_ICON_DATA, plain)) else ""))
		if JS.t(id):
			icon = SpellIcons.spellIconSVG({"id": id, "element": JS.or_((enemy.get("element") if JS.t(enemy) else enemy), "Neutral")}, 26)
	var name_ = ("Hidden" if hidden else JS.replace(label, JS.re("^[^\\sA-Za-z]+\\s*", ""), ""))
	card.className = "played-card " + ("mine" if JS.t(isPlayer) else "theirs")
	card.innerHTML = ("<div class=\"pc-order\">" + JS.s(order) + "</div><div class=\"pc-emoji\">" + icon + "</div><div class=\"pc-name\">" + name_ + "</div>") + ("<div class=\"pc-dmg\">" + JS.s(JS.idx(dmg, 1)) + ("×2" if JS.t(action.get("castTwice")) else "") + "</div>" if (JS.t(dmg) and JS.num(JS.idx(dmg, 1)) > 0) else ("<div class=\"pc-dmg\">×2</div>" if (JS.t(action.get("castTwice")) and not hidden) else "")) + ("<div class=\"pc-priority\">" + ("↑" if pri > 0 else "↓") + JS.s(abs(pri)) + "</div>" if pri != 0 else "")
	if ((not JS.t(isPlayer) and JS.t(intent)) and not hidden):
		card.onclick = func(): return showEnemyMoveInfo(enemy, intent, name_, hint)
	card.title = ("Tap to take this back. Drag to reorder." if JS.t(isPlayer) else JS.s((enemy.get("name") if JS.t(enemy) else "Enemy")) + ": " + name_ + ("\n" + JS.s(hint) if JS.t(hint) else ""))
	return card

# Tapping an enemy's card opens the same panel as the ℹ button on a spell
func showEnemyMoveInfo(enemy = null, intent = null, name_ = null, hint = null):
	UI.showSpellInfo({
		"id": JS.or_(intent.get("id"), "power_strike"),
		"name": name_,
		"element": JS.or_((enemy.get("element") if JS.t(enemy) else enemy), "Neutral"),
		"isEnemyMove": true,
		"desc": JS.s((enemy.get("name") if JS.t(enemy) else "The enemy")) + " does this when you end your turn." + (" " + JS.s(hint) if JS.t(hint) else ""),
		"effectLines": JS.or_(intent.get("lines"), []),
	})

# While the turn plays out, the same row stays up and marks the action that is happening
func showTurnOrder(flatActions = null):
	var row = document.getElementById("played-card-row")
	if not JS.t(row):
		return
	row.innerHTML = ""
	var _arr1 = JS.iter(flatActions)
	for i in range(len(_arr1)):
		var entry = _arr1[i]
		var isPlayer = entry.get("p").get("id") == "player"
		row.appendChild(turnCard(isPlayer, entry.get("action"), (null if isPlayer else JS.idx(State.combat.get("enemies"), entry.get("p").get("idx"))), i + 1, true))

func stepTurnOrder(idx = null):
	var row = document.getElementById("played-card-row")
	if not JS.t(row):
		return
	var cards = row.querySelectorAll(".played-card")
	var _arr2 = JS.iter(cards)
	for i in range(len(_arr2)):
		var card = _arr2[i]
		card.classList.toggle("now", JS.eq(i, idx))
		card.classList.toggle("past", i < idx)
	if JS.t(JS.idx(cards, idx)):
		row.scrollLeft = max(0, (JS.idx(cards, idx).offsetLeft - (row.clientWidth / 2.0)) + 32)

func resetBattleBanner():
	_bannerFirst = true
	hideBattleBanner()

func hideBattleBanner():
	JS.clearTimeout(_bannerTimer)
	var old = document.getElementById("battle-banner")
	if JS.t(old):
		old.remove()

func battleBanner(title = null, sub = null, kind = null):
	hideBattleBanner()
	var arena = document.getElementById("battle-arena")
	if not JS.t(arena):
		return
	var box = document.createElement("div")
	box.id = "battle-banner"
	box.className = kind
	box.innerHTML = "<div class=\"bb-title\">" + JS.s(title) + "</div>" + ("<div class=\"bb-sub\">" + JS.s(sub) + "</div>" if JS.t(sub) else "")
	arena.appendChild(box)
	_bannerTimer = JS.setTimeout(hideBattleBanner, (950 if JS.eq(kind, "turn") else 1300))

# The first round names the battle. Later rounds say that it is the player's turn.
func battleRoundBanner():
	if (JS.t(State.combat.get("over")) or JS.t(document.getElementById("part-meeting"))):
		_bannerFirst = false
		return
	if JS.t(_bannerFirst):
		battleBanner(JS.or_(State.combat.get("_title"), "Battle"), JS.join(JS.arr(JS.or_(State.combat.get("enemies"), [])).map(func(e = null): return e.get("name")), ", "), "start")
	else:
		battleBanner("Your turn", "", "turn")
	_bannerFirst = false

# ── Portrait ──────────────────────────────────────────────────────────────────
func drawHudPortrait():
	var canvas = document.getElementById("hud-portrait")
	if not JS.t(canvas):
		return
	var ctx = canvas.getContext("2d")
	var rows = Sprites.getPlayerCharSprite()
	var colors = Characters.getWizColorMap()
	ctx.clearRect(0, 0, canvas.width, canvas.height)
	# Hat and face only
	for r in range(22):
		for c in range(20):
			var color = JS.idx(colors, JS.or_(JS.idx(JS.or_(JS.idx(rows, r), ""), c + 3), "."))
			if not JS.t(color):
				continue
			ctx.fillStyle = color
			ctx.fillRect(c * 3, r * 3, 3, 3)

# ── Hand ──────────────────────────────────────────────────────────────────────
# Overlaps the cards just enough for all of them to fit across the screen
func fitHand(cards = null):
	var row = document.getElementById("card-hand-row")
	if (not JS.t(row) or len(cards) < 2):
		return
	row.classList.toggle("many", len(cards) > 5)
	var cardW = JS.or_(JS.idx(cards, 0).get("offsetWidth"), 104)
	var room = (JS.or_(row.get("clientWidth"), window.innerWidth)) - 28
	var loose = (-8 if window.innerWidth < 700 else -14)
	var gap = min(loose, floori((room - cardW) / float((len(cards) - 1))) - cardW)
	var _arr3 = JS.iter(cards)
	for i in range(len(_arr3)):
		var card = _arr3[i]
		if i > 0:
			card.style.marginLeft = JS.s(gap) + "px"
