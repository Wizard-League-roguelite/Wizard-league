# BattleArena — generated from js/rendering/battleArena.js by tools/js2gd.js
extends Node

# ===== battleArena.js =====
# ─── BATTLE ARENA — where a battle stands: a duelling ring in the zone you are walking through ──
# Uses the cells and the colours of zoneArt.js. The scene is painted once for each battle and size,
# then copied; flames, the crowd and what drifts in the air are drawn over it every frame.
# 
# road    a battle on the way: an old ring, worn and half grown over, different every time
# rival   the rival's: standing stones and his violet flags
# trial   a Badge Trial: a stadium with stands, a crowd and the leader's banners
var _arenaCanvas = null
var _arenaKey = ""
var _arenaFires = null
var _arenaCrowd = null
var ARENA_HATS = null

func _boot():
	_arenaFires = []
	_arenaCrowd = []
	ARENA_HATS = ["#c84838", "#3c78c8", "#48a048", "#d8b030", "#9058c8", "#48b0b8", "#c87838", "#b8b8c8"]

func arenaCell(W = null, H = null):
	return (3 if W < 700 else (2 if H < 520 else max(3, min(6, JS.round(H / 180.0)))))

func arenaKind():
	if (JS.some(JS.or_(State.combat.get("enemies"), []), func(e = null): return JS.t(e.get("isGym"))) or JS.t(State.combat.get("_isGauntletBoss"))):
		return "trial"
	return ("rival" if JS.t(State.combat.get("_isRival")) else "road")

func drawBattleArena(ctx = null, W = null, H = null):
	var el = JS.or_(JS.or_(State.currentZoneElement, State.playerElement), "Earth")
	var kind = arenaKind()
	var key = el + "|" + kind + "|" + JS.s(W) + "|" + JS.s(H) + "|" + JS.s(State.battleNumber) + "|" + JS.s(State.currentGymIdx)
	if not JS.eq(key, _arenaKey):
		# A new canvas each time: the copy can lag a frame behind, so the first frame is painted directly
		_arenaCanvas = document.createElement("canvas")
		_arenaCanvas.width = W
		_arenaCanvas.height = H
		_paintArena(_arenaCanvas.getContext("2d"), W, H, el, kind)
		_arenaKey = key
		_paintArena(ctx, W, H, el, kind)
	else:
		ctx.drawImage(_arenaCanvas, 0, 0)
	_drawArenaLife(ctx, W, H, el)

# ── The ring under the fighters ───────────────────────────────────────────────
func _arenaRing(g = null, R = null, look = null, color = null, worn = null, seed_ = null):
	var thick = max(2, JS.round(R.get("ry") * 0.13))
	ZoneArt.zaPatch(g, R.get("x"), (R.get("y") + thick) + 2, JS.round(R.get("rx") * 1.03), R.get("ry") + 2, "rgba(8,4,16,0.32)", 1)
	var row = func(dy = null, ry = null, rx = null): return sqrt(max(0, 1 - pow((dy + 0.5) / float(ry), 2))) * rx
	var dy = -R.get("ry")
	while dy < R.get("ry"):
		var half = row.call(dy, R.get("ry"), R.get("rx"))
		if dy >= 0:
			ZoneArt.zaR(g, JS.idx(look.get("stone"), 2), R.get("x") - half, (R.get("y") + dy) + 1, half * 2, thick)
		dy += 1
	# The side of the step, in blocks
	var a = 0.05
	while a < PI:
		ZoneArt.zaR(g, "rgba(8,4,16,0.4)", R.get("x") + (cos(a) * R.get("rx")), (R.get("y") + (sin(a) * R.get("ry"))) + 1, 1, thick)
		a += 0.075
	var dy_2 = -R.get("ry")
	while dy_2 < R.get("ry"):
		var half = row.call(dy_2, R.get("ry"), R.get("rx"))
		var k = (dy_2 + R.get("ry")) / float((R.get("ry") * 2))
		ZoneArt.zaR(g, ZoneArt.zaMix(JS.idx(look.get("stone"), 1), JS.idx(look.get("stone"), 2), 0.42 - (k * 0.3)), R.get("x") - half, R.get("y") + dy_2, half * 2, 1)
		dy_2 += 1
	# Slabs, in rings that get closer together towards the far side
	var rings = [0.3, 0.52, 0.76, 0.95]
	for i in range(len(rings)):
		var n = JS.round((R.get("rx") * rings[i]) * 5)
		for s in range(ceili(n)):
			var a_2 = ((s / float(n)) * PI) * 2
			ZoneArt.zaR(g, "rgba(10,6,20,0.42)", R.get("x") + ((cos(a_2) * R.get("rx")) * rings[i]), R.get("y") + ((sin(a_2) * R.get("ry")) * rings[i]), 1, 1)
		var cuts = [8, 14, 20, 28][i]
		var from = (JS.idx(rings, i - 1) if JS.t(i) else 0.02)
		for c in range(ceili(cuts)):
			var a_2 = (((c + ((JS.mod(i, 2)) * 0.5)) / float(cuts)) * PI) * 2
			var len_ = max(2, JS.round(((rings[i] - from) * R.get("rx")) * max(abs(cos(a_2)), 0.25)))
			for s in range(ceili(len_)):
				var r = from + (((rings[i] - from) * s) / float(len_))
				ZoneArt.zaR(g, "rgba(10,6,20,0.34)", R.get("x") + ((cos(a_2) * R.get("rx")) * r), R.get("y") + ((sin(a_2) * R.get("ry")) * r), 1, 1)
			# Some slabs are paler, some are gone and the ground shows
			var mid = (from + rings[i]) / 2.0
			var sa = a_2 + (PI / float(cuts))
			var roll = CutsceneKit.csHash((seed_ + (i * 40)) + c)
			var px = R.get("x") + ((cos(sa) * R.get("rx")) * mid)
			var py = R.get("y") + ((sin(sa) * R.get("ry")) * mid)
			var w = ((rings[i] - from) * R.get("rx")) * 0.34
			if roll > 0.72:
				g.globalAlpha = 0.34
				ZoneArt.zaPatch(g, px, py, w, max(2, JS.round(w * 0.2)), JS.idx(look.get("stone"), 0), c)
				g.globalAlpha = 1
			elif (JS.t(worn) and roll < 0.2):
				ZoneArt.zaPatch(g, px, py, w * 0.8, max(2, JS.round(w * 0.19)), JS.idx(look.get("ground"), 2), c)
				ZoneArt.zaPatch(g, px, py, w * 0.6, max(1, JS.round(w * 0.12)), JS.idx(look.get("ground"), 1), c + 2)
	# The rim catches the light on the far side
	var a_2 = PI
	while a_2 < (PI * 2):
		ZoneArt.zaR(g, JS.idx(look.get("stone"), 0), R.get("x") + (cos(a_2) * R.get("rx")), R.get("y") + (sin(a_2) * R.get("ry")), 1, 1)
		a_2 += 0.6 / float(R.get("rx"))
	var a_3 = 0
	while a_3 < PI:
		if (not JS.t(worn) or CutsceneKit.csHash(floori(a_3 * 14) + seed_) > 0.22):
			ZoneArt.zaR(g, JS.idx(look.get("stone"), 0), R.get("x") + (cos(a_3) * R.get("rx")), R.get("y") + (sin(a_3) * R.get("ry")), 1, 1)
		a_3 += 0.6 / float(R.get("rx"))
	# The mark in the middle: a circle and a star in the zone's colour
	var inlay = func(r = null, a_4 = null): return ZoneArt.zaR(g, color, R.get("x") + ((cos(a_4) * R.get("rx")) * r), R.get("y") + ((sin(a_4) * R.get("ry")) * r), (1 if JS.t(worn) else 2), 1)
	g.globalAlpha = (0.6 if JS.t(worn) else 0.95)
	var a_4 = 0
	while a_4 < (PI * 2):
		if (not JS.t(worn) or CutsceneKit.csHash(floori(a_4 * 9) + seed_) > 0.3):
			inlay.call(0.64, a_4)
		a_4 += 1 / float((R.get("rx") * 0.64))
	var pts = []
	for i in range(8):
		pts.append({"x": cos(((i + 0.5) * PI) / 4.0) * 0.62, "y": sin(((i + 0.5) * PI) / 4.0) * 0.62})
	g.globalAlpha = (0.36 if JS.t(worn) else 0.8)
	for i in range(8):
		var p = pts[i]
		var q = JS.idx(pts, JS.mod(i + 3, 8))
		var n = JS.round(R.get("rx") * 1.15)
		for s in range(ceili(n)):
			if (not JS.t(worn) or CutsceneKit.csHash((floori(s / 7.0) + (i * 20)) + seed_) > 0.34):
				ZoneArt.zaR(g, color, R.get("x") + ((p.get("x") + (((q.get("x") - p.get("x")) * s) / float(n))) * R.get("rx")), R.get("y") + ((p.get("y") + (((q.get("y") - p.get("y")) * s) / float(n))) * R.get("ry")), 1, 1)
	g.globalAlpha = 1

# ── The stands of a Badge Trial ───────────────────────────────────────────────
func _arenaStands(g = null, W = null, hz = null, s = null, look = null, color = null, seed_ = null):
	var n = func(v = null): return max(1, JS.round(v * s))
	var rows = 3
	var rh = n.call(7)
	var base = hz + n.call(3)
	var top = (base - n.call(11)) - (rows * rh)
	# The arcade along the top
	ZoneArt.zaBricks(g, 0, top - n.call(13), W, n.call(13), look.get("stone"), seed_)
	ZoneArt.zaR(g, JS.idx(look.get("stone"), 0), 0, top - n.call(14), W, n.call(1.4))
	var x = n.call(6)
	while x < W:
		var r = 0
		while r < n.call(10):
			var k = max(0, ((r / float(n.call(10))) - 0.5) * 2)
			var half = n.call(5) * sqrt(1 - (k * k))
			ZoneArt.zaR(g, ZoneArt.zaMix(JS.idx(look.get("sky"), 1), JS.idx(look.get("sky"), 2), 0.3), (x + n.call(4)) - half, (top - 1) - r, half * 2, 1)
			r += 1
		x += n.call(17)
	var x_2 = 0
	while x_2 < W:
		ZoneArt.zaR(g, JS.idx(look.get("stone"), 1), x_2, top - n.call(16.5), n.call(4), n.call(3))
		x_2 += n.call(8)
	# Rows of seats, and who sits in them
	for r in range(ceili(rows)):
		var y = top + (r * rh)
		ZoneArt.zaR(g, ZoneArt.zaMix(JS.idx(look.get("stone"), 2), "#0c0814", 0.5 - (r * 0.11)), 0, y, W, rh)
		ZoneArt.zaR(g, JS.idx(look.get("stone"), 2), 0, (y + rh) - n.call(1.4), W, n.call(1.4))
		var x_3 = (JS.mod(r, 2)) * n.call(3)
		while x_3 < W:
			if CutsceneKit.csHash((seed_ + (x_3 * 3)) + (r * 91)) > 0.26:
				var beat = (seed_ + (x_3 * 7)) + (r * 13)
				var hat = JS.idx(ARENA_HATS, floori(CutsceneKit.csHash(beat) * 8))
				var shade = 0.42 - (r * 0.12)
				_arenaCrowd.append({
					"x": x_3 + (CutsceneKit.csHash(x_3 + r) * 2),
					"y": (y + rh) - n.call(1.4),
					"beat": beat,
					"robe": ZoneArt.zaMix(hat, "#140c1c", shade + 0.25),
					"hat": ZoneArt.zaMix(hat, "#140c1c", shade),
					"face": ZoneArt.zaMix("#e4b088", "#140c1c", shade),
				})
			x_3 += n.call(6)
	# The wall round the floor, with the leader's banners
	ZoneArt.zaBricks(g, 0, base - n.call(11), W, n.call(13), look.get("stone"), seed_ + 4)
	ZoneArt.zaR(g, JS.idx(look.get("stone"), 0), 0, base - n.call(11), W, n.call(1.6))
	var x_3 = n.call(13)
	while x_3 < W:
		ZoneArt.zaBanner(g, x_3, base - n.call(10), n.call(7), n.call(12), color)
		x_3 += n.call(34)

func _drawSpectator(g = null, c = null, s = null, t = null):
	var n = func(v = null): return max(1, JS.round(v * s))
	var y = c.get("y") - (1 if sin((t * (2.4 + (CutsceneKit.csFrac(c.get("beat") * 0.37) * 2))) + c.get("beat")) > 0.72 else 0)
	ZoneArt.zaR(g, c.get("robe"), c.get("x"), y - n.call(2), n.call(4), n.call(2))
	ZoneArt.zaR(g, c.get("face"), c.get("x") + n.call(1), y - n.call(3.4), n.call(2), n.call(1.6))
	ZoneArt.zaR(g, c.get("hat"), c.get("x"), y - n.call(4), n.call(4), 1)
	ZoneArt.zaR(g, c.get("hat"), c.get("x") + n.call(1), y - n.call(6), n.call(2), n.call(2))

# A stone that stands on its own at the edge of the rival's ring
func _arenaMonolith(g = null, x = null, y = null, s = null, look = null, seed_ = null):
	var h = JS.round((19 + (CutsceneKit.csHash(seed_) * 8)) * s)
	var w = JS.round(8 * s)
	ZoneArt.zaShade(g, x + (2 * s), y, 8 * s)
	for r in range(ceili(h)):
		var half = ((w / 2.0) * (0.7 if r > (h - (4 * s)) else 1)) + ((CutsceneKit.csHash(seed_ + floori(r / 3.0)) - 0.5) * s)
		ZoneArt.zaR(g, JS.idx(look.get("stone"), 1), x - half, y - r, half * 2, 1)
		ZoneArt.zaR(g, JS.idx(look.get("stone"), 0), x - half, y - r, half * 0.6, 1)
		ZoneArt.zaR(g, JS.idx(look.get("stone"), 2), x + (half * 0.4), y - r, half * 0.6, 1)
	for k in JS.iter([0.34, 0.5, 0.66]):
		ZoneArt.zaR(g, "#b07cff", x - s, y - (h * k), 2 * s, max(1, s))

# ── The whole scene ───────────────────────────────────────────────────────────
func _paintArena(ctx = null, W = null, H = null, el = null, kind = null):
	var u = arenaCell(W, H)
	var look = ZoneArt.zoneLook(el)
	var CW = ceili(W / float(u))
	var CH = ceili(H / float(u))
	var upright = (W < 700 and H > W)
	var low = (not upright and H < 520)
	var s = (0.95 if upright else (0.9 if low else 1.15))
	var seed_ = (11 + (State.battleNumber * 7)) + (State.currentGymIdx * 31)
	var hz = JS.round(CH * Sprites._horizonFrac())
	var flip = (JS.mod(State.battleNumber, 2)) == 0
	Sprites._fitBattle(W, H, len(JS.or_(State.combat.get("enemies"), [])))
	var back = Sprites._enemyFeet / float(u)
	var front = Sprites._playerFeet / float(u)
	# Wide enough for both sides to stand on
	var R = {
		"x": JS.round(CW * 0.49),
		"y": JS.round(((back + front) / 2.0) + (1 if upright else 2)),
		"rx": JS.round(CW * (0.6 if upright else 0.46)),
		"ry": JS.round(((front - back) / 2.0) + (9 if low else 13)),
	}
	var color = (JS.or_((JS.or_(Encounters.currentGymDef(), {})).get("color"), look.get("accent")) if JS.eq(kind, "trial") else ("#b07cff" if JS.eq(kind, "rival") else look.get("accent")))
	_arenaFires = []
	_arenaCrowd = []
	ctx.save()
	ctx.scale(u, u)
	var g = ctx
	ZoneArt.zaBackdrop(g, el, CW, hz, (0.8 if flip else 0.22), s * (0.95 if upright else 0.92), seed_)
	# The ground, darker and coarser as it comes closer
	var top = (ZoneArt.zaMix(JS.idx(look.get("liquid"), 1), JS.idx(look.get("liquid"), 2), 0.4) if JS.t(look.get("isles")) else JS.idx(look.get("far"), 1))
	var y = hz
	while y < CH:
		var k = (y - hz) / float((CH - hz))
		ZoneArt.zaR(g, (ZoneArt.zaMix(top, JS.idx(look.get("ground"), 1), k / 0.1) if k < 0.1 else ZoneArt.zaMix(JS.idx(look.get("ground"), 1), JS.idx(look.get("ground"), 2), (k - 0.1) * 0.9)), 0, y, CW, 2)
		y += 2
	for i in range(ceili(CW * 0.5)):
		var k = CutsceneKit.csHash((i * 1.9) + seed_)
		var y_2 = (hz + 5) + ((k * k) * (CH - hz))
		var near = 0.3 + ((k * k) * 1.2)
		g.globalAlpha = 0.36
		ZoneArt.zaPatch(g, CutsceneKit.csHash(i + seed_) * CW, y_2, (8 + (CutsceneKit.csHash(i + 4) * 20)) * near, max(1, JS.round((2 + (CutsceneKit.csHash(i + 7) * 3)) * near)), (JS.idx(look.get("ground"), 0) if CutsceneKit.csHash(i + 2) > 0.5 else JS.idx(look.get("ground"), 2)), i)
	g.globalAlpha = 1
	if JS.eq(kind, "trial"):
		_arenaStands(g, CW, hz, s, look, color, seed_)
	else:
		# The edge of the woods, right behind the ring
		for i in range(ceili(CW / 9.0)):
			var x = (i + CutsceneKit.csHash(i + seed_)) * 9
			var side = abs((x / float(CW)) - 0.5) * 2
			if CutsceneKit.csHash((i * 3) + seed_) < (0.3 + (side * 0.5)):
				ZoneArt.zaProp(g, JS.idx(look.get("trees"), floori(CutsceneKit.csHash((i + seed_) + 3) * 3)), JS.round(x), (hz + 3) + JS.round(CutsceneKit.csHash(i + 8) * 5), s * (0.7 + (side * 0.4)), look, seed_ + (i * 5))
	_arenaRing(g, R, look, color, JS.eq(kind, "road"), seed_)
	# What stands round the ring, from the back to the front
	var things = []
	var _fn1 = func(x = null, y_2 = null, size = null, what = null):
		things.append({"x": JS.round(x), "y": JS.round(y_2), "s": size, "what": what})
	var add = _fn1
	var edge = func(a = null): return {"x": R.get("x") + ((cos(a) * R.get("rx")) * 1.07), "y": R.get("y") + ((sin(a) * R.get("ry")) * 1.1)}
	if JS.eq(kind, "trial"):
		var _arr2 = JS.iter(JS.concat([-2.62, -0.52], [([] if upright else [-2.95, -0.19])]))
		for i in range(len(_arr2)):
			var a = _arr2[i]
			var p = edge.call(a)
			add.call(CutsceneKit.csClamp(p.get("x"), 7, CW - 7), p.get("y"), s * (1.2 if i < 2 else 1.6), "fire")
	elif JS.eq(kind, "rival"):
		for a in JS.iter([-2.7, -2.25, -1.75, -1.3, -0.85, -0.4]):
			var p = edge.call(a)
			add.call(CutsceneKit.csClamp(p.get("x"), 6, CW - 6), p.get("y"), s, "stone")
		for a in JS.iter([-2.95, -0.18]):
			var p = edge.call(a)
			add.call(CutsceneKit.csClamp(p.get("x"), 9, CW - 12), p.get("y"), s, "flag")
	else:
		var _arr3 = JS.iter([-2.6, -0.55])
		for i in range(len(_arr3)):
			var a = _arr3[i]
			var p = edge.call(a)
			if CutsceneKit.csHash(seed_ + i) > 0.25:
				add.call(CutsceneKit.csClamp(p.get("x"), 7, CW - 7), p.get("y"), s * 1.1, "fire")
		if CutsceneKit.csHash(seed_ + 6) > 0.5:
			var p = edge.call((-1.95) + (CutsceneKit.csHash(seed_) * 0.8))
			add.call(p.get("x"), p.get("y"), s * 0.8, "pillar")
	for i in range(16):
		var left = (JS.mod(i, 2)) == 0
		var k = CutsceneKit.csHash(seed_ + (i * 9))
		var y_2 = (hz + 12) + (k * ((CH * 0.86) - hz))
		var near = 0.9 + (((y_2 - hz) / float((CH - hz))) * 1.1)
		var x = ((CutsceneKit.csHash(seed_ + (i * 4)) * CW) * 0.13 if left else CW - ((CutsceneKit.csHash(seed_ + (i * 4)) * CW) * 0.13))
		var out = (pow((x - R.get("x")) / float((R.get("rx") + (8 * near))), 2) + pow((y_2 - R.get("y")) / float((R.get("ry") + 5)), 2)) > 1
		if out:
			add.call(x, y_2, s * near, ("rock" if JS.eq(kind, "trial") else JS.idx(look.get("trees"), floori(CutsceneKit.csHash(seed_ + (i * 6)) * 3))))
	JS.sort(things, func(a = null, b = null): return a.get("y") - b.get("y"))
	var _arr4 = JS.iter(things)
	for i in range(len(_arr4)):
		var o = _arr4[i]
		if JS.eq(o.get("what"), "fire"):
			ZoneArt.zaBrazier(g, o.get("x"), o.get("y"), o.get("s"), look)
			_arenaFires.append({"x": o.get("x"), "y": o.get("y") - (10 * o.get("s")), "s": o.get("s")})
		elif JS.eq(o.get("what"), "stone"):
			_arenaMonolith(g, o.get("x"), o.get("y"), o.get("s"), look, seed_ + i)
		elif JS.eq(o.get("what"), "pillar"):
			ZoneArt.zaShade(g, o.get("x") + 2, o.get("y"), 8)
			ZoneArt.zaBricks(g, o.get("x") - 4, o.get("y") - 14, 8, 14, look.get("stone"), seed_)
			ZoneArt.zaR(g, JS.idx(look.get("stone"), 0), o.get("x") - 5, o.get("y") - 1, 10, 1)
			ZoneArt.zaLump(g, o.get("x") + 11, o.get("y") - 1, 5, 3, look.get("stone"), seed_)
		elif JS.eq(o.get("what"), "flag"):
			ZoneArt.zaR(g, "#4c3020", o.get("x") - 1, o.get("y") - (30 * o.get("s")), 2, 30 * o.get("s"))
			ZoneArt.zaBanner(g, o.get("x") + 1, o.get("y") - (29 * o.get("s")), 9 * o.get("s"), 17 * o.get("s"), "#8c5ce0")
		else:
			ZoneArt.zaProp(g, o.get("what"), o.get("x"), o.get("y"), o.get("s"), look, seed_ + (i * 3))
	for i in range(ceili(CW / 7.0)):
		var x = CutsceneKit.csHash(seed_ + (i * 2.7)) * CW
		var k = CutsceneKit.csHash(seed_ + (i * 5.3))
		var y_2 = (hz + 8) + (k * ((CH - hz) - 8))
		if (pow((x - R.get("x")) / float((R.get("rx") + 3)), 2) + pow((y_2 - R.get("y")) / float((R.get("ry") + 3)), 2)) > 1:
			ZoneArt.zaCover(g, JS.round(x), JS.round(y_2), 1 + k, look, i + seed_)
	ctx.restore()

# ── What moves ────────────────────────────────────────────────────────────────
func _drawArenaLife(ctx = null, W = null, H = null, el = null):
	var u = arenaCell(W, H)
	var t = JS.now() / 1000.0
	ctx.save()
	ctx.scale(u, u)
	var s = (0.95 if (W < 700 and H > W) else (0.9 if H < 520 else 1.15))
	for c in JS.iter(_arenaCrowd):
		_drawSpectator(ctx, c, s, t)
	var _arr5 = JS.iter(_arenaFires)
	for i in range(len(_arr5)):
		var f = _arr5[i]
		var r = JS.round((15 + sin((t * 7) + (i * 2))) * f.get("s"))
		ZoneArt.zaPatch(ctx, JS.round(f.get("x")), JS.round(f.get("y")), r, JS.round(r * 0.8), "rgba(255,150,60,0.07)", 0)
		ZoneArt.zaPatch(ctx, JS.round(f.get("x")), JS.round(f.get("y")), JS.round(r * 0.55), JS.round(r * 0.5), "rgba(255,180,80,0.12)", 0)
		ZoneArt.zaFlame(ctx, f.get("x"), f.get("y"), f.get("s"), t, i)
	ctx.restore()
	# Far lightning, now and then
	if JS.eq(el, "Lightning"):
		var beat = CutsceneKit.csFrac(t / 6.5)
		if (beat < 0.03 or (beat > 0.05 and beat < 0.065)):
			ctx.fillStyle = "rgba(200,210,255,0.16)"
			ctx.fillRect(0, 0, W, JS.round(H * Sprites._horizonFrac()))
	ZoneArt.drawZoneAir(ctx, el, W, H, 0, u, t, (16 if W < 700 else 30))
