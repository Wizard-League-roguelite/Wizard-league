# Cutscene — generated from js/rendering/cutscene.js by tools/js2gd.js
extends Node

var HERO = "Water"
var NIGHT = null
var PORTAL = null
var FALL = null
var VEIL = null
var SCENES = null

func _boot():
	# ===== cutscene.js =====
	# Opening cinematic, played on the first run of a new save.
	# The Mirewood → the doorway → the reflection → the fall → the Veil → the staff → title → the road ahead.
	# Captions only say what the player can see. What it means is left for them to work out.
	# Player, camera and drawing helpers are in cutsceneKit.js.
	# blue robes, as on the lobby map before an element is chosen
	NIGHT = {"id": "night", "shade": [16, 18, 48], "k": 0.42, "rim": [176, 188, 255], "side": 1}
	PORTAL = {"id": "portal", "shade": [26, 10, 58], "k": 0.5, "rim": [220, 150, 255], "side": 1}
	FALL = {"id": "fall", "shade": [60, 20, 120], "k": 0.35, "rim": [255, 224, 255], "side": 1}
	VEIL = {"id": "veil", "shade": [24, 12, 58], "k": 0.34, "rim": [226, 160, 255], "side": -1}
	SCENES = [
		{
			"d": 13.5,
			"draw": drawWoods,
			"snd": "opening_1",
			"fadeIn": 1.4,
			"caps": [
				[0.05, 0.37, "Your staff had snapped that morning."],
				[0.41, 0.7, "You had tried glue.  You had tried string."],
				[0.74, 0.97, "A wizard without a staff is just someone in a hat."],
			],
		},
		{
			"d": 10.5,
			"draw": drawDoorway,
			"snd": "opening_2",
			"caps": [
				[0.06, 0.44, "You had walked this path a hundred times."],
				[0.5, 0.96, "There had never been a door."],
			],
		},
		{
			"d": 7,
			"draw": drawReflection,
			"snd": "opening_3",
			"fadeOut": 0.35,
			"fadeCol": [246, 226, 255],
			"caps": [[0.08, 0.42, "It was perfect."], [0.52, 0.94, "It looked like it had been waiting."]],
		},
		{
			"d": 4.2,
			"draw": drawFall,
			"snd": "opening_4",
			"fadeIn": 0.4,
			"fadeOut": 0.05,
			"fadeCol": [246, 226, 255],
			"caps": [[0.16, 0.8, "You reached for it."]],
		},
		{
			"d": 13,
			"draw": drawArrival,
			"snd": "opening_5",
			"fadeIn": 0.8,
			"fadeOut": 0.5,
			"caps": [
				[0.24, 0.52, "Somewhere, a bell was ringing."],
				[0.57, 0.96, "The door was gone.  So was the forest."],
			],
		},
		{
			"d": 9.5,
			"draw": drawStaff,
			"snd": "opening_6",
			"fadeIn": 0.5,
			"caps": [
				[0.04, 0.44, "The staff had come through with you."],
				[0.53, 0.97, "It was warm, as if someone had only just let go."],
			],
		},
		{"d": 5.5, "draw": drawTitle, "snd": "opening_7", "fadeIn": 0.3, "caps": []},
		{
			"d": 8.5,
			"draw": drawRoad,
			"snd": "opening_8",
			"fadeOut": 1,
			"caps": [
				[0.08, 0.44, "Everyone was walking to the castle."],
				[0.5, 0.94, "No one could tell you how long they had been walking."],
			],
		},
	]

# One line of pines, painted once and then moved as a layer
func pines(key = null, base = null, h = null, count = null, col = null, lit = null, seed_ = null):
	var n = max(6, JS.round(((count * CutsceneKit.csW) / 1280.0) / float(CutsceneKit.csK)))
	var x0 = (-CutsceneKit.csW) * 0.25
	var w = CutsceneKit.csW * 1.95
	var _fn1 = func(g = null, aw = null, ah = null):
		for i in range(ceili(n)):
			var ph = h * (0.68 + (CutsceneKit.csHash(seed_ + i) * 0.5))
			CutsceneKit.csPine(g, ((i + (CutsceneKit.csHash((seed_ + i) + 60) * 0.7)) / float(n)) * aw, (h * 1.25) + (ph * 0.1), ph, CutsceneKit.csMix(col, [0, 0, 0], CutsceneKit.csHash((seed_ + i) + 30) * 0.18), lit)
		g.fillStyle = CutsceneKit.csRgb(col, 1)
		g.fillRect(0, h * 1.25, aw, CutsceneKit.csH * 0.5)
	CutsceneKit.csArt(key, x0, base - (h * 1.25), w, (h * 1.25) + (CutsceneKit.csH * 0.5), _fn1)

func forestFloor(key = null, base = null, path = null):
	var _fn2 = func(g = null, w = null, h = null):
		var grd = g.createLinearGradient(0, 0, 0, h * 0.6)
		grd.addColorStop(0, "#222a55")
		grd.addColorStop(1, "#0a0c20")
		g.fillStyle = grd
		g.fillRect(0, 14, w, h)
		if JS.t(path):
			g.fillStyle = "rgba(126,116,150,0.22)"
			g.fillRect(0, 24, w, 34)
			for i in range(130):
				g.fillStyle = CutsceneKit.csRgb([150, 142, 186], 0.08 + (CutsceneKit.csHash(i) * 0.14))
				g.fillRect(CutsceneKit.csHash(i + 4) * w, 26 + (CutsceneKit.csHash(i + 8) * 28), 8 + (CutsceneKit.csHash(i + 2) * 16), 4)
		for i in range(240):
			var gx = CutsceneKit.csHash(i + 20) * w
			var gh = 8 + (CutsceneKit.csHash(i + 31) * 14)
			var gy = (16 if JS.t(JS.mod(i, 3)) else 74 + (CutsceneKit.csHash(i + 77) * 30))
			g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([38, 58, 92], [20, 26, 58], CutsceneKit.csHash(i + 5)), 1)
			g.beginPath()
			g.moveTo(gx - 3, gy + 2)
			g.lineTo(gx + ((CutsceneKit.csHash(i) - 0.5) * 12), gy - gh)
			g.lineTo(gx + 3, gy + 2)
			g.closePath()
			g.fill()
	CutsceneKit.csArt(key, (-CutsceneKit.csW) * 0.3, base - 14, CutsceneKit.csW * 2.1, CutsceneKit.csH * 0.6, _fn2)

func nearTrunks(key = null, seed_ = null, n = null, xs = null):
	var _fn3 = func(g = null, w = null, h = null):
		g.fillStyle = "#05060f"
		for i in range(ceili(n)):
			var x = (((xs[i] + 0.4) / 2.6) * w if JS.t(xs) else (((i + 0.2) + (CutsceneKit.csHash(seed_ + i) * 0.5)) / float(n)) * w)
			var tw = 26 + (CutsceneKit.csHash((seed_ + i) + 9) * 24)
			g.beginPath()
			g.moveTo(x - (tw * 0.4), 0)
			g.lineTo(x + (tw * 0.4), 0)
			g.lineTo(x + (tw * 0.55), h * 0.72)
			g.lineTo(x + (tw * 1.3), h)
			g.lineTo(x - (tw * 1.3), h)
			g.lineTo(x - (tw * 0.55), h * 0.72)
			g.closePath()
			g.fill()
			for b in range(4):
				var by = h * (0.4 + (b * 0.08))
				var sd = (1 if JS.t(JS.mod(b, 2)) else -1)
				g.beginPath()
				g.moveTo(x, by)
				g.lineTo(x + ((sd * tw) * 3), (by - 40) + (CutsceneKit.csHash(b + i) * 70))
				g.lineTo(x, by + 16)
				g.closePath()
				g.fill()
	CutsceneKit.csArt(key, (-CutsceneKit.csW) * 0.4, (-CutsceneKit.csH) * 0.9, CutsceneKit.csW * 2.6, CutsceneKit.csH * 2.1, _fn3)

# ── 1. The Mirewood ─────────────────────────────────────────────────────────
func drawWoods(t = null, s = null):
	var gy = CutsceneKit.csH * (0.62 if JS.t(CutsceneKit.csTall) else 0.71)
	var px = 5.2 * CutsceneKit.csK
	var tilt = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.5, 5))
	var go = CutsceneKit.csRange(s, 1.5, 12.4)
	var camX = (go * CutsceneKit.csW) * 0.62
	CutsceneKit.csCam(camX, ((-CutsceneKit.csH) * 0.42) * (1 - tilt), 1 + (0.1 * tilt), 0, 0)
	CutsceneKit.csFill([[0, "#0b1238"], [0.45, "#26306e"], [0.72, "#5a5296"], [1, "#2a2458"]])
	CutsceneKit.csDepth(0.12)
	CutsceneKit.csStars(110, CutsceneKit.csH * 0.75, 0.9)
	CutsceneKit.csMoon(CutsceneKit.csW * 0.72, CutsceneKit.csH * 0.02, 58 * CutsceneKit.csK)
	for i in range(4):
		CutsceneKit.csCloud(((CutsceneKit.csFrac(CutsceneKit.csHash(i + 3) + (CutsceneKit.csSec * 0.004)) * CutsceneKit.csW) * 1.4) - (CutsceneKit.csW * 0.1), CutsceneKit.csH * (0.02 + (i * 0.12)), 420, [120, 126, 200], 0.1)
	CutsceneKit.csDepth(0.2)
	pines("p1", gy - 70, 190 * CutsceneKit.csK, 30, [72, 74, 140], null, 1)
	CutsceneKit.csHaze(gy - 210, 230, [130, 130, 210], 0.34)
	CutsceneKit.csDepth(0.38)
	pines("p2", gy - 44, 270 * CutsceneKit.csK, 22, [48, 52, 110], [130, 140, 220], 2)
	CutsceneKit.csHaze(gy - 160, 190, [104, 104, 190], 0.32)
	CutsceneKit.csDepth(0.62)
	pines("p3", gy - 16, 340 * CutsceneKit.csK, 15, [28, 32, 76], [104, 116, 200], 3)
	CutsceneKit.csFlat()
	for i in range(4):
		CutsceneKit.csShaft(CutsceneKit.csW * (0.95 - (i * 0.13)), 0, 24, 150, CutsceneKit.csH * 0.8, (-CutsceneKit.csW) * 0.24, [176, 186, 255], (0.1 + (0.03 * sin((CutsceneKit.csSec * 0.6) + (i * 2)))) * tilt)
	CutsceneKit.csDepth(1)
	forestFloor("floor", gy, true)
	CutsceneKit.csHaze(gy - 60, 120, [96, 96, 180], 0.22)
	# The wizard and his lantern
	var walking = s < 12.4
	var x = ((CutsceneKit.csW * 0.3) + camX) + ((go * CutsceneKit.csW) * 0.12)
	var y = gy + 32
	CutsceneKit.csGlow(x + (60 * CutsceneKit.csK), y - (58 * CutsceneKit.csK), 210 * CutsceneKit.csK, [255, 176, 84], 0.5 + (0.05 * sin(CutsceneKit.csSec * 9)))
	CutsceneKit.csShadow(x, y, 58 * CutsceneKit.csK, 0.4)
	CutsceneKit.csFig("young", HERO, NIGHT, x, y + CutsceneKit.csBob(2.6, px, walking), px, {"bare": true, "step": CutsceneKit.csStep(5.2, walking)})
	# His old staff, snapped in two: a stump in one hand, the rest hanging by a splinter
	var bx = x - (px * 9)
	var by = (y - (px * 13)) + CutsceneKit.csBob(2.6, px, walking)
	var hang = 2.5 + (sin((CutsceneKit.csSec * 5.2) * PI) * 0.14 if walking else 0)
	CutsceneKit.csCtx.fillStyle = "#7a5230"
	CutsceneKit.csCtx.fillRect(bx - (px / 2.0), by - (px * 5), px, px * 14)
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(bx, by - (px * 5))
	CutsceneKit.csCtx.rotate(hang)
	CutsceneKit.csCtx.fillStyle = "#7a5230"
	CutsceneKit.csCtx.fillRect((-px) / 2.0, (-px) * 11, px, px * 11)
	CutsceneKit.csCtx.fillStyle = "#4a4460"
	CutsceneKit.csCtx.fillRect(-px, (-px) * 13, px * 2, px * 2)
	CutsceneKit.csCtx.restore()
	CutsceneKit.csCtx.fillStyle = "#e0b27a"
	CutsceneKit.csCtx.fillRect(bx - (px / 2.0), by - (px * 6), px * 0.5, px)
	CutsceneKit.csCtx.fillRect(bx, by - (px * 5.4), px * 0.5, px * 0.5)
	var lx = x + (58 * CutsceneKit.csK)
	var ly = (y - (62 * CutsceneKit.csK)) + (sin(CutsceneKit.csSec * 5) * 3)
	CutsceneKit.csCtx.fillStyle = "#3a2a1c"
	CutsceneKit.csCtx.fillRect(lx - 9, ly - 16, 18, 5)
	CutsceneKit.csCtx.fillRect(lx - 9, ly + 11, 18, 5)
	CutsceneKit.csCtx.fillStyle = "#ffd98c"
	CutsceneKit.csCtx.fillRect(lx - 7, ly - 11, 14, 22)
	CutsceneKit.csDrift(30, 5, camX - 40, gy - 230, CutsceneKit.csW + 80, 260, 9, -14, [255, 226, 140], 4, 0.9)
	CutsceneKit.csDepth(1.5)
	nearTrunks("near", 4, (3 if JS.t(CutsceneKit.csTall) else 4))

# ── 2. The doorway ──────────────────────────────────────────────────────────
func clearing(gy = null):
	CutsceneKit.csFill([[0, "#080c2a"], [0.5, "#1c1e54"], [0.8, "#3a2f72"], [1, "#181338"]])
	CutsceneKit.csDepth(0.1)
	CutsceneKit.csStars(80, CutsceneKit.csH * 0.6, 0.8)
	CutsceneKit.csDepth(0.3)
	pines("c1", gy - 40, 250 * CutsceneKit.csK, 22, [44, 42, 100], null, 21)
	CutsceneKit.csHaze(gy - 170, 200, [96, 70, 190], 0.3)
	CutsceneKit.csDepth(0.6)
	pines("c2", gy - 14, 330 * CutsceneKit.csK, 14, [24, 24, 64], [120, 70, 200], 22)
	CutsceneKit.csDepth(1)
	forestFloor("cfloor", gy, false)

func drawDoorway(t = null, s = null):
	var gy = CutsceneKit.csH * (0.6 if JS.t(CutsceneKit.csTall) else 0.71)
	var px = 5.2 * CutsceneKit.csK
	var power = CutsceneKit.csInOut(CutsceneKit.csRange(s, 1.6, 7.5))
	var doorH = (470 if JS.t(CutsceneKit.csTall) else 440)
	var doorX = CutsceneKit.csW * (0.6 if JS.t(CutsceneKit.csTall) else 0.62)
	CutsceneKit.csCam(CutsceneKit.csLerp(-60, (24 if JS.t(CutsceneKit.csTall) else 50), CutsceneKit.csInOut(t)), CutsceneKit.csLerp(20, -10, t), CutsceneKit.csLerp(1, 1.2, CutsceneKit.csInOut(t)), 0, power * 1.2)
	clearing(gy)
	# Light spilling onto the clearing
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(doorX, gy + 26)
	CutsceneKit.csCtx.scale(1, 0.24)
	CutsceneKit.csGlow(0, 0, 460, [170, 90, 255], 0.75 * power)
	CutsceneKit.csCtx.restore()
	CutsceneKit.csPortal(doorX, gy + 18, doorH, power, true)
	# Someone's staff, standing in the light
	var show = CutsceneKit.csInOut(CutsceneKit.csRange(s, 5.2, 7.2))
	if show > 0:
		CutsceneKit.csCtx.save()
		CutsceneKit.csCtx.globalAlpha = show
		CutsceneKit.csStaff(doorX, (gy - 34) + (sin(CutsceneKit.csSec * 1.3) * 5), doorH * 0.52, 0, 0.75 * show)
		CutsceneKit.csCtx.restore()
	# Motes pulled into the opening
	for i in range(46):
		var k = CutsceneKit.csFrac(CutsceneKit.csHash(i) + (CutsceneKit.csSec * 0.16))
		var a = (CutsceneKit.csHash(i + 70) * PI) * 2
		var r = ((1 - k) * 430) + 14
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([228, 180, 255], power * sin(k * PI))
		CutsceneKit.csCtx.fillRect(doorX + (cos(a + (k * 2)) * r), (gy - (doorH * 0.42)) + ((sin(a + (k * 2)) * r) * 0.62), 4, 4)
	var walk = CutsceneKit.csRange(s, 0.3, 3.2)
	var moving = s < 3.2
	var x = CutsceneKit.csLerp(-60, CutsceneKit.csW * (0.2 if JS.t(CutsceneKit.csTall) else 0.3), walk)
	var y = gy + 40
	CutsceneKit.csShadow(x, y, 58 * CutsceneKit.csK, 0.45)
	CutsceneKit.csFig("young", HERO, PORTAL, x, y + CutsceneKit.csBob(2.6, px, moving), px, {"bare": true, "step": CutsceneKit.csStep(5.2, moving)})
	CutsceneKit.csHaze(gy - 20, 120, [120, 70, 210], 0.24 + (power * 0.14))
	CutsceneKit.csDepth(1.45)
	nearTrunks("dnear", 13, 2, ([-0.02, 1.12] if JS.t(CutsceneKit.csTall) else [0.05, 1.06]))

# ── 3. The reflection ───────────────────────────────────────────────────────
func drawReflection(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var cy = CutsceneKit.csH * 0.46
	var other = CutsceneKit.csInOut(CutsceneKit.csRange(s, 3.3, 4.6))
	CutsceneKit.csCam(0, 0, 1 + (0.12 * CutsceneKit.csInOut(t)), 0, other * 2)
	CutsceneKit.csFill([[0, "#1a0640"], [0.5, "#5a1fae"], [1, "#160434"]])
	CutsceneKit.csDepth(0.5)
	CutsceneKit.csGlow(cx, cy, CutsceneKit.csH * 0.75, [210, 130, 255], 0.6)
	# Ripples across the surface
	for i in range(7):
		var k = CutsceneKit.csFrac((i / 7.0) + (CutsceneKit.csSec * 0.1))
		CutsceneKit.csRing(cx, cy, 60 + ((k * CutsceneKit.csW) * 0.6), 0.8, [240, 206, 255], 0.34 * sin(k * PI), 3)
	# Someone stands behind the reflection, with nothing in his hands
	if other > 0:
		var hp = (19 if JS.t(CutsceneKit.csTall) else 22)
		var hx = cx - (120 if JS.t(CutsceneKit.csTall) else 210)
		CutsceneKit.csGlow(hx, cy - 60, 460, [8, 0, 24], 0.9 * other)
		CutsceneKit.csFig("dark", "", {"id": "behind", "shade": [30, 10, 66], "k": 0.6, "rim": [214, 170, 255], "side": 1}, hx, (cy + (hp * 21)) + ((1 - other) * 40), hp, {"a": other * 0.92})
	CutsceneKit.csDepth(1)
	var px = (13 if JS.t(CutsceneKit.csTall) else 15)
	var wob = sin(CutsceneKit.csSec * 1.7) * 3
	CutsceneKit.csFig("young", HERO, {"id": "mirror", "shade": [44, 14, 96], "k": 0.3, "rim": [244, 206, 255], "side": -1}, cx + wob, cy + (px * 20), px, {"flip": true, "a": 0.96})
	CutsceneKit.csGlow((cx + wob) + (px * 9), cy - (px * 10), 190, [226, 160, 255], 0.55 + (0.35 * other))
	CutsceneKit.csDepth(1.3)
	var _arr4 = JS.iter(JS.slice(CutsceneKit.CS_RUNES, 0, 10))
	for i in range(len(_arr4)):
		var r = _arr4[i]
		var a = (CutsceneKit.csSec * 0.22) + ((i * PI) / 5.0)
		var rr = min(CutsceneKit.csW * 0.44, CutsceneKit.csH * 0.46)
		CutsceneKit.csCtx.font = "40px serif"
		CutsceneKit.csCtx.textAlign = "center"
		CutsceneKit.csCtx.textBaseline = "middle"
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([240, 206, 255], 0.55 * CutsceneKit.csRange(s, 0.6, 1.8))
		CutsceneKit.csCtx.fillText(r, cx + (cos(a) * rr), cy + ((sin(a) * rr) * 0.86))
	CutsceneKit.csFlat()
	CutsceneKit.csDrift(26, 77, 0, 0, CutsceneKit.csW, CutsceneKit.csH, 6, -30, [255, 220, 255], 4, 0.7)

# ── 4. The fall ─────────────────────────────────────────────────────────────
func drawFall(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var cy = CutsceneKit.csH * 0.48
	var R = JS.hypot([CutsceneKit.csW, CutsceneKit.csH]) * 0.6
	CutsceneKit.csCam(0, 0, 1, sin(CutsceneKit.csSec * 0.9) * 0.08, 5 * (1 - t))
	CutsceneKit.csFill([[0, "#12032e"], [0.5, "#2c0a66"], [1, "#12032e"]])
	CutsceneKit.csDepth(1)
	CutsceneKit.csGlow(cx, cy, R * 0.9, [150, 70, 255], 0.7)
	# Tunnel rings rushing past
	for i in range(12):
		var k = CutsceneKit.csFrac((i / 12.0) + (s * 0.42))
		var r = ((pow(k, 2.4) * R) * 1.3) + 8
		CutsceneKit.csRing(cx + ((sin(i + s) * 26) * (1 - k)), cy + ((cos((i * 2) + s) * 20) * (1 - k)), r, 0.86, ([226, 160, 255] if JS.t(JS.mod(i, 2)) else [120, 80, 255]), 0.85 * sin(k * PI), 2 + (k * 16))
	# Streaks in the colours of the eight elements
	for i in range(64):
		var k = CutsceneKit.csFrac(CutsceneKit.csHash(i) + (s * (0.6 + (CutsceneKit.csHash(i + 9) * 0.6))))
		var a = ((CutsceneKit.csHash(i + 40) * PI) * 2) + (s * 0.5)
		var r0 = (pow(k, 2) * R) + 30
		var r1 = (r0 + 16) + (k * 190)
		CutsceneKit.csCtx.strokeStyle = CutsceneKit.csRgb(JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(i, 8)).get("c"), 0.8 * sin(k * PI))
		CutsceneKit.csCtx.lineWidth = 1.5 + (k * 4)
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(cx + (cos(a) * r0), cy + (sin(a) * r0))
		CutsceneKit.csCtx.lineTo(cx + (cos(a) * r1), cy + (sin(a) * r1))
		CutsceneKit.csCtx.stroke()
	CutsceneKit.csCtx.textAlign = "center"
	CutsceneKit.csCtx.textBaseline = "middle"
	for i in range(16):
		var k = CutsceneKit.csFrac((i / 16.0) + (s * 0.3))
		var a = (i * 2.4) + (s * 0.9)
		var r = (pow(k, 1.8) * R) + 40
		CutsceneKit.csCtx.font = JS.s(JS.round(16 + (k * 70))) + "px serif"
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([255, 236, 255], 0.8 * sin(k * PI))
		CutsceneKit.csCtx.fillText(CutsceneKit.CS_RUNES[i], cx + (cos(a) * r), cy + (sin(a) * r))
	CutsceneKit.csGlow(cx, cy, 190, [255, 236, 255], 0.75)
	var px = CutsceneKit.csLerp(12, 2.6, CutsceneKit.csInOut(t)) * CutsceneKit.csK
	CutsceneKit.csFig("young", HERO, FALL, cx + (sin(s * 2.1) * 34), (cy + (px * 14)) + (cos(s * 1.7) * 20), px, {"bare": true, "rot": s * 2.3})
	# The new staff tumbles just out of reach
	CutsceneKit.csStaff(cx + ((cos(s * 1.4) * px) * 24), (cy + (px * 14)) + ((sin(s * 1.4) * px) * 12), px * 29, s * 2.9, 0.8)
	CutsceneKit.csFlat()
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([246, 226, 255], pow(CutsceneKit.csRange(t, 0.82, 1), 2))
	CutsceneKit.csCtx.fillRect(0, 0, CutsceneKit.csW, CutsceneKit.csH)

# ── The Veil: sky, dial, castle and meadow, shared by scenes 5, 6 and 8 ──────
func drawVeil(gy = null, castleS = null, dialA = null):
	CutsceneKit.csFill([[0, "#0c0530"], [0.4, "#2b0f62"], [0.68, "#74338f"], [0.8, "#a84a7c"], [1, "#1c0c3c"]])
	CutsceneKit.csDepth(0.08)
	CutsceneKit.csStars(120, CutsceneKit.csH * 0.6, 1)
	# Aurora in the eight element colours
	var _arr5 = JS.iter(CutsceneKit.CS_ELEMENTS)
	for i in range(len(_arr5)):
		var e = _arr5[i]
		var x = ((CutsceneKit.csW * (i + 0.5)) / 8.0) + (sin((CutsceneKit.csSec * 0.35) + i) * 26)
		var lean = sin((CutsceneKit.csSec * 0.25) + (i * 1.3)) * 60
		var a = 0.075 + (0.025 * sin((CutsceneKit.csSec * 0.7) + (i * 1.7)))
		for k in JS.iter([0.35, 0.7, 1.05, 1.4]):
			CutsceneKit.csShaft(x, (-CutsceneKit.csH) * 0.35, (CutsceneKit.csW * 0.12) * k, (CutsceneKit.csW * 0.26) * k, CutsceneKit.csH * 1.02, lean, e.get("c"), a)
	var dr = min(CutsceneKit.csW * 0.42, CutsceneKit.csH * 0.33)
	CutsceneKit.csDial(CutsceneKit.csW / 2.0, gy - (CutsceneKit.csH * 0.36), dr, [236, 200, 255], dialA, CutsceneKit.csSec * 0.09)
	CutsceneKit.csDepth(0.3)
	var _fn7 = func(g = null, w = null, h = null):
		var _arr6 = JS.iter([[0, "#3c1c64", 70, 0.011], [30, "#29144e", 52, 0.017]])
		for n in range(len(_arr6)):
			var l = _arr6[n]
			g.fillStyle = JS.idx(l, 1)
			g.beginPath()
			g.moveTo(0, h)
			for x in range(0, floori(w) + 1, 12):
				g.lineTo(x, ((80 + JS.un(JS.idx(l, 0))) - ((sin((x * JS.un(JS.idx(l, 3))) + (n * 2)) * JS.un(JS.idx(l, 2))) * 0.5)) - ((sin(((x * JS.un(JS.idx(l, 3))) * 2.3) + n) * JS.un(JS.idx(l, 2))) * 0.4))
			g.lineTo(w, h)
			g.closePath()
			g.fill()
	CutsceneKit.csArt("hills", (-CutsceneKit.csW) * 0.25, gy - 150, CutsceneKit.csW * 1.5, CutsceneKit.csH * 0.8, _fn7)
	CutsceneKit.csDepth(0.5)
	CutsceneKit.csCtx.fillStyle = "#1b1440"
	CutsceneKit.csCtx.fillRect((-CutsceneKit.csW) * 0.5, gy + 2, CutsceneKit.csW * 2, CutsceneKit.csH)
	CutsceneKit.csCastle(CutsceneKit.csW / 2.0, gy + 6, castleS, 0)
	CutsceneKit.csHaze(gy - 90, 150, [200, 100, 190], 0.3)
	CutsceneKit.csDepth(1)
	var _fn8 = func(g = null, w = null, h = null):
		var m = g.createLinearGradient(0, 0, 0, h * 0.7)
		m.addColorStop(0, "#2c3a5e")
		m.addColorStop(0.4, "#1c2446")
		m.addColorStop(1, "#0c0c24")
		g.fillStyle = m
		g.beginPath()
		g.moveTo(0, h)
		for x in range(0, floori(w) + 1, 16):
			g.lineTo(x, 24 + (sin(x * 0.007) * 9))
		g.lineTo(w, h)
		g.closePath()
		g.fill()
		# The road to the castle, narrowing into the distance
		g.fillStyle = "#54486e"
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
				g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([124, 108, 156], [44, 36, 66], CutsceneKit.csHash((r * 9) + i)), 0.8)
				g.fillRect(((w / 2.0) - hw) + ((((i + (CutsceneKit.csHash(r + (i * 3)) * 0.6)) / 9.0) * hw) * 2), y, hw / 6.0, sz)
		for i in range(420):
			var gy2 = 30 + ((pow(CutsceneKit.csHash(i + 6), 1.5) * h) * 0.7)
			var gx = CutsceneKit.csHash(i) * w
			var k = (gy2 - 20) / float(h)
			if abs(gx - (w / 2.0)) < (20 + (k * 230)):
				continue
			var gh = 6 + (k * 30)
			g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([84, 108, 150], [26, 34, 70], CutsceneKit.csHash(i + 3)), 1)
			g.beginPath()
			g.moveTo((gx - 1) - (k * 4), gy2)
			g.lineTo(gx + ((CutsceneKit.csHash(i + 1) - 0.5) * gh), gy2 - gh)
			g.lineTo((gx + 1) + (k * 4), gy2)
			g.closePath()
			g.fill()
	CutsceneKit.csArt("meadow", (-CutsceneKit.csW) * 0.4, gy - 24, CutsceneKit.csW * 1.8, CutsceneKit.csH * 0.8, _fn8)

# ── 5. Waking in The Veil ───────────────────────────────────────────────────
func drawArrival(t = null, s = null):
	var gy = CutsceneKit.csH * (0.54 if JS.t(CutsceneKit.csTall) else 0.62)
	var px = 5 * CutsceneKit.csK
	var hit = 2.3
	var fall = CutsceneKit.csRange(s, 0.5, hit)
	var after = s - hit
	var up = 1 - CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.6, 2.2))
	CutsceneKit.csCam(0, ((-CutsceneKit.csH) * 0.24) * up, 1 + (0.1 * CutsceneKit.csInOut(CutsceneKit.csRange(s, 3, 12))), 0, (16 * exp((-after) * 4) if after > 0 else 0))
	drawVeil(gy, (0.62 if JS.t(CutsceneKit.csTall) else 0.7), 0.16 + (0.34 * CutsceneKit.csRange(s, 5, 8)))
	var x = CutsceneKit.csW / 2.0
	var y = gy + (CutsceneKit.csH * (0.11 if JS.t(CutsceneKit.csTall) else 0.15))
	if fall < 1:
		var fy = CutsceneKit.csLerp((-CutsceneKit.csH) * 0.5, y, fall * fall)
		CutsceneKit.csGlow(x, fy - 60, 170, [206, 130, 255], 0.8)
		CutsceneKit.csShaft(x, fy - 520, 6, 74, 470, 0, [214, 150, 255], 0.05)
		CutsceneKit.csCtx.fillStyle = "rgba(224,170,255,0.5)"
		for i in range(7):
			CutsceneKit.csCtx.fillRect((x - 50) + (i * 16), (fy - 210) - (CutsceneKit.csHash(i) * 170), 4, 130)
		CutsceneKit.csFig("young", HERO, VEIL, x, fy, px, {"bare": true, "rot": 2.6 + (fall * 4)})
	else:
		CutsceneKit.csRing(x, y, 40 + (CutsceneKit.csOut(after / 1.3) * 430), 0.24, [226, 170, 255], 0.8 * (1 - CutsceneKit.csRange(after, 0, 1.3)), 7)
		CutsceneKit.csDust(x, y, after, 260 * CutsceneKit.csK, [160, 130, 200])
		CutsceneKit.csBurst(x, y - 10, after, 34, 200, 560, 160, 1.5, [230, 184, 255], 6)
		var rise = CutsceneKit.csInOut(CutsceneKit.csRange(after, 1.6, 3))
		CutsceneKit.csShadow(x, y, 60 * CutsceneKit.csK, 0.45)
		CutsceneKit.csFig("young", HERO, VEIL, x, y + (((1 - rise) * px) * 9), px, {"bare": true, "rot": 1.5 * (1 - rise), "flip": (s > 7.4 and s < 9.4)})
	CutsceneKit.csDrift(34, 31, 0, gy - 260, CutsceneKit.csW, 520, 5, -16, [236, 190, 255], 4, 0.75)

# ── 6. The staff ────────────────────────────────────────────────────────────
func drawStaff(t = null, s = null):
	var gy = CutsceneKit.csH * (0.54 if JS.t(CutsceneKit.csTall) else 0.62)
	var px = 5 * CutsceneKit.csK
	var take = 4.6
	var got = s >= take
	var after = s - take
	var x = CutsceneKit.csW / 2.0
	var y = gy + (CutsceneKit.csH * (0.11 if JS.t(CutsceneKit.csTall) else 0.15))
	CutsceneKit.csCam(0, (60 if JS.t(CutsceneKit.csTall) else 72), CutsceneKit.csLerp(1.1, (1.35 if JS.t(CutsceneKit.csTall) else 1.6), CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 5))), 0, (9 * exp((-after) * 3.5) if got else 0))
	drawVeil(gy, (0.62 if JS.t(CutsceneKit.csTall) else 0.7), 0.4)
	CutsceneKit.csShadow(x, y, 60 * CutsceneKit.csK, 0.45)
	var handX = x - (px * 9)
	var len_ = px * 29
	if not got:
		# Lying in the grass, then rising to his hand
		var lift = CutsceneKit.csInOut(CutsceneKit.csRange(s, 2.8, take))
		var sx = CutsceneKit.csLerp(x - (110 if JS.t(CutsceneKit.csTall) else 150), handX, lift)
		var sy = CutsceneKit.csLerp(y + 12, y - (len_ / 2.0), lift)
		var an = CutsceneKit.csLerp(1.42, 0, lift)
		CutsceneKit.csGlow(sx, sy, 130 + (30 * sin(CutsceneKit.csSec * 4)), [206, 130, 255], 0.35 + (0.5 * CutsceneKit.csRange(s, 0.8, 3)))
		CutsceneKit.csCtx.save()
		CutsceneKit.csCtx.translate(sx, sy)
		CutsceneKit.csCtx.rotate(an)
		CutsceneKit.csCtx.fillStyle = "#8a5a2c"
		CutsceneKit.csCtx.fillRect((-px) / 2.0, (-len_) / 2.0, px, len_)
		CutsceneKit.csCtx.fillStyle = "#c98e4e"
		CutsceneKit.csCtx.fillRect((-px) / 2.0, (-len_) / 2.0, px * 0.35, len_)
		CutsceneKit.csCtx.fillStyle = "#f2ccff"
		CutsceneKit.csCtx.fillRect(-px, ((-len_) / 2.0) - (px * 2), px * 2, px * 2)
		CutsceneKit.csCtx.restore()
		CutsceneKit.csFig("young", HERO, VEIL, x, y, px, {"bare": true})
	else:
		var top = y - (px * 30)
		for i in range(12):
			var a = (((i / 12.0) * PI) * 2) + (CutsceneKit.csSec * 0.14)
			var l = 560 * CutsceneKit.csOut(after / 0.8)
			CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([232, 186, 255], 0.17 * (1 - CutsceneKit.csRange(after, 1.4, 3.4)))
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.moveTo(handX, top)
			CutsceneKit.csCtx.lineTo(handX + (cos(a) * l), top + (sin(a) * l))
			CutsceneKit.csCtx.lineTo(handX + (cos(a + 0.16) * l), top + (sin(a + 0.16) * l))
			CutsceneKit.csCtx.closePath()
			CutsceneKit.csCtx.fill()
		CutsceneKit.csRing(handX, top, 20 + (CutsceneKit.csOut(after / 1.1) * 620), 1, [246, 214, 255], 0.9 * (1 - CutsceneKit.csRange(after, 0, 1.1)), 8)
		CutsceneKit.csBurst(handX, top, after, 40, 300, 520, 120, 1.6, [246, 206, 255], 6)
		CutsceneKit.csFig("young", HERO, VEIL, x, y, px, {})
		CutsceneKit.csGlow(handX, top, 150, [220, 150, 255], 0.85)
		CutsceneKit.csCtx.fillStyle = "#fff4ff"
		CutsceneKit.csCtx.fillRect(handX - (px * 0.9), top - px, px * 1.8, px * 1.8)
	CutsceneKit.csDrift(28, 31, 0, gy - 260, CutsceneKit.csW, 520, 5, -16, [236, 190, 255], 4, 0.75)

# ── 7. Title ────────────────────────────────────────────────────────────────
func drawTitle(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var cy = CutsceneKit.csH * 0.42
	var R = min(CutsceneKit.csW * 0.43, CutsceneKit.csH * 0.36)
	CutsceneKit.csCam(0, 0, 1 + (0.05 * t), 0, (7 * exp((-max(0, s - 0.55)) * 5)) * (1 if s > 0.55 else 0))
	CutsceneKit.csFill([[0, "#07031a"], [0.45, "#260d56"], [1, "#07031a"]])
	CutsceneKit.csDepth(0.3)
	CutsceneKit.csStars(110, CutsceneKit.csH, 0.8)
	CutsceneKit.csDepth(1)
	CutsceneKit.csGlow(cx, cy, R * 1.8, [130, 60, 240], 0.5)
	CutsceneKit.csDial(cx, cy, R, [190, 140, 255], 0.3 * CutsceneKit.csRange(s, 0, 1.5), CutsceneKit.csSec * 0.14)
	var _arr9 = JS.iter(CutsceneKit.CS_ELEMENTS)
	for i in range(len(_arr9)):
		var e = _arr9[i]
		var on = CutsceneKit.csOut(CutsceneKit.csRange(s, 1.2 + (i * 0.16), 1.9 + (i * 0.16)))
		var a = (((-PI) / 2.0) + ((i * PI) / 4.0)) + (CutsceneKit.csSec * 0.1)
		var x = cx + ((cos(a) * R) * 1.02)
		var y = cy + ((sin(a) * R) * 1.02)
		CutsceneKit.csGlow(x, y, 74 * on, e.get("c"), 0.85 * on)
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(e.get("c"), [255, 255, 255], 0.5), on)
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.arc(x, y, 9 * on, 0, PI * 2)
		CutsceneKit.csCtx.fill()
	var slam = CutsceneKit.csOut(CutsceneKit.csRange(s, 0.15, 0.6))
	var big = CutsceneKit.csLerp(1.6, 1, slam)
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(cx, cy)
	CutsceneKit.csCtx.scale(big, big)
	CutsceneKit.csCtx.translate(-cx, -cy)
	var lines = (["WIZARD'S", "LEAGUE"] if JS.t(CutsceneKit.csTall) else ["WIZARD'S LEAGUE"])
	var _arr10 = JS.iter(lines)
	for i in range(len(_arr10)):
		var l = _arr10[i]
		var y = cy + ((i - ((len(lines) - 1) / 2.0)) * 96)
		CutsceneKit.csTitle(l, y + 5, 104, 0.84, "#3c1a10", "rgba(0,0,0,0)", slam, 0)
		CutsceneKit.csTitle(l, y, 104, 0.84, "#ffd981", "#ffb347", slam, 26)
	CutsceneKit.csCtx.restore()
	CutsceneKit.csBurst(cx, cy, s - 0.55, 60, 400, 900, 60, 1.8, [255, 214, 130], 6)
	var sub = cy + (128 if JS.t(CutsceneKit.csTall) else 82)
	var k = CutsceneKit.csInOut(CutsceneKit.csRange(s, 1.2, 2.2))
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([214, 176, 255], 0.6 * k)
	CutsceneKit.csCtx.fillRect(cx - (150 * k), sub - 24, 300 * k, 2)
	CutsceneKit.csTitle("T H E   V E I L", sub + 8, 30, 0.7, "#d9b8ff", "#8a40ff", k, 12)

# ── 8. The road ahead ───────────────────────────────────────────────────────
func drawRoad(t = null, s = null):
	var gy = CutsceneKit.csH * (0.54 if JS.t(CutsceneKit.csTall) else 0.6)
	var go = CutsceneKit.csInOut(CutsceneKit.csRange(s, 1.2, 7.4))
	CutsceneKit.csCam(0, CutsceneKit.csLerp((-CutsceneKit.csH) * 0.2, 0, CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 3))), CutsceneKit.csLerp(1, 1.22, CutsceneKit.csInOut(t)), 0, 0)
	drawVeil(gy, (0.86 if JS.t(CutsceneKit.csTall) else 1), 0.34)
	var y = CutsceneKit.csLerp(CutsceneKit.csH * (0.74 if JS.t(CutsceneKit.csTall) else 0.84), gy + 60, go)
	var px = CutsceneKit.csLerp(6.4, 2.5, go) * CutsceneKit.csK
	var moving = (s > 1.2 and s < 7.4)
	# Everyone else is already walking
	var walkers = []
	for i in range(12):
		var k = CutsceneKit.csFrac((i / 12.0) + (s * 0.045))
		var sd = (1 if JS.t(JS.mod(i, 2)) else -1)
		walkers.append({
			"y": CutsceneKit.csLerp(CutsceneKit.csH * (0.8 if JS.t(CutsceneKit.csTall) else 0.96), gy + 14, k),
			"x": (CutsceneKit.csW / 2.0) + (sd * CutsceneKit.csLerp(CutsceneKit.csW * 0.38, 15, pow(k, 0.7))),
			"px": CutsceneKit.csLerp(5.4, 1.3, k) * CutsceneKit.csK,
			"el": JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(i * 3, 8)).get("el"),
			"k": k,
		})
	JS.sort(walkers, func(a = null, b = null): return a.get("y") - b.get("y"))
	for w in JS.iter(walkers):
		CutsceneKit.csShadow(w.get("x"), w.get("y"), w.get("px") * 10, 0.35)
		CutsceneKit.csFig("crowd", w.get("el"), VEIL, w.get("x"), w.get("y") + CutsceneKit.csBob(2.6, w.get("px"), true), w.get("px"), {
			"step": CutsceneKit.csStep(5.2, true),
			"flip": w.get("x") > (CutsceneKit.csW / 2.0),
			"a": CutsceneKit.csRange(w.get("k"), 0, 0.08) * CutsceneKit.csRange(1 - w.get("k"), 0, 0.1),
		})
	CutsceneKit.csShadow(CutsceneKit.csW / 2.0, y, px * 11, 0.4)
	CutsceneKit.csFig("young", HERO, VEIL, CutsceneKit.csW / 2.0, y + CutsceneKit.csBob(2.6, px, moving), px, {"step": CutsceneKit.csStep(5.2, moving)})
	CutsceneKit.csGlow((CutsceneKit.csW / 2.0) - (px * 9), y - (px * 30), px * 22, [220, 150, 255], 0.75)
	CutsceneKit.csDrift(34, 31, 0, gy - 260, CutsceneKit.csW, 520, 5, -16, [236, 190, 255], 4, 0.75)

func playCutscene(onComplete = null):
	CutsceneKit.csPlay(SCENES, onComplete)
