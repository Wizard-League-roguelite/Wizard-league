# ZoneLand — generated from js/rendering/zoneLand.js by tools/js2gd.js
extends Node

var LAND_LEDGES = null

func _boot():
	# ===== zoneLand.js =====
	# ─── ZONE LAND — the ground of the zone map: hills, rivers or islands, roads, and the leader's hall ──
	# Uses the cells and the colours of zoneArt.js.
	LAND_LEDGES = [3.5, 6.5, 9.5, 12.4]

# the land steps up after these stops
func mapCell(W = null):
	return (2 if W < 700 else 3)

# Smooth random hills between 0 and 1, for where the woods and the bare ground are
func _landNoise(x = null, y = null, seed_ = null):
	var i = floori(x)
	var j = floori(y)
	var fx = x - i
	var fy = y - j
	var at = func(a = null, b = null): return CutsceneKit.csHash(((a * 7.3) + (b * 31.1)) + seed_)
	var sx = (fx * fx) * (3 - (2 * fx))
	var sy = (fy * fy) * (3 - (2 * fy))
	var top = (at.call(i, j) * (1 - sx)) + (at.call(i + 1, j) * sx)
	var low = (at.call(i, j + 1) * (1 - sx)) + (at.call(i + 1, j + 1) * sx)
	return (top * (1 - sy)) + (low * sy)

func _riverX(y = null, L = null):
	var k = CutsceneKit.csClamp((y - L.get("hz")) / float((L.get("H") - L.get("hz"))), 0, 1)
	var wind = (0.5 + (0.33 * sin((k * 9.5) + JS.un(L.get("seed"))))) + (0.05 * sin(k * 31))
	return L.get("W") * CutsceneKit.csLerp(0.2, wind, min(1, k * 9))

# half: half its width on this row, more where it runs across the slope
func _landRiver(y = null, L = null):
	var k = CutsceneKit.csClamp((y - L.get("hz")) / float((L.get("H") - L.get("hz"))), 0, 1)
	var lean = (_riverX(y + 2, L) - _riverX(y - 2, L)) / 4.0
	return {
		"x": _riverX(y, L),
		"half": ((1.5 + ((min(1, k * 5) * L.get("W")) * 0.01)) + (sin(k * 40) * 0.6)) * min(3, sqrt(1 + (lean * lean))),
	}

func _inRiver(x = null, y = null, L = null, room = null):
	var r = _landRiver(y, L)
	return abs(x - r.get("x")) < (r.get("half") + room)

func _ledgeAt(i = null, x = null, L = null):
	var y = (JS.callm(L, "tierY", [JS.idx(LAND_LEDGES, i)]) + (sin(((x * 0.035) + (i * 2)) + JS.un(L.get("seed"))) * 5)) + (sin((x * 0.11) + i) * 1.6)
	return {
		"y": JS.round(y),
		"h": JS.round(CutsceneKit.csClamp((_landNoise(x / 34.0, i * 5.5, L.get("seed")) * 2.2) - 0.5, 0, 1) * 8),
	}

func _onLedge(x = null, y = null, L = null):
	var _fn1 = func(t = null, i = null):
		var e = _ledgeAt(i, x, L)
		return ((e.get("h") > 0 and y > (e.get("y") - 2)) and y < ((e.get("y") + e.get("h")) + 5))
	return JS.some(LAND_LEDGES, _fn1)

func _landIsle(p = null, L = null):
	return {
		"x": p.get("x"),
		"y": p.get("y") + 6,
		"rx": (23 if L.get("W") < 260 else 31) + (CutsceneKit.csHash(p.get("x")) * 6),
		"ry": 14 + (CutsceneKit.csHash(p.get("y")) * 3),
	}

# ── Solid ground, with steps in it and a river through it ─────────────────────
func _drawFirmLand(g = null, L = null):
	var look = L.get("look")
	var W = L.get("W")
	var H = L.get("H")
	var hz = L.get("hz")
	var y = hz
	while y < H:
		var k = (y - hz) / float((H - hz))
		ZoneArt.zaR(g, (ZoneArt.zaMix(JS.idx(look.get("far"), 1), JS.idx(look.get("ground"), 1), k / 0.12) if k < 0.12 else ZoneArt.zaMix(JS.idx(look.get("ground"), 1), JS.idx(look.get("ground"), 2), (k - 0.12) * 0.55)), 0, y, W, 3)
		y += 3
	for i in range(ceili((W * H) / 2600.0)):
		var x = CutsceneKit.csHash(i + JS.un(L.get("seed"))) * W
		var y_2 = (hz + 12) + (CutsceneKit.csHash((i * 2.1) + JS.un(L.get("seed"))) * ((H - hz) - 12))
		var light = CutsceneKit.csHash(i + 70) > 0.5
		g.globalAlpha = 0.34
		ZoneArt.zaPatch(g, x, y_2, 10 + (CutsceneKit.csHash(i + 9) * 22), 3 + JS.round(CutsceneKit.csHash(i + 5) * 6), (JS.idx(look.get("ground"), 0) if light else JS.idx(look.get("ground"), 2)), i)
	g.globalAlpha = 1
	for i in range(len(LAND_LEDGES)):
		for x in range(ceili(W)):
			var e = _ledgeAt(i, x, L)
			if e.get("h") < 1:
				continue
			var crack = CutsceneKit.csHash(floori(x / 3.0) + (i * 50))
			ZoneArt.zaR(g, JS.idx(look.get("ground"), 0), x, e.get("y") - 2, 1, 2)
			ZoneArt.zaR(g, JS.idx(look.get("cliff"), 1), x, e.get("y"), 1, e.get("h"))
			ZoneArt.zaR(g, JS.idx(look.get("cliff"), 0), x, e.get("y"), 1, (ceili(e.get("h") * 0.7) if crack > 0.6 else 1))
			if crack < 0.22:
				ZoneArt.zaR(g, JS.idx(look.get("cliff"), 2), x, e.get("y"), 1, e.get("h"))
			ZoneArt.zaR(g, JS.idx(look.get("cliff"), 2), x, (e.get("y") + e.get("h")) - 1, 1, 1)
			ZoneArt.zaR(g, "rgba(8,4,16,0.26)", x, e.get("y") + e.get("h"), 1, 3)
	var y_2 = hz + 1
	while y_2 < H:
		var r = _landRiver(y_2, L)
		var l = JS.round(r.get("x") - r.get("half"))
		var w = JS.round(r.get("half") * 2)
		var _fn2 = func(t = null, i = null):
			var e = _ledgeAt(i, JS.round(r.get("x")), L)
			return (y_2 >= e.get("y") and y_2 < (e.get("y") + e.get("h")))
		var fall = JS.some(LAND_LEDGES, _fn2)
		ZoneArt.zaR(g, look.get("shore"), l - 2, y_2, w + 4, 1)
		ZoneArt.zaR(g, JS.idx(look.get("liquid"), 2), l, y_2, w, 1)
		ZoneArt.zaR(g, JS.idx(look.get("liquid"), 1), l + 1, y_2, max(1, w - 1), 1)
		if fall:
			for x in range(0, ceili(w), 2):
				ZoneArt.zaR(g, JS.idx(look.get("liquid"), 0), l + x, y_2, 1, 1)
		elif CutsceneKit.csHash(y_2 + JS.un(L.get("seed"))) > 0.6:
			ZoneArt.zaR(g, JS.idx(look.get("liquid"), 0), (l + 1) + (CutsceneKit.csHash(y_2 * 1.7) * (w - 4)), y_2, 2 + (CutsceneKit.csHash(y_2) * 3), 1)
		y_2 += 1

# ── Islands: in the sea, or in the sky ────────────────────────────────────────
func _drawIsles(g = null, L = null):
	var look = L.get("look")
	var W = L.get("W")
	var H = L.get("H")
	var hz = L.get("hz")
	var sky = JS.eq(L.get("el"), "Air")
	var y = hz
	while y < H:
		ZoneArt.zaR(g, ZoneArt.zaMix(JS.idx(look.get("liquid"), 1), JS.idx(look.get("liquid"), 2), min(1, ((y - hz) / float((H - hz))) * 1.6)), 0, y, W, 3)
		y += 3
	var i = 0
	while i < ((W * H) / float((5200 if sky else 420))):
		var x = CutsceneKit.csHash(i + JS.un(L.get("seed"))) * W
		var y_2 = (hz + 4) + (CutsceneKit.csHash((i * 2.1) + JS.un(L.get("seed"))) * (H - hz))
		if sky:
			g.globalAlpha = 0.55
			ZoneArt.zaCloud(g, x, y_2, 34 + (CutsceneKit.csHash(i) * 50), ["#f4f8ff", JS.idx(look.get("liquid"), 1), JS.idx(look.get("liquid"), 2)], i)
		else:
			g.globalAlpha = 0.4
			ZoneArt.zaR(g, JS.idx(look.get("liquid"), 0), x, y_2, 3 + (CutsceneKit.csHash(i) * 7), 1)
			ZoneArt.zaR(g, JS.idx(look.get("liquid"), 2), x + 1, y_2 + 1, 3 + (CutsceneKit.csHash(i) * 6), 1)
		i += 1
	g.globalAlpha = 1
	var isles = JS.sort(JS.slice(L.get("isles")), func(a = null, b = null): return a.get("y") - b.get("y"))
	var _arr3 = JS.iter(isles)
	for n in range(len(_arr3)):
		var s = _arr3[n]
		if sky:
			var deep = JS.round(s.get("ry") * 1.5)
			for r in range(ceili(deep)):
				var half = (s.get("rx") * pow(1 - (r / float(deep)), 0.62)) + (sin((r * 1.9) + n) * 1.6)
				var l = JS.round(s.get("x") - half)
				var w = JS.round(half * 2)
				ZoneArt.zaR(g, JS.idx(look.get("cliff"), 1), l, s.get("y") + r, w, 1)
				ZoneArt.zaR(g, JS.idx(look.get("cliff"), 0), l, s.get("y") + r, w * 0.3, 1)
				ZoneArt.zaR(g, JS.idx(look.get("cliff"), 2), l + (w * 0.72), s.get("y") + r, w * 0.28, 1)
		else:
			ZoneArt.zaPatch(g, s.get("x"), s.get("y") + 3, s.get("rx") + 7, s.get("ry") + 6, look.get("shore"), n)
			ZoneArt.zaPatch(g, s.get("x"), s.get("y") + 3, s.get("rx") + 3, s.get("ry") + 3, "#e8fcf8", n)
			ZoneArt.zaPatch(g, s.get("x"), s.get("y") + 3, s.get("rx") + 1, s.get("ry") + 1, JS.idx(look.get("cliff"), 1), n)
	var _arr4 = JS.iter(isles)
	for n in range(len(_arr4)):
		var s = _arr4[n]
		ZoneArt.zaPatch(g, s.get("x"), s.get("y"), s.get("rx"), s.get("ry"), JS.idx(look.get("ground"), 2), n)
		ZoneArt.zaPatch(g, s.get("x"), s.get("y") - 1, s.get("rx") - 1, s.get("ry") - 1, JS.idx(look.get("ground"), 1), n)
		g.globalAlpha = 0.7
		ZoneArt.zaPatch(g, s.get("x") - (s.get("rx") * 0.2), s.get("y") - (s.get("ry") * 0.28), s.get("rx") * 0.6, JS.round(s.get("ry") * 0.5), JS.idx(look.get("ground"), 0), n + 3)
		g.globalAlpha = 1

# ── Roads. Where there is no ground under them, they are plank bridges. ───────
func _drawLandRoads(g = null, L = null):
	var look = L.get("look")
	var half = (2.4 if L.get("W") < 260 else 2.2)
	var steps = []
	for e in JS.iter(L.get("edges")):
		var f = JS.idx(L.get("pos"), JS.idx(e, 0))
		var t = JS.idx(L.get("pos"), JS.idx(e, 1))
		if (not JS.t(f) or not JS.t(t)):
			continue
		var c = JS.callm(L, "bend", [e])
		var n = JS.round(JS.hypot([t.get("x") - f.get("x"), t.get("y") - f.get("y")]))
		for i in range(0, floori(n) + 1):
			var p = MapHud.znPathPoint(f, c, t, i / float(n))
			var q = MapHud.znPathPoint(f, c, t, min(1, (i + 1) / float(n)))
			var b = MapHud.znPathPoint(f, c, t, max(0, (i - 1) / float(n)))
			var d = JS.or_(JS.hypot([q.get("x") - b.get("x"), q.get("y") - b.get("y")]), 1)
			var onIsle = func(s = null): return (pow((p.get("x") - s.get("x")) / float((s.get("rx") * 0.96)), 2) + pow((p.get("y") - s.get("y")) / float((s.get("ry") * 0.96)), 2)) < 1
			var bridge = ((not JS.some(L.get("isles"), onIsle)) if JS.t(look.get("isles")) else _inRiver(p.get("x"), p.get("y"), L, 2))
			steps.append({
				"x": p.get("x"),
				"y": p.get("y"),
				"nx": (-(q.get("y") - b.get("y"))) / float(d),
				"ny": (q.get("x") - b.get("x")) / float(d),
				"i": i,
				"bridge": bridge,
			})
	for s in JS.iter(steps):
		if JS.t(s.get("bridge")):
			ZoneArt.zaR(g, "rgba(8,4,20,0.3)", s.get("x") - half, s.get("y") + 4, (half * 2) + 1, 2)
		else:
			ZoneArt.zaR(g, JS.idx(look.get("road"), 2), (s.get("x") - half) - 1, (s.get("y") - half) - 0.4, (half * 2) + 2, (half * 2) + 1.6)
	for s in JS.iter(steps):
		if JS.t(s.get("bridge")):
			continue
		ZoneArt.zaR(g, JS.idx(look.get("road"), 1), s.get("x") - half, (s.get("y") - half) + 0.4, half * 2, (half * 2) - 0.4)
	for s in JS.iter(steps):
		if not JS.t(s.get("bridge")):
			var r = CutsceneKit.csHash((s.get("x") * 3.1) + (s.get("y") * 7.7))
			if r > 0.42:
				ZoneArt.zaR(g, (JS.idx(look.get("road"), 0) if r > 0.72 else JS.idx(look.get("road"), 2)), s.get("x") + (((CutsceneKit.csHash(s.get("x") + s.get("i")) - 0.5) * half) * 1.6), s.get("y") + (((CutsceneKit.csHash(s.get("y") + s.get("i")) - 0.5) * half) * 1.4), (2 if r > 0.86 else 1), 1)
			continue
		var wide = half + 1.2
		var col = ("#2c1c14" if (JS.mod(s.get("i"), 3)) == 0 else ("#a87848" if (JS.mod(s.get("i"), 3)) == 1 else "#84583a"))
		var a = -wide
		while a <= wide:
			ZoneArt.zaR(g, col, s.get("x") + (s.get("nx") * a), s.get("y") + (s.get("ny") * a), 1, 1)
			a += 0.7
	for s in JS.iter(steps):
		if (not JS.t(s.get("bridge")) or JS.t(JS.mod(s.get("i"), 6))):
			continue
		for side in JS.iter([-1, 1]):
			ZoneArt.zaR(g, "#5c3c28", s.get("x") + ((s.get("nx") * side) * (half + 1.6)), (s.get("y") + ((s.get("ny") * side) * (half + 1.6))) - 2, 1, 3)
			ZoneArt.zaR(g, "#d8a868", s.get("x") + ((s.get("nx") * side) * (half + 1.6)), (s.get("y") + ((s.get("ny") * side) * (half + 1.6))) - 3, 1, 1)

# ── What stands by the stops ──────────────────────────────────────────────────
func _drawTent(g = null, x = null, y = null):
	ZoneArt.zaShade(g, x + 2, y, 11)
	for r in range(12):
		var half = 9 * (1 - (r / 12.0))
		ZoneArt.zaR(g, "#a85c34", x - half, y - r, half * 2, 1)
		ZoneArt.zaR(g, "#d08850", x - half, y - r, half * 0.8, 1)
	for r in range(8):
		ZoneArt.zaR(g, "#24120e", x - (3 * (1 - (r / 8.0))), y - r, 6 * (1 - (r / 8.0)), 1)
	ZoneArt.zaR(g, "#5c3420", x, y - 14, 1, 3)

func _drawStall(g = null, x = null, y = null):
	ZoneArt.zaShade(g, x + 2, y, 12)
	ZoneArt.zaR(g, "#4c3020", x - 9, y - 13, 2, 13)
	ZoneArt.zaR(g, "#4c3020", x + 7, y - 13, 2, 13)
	ZoneArt.zaR(g, "#7c5030", x - 9, y - 6, 18, 6)
	ZoneArt.zaR(g, "#a87444", x - 9, y - 6, 18, 1)
	ZoneArt.zaR(g, "#e85c5c", x - 6, y - 8, 2, 2)
	ZoneArt.zaR(g, "#5cc8e8", x - 2, y - 8, 2, 2)
	ZoneArt.zaR(g, "#a4e05c", x + 3, y - 8, 2, 2)
	for c in range(6):
		ZoneArt.zaR(g, ("#f0e4cc" if JS.t(JS.mod(c, 2)) else "#2c9c70"), (x - 11) + (c * 4), y - 17, 4, 5)
		ZoneArt.zaR(g, "rgba(0,0,0,0.22)", (x - 11) + (c * 4), y - 13, 4, 1)

func _drawRivalFlags(g = null, x = null, y = null):
	for o in JS.iter([-19, 17]):
		ZoneArt.zaR(g, "#4c3020", (x + o) - 1, y - 24, 1, 26)
		ZoneArt.zaBanner(g, x + o, y - 23, 6, 14, "#8c5ce0")

# ── The whole land. L holds its size in cells, its colours, and where the stops are. ──
func drawMapLand(ctx = null, W = null, H = null, horizY = null, pos = null, edges = null):
	var u = mapCell(W)
	var el = JS.or_(State.currentZoneElement, "Earth")
	var nodes = State._zoneGraph.get("nodes")
	var cells = {}
	for n in JS.iter(nodes):
		cells[n.id] = {"x": JS.idx(pos, n.id).get("x") / float(u), "y": JS.idx(pos, n.id).get("y") / float(u)}
	var _fn5 = func(e = null):
		# The bend is worked out in pixels, so the road lies exactly where the player walks
		var c = MapHud.znPathBend(JS.idx(e, 0), JS.idx(e, 1), JS.idx(pos, JS.idx(e, 0)), JS.idx(pos, JS.idx(e, 1)))
		return {"x": c.get("x") / float(u), "y": c.get("y") / float(u)}
	var L = {
		"W": ceili(W / float(u)),
		"H": ceili(H / float(u)),
		"hz": JS.round(horizY / float(u)),
		"el": el,
		"look": ZoneArt.zoneLook(el),
		"seed": 3 + (State.currentGymIdx * 17),
		"pos": cells,
		"edges": edges,
		"isles": [],
		"tierY": func(t = null): return MapCanvas._znTierToY(t, H) / float(u),
		"bend": _fn5,
	}
	var look = L.get("look")
	var small = L.get("W") < 260
	for n in JS.iter(nodes):
		var s = _landIsle(JS.idx(cells, n.id), L)
		if n.get("type") == "gym":
			s.rx = (74 if small else 96)
			s.ry = 20
			s.y += 4
		L.get("isles").append(s)
	ctx.save()
	ctx.scale(u, u)
	var g = ctx
	ZoneArt.zaBackdrop(g, el, L.get("W"), L.get("hz"), (0.2 if small else 0.17), (0.85 if small else 1.25), L.get("seed"))
	# The ground kept clear: roads, stops and their names
	var clear = []
	for e in JS.iter(edges):
		var f = JS.idx(cells, JS.idx(e, 0))
		var t = JS.idx(cells, JS.idx(e, 1))
		var c = JS.callm(L, "bend", [e])
		var k = 0
		while k <= 1.001:
			var p = MapHud.znPathPoint(f, c, t, k)
			clear.append({"x": p.get("x"), "y": p.get("y"), "w": 5, "up": 4, "low": 6})
			k += 0.08
	for n in JS.iter(nodes):
		clear.append({
			"x": JS.idx(cells, n.id).get("x"),
			"y": JS.idx(cells, n.id).get("y"),
			"w": (70 if n.get("type") == "gym" else 19),
			"up": 14,
			"low": 24,
		})
	var free_ = func(x = null, y = null, r = null, tall = null): return JS.every(clear, func(p = null): return ((abs(p.get("x") - x) > (p.get("w") + r) or y < (p.get("y") - p.get("up"))) or (y - tall) > (p.get("y") + p.get("low"))))
	# More islands, for the view
	if JS.t(look.get("isles")):
		for i in range(90):
			var s = {
				"x": CutsceneKit.csHash(i + JS.un(L.get("seed"))) * L.get("W"),
				"y": (L.get("hz") + 40) + (CutsceneKit.csHash((i * 3.3) + JS.un(L.get("seed"))) * ((L.get("H") - L.get("hz")) - 60)),
				"rx": 14 + (CutsceneKit.csHash(i + 6) * 20),
				"ry": 7 + JS.round(CutsceneKit.csHash(i + 8) * 6),
			}
			if (JS.every(L.get("isles"), func(o = null): return (abs(o.get("x") - s.get("x")) > ((o.get("rx") + s.get("rx")) + 5) or abs(o.get("y") - s.get("y")) > ((o.get("ry") + s.get("ry")) + 12))) and JS.t(free_.call(s.get("x"), s.get("y") + 4, s.get("rx"), 14))):
				L.get("isles").append(s)
		_drawIsles(g, L)
	else:
		_drawFirmLand(g, L)
	_drawLandRoads(g, L)
	# Flat stones under each stop
	for n in JS.iter(nodes):
		if n.get("type") == "gym":
			continue
		var p = JS.idx(cells, n.id)
		var w = (17 if n.get("type") == "rival" else (15 if small else 13))
		ZoneArt.zaPatch(g, p.get("x"), p.get("y") + 8, w + 1, 7, JS.idx(look.get("road"), 2), 1)
		ZoneArt.zaPatch(g, p.get("x"), p.get("y") + 7, w, 6, JS.idx(look.get("stone"), 1), 1)
		ZoneArt.zaPatch(g, p.get("x") - 1, p.get("y") + 6, w - 3, 4, JS.idx(look.get("stone"), 0), 2)
	# Woods, rocks and small growth, thick in some places and bare in others
	var spots = []
	var gapX = 12
	var gapY = 8
	var gy = L.get("hz") + 14
	while gy < (L.get("H") + 6):
		var gx = 0
		while gx < L.get("W"):
			var id = ((gx * 1.7) + (gy * 53.3)) + JS.un(L.get("seed"))
			var x = gx + (CutsceneKit.csHash(id) * gapX)
			var y = gy + (CutsceneKit.csHash(id + 1) * gapY)
			var thick = _landNoise(x / 46.0, y / 34.0, L.get("seed"))
			var roll = CutsceneKit.csHash(id + 2)
			var isle = (JS.find(L.get("isles"), func(s = null): return (pow((x - s.get("x")) / float((s.get("rx") * 0.8)), 2) + pow((y - s.get("y")) / float((s.get("ry") * 0.74)), 2)) < 1) if JS.t(look.get("isles")) else null)
			if (JS.t(look.get("isles")) and not JS.t(isle)):
				gx += gapX
				continue
			if (not JS.t(look.get("isles")) and (_inRiver(x, y, L, 7) or _onLedge(x, y, L))):
				gx += gapX
				continue
			if (roll < (0.62 if JS.t(look.get("isles")) else CutsceneKit.csClamp((thick - 0.42) * 2.4, 0.02, 0.72)) and JS.t(free_.call(x, y, (3 if JS.t(look.get("isles")) else 6), (4 if JS.t(look.get("isles")) else 14)))):
				spots.append({
					"x": x,
					"y": y,
					"s": 0.75 + (CutsceneKit.csHash(id + 3) * 0.45),
					"kind": JS.idx(look.get("trees"), floori(CutsceneKit.csHash(id + 4) * 3)),
					"seed": id,
				})
			elif (roll > 0.66 and JS.t(free_.call(x, y, 2, 4))):
				spots.append({"x": x, "y": y, "s": 1, "kind": ("rock" if roll > 0.95 else "cover"), "seed": id})
			gx += gapX
		gy += gapY
	JS.sort(spots, func(a = null, b = null): return a.get("y") - b.get("y"))
	for o in JS.iter(spots):
		if JS.eq(o.get("kind"), "cover"):
			ZoneArt.zaCover(g, JS.round(o.get("x")), JS.round(o.get("y")), o.get("s"), look, o.get("seed"))
		else:
			ZoneArt.zaProp(g, o.get("kind"), JS.round(o.get("x")), JS.round(o.get("y")), o.get("s") * (0.8 if JS.eq(o.get("kind"), "mesa") else 1), look, o.get("seed"))
	for n in JS.iter(nodes):
		var p = JS.idx(cells, n.id)
		# On the side with room for it: inside the picture, off the river, clear of the other stops
		var _fn6 = func(side = null):
			var x = p.get("x") + (side * 25)
			return JS.andf(JS.andf((x > 11 and x < (L.get("W") - 11)), func(): return (look.get("isles") if JS.t(look.get("isles")) else (not _inRiver(x, p.get("y") + 8, L, 11)))), func(): return JS.every(nodes, func(o = null): return ((JS.eq(o.id, n.id) or abs(JS.idx(cells, o.id).get("x") - x) > 24) or abs(JS.idx(cells, o.id).get("y") - p.get("y")) > 26)))
		var roomy = _fn6
		var inner = (-1 if p.get("x") > (L.get("W") / 2.0) else 1)
		var side = (inner if JS.t(roomy.call(inner)) else (-inner if JS.t(roomy.call(-inner)) else 0))
		if (n.get("type") == "campfire" and JS.t(side)):
			_drawTent(g, JS.round(p.get("x") + (side * 25)), JS.round(p.get("y") + 9))
		if (n.get("type") == "shop" and JS.t(side)):
			_drawStall(g, JS.round(p.get("x") + (side * 26)), JS.round(p.get("y") + 9))
		if n.get("type") == "rival":
			_drawRivalFlags(g, JS.round(p.get("x")), JS.round(p.get("y") + 7))
		if n.get("type") == "gym":
			ZoneArt.zaHall(g, JS.round(p.get("x")), JS.round(p.get("y") + 17), 1.35, look, JS.or_((JS.or_(Encounters.currentGymDef(), {})).get("color"), look.get("accent")), 5)
	# A little darker towards the sides
	for i in range(10):
		var w = JS.round(L.get("W") * 0.016)
		ZoneArt.zaR(g, CutsceneKit.csRgb([8, 4, 18], 0.26 * (1 - (i / 10.0))), i * w, L.get("hz"), w, L.get("H"))
		ZoneArt.zaR(g, CutsceneKit.csRgb([8, 4, 18], 0.26 * (1 - (i / 10.0))), L.get("W") - ((i + 1) * w), L.get("hz"), w, L.get("H"))
	ctx.restore()
