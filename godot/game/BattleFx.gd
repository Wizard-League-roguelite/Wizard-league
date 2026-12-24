# BattleFx — generated from js/rendering/battleFx.js by tools/js2gd.js
extends Node

var FX_STATUS = null
var _fxPops = null
var _fxSeen = null
# last known state of each enemy
var _fxMe = null
# last known state of the player
var _fxLunge = null

func _boot():
	# ===== battleFx.js =====
	# ─── BATTLE EFFECTS — numbers that pop up, steps and flinches, target marker, light ──
	# Everything here only reads the battle. It compares each fighter with the frame before, so any
	# change to HP, Armor or a status shows up, whatever caused it.
	FX_STATUS = [
		["burnStacks", "Burn", "#ff8a3c"],
		["frostStacks", "Frost", "#9fe4ff"],
		["rootStacks", "Root", "#7ddc5a"],
		["shockStacks", "Shock", "#ffe04a"],
		["foamStacks", "Foam", "#7ab8ff"],
		["stoneStacks", "Stone", "#d2ac6c"],
		["momentumStacks", "Momentum", "#c4f0f4"],
	]
	_fxPops = []
	# numbers in the air
	_fxSeen = []

# who is stepping forward to act
func battleFxReset():
	_fxPops = []
	_fxSeen = []
	_fxMe = null
	_fxLunge = null
	BattleHud.resetBattleBanner()

# ── Steps and flinches ────────────────────────────────────────────────────────
func battleFxLunge(side = null, idx = null):
	_fxLunge = {"side": side, "idx": idx, "at": JS.now()}

# How far to draw this fighter from where they stand
func battleFxShift(side = null, idx = null):
	var now = JS.now()
	var away = (-1 if JS.eq(side, "player") else 1)
	var dx = 0
	if ((JS.t(_fxLunge) and JS.eq(_fxLunge.get("side"), side)) and JS.eq(_fxLunge.get("idx"), idx)):
		var k = (now - _fxLunge.get("at")) / 300.0
		if k < 1:
			dx -= (away * sin(k * PI)) * 26
	var seen = (_fxMe if JS.eq(side, "player") else JS.idx(_fxSeen, idx))
	if JS.t(seen):
		var k = (now - seen.get("hitAt")) / 280.0
		if k < 1:
			dx += ((away * (1 - k)) * 12) + ((sin(k * 30) * 4) * (1 - k))
	return JS.round(dx)

# A beaten enemy fades away
func battleFxGhost(idx = null):
	var seen = JS.idx(_fxSeen, idx)
	if (not JS.t(seen) or not JS.t(seen.get("deadAt"))):
		return (1 if JS.t(seen) else 0)
	return max(0, 1 - ((JS.now() - seen.get("deadAt")) / 600.0))

# ── HP bars: a pale strip shows what was just lost, then drains ───────────────
# idx -1 is the player
func battleFxTrail(idx = null, pct = null):
	var seen = (_fxMe if idx < 0 else JS.idx(_fxSeen, idx))
	return (JS.toFixed(max(seen.get("trail"), pct), 1) if JS.t(seen) else pct)

func _fxDrain(seen = null, pct = null, elId = null, now = null):
	if seen.get("trail") <= pct:
		seen.trail = pct
		return
	if (now - seen.get("hitAt")) < 380:
		return
	seen.trail = max(pct, seen.get("trail") - 1.4)
	var el = document.getElementById(elId)
	if JS.t(el):
		el.style.width = JS.toFixed(seen.get("trail"), 1) + "%"

# ── Numbers ───────────────────────────────────────────────────────────────────
func _fxPop(side = null, idx = null, text = null, color = null, size = null):
	var at = [null]
	var now = JS.now()
	# Wait for the one before it, so that several do not cover each other
	at[0] = now
	for p in JS.iter(_fxPops):
		if ((JS.eq(p.get("side"), side) and JS.eq(p.get("idx"), idx)) and (p.get("at") + 300) > at[0]):
			at[0] = p.get("at") + 300
	_fxPops.append({"side": side, "idx": idx, "text": text, "color": color, "size": size, "at": at[0]})

func _fxLook(side = null, idx = null, seen = null, hp = null, maxHP = null, st = null, now = null):
	var lost = seen.get("hp") - hp
	if lost > 0:
		var share = lost / float(max(1, maxHP))
		_fxPop(side, idx, "-" + JS.s(JS.round(lost)), ("#ff5a48" if JS.eq(side, "player") else "#fff0c0"), (44 if share > 0.25 else (34 if share > 0.1 else 26)))
		seen.hitAt = now
	elif lost < 0:
		_fxPop(side, idx, "+" + JS.s(JS.round(-lost)), "#6fe070", 28)
	seen.hp = hp
	var block = JS.round(JS.or_(st.get("block"), 0))
	if block > seen.get("block"):
		_fxPop(side, idx, "+" + JS.s(block - seen.get("block")) + " Armor", "#8cc8ff", 20)
	seen.block = block
	var _arr1 = JS.iter(FX_STATUS)
	for i in range(len(_arr1)):
		var s = _arr1[i]
		var v = floori(JS.or_(JS.idx(st, JS.idx(s, 0)), 0))
		if v > JS.un(JS.idx(seen.get("stacks"), i)):
			_fxPop(side, idx, "+" + JS.s(v - JS.un(JS.idx(seen.get("stacks"), i))) + " " + JS.s(JS.idx(s, 1)), JS.idx(s, 2), 18)
		seen.get("stacks")[i] = v

func _fxStart(hp = null, maxHP = null, st = null):
	return {
		"hp": hp,
		"trail": max(0, (hp / float(max(1, maxHP))) * 100),
		"hitAt": -9999,
		"deadAt": 0,
		"block": JS.round(JS.or_(st.get("block"), 0)),
		"stacks": JS.arr(FX_STATUS).map(func(s = null): return floori(JS.or_(JS.idx(st, JS.idx(s, 0)), 0))),
	}

func battleFxTick(ctx = null, W = null, H = null):
	var now = JS.now()
	var max_ = Helpers.maxHPFor("player")
	if not JS.t(_fxMe):
		_fxMe = _fxStart(State.player.get("hp"), max_, State.status.get("player"))
	_fxLook("player", 0, _fxMe, State.player.get("hp"), max_, State.status.get("player"), now)
	_fxDrain(_fxMe, max(0, (State.player.get("hp") / float(max_)) * 100), "player-hud-hp-trail", now)
	var foes = JS.or_(State.combat.get("enemies"), [])
	var _arr2 = JS.iter(foes)
	for i in range(len(_arr2)):
		var e = _arr2[i]
		while len(_fxSeen) <= i:
			var late = JS.idx(foes, len(_fxSeen))
			_fxSeen.append(_fxStart(late.get("hp"), late.get("enemyMaxHP"), late.get("status")))
		var seen = JS.idx(_fxSeen, i)
		_fxLook("enemy", i, seen, e.get("hp"), e.get("enemyMaxHP"), e.get("status"), now)
		if (not JS.t(e.get("alive")) and not JS.t(seen.get("deadAt"))):
			seen.deadAt = now
		if JS.t(e.get("alive")):
			_fxDrain(seen, max(0, (e.get("hp") / float(e.get("enemyMaxHP"))) * 100), "foe-trail-" + JS.s(i), now)
	if JS.t(State.status.get("player").get("barrier")):
		_fxBarrier(ctx, Sprites.playerSpritePos(W, H))
	var _arr3 = JS.iter(foes)
	for i in range(len(_arr3)):
		var e = _arr3[i]
		if (JS.t(e.get("alive")) and JS.t(e.get("status").get("barrier"))):
			_fxBarrier(ctx, Sprites.enemySpritePos(i, foes, W, H))
	ctx.save()
	ctx.textAlign = "center"
	ctx.lineJoin = "round"
	for p in JS.iter(_fxPops):
		var k = (now - p.get("at")) / 1100.0
		if ((k < 0 or k >= 1) or (JS.eq(p.get("side"), "enemy") and not JS.t(JS.idx(foes, p.get("idx"))))):
			continue
		var r = (Sprites.playerSpritePos(W, H) if JS.eq(p.get("side"), "player") else Sprites.enemySpritePos(p.get("idx"), foes, W, H))
		var grow = (0.6 + ((k / 0.12) * 0.6) if k < 0.12 else (1.2 - ((k - 0.12) * 2) if k < 0.22 else 1))
		var size = JS.round((p.size * 0.8 if W < 700 else p.size) * grow)
		var x = r.get("x") + (r.get("w") / 2.0)
		var y = (r.get("y") + (r.get("h") * 0.45)) - (k * (96 if W < 700 else 130))
		ctx.globalAlpha = ((1 - k) / 0.3 if k > 0.7 else 1)
		ctx.font = "bold " + JS.s(size) + "px 'Cinzel', serif"
		ctx.lineWidth = max(3, size / 6.0)
		ctx.strokeStyle = "#120806"
		ctx.strokeText(p.get("text"), x, y)
		ctx.fillStyle = p.get("color")
		ctx.fillText(p.get("text"), x, y)
	ctx.restore()
	_fxPops = JS.arr(_fxPops).filter(func(p = null): return (now - p.get("at")) < 1100)

# ── Barrier: a six-sided pane in front of the wizard ──────────────────────────
func _fxBarrier(ctx = null, r = null):
	var x = r.get("x") + (r.get("w") / 2.0)
	var y = r.get("y") + (r.get("h") / 2.0)
	var w = r.get("w") * 0.72
	var h = r.get("h") * 0.62
	ctx.save()
	ctx.beginPath()
	ctx.moveTo(x, y - h)
	ctx.lineTo(x + w, y - (h / 2.0))
	ctx.lineTo(x + w, y + (h / 2.0))
	ctx.lineTo(x, y + h)
	ctx.lineTo(x - w, y + (h / 2.0))
	ctx.lineTo(x - w, y - (h / 2.0))
	ctx.closePath()
	ctx.fillStyle = "rgba(120,190,255,0.16)"
	ctx.strokeStyle = "rgba(170,220,255,0.85)"
	ctx.lineWidth = 3
	ctx.fill()
	ctx.stroke()
	ctx.restore()

# ── Target marker ─────────────────────────────────────────────────────────────
func battleFxTarget(ctx = null, x = null, top = null):
	var y = (top - 10) + JS.round(sin(JS.now() * 0.006) * 3)
	ctx.save()
	ctx.beginPath()
	ctx.moveTo(x - 11, y - 12)
	ctx.lineTo(x + 11, y - 12)
	ctx.lineTo(x, y + 2)
	ctx.closePath()
	ctx.fillStyle = "#ffd070"
	ctx.strokeStyle = "#2a1206"
	ctx.lineWidth = 3
	ctx.stroke()
	ctx.fill()
	ctx.restore()

# ── Light: a pool under each fighter, darkness at the edges ───────────────────
func _fxPool(ctx = null, x = null, y = null, rx = null, color = null):
	var rgb = JS.join(JS.arr(JS.match_(JS.slice(color, 1), JS.re("..", "g"))).map(func(h = null): return JS.parseInt(h, 16)), ",")
	ctx.save()
	ctx.translate(x, y)
	ctx.scale(1, 0.26)
	var g = ctx.createRadialGradient(0, 0, 0, 0, 0, rx)
	g.addColorStop(0, "rgba(" + rgb + ",0.42)")
	g.addColorStop(0.55, "rgba(" + rgb + ",0.18)")
	g.addColorStop(1, "rgba(" + rgb + ",0)")
	ctx.fillStyle = g
	ctx.beginPath()
	ctx.arc(0, 0, rx, 0, PI * 2)
	ctx.fill()
	ctx.restore()

func battleFxGround(ctx = null, W = null, H = null):
	var side = ctx.createLinearGradient(0, 0, W, 0)
	side.addColorStop(0, "rgba(4,2,10,0.34)")
	side.addColorStop(0.18, "rgba(4,2,10,0)")
	side.addColorStop(0.82, "rgba(4,2,10,0)")
	side.addColorStop(1, "rgba(4,2,10,0.34)")
	ctx.fillStyle = side
	ctx.fillRect(0, 0, W, H)
	var down = ctx.createLinearGradient(0, H * 0.6, 0, H)
	down.addColorStop(0, "rgba(4,2,10,0)")
	down.addColorStop(1, "rgba(4,2,10,0.62)")
	ctx.fillStyle = down
	ctx.fillRect(0, JS.round(H * 0.6), W, H)
	var pp = Sprites.playerSpritePos(W, H)
	_fxPool(ctx, pp.get("x") + (pp.get("w") / 2.0), pp.get("y") + pp.get("h"), pp.get("w") * 1.05, "#ffd890")
	var _arr4 = JS.iter(JS.or_(State.combat.get("enemies"), []))
	for i in range(len(_arr4)):
		var e = _arr4[i]
		if not JS.t(e.get("alive")):
			continue
		var ep = Sprites.enemySpritePos(i, State.combat.get("enemies"), W, H)
		_fxPool(ctx, ep.get("x") + (ep.get("w") / 2.0), ep.get("y") + ep.get("h"), ep.get("w") * 0.95, ("#ffb84a" if JS.eq(i, State.combat.get("targetIdx")) else "#c8b8e8"))
