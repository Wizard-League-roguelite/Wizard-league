# CutsceneSets — generated from js/rendering/cutsceneSets.js by tools/js2gd.js
extends Node

var CS_NIGHT_MEADOW = null
var CS_DAY_MEADOW = null
# ── The staff tree ────────────────────────────────────────────────────────────
# Positions are fractions of the tree's height, from its foot. Branches: { x0, y0, x1, y1, w0, w1, a, b },
# growing while the tree goes from a to b (0..1). Leaves: { x, y, r, c, at }.
var _csTreeShape = null
var CS_HOOKS = null

func _boot():
	CS_NIGHT_MEADOW = {
		"top": "#2c3a5e",
		"mid": "#1c2446",
		"low": "#0c0c24",
		"road": "#54486e",
		"stone": [124, 108, 156],
		"dark": [44, 36, 66],
		"tip": [84, 108, 150],
		"root": [26, 34, 70],
	}
	CS_DAY_MEADOW = {
		"top": "#8fae62",
		"mid": "#5b8450",
		"low": "#23463a",
		"road": "#b49a78",
		"stone": [214, 190, 150],
		"dark": [128, 104, 84],
		"tip": [176, 200, 110],
		"root": [58, 104, 66],
	}
	# Where staffs hang on the tree: the top end of each one, in units
	CS_HOOKS = [[-0.5, -0.36], [-0.36, -0.34], [-0.22, -0.31], [0.24, -0.33], [0.38, -0.35], [0.52, -0.37]]

# ===== cutsceneSets.js =====
# Places and props that more than one cutscene uses: The Veil, the great hall, the staff tree
# and the wipes between scenes. Drawing helpers are in cutsceneKit.js.
# ── The Veil: sky, dial, castle and meadow ───────────────────────────────────
# turn: how far the dial has turned     o: { day: 0 = night, 1 = morning, brk: seconds since the dial broke }
func csDialAt(gy = null):
	return {
		"x": CutsceneKit.csW / 2.0,
		"y": gy - (CutsceneKit.csH * 0.36),
		"r": min(CutsceneKit.csW * 0.42, CutsceneKit.csH * 0.33),
	}

# The dial coming apart: arcs and runes drift out and fall
func csDialBreak(x = null, y = null, r = null, col = null, a = null, turn = null, s = null):
	var k = CutsceneKit.csRange(s, 0, 4.5)
	var ctx = CutsceneKit.csCtx
	if k >= 1:
		return
	for i in range(30):
		var outer = i < 18
		var n = (18 if outer else 12)
		var rr = (r if outer else r * 0.8)
		var an = (((i / float(n)) * PI) * 2) + 0.1
		var push = CutsceneKit.csOut(s / 3.0) * (40 + (CutsceneKit.csHash(i) * 110))
		var drop = (s * s) * (8 + (CutsceneKit.csHash(i + 40) * 16))
		ctx.save()
		ctx.translate(x + (cos(an) * (rr + push)), (y + (sin(an) * (rr + push))) + drop)
		ctx.rotate(((CutsceneKit.csHash(i + 9) - 0.5) * s) * 1.6)
		ctx.strokeStyle = CutsceneKit.csRgb(col, (a * 1.6) * (1 - k))
		ctx.lineWidth = (4 if outer else 2.5)
		ctx.beginPath()
		ctx.arc((-cos(an)) * rr, (-sin(an)) * rr, rr, an, an + (((PI * 2) / float(n)) * 0.8))
		ctx.stroke()
		ctx.restore()
	ctx.font = JS.s(JS.round(r * 0.13)) + "px serif"
	ctx.textAlign = "center"
	ctx.textBaseline = "middle"
	for i in range(16):
		var an = (((i / 16.0) * PI) * 2) + turn
		var push = CutsceneKit.csOut(s / 3.0) * (20 + (CutsceneKit.csHash(i + 5) * 90))
		ctx.fillStyle = CutsceneKit.csRgb([255, 236, 255], (1 - k) * 0.9)
		ctx.fillText(CutsceneKit.CS_RUNES[i], x + (cos(an) * ((r * 0.87) + push)), (y + (sin(an) * ((r * 0.87) + push))) + ((s * s) * (6 + (CutsceneKit.csHash(i + 60) * 18))))

func _csHills(key = null, a = null, near = null, far = null):
	if a <= 0.004:
		return
	CutsceneKit.csCtx.globalAlpha = a
	var _fn2 = func(g = null, w = null, h = null):
		var _arr1 = JS.iter([[0, far, 70, 0.011], [30, near, 52, 0.017]])
		for n in range(len(_arr1)):
			var l = _arr1[n]
			g.fillStyle = JS.idx(l, 1)
			g.beginPath()
			g.moveTo(0, h)
			for x in range(0, floori(w) + 1, 12):
				g.lineTo(x, ((80 + JS.un(JS.idx(l, 0))) - ((sin((x * JS.un(JS.idx(l, 3))) + (n * 2)) * JS.un(JS.idx(l, 2))) * 0.5)) - ((sin(((x * JS.un(JS.idx(l, 3))) * 2.3) + n) * JS.un(JS.idx(l, 2))) * 0.4))
			g.lineTo(w, h)
			g.closePath()
			g.fill()
	CutsceneKit.csArt(key, (-CutsceneKit.csW) * 0.25, csVeilGy() - 150, CutsceneKit.csW * 1.5, CutsceneKit.csH * 0.8, _fn2)
	CutsceneKit.csCtx.globalAlpha = 1

# pal: { top, mid, low } of the ground, { road, stone, dark } of the road, { tip, root } of the grass
func _csMeadow(key = null, a = null, pal = null):
	if a <= 0.004:
		return
	CutsceneKit.csCtx.globalAlpha = a
	var _fn3 = func(g = null, w = null, h = null):
		var m = g.createLinearGradient(0, 0, 0, h * 0.7)
		m.addColorStop(0, pal.get("top"))
		m.addColorStop(0.4, pal.get("mid"))
		m.addColorStop(1, pal.get("low"))
		g.fillStyle = m
		g.beginPath()
		g.moveTo(0, h)
		for x in range(0, floori(w) + 1, 16):
			g.lineTo(x, 24 + (sin(x * 0.007) * 9))
		g.lineTo(w, h)
		g.closePath()
		g.fill()
		# The road to the castle, narrowing into the distance
		g.fillStyle = pal.get("road")
		g.beginPath()
		g.moveTo((w / 2.0) - 16, 26)
		g.lineTo((w / 2.0) + 16, 26)
		g.lineTo((w / 2.0) + 230, h)
		g.lineTo((w / 2.0) - 230, h)
		g.closePath()
		g.fill()
		for r in range(26):
			var y = 28 + (pow(r / 26.0, 1.8) * h)
			var hw = 16 + (((y - 26) / float(h)) * 214)
			var sz = 2 + (r * 0.7)
			for i in range(9):
				g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(pal.get("stone"), pal.get("dark"), CutsceneKit.csHash((r * 9) + i)), 0.8)
				g.fillRect(((w / 2.0) - hw) + ((((i + (CutsceneKit.csHash(r + (i * 3)) * 0.6)) / 9.0) * hw) * 2), y, hw / 6.0, sz)
		for i in range(420):
			var gy2 = 30 + ((pow(CutsceneKit.csHash(i + 6), 1.5) * h) * 0.7)
			var gx = CutsceneKit.csHash(i) * w
			var k = (gy2 - 20) / float(h)
			if abs(gx - (w / 2.0)) < (20 + (k * 230)):
				continue
			var gh = 6 + (k * 30)
			g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(pal.get("tip"), pal.get("root"), CutsceneKit.csHash(i + 3)), 1)
			g.beginPath()
			g.moveTo((gx - 1) - (k * 4), gy2)
			g.lineTo(gx + ((CutsceneKit.csHash(i + 1) - 0.5) * gh), gy2 - gh)
			g.lineTo((gx + 1) + (k * 4), gy2)
			g.closePath()
			g.fill()
	CutsceneKit.csArt(key, (-CutsceneKit.csW) * 0.4, csVeilGy() - 24, CutsceneKit.csW * 1.8, CutsceneKit.csH * 0.8, _fn3)
	CutsceneKit.csCtx.globalAlpha = 1

func csVeilGy():
	return CutsceneKit.csH * (0.54 if JS.t(CutsceneKit.csTall) else 0.62)

# where the meadow starts
func csVeilCastle():
	return (0.62 if JS.t(CutsceneKit.csTall) else 0.7)

func csVeil(dialA = null, turn = null, o = null):
	var op = JS.or_(o, {})
	var day = JS.or_(op.get("day"), 0)
	var brk = JS.or_(op.get("brk"), 0)
	var gy = csVeilGy()
	var d = csDialAt(gy)
	var sky = [
		[[12, 5, 48], [84, 128, 204]],
		[[43, 15, 98], [142, 176, 228]],
		[[116, 51, 143], [240, 200, 196]],
		[[168, 74, 124], [255, 220, 164]],
		[[28, 12, 60], [120, 120, 130]],
	]
	var _fn4 = func(at = null, i = null):
		return [
			at,
			CutsceneKit.csRgb(CutsceneKit.csMix(JS.idx(JS.idx(sky, i), 0), JS.idx(JS.idx(sky, i), 1), day), 1),
		]
	CutsceneKit.csFill(JS.map([0, 0.4, 0.68, 0.8, 1], _fn4))
	CutsceneKit.csDepth(0.08)
	if day < 1:
		CutsceneKit.csStars(120, CutsceneKit.csH * 0.6, 1 - day)
	if day > 0:
		CutsceneKit.csGlow(CutsceneKit.csW * 0.76, gy - 30, CutsceneKit.csH * 0.8, [255, 226, 160], 0.85 * day)
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([255, 246, 214], day)
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.arc(CutsceneKit.csW * 0.76, (gy + 60) - (130 * day), 44, 0, PI * 2)
		CutsceneKit.csCtx.fill()
		for i in range(5):
			CutsceneKit.csCloud(((CutsceneKit.csFrac(CutsceneKit.csHash(i + 3) + (CutsceneKit.csSec * 0.004)) * CutsceneKit.csW) * 1.4) - (CutsceneKit.csW * 0.1), CutsceneKit.csH * (0.06 + (i * 0.09)), 420, [255, 238, 226], 0.3 * day)
	# Aurora in the eight element colours
	if day < 1:
		var _arr5 = JS.iter(CutsceneKit.CS_ELEMENTS)
		for i in range(len(_arr5)):
			var e = _arr5[i]
			var x = ((CutsceneKit.csW * (i + 0.5)) / 8.0) + (sin((CutsceneKit.csSec * 0.35) + i) * 26)
			var lean = sin((CutsceneKit.csSec * 0.25) + (i * 1.3)) * 60
			var a = (0.075 + (0.025 * sin((CutsceneKit.csSec * 0.7) + (i * 1.7)))) * (1 - day)
			for k in JS.iter([0.35, 0.7, 1.05, 1.4]):
				CutsceneKit.csShaft(x, (-CutsceneKit.csH) * 0.35, (CutsceneKit.csW * 0.12) * k, (CutsceneKit.csW * 0.26) * k, CutsceneKit.csH * 1.02, lean, e.get("c"), a)
	if brk > 0:
		csDialBreak(d.get("x"), d.get("y"), d.get("r"), [236, 200, 255], dialA, turn, brk)
	else:
		CutsceneKit.csDial(d.get("x"), d.get("y"), d.get("r"), [236, 200, 255], dialA, turn)
	CutsceneKit.csDepth(0.3)
	_csHills("hills", 1, "#29144e", "#3c1c64")
	_csHills("hillsDay", day, "#6f8f86", "#8fa3b4")
	CutsceneKit.csDepth(0.5)
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([27, 20, 64], [92, 126, 88], day), 1)
	CutsceneKit.csCtx.fillRect((-CutsceneKit.csW) * 0.5, gy + 2, CutsceneKit.csW * 2, CutsceneKit.csH)
	CutsceneKit.csCastle(CutsceneKit.csW / 2.0, gy + 6, csVeilCastle(), 0)
	CutsceneKit.csHaze(gy - 90, 150, CutsceneKit.csMix([200, 100, 190], [255, 226, 190], day), 0.3 + (0.2 * day))
	CutsceneKit.csDepth(1)
	_csMeadow("meadow", 1, CS_NIGHT_MEADOW)
	_csMeadow("meadowDay", day, CS_DAY_MEADOW)

func _csBranch(tree = null, x0 = null, y0 = null, an = null, len_ = null, w = null, a = null, depth = null, seed_ = null):
	var x1 = x0 + (cos(an) * len_)
	var y1 = y0 + (sin(an) * len_)
	var b = (a + 0.2) - (depth * 0.02)
	tree.get("limbs").append({"x0": x0, "y0": y0, "x1": x1, "y1": y1, "w0": w, "w1": w * 0.62, "a": a, "b": b})
	if depth >= 2:
		var n = (5 if JS.eq(depth, 2) else 8)
		for i in range(ceili(n)):
			var t = (CutsceneKit.csHash(seed_ + (i * 3.1)) * PI) * 2
			var r = sqrt(CutsceneKit.csHash(seed_ + (i * 5.7))) * 0.085
			tree.get("leaves").append({
				"x": x1 + ((cos(t) * r) * 1.25),
				"y": y1 + (sin(t) * r),
				"r": 0.024 + (CutsceneKit.csHash(seed_ + (i * 9.3)) * 0.028),
				"c": CutsceneKit.csHash(seed_ + (i * 2.3)),
				"at": min(0.93, b + (CutsceneKit.csHash(seed_ + i) * 0.14)),
			})
	if depth >= 4:
		return
	var kids = (3 if JS.eq(depth, 0) else 2)
	for i in range(ceili(kids)):
		var spread = ((i - ((kids - 1) / 2.0)) * (0.62 if JS.eq(depth, 0) else 0.8)) + ((CutsceneKit.csHash(seed_ + (i * 17)) - 0.5) * 0.3)
		# Everything bends a little back towards the light
		var next = an + spread
		var up = next + ((((-PI) / 2.0) - next) * 0.12)
		_csBranch(tree, x1, y1, up, len_ * (0.66 + (CutsceneKit.csHash(seed_ + (i * 23)) * 0.12)), w * 0.58, b - 0.04, depth + 1, ((seed_ * 1.7) + (i * 31)) + 3)

func _csTreeMake():
	var tree = {"limbs": [], "leaves": [], "back": []}
	# Trunk, then five limbs
	for l in JS.iter([
		[0, 0, 0.012, -0.12, 0.085, 0.068, 0, 0.14],
		[0.012, -0.12, -0.01, -0.24, 0.068, 0.058, 0.1, 0.24],
		[-0.01, -0.24, 0, -0.36, 0.058, 0.05, 0.2, 0.34],
	]):
		tree.get("limbs").append({
			"x0": JS.idx(l, 0),
			"y0": JS.idx(l, 1),
			"x1": JS.idx(l, 2),
			"y1": JS.idx(l, 3),
			"w0": JS.idx(l, 4),
			"w1": JS.idx(l, 5),
			"a": JS.idx(l, 6),
			"b": JS.idx(l, 7),
		})
	_csBranch(tree, -0.01, -0.27, -2.8, 0.24, 0.036, 0.26, 0, 5)
	_csBranch(tree, 0, -0.29, -0.34, 0.24, 0.036, 0.28, 0, 19)
	_csBranch(tree, 0, -0.34, -2.2, 0.2, 0.036, 0.3, 0, 41)
	_csBranch(tree, 0, -0.34, -0.94, 0.2, 0.036, 0.32, 0, 67)
	_csBranch(tree, 0, -0.36, -1.56, 0.2, 0.04, 0.32, 0, 83)
	# Leaves behind the limbs, so the crown is not hollow
	for i in range(150):
		var t = (CutsceneKit.csHash(i + 500) * PI) * 2
		var r = sqrt(CutsceneKit.csHash(i + 700))
		tree.get("back").append({
			"x": (cos(t) * r) * 0.5,
			"y": (-0.66) + ((sin(t) * r) * 0.25),
			"r": 0.03 + (CutsceneKit.csHash(i + 900) * 0.03),
			"c": CutsceneKit.csHash(i + 300) * 0.6,
			"at": 0.6 + (CutsceneKit.csHash(i + 100) * 0.3),
		})
	# Lighter towards the top left, where the light comes from
	for l in JS.iter(tree.get("leaves")):
		l.c = CutsceneKit.csClamp(((l.get("c") * 0.75) + (((-l.get("y")) - 0.55) * 0.55)) - (l.get("x") * 0.12), 0, 1)
	JS.sort(tree.get("leaves"), func(p = null, q = null): return p.get("c") - q.get("c"))
	return tree

func _csLeaves(list = null, x = null, y = null, h = null, g = null, day = null, bright = null):
	var cold = [[30, 50, 84], [44, 88, 112], [74, 136, 144], [156, 220, 200]]
	var warm = [[36, 82, 58], [62, 124, 66], [104, 164, 78], [196, 214, 110]]
	var _arr6 = JS.iter(list)
	for i in range(len(_arr6)):
		var l = _arr6[i]
		var k = CutsceneKit.csOut(CutsceneKit.csRange(g, l.get("at"), l.get("at") + 0.07))
		if k <= 0:
			continue
		var flower = ((JS.mod(i, 13)) == 5 if JS.t(bright) else bright)
		var tone = (0 if l.get("c") < 0.24 else (1 if l.get("c") < 0.5 else (2 if l.get("c") < 0.72 else 3)))
		var z = ((l.get("r") * h) * k) * (0.4 if JS.t(flower) else (0.6 if tone == 3 else 1))
		var sway = sin((CutsceneKit.csSec * 1.1) + (l.get("x") * 7)) * 2.4
		var c = CutsceneKit.csMix(JS.idx(cold, tone), JS.idx(warm, tone), day)
		CutsceneKit.csCtx.fillStyle = ("#ffe2ff" if JS.t(flower) else CutsceneKit.csRgb((c if JS.t(bright) else CutsceneKit.csMix(c, [16, 24, 50], 0.35)), 1))
		CutsceneKit.csCtx.fillRect(((x + (l.get("x") * h)) + sway) - z, (y + (l.get("y") * h)) - z, z * 2, z * 2)

func csTreeH():
	return (min(500, CutsceneKit.csW * 0.88) if JS.t(CutsceneKit.csTall) else CutsceneKit.csH * 0.72)

# (x, y): the foot of the trunk; h: full height; g: 0..1 how far it has grown; day: 0..1
func csTree(x = null, y = null, h = null, g = null, day = null):
	if g <= 0:
		return
	if not JS.t(_csTreeShape):
		_csTreeShape = _csTreeMake()
	var ctx = CutsceneKit.csCtx
	var thick = CutsceneKit.csLerp(0.25, 1, CutsceneKit.csRange(g, 0, 0.8))
	CutsceneKit.csGlow(x, y - (h * 0.55), h * 0.85, CutsceneKit.csMix([200, 130, 255], [255, 236, 190], day), (0.4 * CutsceneKit.csRange(g, 0, 0.4)) * (1 - (0.4 * day)))
	_csLeaves(_csTreeShape.get("back"), x, y, h, g, day, 0)
	# Roots
	for r in JS.iter([[-1, 0.15], [1, 0.17], [-0.5, 0.1], [0.55, 0.11]]):
		var l = (JS.un(JS.idx(r, 1)) * h) * CutsceneKit.csRange(g, 0.02, 0.4)
		var w = (h * 0.028) * thick
		ctx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([58, 36, 60], [98, 66, 52], day), 1)
		ctx.beginPath()
		ctx.moveTo(x - w, y - ((h * 0.05) * thick))
		ctx.quadraticCurveTo(x + ((JS.un(JS.idx(r, 0)) * l) * 0.4), y - (h * 0.012), x + (JS.un(JS.idx(r, 0)) * l), y + (h * 0.014))
		ctx.quadraticCurveTo(x + ((JS.un(JS.idx(r, 0)) * l) * 0.4), y + (h * 0.016), x + w, y + (h * 0.008))
		ctx.closePath()
		ctx.fill()
	var bark = CutsceneKit.csMix([74, 46, 74], [122, 82, 58], day)
	var lit = CutsceneKit.csMix([196, 140, 214], [214, 164, 104], day)
	for b in JS.iter(_csTreeShape.get("limbs")):
		var k = CutsceneKit.csOut(CutsceneKit.csRange(g, b.get("a"), b.get("b")))
		if k <= 0:
			continue
		var x1 = CutsceneKit.csLerp(b.get("x0"), b.get("x1"), k)
		var y1 = CutsceneKit.csLerp(b.get("y0"), b.get("y1"), k)
		var ln = JS.hypot([b.get("x1") - b.get("x0"), b.get("y1") - b.get("y0")])
		var nx = ((-(b.get("y1") - b.get("y0"))) / float(ln)) * h
		var ny = ((b.get("x1") - b.get("x0")) / float(ln)) * h
		var w0 = (b.get("w0") / 2.0) * thick
		var w1 = (CutsceneKit.csLerp(b.get("w0") * 0.3, b.get("w1"), k) / 2.0) * thick
		var ax = x + (b.get("x0") * h)
		var ay = y + (b.get("y0") * h)
		var bx = x + (x1 * h)
		var by = y + (y1 * h)
		ctx.fillStyle = CutsceneKit.csRgb(bark, 1)
		ctx.beginPath()
		ctx.moveTo(ax + (nx * w0), ay + (ny * w0))
		ctx.lineTo(bx + (nx * w1), by + (ny * w1))
		ctx.lineTo(bx - (nx * w1), by - (ny * w1))
		ctx.lineTo(ax - (nx * w0), ay - (ny * w0))
		ctx.closePath()
		ctx.fill()
		ctx.fillStyle = CutsceneKit.csRgb(lit, 0.5)
		ctx.beginPath()
		ctx.moveTo(ax + (nx * w0), ay + (ny * w0))
		ctx.lineTo(bx + (nx * w1), by + (ny * w1))
		ctx.lineTo(bx + ((nx * w1) * 0.35), by + ((ny * w1) * 0.35))
		ctx.lineTo(ax + ((nx * w0) * 0.35), ay + ((ny * w0) * 0.35))
		ctx.closePath()
		ctx.fill()
	_csLeaves(_csTreeShape.get("leaves"), x, y, h, g, day, 1)

func csHook(i = null, x = null, y = null, h = null):
	return {"x": x + (JS.un(JS.idx(JS.idx(CS_HOOKS, i), 0)) * h), "y": y + (JS.un(JS.idx(JS.idx(CS_HOOKS, i), 1)) * h)}

# ── Wipes ─────────────────────────────────────────────────────────────────────
# Something close to the camera passes by and the next scene is behind it.
# k: 0 = not there yet, 1 = covers the picture, 2 = gone. kind: 'tree' or 'pillar'
func csWipe(k = null, kind = null):
	if (k <= 0 or k >= 2):
		return
	var w = CutsceneKit.csW * 1.16
	var x = (CutsceneKit.csW * 1.1) - ((((CutsceneKit.csW * 1.1) + (w * 1.1)) * k) / 2.0)
	CutsceneKit.csFlat()
	var _fn7 = func(g = null, aw = null, ah = null):
		if JS.eq(kind, "pillar"):
			CutsceneKit.csBricks(g, 0, 0, aw, ah, 74, [74, 60, 100], 12)
		else:
			# Bark, lit by the moon from the front
			g.fillStyle = "#1b1d3d"
			g.fillRect(0, 0, aw, ah)
			var n = ceili(aw / 26.0)
			for c in range(ceili(n)):
				var cx = (c / float(n)) * aw
				var tone = CutsceneKit.csHash(c + 3)
				g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([20, 22, 48], [58, 62, 112], tone), 1)
				g.beginPath()
				g.moveTo(cx, 0)
				for r in range(1, 9 + 1):
					g.lineTo(cx + ((CutsceneKit.csHash((c * 9) + r) - 0.5) * 16), (ah * r) / 9.0)
				for r in range(9, 0 - 1, -1):
					g.lineTo((cx + 18) + ((CutsceneKit.csHash(((c * 9) + 9) + r) - 0.5) * 12), (ah * r) / 9.0)
				g.closePath()
				g.fill()
				g.fillStyle = "rgba(6,6,20,0.6)"
				for r in range(5):
					g.fillRect(cx + (CutsceneKit.csHash(c + (r * 7)) * 12), CutsceneKit.csHash((c * 3) + r) * ah, 14, 4)
		var e = g.createLinearGradient(0, 0, aw, 0)
		e.addColorStop(0, "rgba(4,3,14,0.95)")
		e.addColorStop(0.12, "rgba(4,3,14,0.35)")
		e.addColorStop(0.5, "rgba(4,3,14,0)")
		e.addColorStop(0.88, "rgba(4,3,14,0.35)")
		e.addColorStop(1, "rgba(4,3,14,0.95)")
		g.fillStyle = e
		g.fillRect(0, 0, aw, ah)
	CutsceneKit.csArt("wipe" + JS.s(kind), x, 0, w, CutsceneKit.csH, _fn7)

# ── The great hall ───────────────────────────────────────────────────────────
# cold: 0 = warm torchlight, 1 = the torches have turned violet. The far wall is at depth 0.75.
func csHall(gy = null, cold = null):
	var flame = CutsceneKit.csMix([255, 156, 62], [132, 96, 255], cold)
	CutsceneKit.csFill([[0, "#0c0718"], [0.5, "#1f1432"], [1, "#0a0614"]])
	CutsceneKit.csDepth(0.75)
	var ww = min(CutsceneKit.csW * 1.1, 980)
	var top = gy - (CutsceneKit.csH * 0.78)
	var _fn8 = func(g = null, w = null, h = null):
		CutsceneKit.csBricks(g, 0, 0, w, h, 24, [52, 40, 74], 7)
		var m = g.createLinearGradient(0, 0, 0, h)
		m.addColorStop(0, "rgba(6,3,14,0.9)")
		m.addColorStop(0.6, "rgba(6,3,14,0.25)")
		m.addColorStop(1, "rgba(6,3,14,0.5)")
		g.fillStyle = m
		g.fillRect(0, 0, w, h)
		# Tall window behind the throne
		g.fillStyle = "#1a0f24"
		CutsceneKit.csArchPath(g, w / 2.0, h * 0.78, 250, h * 0.66)
		g.fill()
		var wg = g.createLinearGradient(0, h * 0.1, 0, h * 0.78)
		wg.addColorStop(0, "#7a1c44")
		wg.addColorStop(1, "#2c0c2c")
		g.fillStyle = wg
		CutsceneKit.csArchPath(g, w / 2.0, h * 0.77, 222, h * 0.63)
		g.fill()
		g.fillStyle = "#1a0f24"
		for o in JS.iter([-56, 0, 56]):
			g.fillRect(((w / 2.0) + o) - 4, h * 0.14, 8, h * 0.64)
		for o in JS.iter([0.34, 0.54]):
			g.fillRect((w / 2.0) - 111, h * o, 222, 8)
	CutsceneKit.csArt("hallback", (CutsceneKit.csW / 2.0) - (ww / 2.0), top, ww, gy - top, _fn8)
	CutsceneKit.csGlow(CutsceneKit.csW / 2.0, gy - 250, 300, CutsceneKit.csMix([190, 50, 110], [120, 80, 255], cold), 0.35)
	CutsceneKit.csDepth(1)
	# Floor, carpet and steps
	var _fn9 = func(g = null, w = null, h = null):
		var m = g.createLinearGradient(0, 0, 0, h)
		m.addColorStop(0, "#3a2c50")
		m.addColorStop(0.5, "#1c1430")
		m.addColorStop(1, "#0a0614")
		g.fillStyle = m
		g.fillRect(0, 0, w, h)
		g.strokeStyle = "rgba(8,4,18,0.65)"
		g.lineWidth = 2
		for i in range(-14, 14 + 1):
			g.beginPath()
			g.moveTo((w / 2.0) + (i * 34), 0)
			g.lineTo((w / 2.0) + (i * 150), h)
			g.stroke()
		for i in range(1, 9):
			var y = pow(i / 9.0, 1.8) * h
			g.beginPath()
			g.moveTo(0, y)
			g.lineTo(w, y)
			g.stroke()
		var c = g.createLinearGradient(0, 0, 0, h)
		c.addColorStop(0, "#8a1630")
		c.addColorStop(1, "#3c0a1c")
		g.fillStyle = "#b8863a"
		g.beginPath()
		g.moveTo((w / 2.0) - 62, 0)
		g.lineTo((w / 2.0) + 62, 0)
		g.lineTo((w / 2.0) + 226, h)
		g.lineTo((w / 2.0) - 226, h)
		g.closePath()
		g.fill()
		g.fillStyle = c
		g.beginPath()
		g.moveTo((w / 2.0) - 56, 0)
		g.lineTo((w / 2.0) + 56, 0)
		g.lineTo((w / 2.0) + 206, h)
		g.lineTo((w / 2.0) - 206, h)
		g.closePath()
		g.fill()
	CutsceneKit.csArt("hallfloor", (-CutsceneKit.csW) * 0.2, gy - 4, CutsceneKit.csW * 1.4, CutsceneKit.csH * 0.6, _fn9)
	var _fn10 = func(g = null, w = null, h = null):
		for d in JS.iter([[70, 0, "#5d4a78"], [36, 18, "#4d3c66"], [0, 36, "#3e3054"]]):
			g.fillStyle = JS.idx(d, 2)
			g.fillRect(JS.idx(d, 0), JS.idx(d, 1), 400 - (JS.un(JS.idx(d, 0)) * 2), 20)
			g.fillStyle = "rgba(255,220,255,0.14)"
			g.fillRect(JS.idx(d, 0), JS.idx(d, 1), 400 - (JS.un(JS.idx(d, 0)) * 2), 3)
		g.fillStyle = "#8a1630"
		g.fillRect(146, 0, 108, 60)
		g.fillStyle = "rgba(0,0,0,0.3)"
		g.fillRect(146, 17, 108, 3)
		g.fillRect(146, 35, 108, 3)
	CutsceneKit.csArt("dais", (CutsceneKit.csW / 2.0) - 200, gy - 46, 400, 60, _fn10)
	# Pillars, banners and torches, nearer pairs further out
	var _arr11 = JS.iter([[190, 0.62], [300, 0.85], [450, 1.2], [650, 1.6]])
	for i in range(len(_arr11)):
		var p = _arr11[i]
		var w = 54 * JS.un(JS.idx(p, 1))
		var foot = gy + ((JS.un(JS.idx(p, 1)) - 0.62) * 150)
		var h = CutsceneKit.csH * 1.2
		if (JS.un(JS.idx(p, 0)) - w) > (CutsceneKit.csW * 0.62):
			continue
		var _fn12 = func(g = null, aw = null, ah = null):
			CutsceneKit.csBricks(g, w * 0.5, 0, w, ah - (20 * JS.un(JS.idx(p, 1))), 26 * JS.un(JS.idx(p, 1)), [82, 66, 108], 50 + i)
			var e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0)
			e.addColorStop(0, "rgba(0,0,0,0.6)")
			e.addColorStop(0.6, "rgba(0,0,0,0.05)")
			e.addColorStop(1, "rgba(0,0,0,0.4)")
			g.fillStyle = e
			g.fillRect(w * 0.5, 0, w, ah)
			g.fillStyle = "#4a3a62"
			g.fillRect(w * 0.3, ah - (34 * JS.un(JS.idx(p, 1))), w * 1.4, 34 * JS.un(JS.idx(p, 1)))
		CutsceneKit.csArt("pillar" + JS.s(i), ((CutsceneKit.csW / 2.0) - JS.un(JS.idx(p, 0))) - w, foot - h, w * 2, h + (20 * JS.un(JS.idx(p, 1))), _fn12)
		var _fn13 = func(g = null, aw = null, ah = null):
			CutsceneKit.csBricks(g, w * 0.5, 0, w, ah - (20 * JS.un(JS.idx(p, 1))), 26 * JS.un(JS.idx(p, 1)), [82, 66, 108], 60 + i)
			var e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0)
			e.addColorStop(0, "rgba(0,0,0,0.4)")
			e.addColorStop(0.4, "rgba(0,0,0,0.05)")
			e.addColorStop(1, "rgba(0,0,0,0.6)")
			g.fillStyle = e
			g.fillRect(w * 0.5, 0, w, ah)
			g.fillStyle = "#4a3a62"
			g.fillRect(w * 0.3, ah - (34 * JS.un(JS.idx(p, 1))), w * 1.4, 34 * JS.un(JS.idx(p, 1)))
		CutsceneKit.csArt("pillarR" + JS.s(i), ((CutsceneKit.csW / 2.0) + JS.un(JS.idx(p, 0))) - w, foot - h, w * 2, h + (20 * JS.un(JS.idx(p, 1))), _fn13)
		for sd in JS.iter([-1, 1]):
			var x = (CutsceneKit.csW / 2.0) + (sd * JS.un(JS.idx(p, 0)))
			var e = JS.idx(CutsceneKit.CS_ELEMENTS, (i * 2) + (1 if sd > 0 else 0))
			var bw = w * 0.5
			var by = foot - (330 * JS.un(JS.idx(p, 1)))
			var sway = sin(((CutsceneKit.csSec * 1.1) + i) + sd) * 3
			CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(e.get("c"), [30, 10, 30], 0.45), 1)
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.moveTo(x - (bw / 2.0), by)
			CutsceneKit.csCtx.lineTo(x + (bw / 2.0), by)
			CutsceneKit.csCtx.lineTo((x + (bw / 2.0)) + sway, by + (116 * JS.un(JS.idx(p, 1))))
			CutsceneKit.csCtx.lineTo(x + sway, by + (98 * JS.un(JS.idx(p, 1))))
			CutsceneKit.csCtx.lineTo((x - (bw / 2.0)) + sway, by + (116 * JS.un(JS.idx(p, 1))))
			CutsceneKit.csCtx.closePath()
			CutsceneKit.csCtx.fill()
			CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(e.get("c"), 1)
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.arc(x + (sway * 0.4), by + (44 * JS.un(JS.idx(p, 1))), bw * 0.2, 0, PI * 2)
			CutsceneKit.csCtx.fill()
			# Torch
			var ty = foot - (158 * JS.un(JS.idx(p, 1)))
			var f = 0.82 + (0.18 * sin(((CutsceneKit.csSec * 9) + (i * 2)) + sd))
			var z = JS.idx(p, 1)
			CutsceneKit.csGlow(x, ty - (12 * z), 170 * z, flame, 0.6 * f)
			CutsceneKit.csCtx.fillStyle = "#2a1a16"
			CutsceneKit.csCtx.fillRect(x - (5 * z), ty, 10 * z, 30 * z)
			CutsceneKit.csCtx.fillRect(x - (11 * z), ty - (4 * z), 22 * z, 7 * z)
			var _arr14 = JS.iter([[9, 34, flame], [6, 23, CutsceneKit.csMix(flame, [255, 230, 150], 0.6)], [3, 12, [255, 250, 226]]])
			for n in range(len(_arr14)):
				var q = _arr14[n]
				CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(JS.idx(q, 2), 0.95)
				CutsceneKit.csCtx.beginPath()
				CutsceneKit.csCtx.moveTo(x - (JS.un(JS.idx(q, 0)) * z), ty - (4 * z))
				CutsceneKit.csCtx.quadraticCurveTo(x - (JS.un(JS.idx(q, 0)) * z), ty - ((JS.un(JS.idx(q, 1)) * z) * 0.6), x + ((sin(((CutsceneKit.csSec * 7) + i) + n) * 4) * z), ty - ((4 + (JS.un(JS.idx(q, 1)) * f)) * z))
				CutsceneKit.csCtx.quadraticCurveTo(x + (JS.un(JS.idx(q, 0)) * z), ty - ((JS.un(JS.idx(q, 1)) * z) * 0.6), x + (JS.un(JS.idx(q, 0)) * z), ty - (4 * z))
				CutsceneKit.csCtx.closePath()
				CutsceneKit.csCtx.fill()
			CutsceneKit.csDrift(5, (i * 9) + (sd * 3), x - (14 * z), ty - (130 * z), 28 * z, 120 * z, 0, -46, flame, 3 * z, 0.9)

func csThrone(x = null, y = null, s = null):
	var _fn15 = func(g = null, w = null, h = null):
		g.scale(s, s)
		g.fillStyle = "#170c1f"
		for p in JS.iter([[-52, 0.3], [-28, 0.7], [0, 1], [28, 0.7], [52, 0.3]]):
			g.beginPath()
			g.moveTo((90 + JS.un(JS.idx(p, 0))) - 16, 90)
			g.lineTo(90 + JS.un(JS.idx(p, 0)), 70 - (JS.un(JS.idx(p, 1)) * 68))
			g.lineTo((90 + JS.un(JS.idx(p, 0))) + 16, 90)
			g.closePath()
			g.fill()
		CutsceneKit.csBricks(g, 24, 74, 132, 140, 20, [46, 28, 56], 90)
		g.fillStyle = "#5c1024"
		g.fillRect(46, 92, 88, 110)
		g.fillStyle = "rgba(255,90,90,0.16)"
		g.fillRect(46, 92, 88, 4)
		CutsceneKit.csBricks(g, 6, 140, 30, 74, 18, [66, 44, 76], 91)
		CutsceneKit.csBricks(g, 144, 140, 30, 74, 18, [66, 44, 76], 92)
		g.fillStyle = "#b8863a"
		g.fillRect(4, 134, 34, 7)
		g.fillRect(142, 134, 34, 7)
		g.fillRect(24, 72, 132, 4)
	CutsceneKit.csArt("throne" + JS.s(s), x - (90 * s), y - (214 * s), 180 * s, 216 * s, _fn15)
