# LeaderMoments — generated from js/rendering/leader_moments.js by tools/js2gd.js
extends Node

var NIGHT = null
var DAY = null
var FORGE = null
var size = null
var LOSSES = 263
var MOMENTS = null

func _boot():
	# ===== leader_moments.js =====
	# A short scene after a gym leader is beaten, before the rewards. Nobody in The Veil knows that the
	# day repeats, but each leader has half noticed something. Every leader has three, each shown once:
	# 1  the first win over them
	# 2  the next win, in a later run: they nearly remember you
	# 3  the first win after the staff has been planted (new game plus), when they do remember
	# Each scene has one cut inside it, from the leader to the thing they are talking about.
	# Player, camera and drawing helpers are in cutsceneKit.js.
	NIGHT = {"id": "lmnight", "shade": [20, 12, 48], "k": 0.3, "rim": [214, 180, 255], "side": 1}
	DAY = {"id": "lmday", "shade": [70, 40, 70], "k": 0.1, "rim": [255, 236, 186], "side": 1}
	FORGE = {"id": "lmforge", "shade": [44, 12, 18], "k": 0.26, "rim": [255, 170, 80], "side": 1}
	size = func(): return (6 if JS.t(CutsceneKit.csTall) else 6.6)
	MOMENTS = {
		"Fire": [
			{
				"d": 12.8,
				"draw": drawFire1,
				"snd": "fire_1",
				"caps": [
					[0.051, 0.289, "“Well.  That has never happened before.”"],
					[0.293, 0.703, "Behind Ignis was a wall of tally marks, one for every loss."],
					[0.707, 0.991, "It was all the same handwriting."],
				],
			},
			{
				"d": 10,
				"draw": drawFire2,
				"snd": "fire_2",
				"caps": [
					[0.055, 0.24, "“You again.”"],
					[0.245, 0.48, "“Why did I say again?”"],
					[0.485, 0.995, "Ignis reached for the chalk, and found it already in hand."],
				],
			},
			{
				"d": 12.4,
				"draw": drawFire3,
				"snd": "fire_3",
				"caps": [
					[0.044, 0.298, "“You have beaten me before.  I remember it!”"],
					[0.302, 0.645, "Ignis had wiped the wall clean, and drew a single mark."],
					[0.649, 0.986, "Nobody had ever been so proud of losing."],
				],
			},
		],
		"Lightning": [
			{
				"d": 10.4,
				"draw": drawLightning1,
				"snd": "lightning_1",
				"caps": [
					[0.053, 0.25, "“You want to ask about the bell.”"],
					[0.255, 0.558, "You had been about to ask about the bell."],
					[0.562, 0.981, "“It rings for morning.  I have never actually seen one.”"],
				],
			},
			{
				"d": 9.6,
				"draw": drawLightning2,
				"snd": "lightning_2",
				"caps": [
					[0.057, 0.281, "“You always step to the left.”"],
					[0.286, 0.646, "As far as Volta knew, you had never met."],
					[0.651, 0.977, "You had stepped to the left."],
				],
			},
			{
				"d": 8,
				"draw": drawLightning3,
				"snd": "lightning_3",
				"caps": [
					[0.069, 0.438, "“So that is morning.  It is very bright.”"],
					[0.444, 0.994, "Volta had been early for every one since."],
				],
			},
		],
		"Nature": [
			{
				"d": 10,
				"draw": drawNature1,
				"snd": "nature_1",
				"caps": [
					[0.055, 0.46, "“I planted this the day I came here.  Any day now.”"],
					[0.465, 0.995, "It was a very small seedling.  It was a very old pot."],
				],
			},
			{
				"d": 8.8,
				"draw": drawNature2,
				"snd": "nature_2",
				"caps": [
					[0.062, 0.489, "“I dreamed that it grew.  You were there, holding that.”"],
					[0.494, 0.98, "The seedling was leaning towards your staff."],
				],
			},
			{
				"d": 8.8,
				"draw": drawNature3,
				"snd": "nature_3",
				"caps": [
					[0.062, 0.352, "“Look!  A second leaf!”"],
					[0.358, 0.986, "It was the best news anyone in the Veil had heard in years."],
				],
			},
		],
		"Air": [
			{
				"d": 11.4,
				"draw": drawAir1,
				"snd": "air_1",
				"caps": [
					[0.048, 0.43, "“I flew to the edge of the world once, to see what was past it."],
					[0.434, 0.675, "I landed right here.”"],
					[0.68, 0.996, "You had been hoping for directions."],
				],
			},
			{
				"d": 9.4,
				"draw": drawAir2,
				"snd": "air_2",
				"caps": [
					[0.059, 0.5, "“The wind keeps saying your name.  I never told it.”"],
					[0.505, 0.983, "High in the castle, someone closed a window."],
				],
			},
			{
				"d": 11.4,
				"draw": drawAir3,
				"snd": "air_3",
				"caps": [
					[0.048, 0.412, "“I went past the edge yesterday.  It keeps going!”"],
					[0.417, 0.632, "You asked what was out there."],
					[0.636, 0.956, "Zephyr had already left to look."],
				],
			},
		],
	}

func heroEl():
	return JS.or_(State.playerElement, "Water")

func floorY():
	return CutsceneKit.csH * (0.62 if JS.t(CutsceneKit.csTall) else 0.7)

func apart():
	return (128 if JS.t(CutsceneKit.csTall) else 190)

# Moves the camera to (x, y), a little above the middle so the caption has room
func lookAt(x = null, y = null, zoom = null, shake = null):
	CutsceneKit.csCam(x - (CutsceneKit.csW / 2.0), (y - (CutsceneKit.csH / 2.0)) + ((CutsceneKit.csH * 0.08) / float(zoom)), zoom, 0, shake)

# Two figures after the fight. The leader gets up during the first half second.
func leader(el = null, look = null, x = null, y = null, px = null, s = null):
	var up = CutsceneKit.csOut(CutsceneKit.csRange(s, 0.1, 0.9))
	CutsceneKit.csShadow(x, y, px * 11, 0.45)
	CutsceneKit.csFig("guard", el, look, x, y + (((1 - up) * px) * 2), px, {"rot": (1 - up) * 0.16})
	CutsceneKit.csDust(x, y, s + 0.25, 120, [150, 130, 160])

func hero(look = null, x = null, y = null, px = null):
	CutsceneKit.csShadow(x, y, px * 11, 0.45)
	CutsceneKit.csFig("hero", heroEl(), look, x, y, px, {})
	CutsceneKit.csGlow(x - (px * 9), y - (px * 30), 90, [226, 160, 255], 0.6)

func ground(key = null, gy = null, top = null, low = null, seed_ = null):
	var _fn1 = func(g = null, w = null, h = null):
		var m = g.createLinearGradient(0, 0, 0, h * 0.7)
		m.addColorStop(0, CutsceneKit.csRgb(top, 1))
		m.addColorStop(1, CutsceneKit.csRgb(low, 1))
		g.fillStyle = m
		g.fillRect(0, 0, w, h)
		for i in range(150):
			var v = pow(CutsceneKit.csHash(i + seed_), 1.5)
			var sz = 3 + (v * 16)
			g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(top, low, CutsceneKit.csHash((i + seed_) + 40)), 0.7)
			g.fillRect(CutsceneKit.csHash((i + seed_) + 80) * w, 4 + ((v * h) * 0.8), sz * 3, sz * 0.5)
	CutsceneKit.csArt(key, (-CutsceneKit.csW) * 0.3, gy - 10, CutsceneKit.csW * 1.6, CutsceneKit.csH * 0.7, _fn1)

# ── Fire: the wall of tally marks ───────────────────────────────────────────
# Marks are counted from the top left, in fives. Returns where mark number i is.
func markAt(i = null, gy = null):
	var group = floori(i / 5.0)
	var row = floori(group / 11.0)
	return {
		"x": (((CutsceneKit.csW / 2.0) - 330) + ((JS.mod(group, 11)) * 60)) + ((JS.mod(i, 5)) * 9),
		"y": (gy - 400) + (row * 44),
	}

func mark(g = null, x = null, y = null, i = null, k = null, a = null):
	g.strokeStyle = CutsceneKit.csRgb([236, 226, 214], a)
	g.lineWidth = 3
	g.lineCap = "round"
	g.beginPath()
	if (JS.mod(i, 5)) == 4:
		g.moveTo(x - 42, y + 22)
		g.lineTo(CutsceneKit.csLerp(x - 42, x + 1, k), CutsceneKit.csLerp(y + 22, y + 4, k))
	else:
		var lean = (CutsceneKit.csHash(i) - 0.5) * 5
		g.moveTo(x, y)
		g.lineTo(CutsceneKit.csLerp(x, x + lean, k), CutsceneKit.csLerp(y, y + 27, k))
	g.stroke()
	g.lineCap = "butt"

func forge(gy = null, marks = null):
	CutsceneKit.csFill([[0, "#12060c"], [0.6, "#3a1218"], [1, "#0c0408"]])
	CutsceneKit.csDepth(1)
	var _fn2 = func(g = null, w = null, h = null):
		CutsceneKit.csBricks(g, 0, 0, w, h, 26, [92, 52, 54], 21)
		var m = g.createLinearGradient(0, 0, 0, h)
		m.addColorStop(0, "rgba(12,3,8,0.85)")
		m.addColorStop(0.4, "rgba(12,3,8,0.2)")
		m.addColorStop(1, "rgba(12,3,8,0.45)")
		g.fillStyle = m
		g.fillRect(0, 0, w, h)
		if not JS.t(marks):
			# wiped clean, not very well
			for i in range(26):
				g.fillStyle = "rgba(226,214,204,0.045)"
				g.fillRect(((w / 2.0) - 350) + (CutsceneKit.csHash(i) * 480), (h - 410) + (CutsceneKit.csHash(i + 50) * 250), 120 + (CutsceneKit.csHash(i + 9) * 120), 22)
	CutsceneKit.csArt("lmwall", (CutsceneKit.csW / 2.0) - 700, gy - 620, 1400, 622, _fn2)
	for i in range(ceili(marks)):
		var p = markAt(i, gy)
		mark(CutsceneKit.csCtx, p.get("x"), p.get("y"), i, 1, 0.5 + (0.35 * CutsceneKit.csHash(i + 3)))
	ground("lmforge", gy, [96, 48, 44], [20, 8, 14], 5)
	for sd in JS.iter([-1, 1]):
		var x = (CutsceneKit.csW / 2.0) + (sd * min(CutsceneKit.csW * 0.44, 470))
		var f = 0.85 + (0.15 * sin((CutsceneKit.csSec * 9) + sd))
		CutsceneKit.csGlow(x, gy - 90, 380, [255, 120, 40], 0.55 * f)
		CutsceneKit.csCtx.fillStyle = "#241016"
		CutsceneKit.csCtx.fillRect(x - 7, gy - 74, 14, 78)
		CutsceneKit.csCtx.fillRect(x - 34, gy - 84, 68, 16)
		var _arr3 = JS.iter([[26, 74, [255, 110, 36]], [17, 50, [255, 180, 70]], [8, 28, [255, 244, 200]]])
		for n in range(len(_arr3)):
			var q = _arr3[n]
			CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(JS.idx(q, 2), 0.95)
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.moveTo(x - JS.un(JS.idx(q, 0)), gy - 84)
			CutsceneKit.csCtx.quadraticCurveTo(x - JS.un(JS.idx(q, 0)), (gy - 84) - (JS.un(JS.idx(q, 1)) * 0.6), x + (sin((CutsceneKit.csSec * 7) + n) * 6), (gy - 84) - (JS.un(JS.idx(q, 1)) * f))
			CutsceneKit.csCtx.quadraticCurveTo(x + JS.un(JS.idx(q, 0)), (gy - 84) - (JS.un(JS.idx(q, 1)) * 0.6), x + JS.un(JS.idx(q, 0)), gy - 84)
			CutsceneKit.csCtx.closePath()
			CutsceneKit.csCtx.fill()

func embers():
	CutsceneKit.csDrift(34, 12, 0, CutsceneKit.csH * 0.05, CutsceneKit.csW, CutsceneKit.csH * 0.8, 6, -60, [255, 170, 80], 4, 0.9)

# An arm reaching from the leader's sleeve to (hx, hy), with a piece of chalk
func chalkArm(x = null, y = null, px = null, hx = null, hy = null):
	var sx = x - (px * 6)
	var sy = y - (px * 13)
	for i in range(0, 8 + 1):
		CutsceneKit.csCtx.fillStyle = ("#e0b48e" if i > 6 else ("#8e2a1c" if JS.t(JS.mod(i, 2)) else "#b43c22"))
		CutsceneKit.csCtx.fillRect(CutsceneKit.csLerp(sx, hx, i / 8.0) - (px * 1.1), CutsceneKit.csLerp(sy, hy, i / 8.0) - (px * 1.1), px * 2.2, px * 2.2)
	CutsceneKit.csCtx.fillStyle = "#f6efe6"
	CutsceneKit.csCtx.fillRect(hx - (px * 1.6), hy - (px * 2.2), px * 0.9, px * 2)

# What Ignis stands on to reach
func ladder(x = null, y = null, gy = null):
	var foot = gy + 26
	for sd in JS.iter([-1, 1]):
		CutsceneKit.csCtx.fillStyle = ("#7a4e2c" if sd < 0 else "#96643a")
		CutsceneKit.csCtx.fillRect((x + (sd * 34)) - 5, y - 10, 10, (foot - y) + 10)
	var ry = y
	while ry < (foot - 10):
		CutsceneKit.csCtx.fillStyle = "#a8744a"
		CutsceneKit.csCtx.fillRect(x - 38, ry, 76, 8)
		CutsceneKit.csCtx.fillStyle = "rgba(40,14,8,0.4)"
		CutsceneKit.csCtx.fillRect(x - 38, ry + 8, 76, 4)
		ry += 30

func drawFire1(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 3.7
	var y = gy + 40
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.04, 1.1, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		# Along the marks, then back until they fill the wall
		var k = CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 9))
		lookAt(CutsceneKit.csLerp((CutsceneKit.csW / 2.0) - 210, CutsceneKit.csW / 2.0, k), CutsceneKit.csLerp(gy - 340, gy - 262, k), CutsceneKit.csLerp(2.2, (0.98 if JS.t(CutsceneKit.csTall) else 1.3), k), 0)
	forge(gy, LOSSES)
	if s < cut:
		hero(FORGE, (CutsceneKit.csW / 2.0) - apart(), y + 34, px)
		leader("Fire", FORGE, (CutsceneKit.csW / 2.0) + apart(), y, px, s)
	embers()

func drawFire2(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 4.75
	var y = gy + 40
	var p = markAt(LOSSES, gy)
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.04, 1.12, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		lookAt(p.get("x") + 30, p.get("y") + 50, CutsceneKit.csLerp(1.9, 2.15, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 10))), 0)
	forge(gy, LOSSES)
	if s < cut:
		hero(FORGE, (CutsceneKit.csW / 2.0) - apart(), y + 34, px)
		leader("Fire", FORGE, (CutsceneKit.csW / 2.0) + apart(), y, px, s)
	else:
		# Up at the wall. The chalk stops above the empty place.
		var lx = p.get("x") + 104
		var ly = p.get("y") + 170
		var reach = CutsceneKit.csInOut(CutsceneKit.csRange(s, cut + 0.3, cut + 1.7))
		var draw = CutsceneKit.csRange(s, 8.7, 9.1)
		ladder(lx, ly, gy)
		CutsceneKit.csFig("guard", "Fire", FORGE, lx, ly, 5.2, {})
		if draw > 0:
			mark(CutsceneKit.csCtx, p.get("x"), p.get("y"), LOSSES, draw, 0.95)
		chalkArm(lx, ly, 5.2, CutsceneKit.csLerp(p.get("x") + 66, p.get("x") + 7, reach), CutsceneKit.csLerp(p.get("y") + 118, (p.get("y") + 10) + (27 * draw), reach))
	embers()

func drawFire3(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 3.7
	var y = gy + 40
	var mx = CutsceneKit.csW / 2.0
	var my = gy - 290
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.04, 1.1, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		var k = CutsceneKit.csInOut(CutsceneKit.csRange(s, 7.9, 10.6))
		lookAt(CutsceneKit.csLerp(mx + 34, mx, k), CutsceneKit.csLerp(my + 50, my + 110, k), CutsceneKit.csLerp(2, (1.05 if JS.t(CutsceneKit.csTall) else 1.3), k), 0)
	forge(gy, 0)
	if s < cut:
		hero(FORGE, (CutsceneKit.csW / 2.0) - apart(), y + 34, px)
		leader("Fire", FORGE, (CutsceneKit.csW / 2.0) + apart(), y, px, s)
	else:
		var draw = CutsceneKit.csRange(s, 6.4, 7.1)
		var back = CutsceneKit.csInOut(CutsceneKit.csRange(s, 7.5, 8.3))
		var lx = mx + 112
		var ly = my + 176
		if draw > 0:
			CutsceneKit.csGlow(mx, my + 14, 90, [255, 220, 170], 0.45 * draw)
			mark(CutsceneKit.csCtx, mx, my, 0, draw, 1)
		ladder(lx, ly, gy)
		CutsceneKit.csFig("guard", "Fire", FORGE, lx, ly, 5.2, {})
		chalkArm(lx, ly, 5.2, CutsceneKit.csLerp(mx + 7, mx + 74, back), CutsceneKit.csLerp((my + 10) + (27 * draw), my + 140, back))
	embers()

# ── Lightning: the bell tower ───────────────────────────────────────────────
func tower(gy = null, day = null, swing = null):
	var sky = [
		[[8, 8, 40], [92, 140, 214]],
		[[36, 24, 92], [170, 196, 232]],
		[[92, 60, 130], [255, 214, 160]],
		[[24, 14, 50], [190, 140, 130]],
	]
	var _fn4 = func(at = null, i = null):
		return [
			at,
			CutsceneKit.csRgb(CutsceneKit.csMix(JS.idx(JS.idx(sky, i), 0), JS.idx(JS.idx(sky, i), 1), day), 1),
		]
	CutsceneKit.csFill(JS.map([0, 0.4, 0.72, 1], _fn4))
	CutsceneKit.csDepth(0.15)
	if day < 1:
		CutsceneKit.csStars(90, CutsceneKit.csH * 0.5, 0.8)
		CutsceneKit.csDial(CutsceneKit.csW / 2.0, gy - 270, min(CutsceneKit.csW * 0.44, 290), [226, 200, 255], 0.3, CutsceneKit.csSec * 0.1)
	else:
		CutsceneKit.csGlow(CutsceneKit.csW * (0.14 if JS.t(CutsceneKit.csTall) else 0.32), gy - 130, CutsceneKit.csH * 0.75, [255, 232, 160], 0.95)
		CutsceneKit.csCtx.fillStyle = "#fff6d6"
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.arc(CutsceneKit.csW * (0.14 if JS.t(CutsceneKit.csTall) else 0.32), gy - 120, (40 if JS.t(CutsceneKit.csTall) else 54), 0, PI * 2)
		CutsceneKit.csCtx.fill()
	CutsceneKit.csDepth(0.4)
	for i in range(7):
		CutsceneKit.csCloud(((CutsceneKit.csFrac(CutsceneKit.csHash(i + 3) + (CutsceneKit.csSec * 0.012)) * CutsceneKit.csW) * 1.5) - (CutsceneKit.csW * 0.25), (gy - 60) + ((JS.mod(i, 3)) * 34), 460, ([255, 236, 214] if JS.t(day) else [74, 62, 128]), 0.42)
	CutsceneKit.csDepth(1)
	if not JS.t(day):
		# A flash every few seconds, and the bolt that made it
		var f = CutsceneKit.csFrac(CutsceneKit.csSec / 2.7)
		var n = floori(CutsceneKit.csSec / 2.7)
		var a = (1 - (f / 0.09) if f < 0.09 else 0)
		if a > 0:
			bolt(CutsceneKit.csW * (0.12 + (0.76 * CutsceneKit.csHash(n + 4))), -20, gy - 40, n * 9, a * 0.8)
	# The bell in its stone arch
	var bx = CutsceneKit.csW / 2.0
	var bh = 330
	var stone = ([150, 130, 132] if JS.t(day) else [84, 76, 118])
	var _fn5 = func(g = null, w = null, h = null):
		for sd in JS.iter([-1, 1]):
			CutsceneKit.csBricks(g, ((w / 2.0) + (sd * 112)) - 24, 90, 48, h - 90, 20, stone, 31 + sd)
		CutsceneKit.csBricks(g, (w / 2.0) - 150, 52, 300, 44, 22, stone, 35)
		g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(stone, [30, 10, 40], 0.5), 1)
		g.beginPath()
		g.moveTo((w / 2.0) - 160, 54)
		g.lineTo(w / 2.0, 0)
		g.lineTo((w / 2.0) + 160, 54)
		g.closePath()
		g.fill()
		g.fillStyle = "#4a3424"
		g.fillRect((w / 2.0) - 92, 104, 184, 12)
	CutsceneKit.csArt("lmarch" + JS.s(day), bx - 160, (gy - bh) - 60, 320, bh + 62, _fn5)
	var ctx = CutsceneKit.csCtx
	ctx.save()
	ctx.translate(bx, (gy - bh) + 50)
	ctx.rotate(swing)
	var m = ctx.createLinearGradient(-62, 0, 62, 0)
	m.addColorStop(0, "#5c3a1c")
	m.addColorStop(0.35, "#f2c468")
	m.addColorStop(1, "#6a4420")
	ctx.fillStyle = "#4a3424"
	ctx.fillRect(-7, -4, 14, 26)
	ctx.fillStyle = "#3a2412"
	ctx.beginPath()
	ctx.arc((-swing) * 90, 132, 12, 0, PI * 2)
	ctx.fill()
	ctx.fillStyle = m
	ctx.beginPath()
	ctx.moveTo(-24, 20)
	ctx.quadraticCurveTo(-40, 90, -64, 126)
	ctx.lineTo(64, 126)
	ctx.quadraticCurveTo(40, 90, 24, 20)
	ctx.closePath()
	ctx.fill()
	ctx.fillStyle = "rgba(60,30,10,0.45)"
	ctx.fillRect(-56, 106, 112, 5)
	ctx.fillRect(-32, 44, 64, 4)
	ctx.restore()
	ground("lmtower" + JS.s(day), gy, ([176, 150, 140] if JS.t(day) else [84, 76, 116]), ([84, 64, 78] if JS.t(day) else [16, 12, 36]), 15)

func bolt(x = null, y0 = null, y1 = null, seed_ = null, a = null):
	for l in JS.iter([[9, 0.35], [3, 1]]):
		CutsceneKit.csCtx.strokeStyle = CutsceneKit.csRgb(([255, 222, 90] if JS.un(JS.idx(l, 0)) > 5 else [255, 252, 226]), a * JS.un(JS.idx(l, 1)))
		CutsceneKit.csCtx.lineWidth = JS.idx(l, 0)
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(x + ((CutsceneKit.csHash(seed_) - 0.5) * 120), y0)
		for i in range(1, 8 + 1):
			CutsceneKit.csCtx.lineTo(x + (0 if i == 8 else (CutsceneKit.csHash(seed_ + i) - 0.5) * 60), CutsceneKit.csLerp(y0, y1, i / 8.0))
		CutsceneKit.csCtx.stroke()
	CutsceneKit.csGlow(x, y1, 170, [255, 232, 140], 0.7 * a)

func drawLightning1(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 5.8
	var y = gy + 40
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.02, 1.1, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		lookAt(CutsceneKit.csW / 2.0, gy - 215, CutsceneKit.csLerp(1.75, 2, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 10.4))), 0)
	tower(gy, 0, (0 if s < cut else 0.2 * sin((s - cut) * 3)))
	if s < cut:
		hero(NIGHT, (CutsceneKit.csW / 2.0) - apart(), y + 34, px)
		leader("Lightning", NIGHT, (CutsceneKit.csW / 2.0) + apart(), y, px, s)

func drawLightning2(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 6.1
	var hit = 6.9
	var y = gy + 40
	var hx = ((CutsceneKit.csW / 2.0) - apart()) + 60
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.02, 1.1, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		lookAt(hx - 20, gy - 40, 1.6, (12 * exp((-(s - hit)) * 4) if s > hit else 0))
	tower(gy, 0, 0)
	if s < cut:
		hero(NIGHT, hx - 60, y + 34, px)
		leader("Lightning", NIGHT, (CutsceneKit.csW / 2.0) + apart(), y, px, s)
		return
	# The same step, and the bolt that would have landed
	var k = CutsceneKit.csOut(CutsceneKit.csRange(s, hit - 0.45, hit - 0.1))
	var foot = y + 34
	if s > hit:
		CutsceneKit.csCtx.fillStyle = "rgba(14,8,20,0.75)"
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.ellipse(hx + 40, foot, 56, 11, 0, 0, PI * 2)
		CutsceneKit.csCtx.fill()
		CutsceneKit.csGlow(hx + 40, foot, 100, [255, 200, 90], 0.7 * exp((-(s - hit)) * 1.2))
		CutsceneKit.csBurst(hx + 40, foot - 8, s - hit, 30, 77, 380, 420, 1.1, [255, 236, 150], 5)
		CutsceneKit.csDrift(8, 71, hx + 10, foot - 130, 60, 130, 0, -40, [190, 180, 210], 5, 0.6)
	hero(NIGHT, CutsceneKit.csLerp(hx + 40, hx - 80, k), foot - (sin(k * PI) * 26), px)
	if (s > hit and s < (hit + 0.3)):
		bolt(hx + 40, gy - 520, foot, 5, 1 - ((s - hit) / 0.3))

func drawLightning3(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 3.5
	var y = gy + 40
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.02, 1.08, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		CutsceneKit.csCam((-30 if JS.t(CutsceneKit.csTall) else -90), -40, CutsceneKit.csLerp(1.35, 1.2, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 8))), 0, 0)
	tower(gy, 1, 0)
	if s < cut:
		hero(DAY, (CutsceneKit.csW / 2.0) - apart(), y + 34, px)
		leader("Lightning", DAY, (CutsceneKit.csW / 2.0) + apart(), y, px, s)
	else:
		# Waiting for the sun on a bench, with room for one more
		var x = (CutsceneKit.csW / 2.0) + 10
		var f = y + 16
		CutsceneKit.csShadow(x + 40, f, 130, 0.35)
		CutsceneKit.csCtx.fillStyle = "#6e4a2e"
		CutsceneKit.csCtx.fillRect(x - 62, f - 92, 9, 92)
		CutsceneKit.csCtx.fillRect(x + 134, f - 92, 9, 92)
		CutsceneKit.csCtx.fillStyle = "#9a6a42"
		CutsceneKit.csCtx.fillRect(x - 72, f - 92, 224, 15)
		CutsceneKit.csCtx.fillRect(x - 72, f - 68, 224, 15)
		CutsceneKit.csFig("guard", "Lightning", DAY, x - 6, (f - 24) + (sin(CutsceneKit.csSec * 1.6) * 2), px, {})
		CutsceneKit.csCtx.fillStyle = "#b98352"
		CutsceneKit.csCtx.fillRect(x - 78, f - 34, 236, 14)
		CutsceneKit.csCtx.fillStyle = "#7c5434"
		CutsceneKit.csCtx.fillRect(x - 78, f - 20, 236, 5)
		CutsceneKit.csCtx.fillRect(x - 66, f - 16, 11, 22)
		CutsceneKit.csCtx.fillRect(x + 134, f - 16, 11, 22)
	for i in range(5):
		# birds
		var bx = ((CutsceneKit.csFrac(CutsceneKit.csHash(i + 60) + (CutsceneKit.csSec * 0.03)) * CutsceneKit.csW) * 1.3) - (CutsceneKit.csW * 0.15)
		var by = CutsceneKit.csH * (0.14 + (CutsceneKit.csHash(i + 70) * 0.16))
		var w = 9 * sin((CutsceneKit.csSec * 7) + i)
		CutsceneKit.csCtx.strokeStyle = "rgba(70,50,80,0.8)"
		CutsceneKit.csCtx.lineWidth = 3
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(bx - 13, by - w)
		CutsceneKit.csCtx.lineTo(bx, by)
		CutsceneKit.csCtx.lineTo(bx + 13, by - w)
		CutsceneKit.csCtx.stroke()

# ── Nature: the seedling ────────────────────────────────────────────────────
func grove(gy = null, day = null):
	if JS.t(day):
		CutsceneKit.csFill([[0, "#7fb4dc"], [0.5, "#d8e6c4"], [0.75, "#ffe7ae"], [1, "#3e6a44"]])
	else:
		CutsceneKit.csFill([[0, "#070c28"], [0.5, "#15324c"], [0.75, "#1f5550"], [1, "#06141a"]])
	CutsceneKit.csDepth(0.1)
	if not JS.t(day):
		CutsceneKit.csStars(80, CutsceneKit.csH * 0.4, 0.8)
	CutsceneKit.csGlow(CutsceneKit.csW / 2.0, gy - 150, CutsceneKit.csH * 0.6, ([255, 240, 180] if JS.t(day) else [90, 220, 170]), (0.7 if JS.t(day) else 0.35))
	var _arr6 = JS.iter([[0.35, 26, 330, 0.5], [0.65, 17, 440, 0.2]])
	for n in range(len(_arr6)):
		var l = _arr6[n]
		CutsceneKit.csDepth(JS.idx(l, 0))
		var _fn7 = func(g = null, w = null, h = null):
			var i = 0
			while i < JS.un(JS.idx(l, 1)):
				var x = ((i + CutsceneKit.csHash(i + (n * 40))) / float(JS.un(JS.idx(l, 1)))) * w
				# The nearer row leaves a clearing in the middle
				if (JS.eq(n, 1) and abs(x - (w / 2.0)) < min(CutsceneKit.csW * 0.3, 270)):
					i += 1
					continue
				CutsceneKit.csPine(g, x, h, JS.un(JS.idx(l, 2)) * (0.75 + (CutsceneKit.csHash(i + 8) * 0.45)), CutsceneKit.csMix(([54, 112, 76] if JS.t(day) else [14, 44, 48]), ([170, 200, 160] if JS.t(day) else [36, 92, 92]), JS.idx(l, 3)), ([220, 230, 140] if JS.t(day) else [80, 170, 140]))
				i += 1
		CutsceneKit.csArt("lmpines" + JS.s(n) + JS.s(day), (-CutsceneKit.csW) * 0.25, gy - 520, CutsceneKit.csW * 1.5, 560, _fn7)
	CutsceneKit.csDepth(1)
	CutsceneKit.csHaze(gy - 80, 120, ([255, 246, 210] if JS.t(day) else [90, 190, 170]), 0.25)
	ground("lmgrove" + JS.s(day), gy, ([110, 158, 88] if JS.t(day) else [34, 78, 66]), ([38, 84, 56] if JS.t(day) else [6, 22, 28]), 25)
	var _fn8 = func(g = null, w = null, h = null):
		for i in range(260):
			var v = CutsceneKit.csHash(i + 2)
			var x = CutsceneKit.csHash(i + 400) * w
			var y = 18 + (v * (h - 30))
			var z = 9 + (v * 20)
			g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(([150, 196, 100] if JS.t(day) else [66, 140, 104]), ([70, 126, 72] if JS.t(day) else [20, 60, 56]), CutsceneKit.csHash(i + 9)), 1)
			g.beginPath()
			g.moveTo(x - 3, y)
			g.lineTo(x + ((CutsceneKit.csHash(i + 1) - 0.5) * 14), y - z)
			g.lineTo(x + 3, y)
			g.closePath()
			g.fill()
	CutsceneKit.csArt("lmtufts" + JS.s(day), (-CutsceneKit.csW) * 0.3, gy - 20, CutsceneKit.csW * 1.6, 260, _fn8)
	CutsceneKit.csDrift(26, 14, 0, gy - 260, CutsceneKit.csW, 420, 7, -10, ([255, 250, 200] if JS.t(day) else [170, 255, 190]), 4, 0.85)

func leaf(x = null, y = null, an = null, z = null, col = null):
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(x, y)
	CutsceneKit.csCtx.rotate(an)
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(col, 1)
	CutsceneKit.csCtx.beginPath()
	CutsceneKit.csCtx.moveTo(0, 0)
	CutsceneKit.csCtx.quadraticCurveTo(z * 0.5, (-z) * 0.42, z, 0)
	CutsceneKit.csCtx.quadraticCurveTo(z * 0.5, z * 0.34, 0, 0)
	CutsceneKit.csCtx.fill()
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(col, [255, 255, 220], 0.55), 0.8)
	CutsceneKit.csCtx.fillRect(z * 0.12, -1, z * 0.66, 1.6)
	CutsceneKit.csCtx.restore()

# The pot stands on a stump. lean bends the stem to the right; second: 0..1 the new leaf
func pot(x = null, y = null, lean = null, second = null, day = null):
	var col = ([128, 204, 84] if JS.t(day) else [110, 214, 130])
	CutsceneKit.csShadow(x, y + 2, 66, 0.4)
	var _fn9 = func(g = null, w = null, h = null):
		g.fillStyle = "#5a4030"
		g.fillRect(8, 76, 104, 44)
		g.fillStyle = "#8a6a48"
		g.fillRect(4, 68, 112, 14)
		g.fillStyle = "rgba(0,0,0,0.25)"
		for i in range(7):
			g.fillRect(14 + (i * 14), 84, 3, 34)
		var m = g.createLinearGradient(28, 0, 92, 0)
		m.addColorStop(0, "#8a4a34")
		m.addColorStop(0.35, "#d08a5e")
		m.addColorStop(1, "#6e3828")
		g.fillStyle = m
		g.beginPath()
		g.moveTo(30, 18)
		g.lineTo(90, 18)
		g.lineTo(80, 70)
		g.lineTo(40, 70)
		g.closePath()
		g.fill()
		g.fillRect(25, 10, 70, 13)
		# Cracks, and moss that has had a long time to grow
		g.strokeStyle = "#43201a"
		g.lineWidth = 2
		g.beginPath()
		g.moveTo(70, 23)
		g.lineTo(65, 36)
		g.lineTo(73, 46)
		g.lineTo(66, 60)
		g.moveTo(65, 36)
		g.lineTo(56, 42)
		g.stroke()
		for i in range(46):
			g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([74, 122, 66], [130, 164, 84], CutsceneKit.csHash(i)), 1)
			var k = CutsceneKit.csHash(i + 20)
			var z = 3 + (CutsceneKit.csHash(i + 60) * 4)
			g.fillRect((28 + (k * 22)) - (CutsceneKit.csHash(i + 40) * 4), 14 + (CutsceneKit.csHash(i + 30) * 52), z, z)
		g.fillStyle = "#2c1a14"
		g.fillRect(31, 10, 58, 5)
	CutsceneKit.csArt("lmpot", x - 60, y - 118, 120, 122, _fn9)
	var tx = x + (lean * 26)
	var ty = (y - 142) + (lean * 8)
	CutsceneKit.csGlow(tx, ty, 80, col, 0.4)
	CutsceneKit.csCtx.strokeStyle = CutsceneKit.csRgb(CutsceneKit.csMix(col, [30, 80, 40], 0.4), 1)
	CutsceneKit.csCtx.lineWidth = 4
	CutsceneKit.csCtx.beginPath()
	CutsceneKit.csCtx.moveTo(x, y - 107)
	CutsceneKit.csCtx.quadraticCurveTo(x, y - 128, tx, ty)
	CutsceneKit.csCtx.stroke()
	leaf(tx, ty, ((-2.5) + (lean * 1.5)) + (sin(CutsceneKit.csSec * 1.4) * 0.05), 25, col)
	if second > 0:
		leaf(tx, ty, (-0.6) + (sin((CutsceneKit.csSec * 1.4) + 1) * 0.05), 25 * second, CutsceneKit.csMix(col, [255, 255, 160], 0.25))

func drawNature1(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 4.45
	var y = gy + 40
	var x = CutsceneKit.csW / 2.0
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.03, 1.1, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		lookAt(x, y - 60, CutsceneKit.csLerp(2.1, 2.5, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 10))), 0)
	grove(gy, 0)
	leader("Nature", NIGHT, x - apart(), y, px, s)
	pot(x, y + 14, 0, 0, 0)
	hero(NIGHT, (x + apart()) + 20, y + 34, px)

func drawNature2(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 4.15
	var y = gy + 40
	var x = CutsceneKit.csW / 2.0
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.03, 1.1, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		lookAt(x + 44, y - 112, CutsceneKit.csLerp(1.9, 2.1, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 8.8))), 0)
	grove(gy, 0)
	leader("Nature", NIGHT, x - apart(), y, px, s)
	pot(x, y + 14, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut + 0.4, 6.8)), 0, 0)
	hero(NIGHT, (x + apart()) + 20, y + 34, px)
	if s > cut:
		CutsceneKit.csDrift(12, 91, x + 10, y - 190, 100, 90, -14, -6, [236, 190, 255], 3, 0.9)

func drawNature3(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 2.9
	var y = gy + 40
	var x = CutsceneKit.csW / 2.0
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.03, 1.1, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		var k = CutsceneKit.csInOut(CutsceneKit.csRange(s, 5.2, 8.6))
		lookAt(x, CutsceneKit.csLerp(y - 96, y - 80, k), CutsceneKit.csLerp(2.7, (1.2 if JS.t(CutsceneKit.csTall) else 1.35), k), 0)
	grove(gy, 1)
	leader("Nature", DAY, x - apart(), y - ((abs(sin(CutsceneKit.csSec * 7)) * 12) * CutsceneKit.csRange(s, 0.9, 1.1)), px, s)
	pot(x, y + 14, 0, 0.82 + (0.18 * CutsceneKit.csOut(CutsceneKit.csRange(s, cut, cut + 1.4))), 1)
	hero(DAY, (x + apart()) + 20, y + 34, px)
	if s > cut:
		CutsceneKit.csBurst(x, y - 128, s - cut, 16, 33, 150, 30, 2, [255, 250, 190], 3)

# ── Air: the edge of the world ──────────────────────────────────────────────
func edge(gy = null, day = null):
	var sky = [
		[[10, 10, 52], [84, 140, 220]],
		[[48, 34, 112], [160, 202, 240]],
		[[124, 84, 160], [255, 226, 190]],
		[[60, 40, 96], [214, 220, 236]],
	]
	var _fn10 = func(at = null, i = null):
		return [
			at,
			CutsceneKit.csRgb(CutsceneKit.csMix(JS.idx(JS.idx(sky, i), 0), JS.idx(JS.idx(sky, i), 1), day), 1),
		]
	CutsceneKit.csFill(JS.map([0, 0.4, 0.7, 1], _fn10))
	CutsceneKit.csDepth(0.08)
	if not JS.t(day):
		CutsceneKit.csStars(120, CutsceneKit.csH * 0.6, 1)
		CutsceneKit.csDial(CutsceneKit.csW * 0.5, gy - 250, min(CutsceneKit.csW * 0.46, 300), [226, 206, 255], 0.34, CutsceneKit.csSec * 0.1)
	else:
		CutsceneKit.csGlow(CutsceneKit.csW * 0.6, gy - 30, CutsceneKit.csH * 0.8, [255, 238, 190], 0.9)
	CutsceneKit.csDepth(0.3)
	for i in range(9):
		CutsceneKit.csCloud(((CutsceneKit.csFrac(CutsceneKit.csHash(i + 23) + (CutsceneKit.csSec * 0.01)) * CutsceneKit.csW) * 1.5) - (CutsceneKit.csW * 0.25), (gy - 30) + ((JS.mod(i, 3)) * 40), 520, ([255, 250, 244] if JS.t(day) else [150, 130, 200]), 0.4)
	CutsceneKit.csDepth(0.6)
	for i in range(8):
		CutsceneKit.csCloud(((CutsceneKit.csFrac(CutsceneKit.csHash(i + 43) + (CutsceneKit.csSec * 0.018)) * CutsceneKit.csW) * 1.6) - (CutsceneKit.csW * 0.3), (gy + 70) + ((JS.mod(i, 3)) * 60), 640, ([255, 255, 255] if JS.t(day) else [188, 170, 228]), 0.45)
	CutsceneKit.csDepth(1)
	# A tongue of rock with nothing under it
	var _fn11 = func(g = null, w = null, h = null):
		var top = ([150, 160, 150] if JS.t(day) else [104, 96, 146])
		var low = ([74, 74, 96] if JS.t(day) else [28, 20, 58])
		var m = g.createLinearGradient(0, 0, 0, h)
		m.addColorStop(0, CutsceneKit.csRgb(top, 1))
		m.addColorStop(0.5, CutsceneKit.csRgb(low, 1))
		m.addColorStop(1, CutsceneKit.csRgb(CutsceneKit.csMix(low, [0, 0, 0], 0.4), 1))
		g.fillStyle = m
		g.beginPath()
		g.moveTo(0, 14)
		for i in range(0, 20 + 1):
			g.lineTo((w * i) / 20.0, 8 + (CutsceneKit.csHash(i + 7) * 7))
		for i in range(0, 14 + 1):
			g.lineTo((w * (1 - ((i / 14.0) * 0.5))) - (CutsceneKit.csHash(i) * 26), 40 + (((h - 40) * i) / 14.0))
		for i in range(14, 0 - 1, -1):
			g.lineTo((((w * i) / 14.0) * 0.42) + (CutsceneKit.csHash(i + 30) * 26), 40 + ((h - 40) * (0.2 + ((0.8 * i) / 14.0))))
		g.closePath()
		g.fill()
		for i in range(90):
			g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(top, ([255, 255, 255] if JS.t(JS.mod(i, 2)) else low), 0.3), 0.6)
			g.fillRect(50 + (CutsceneKit.csHash(i + 3) * (w - 100)), 16 + (CutsceneKit.csHash(i + 90) * 100), 10 + (CutsceneKit.csHash(i) * 26), 4)
	CutsceneKit.csArt("lmrock" + JS.s(day), (CutsceneKit.csW / 2.0) - 400, gy - 14, 800, (CutsceneKit.csH - gy) + 160, _fn11)

func gusts(day = null):
	for i in range(9):
		var k = CutsceneKit.csFrac((CutsceneKit.csSec * (0.16 + (CutsceneKit.csHash(i) * 0.12))) + CutsceneKit.csHash(i + 20))
		var x = CutsceneKit.csLerp((-CutsceneKit.csW) * 0.3, CutsceneKit.csW * 1.2, k)
		var y = CutsceneKit.csH * (0.12 + (CutsceneKit.csHash(i + 5) * 0.62))
		CutsceneKit.csCtx.strokeStyle = CutsceneKit.csRgb([240, 250, 255], (0.55 if JS.t(day) else 0.32) * sin(k * PI))
		CutsceneKit.csCtx.lineWidth = 2.5
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(x, y)
		CutsceneKit.csCtx.quadraticCurveTo(x + 80, y - 16, x + 170, y + (sin(CutsceneKit.csSec + i) * 8))
		CutsceneKit.csCtx.stroke()

# A signpost whose arms all point the same way: back. The words can only be read from near by.
func signpost(x = null, y = null, near = null):
	CutsceneKit.csShadow(x, y, 40, 0.4)
	CutsceneKit.csCtx.fillStyle = "#5c4230"
	CutsceneKit.csCtx.fillRect(x - 7, y - 190, 14, 192)
	CutsceneKit.csCtx.fillStyle = "#8e6a48"
	CutsceneKit.csCtx.fillRect(x - 7, y - 190, 4, 192)
	var _arr12 = JS.iter(["BACK", "BACK", "ALSO BACK"])
	for i in range(len(_arr12)):
		var word = _arr12[i]
		var cy = (y - 168) + (i * 42)
		var l = 118 - ((JS.mod(i, 2)) * 14)
		CutsceneKit.csCtx.save()
		CutsceneKit.csCtx.translate(x, cy)
		CutsceneKit.csCtx.rotate(JS.idx([-0.05, 0.04, -0.02], i))
		CutsceneKit.csCtx.fillStyle = "#b08a5e"
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(-l, 0)
		CutsceneKit.csCtx.lineTo((-l) + 20, -16)
		CutsceneKit.csCtx.lineTo(24, -16)
		CutsceneKit.csCtx.lineTo(24, 16)
		CutsceneKit.csCtx.lineTo((-l) + 20, 16)
		CutsceneKit.csCtx.closePath()
		CutsceneKit.csCtx.fill()
		CutsceneKit.csCtx.fillStyle = "rgba(60,34,20,0.35)"
		CutsceneKit.csCtx.fillRect((-l) + 20, 12, l + 4, 4)
		CutsceneKit.csCtx.font = "bold 15px 'Cinzel', serif"
		CutsceneKit.csCtx.textAlign = "center"
		CutsceneKit.csCtx.textBaseline = "middle"
		CutsceneKit.csCtx.fillStyle = "#3a2216"
		if JS.t(near):
			CutsceneKit.csCtx.fillText(word, ((-l) / 2.0) + 18, 0)
		CutsceneKit.csCtx.restore()

func drawAir1(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 7.6
	var y = gy + 40
	var x = CutsceneKit.csW / 2.0
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.02, 1.12, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		lookAt(x - 44, y - 100, CutsceneKit.csLerp(2.1, 2.3, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 11.4))), 0)
	edge(gy, 0)
	signpost(x, y - 14, s > cut)
	hero(NIGHT, (x - apart()) - 10, y + 34, px)
	leader("Air", NIGHT, x + apart(), y, px, s)
	gusts(0)

# The castle from here, close enough to see one window
func window2(gy = null, s = null, shut = null):
	var cs = (1.5 if JS.t(CutsceneKit.csTall) else 1.7)
	var base = gy + 210
	var wy = base - (262 * cs)
	var x = CutsceneKit.csW / 2.0
	CutsceneKit.csFill([[0, "#0a0a34"], [0.5, "#30225e"], [1, "#6a3a70"]])
	CutsceneKit.csDepth(0.1)
	CutsceneKit.csStars(110, CutsceneKit.csH * 0.8, 0.9)
	CutsceneKit.csDepth(1)
	CutsceneKit.csCastle(x, base, cs, 0)
	var lit = 1 - shut
	CutsceneKit.csGlow(x, wy - (16 * cs), 110 * cs, [150, 110, 255], 0.7 * lit)
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([20, 12, 34], [206, 180, 255], lit), 1)
	CutsceneKit.csArchPath(CutsceneKit.csCtx, x, wy + (8 * cs), 36 * cs, 68 * cs)
	CutsceneKit.csCtx.fill()
	CutsceneKit.csFig("dark", "", {"id": "window", "shade": [14, 8, 34], "k": 0.72, "rim": [150, 120, 220], "side": 1}, x, wy + (12 * cs), 1.45 * cs, {})
	# Two shutters
	CutsceneKit.csCtx.fillStyle = "#3c2818"
	for sd in JS.iter([-1, 1]):
		var w = (19 * cs) * shut
		CutsceneKit.csCtx.fillRect((x - (19 * cs) if sd < 0 else (x + (19 * cs)) - w), wy - (60 * cs), w, 69 * cs)
	CutsceneKit.csCtx.fillStyle = "#2a2440"
	CutsceneKit.csCtx.fillRect(x - (24 * cs), wy + (7 * cs), 48 * cs, 14 * cs)
	if shut > 0.98:
		CutsceneKit.csCtx.fillStyle = "rgba(190,150,255,0.7)"
		CutsceneKit.csCtx.fillRect(x - 1, wy - (58 * cs), 2, 65 * cs)

func drawAir2(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 4.55
	var y = gy + 40
	var x = CutsceneKit.csW / 2.0
	# The castle is painted under the first picture too, so its art is ready at the cut
	if (s > cut or s < 0.3):
		var cs = (1.5 if JS.t(CutsceneKit.csTall) else 1.7)
		lookAt(x, (gy + 210) - (280 * cs), CutsceneKit.csLerp(1.15, 1.7, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 9.4))), 0)
		window2(gy, s, CutsceneKit.csOut(CutsceneKit.csRange(s, 6.7, 6.95)))
		if s > cut:
			return
	CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.02, 1.12, s / float(cut)), 0, 9 * exp((-s) * 4))
	edge(gy, 0)
	hero(NIGHT, (x - apart()) - 10, y + 34, px)
	leader("Air", NIGHT, x + apart(), y, px, s)
	gusts(0)

func drawAir3(t = null, s = null):
	var gy = floorY()
	var px = size.call()
	var cut = 7.2
	var y = gy + 40
	var x = CutsceneKit.csW / 2.0
	if s < cut:
		CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1.02, 1.12, s / float(cut)), 0, 9 * exp((-s) * 4))
	else:
		CutsceneKit.csCam((0 if JS.t(CutsceneKit.csTall) else 30), -40, CutsceneKit.csLerp(1.02, 1.12, CutsceneKit.csInOut(CutsceneKit.csRange(s, cut, 11.4))), 0, 0)
	edge(gy, 1)
	hero(DAY, (x - apart()) - 10, y + 34, px)
	if s < cut:
		leader("Air", DAY, x + apart(), y, px, s)
	else:
		# Already a long way out over the clouds
		var k = CutsceneKit.csOut(CutsceneKit.csRange(s, cut - 1.2, 11.4))
		var z = CutsceneKit.csLerp(4.4, 0.8, k)
		var fx = CutsceneKit.csLerp(x + 40, x + (150 if JS.t(CutsceneKit.csTall) else 330), k)
		var fy = CutsceneKit.csLerp(gy - 30, gy - 330, k) + ((sin(CutsceneKit.csSec * 3) * 8) * (1 - k))
		for i in range(1, 16):
			var b = max(0, k - (i * 0.022))
			CutsceneKit.csGlow(CutsceneKit.csLerp(x + 40, x + (150 if JS.t(CutsceneKit.csTall) else 330), b), CutsceneKit.csLerp(gy - 30, gy - 330, b) - (z * 12), 22 * (1 - (i / 18.0)), [255, 255, 255], 0.5 * (1 - (i / 16.0)))
		CutsceneKit.csFig("guard", "Air", DAY, fx, fy, z, {"rot": 0.35})
		CutsceneKit.csDust(x + apart(), y, (s - cut) + 0.1, 160, [230, 236, 240])
	gusts(1)

# Which of a leader's scenes comes next: 0, 1 or 2, or -1 when there is nothing new to see
func nextMoment(el = null):
	if not JS.t(JS.idx(MOMENTS, el)):
		return -1
	var seen = JS.or_(JS.idx(JS.or_(Artifacts.getMeta().get("leaderMoments"), {}), el), 0)
	if Staffs.isNewGamePlus():
		return (2 if seen < 3 else -1)
	return (seen if seen < 2 else -1)

# Shows the next scene of the leader who was just beaten, then calls onDone. Without one, calls it at once.
func playLeaderMoment(el = null, onDone = null):
	var i = (-1 if JS.t(Constants.sandboxMode) else nextMoment(el))
	if i < 0:
		onDone.call()
		return
	var meta = Artifacts.getMeta()
	if not JS.t(meta.get("leaderMoments")):
		meta.leaderMoments = {}
	meta.get("leaderMoments")[el] = i + 1
	Artifacts.saveMeta()
	# The loot screen has no music of its own, so bring the battle's back
	var music = Mp3Audio._smartCurrentKey
	var _fn13 = func():
		onDone.call()
		if (JS.t(music) and not JS.t(Mp3Audio._smartCurrentKey)):
			Mp3Audio.musicPlaySmart(music)
	CutsceneKit.csPlay([JS.idx(JS.idx(MOMENTS, el), i)], _fn13)

# For looking at one scene on its own
func playLeaderScene(el = null, i = null, onDone = null):
	CutsceneKit.csPlay([JS.idx(JS.idx(MOMENTS, el), i)], onDone)
