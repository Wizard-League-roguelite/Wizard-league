# CastleCutscene — generated from js/rendering/castle_cutscene.js by tools/js2gd.js
extends Node

var OUTSIDE = null
var CROWD = null
var CROWD_L = null
var FRONT = null
var DARK = null
var SCENES = null

func _boot():
	# ===== castle_cutscene.js =====
	# Throne room intro, played the first time a wizard enters the castle.
	# The gates → the great hall → the Game Master → the eight leaders → the pause → the League begins.
	# Player, camera and drawing helpers are in cutsceneKit.js.
	OUTSIDE = {"id": "outside", "shade": [24, 14, 48], "k": 0.42, "rim": [255, 176, 110], "side": 1}
	CROWD = {"id": "crowd", "shade": [20, 12, 36], "k": 0.5, "rim": [255, 160, 90], "side": 1}
	CROWD_L = {"id": "crowdL", "shade": [20, 12, 36], "k": 0.5, "rim": [255, 160, 90], "side": -1}
	FRONT = {"id": "front", "shade": [10, 5, 20], "k": 0.82, "rim": [255, 70, 60], "side": 1}
	DARK = {"id": "dark", "shade": [18, 4, 14], "k": 0.18, "rim": [255, 206, 130], "side": 1}
	SCENES = [
		{
			"d": 11.5,
			"draw": drawGates,
			"snd": "throne_1",
			"fadeIn": 1.2,
			"caps": [
				[0.06, 0.44, "They were all cheering.  You asked what for."],
				[0.52, 0.92, "Nobody was quite sure."],
			],
		},
		{
			"d": 11,
			"draw": drawHallScene,
			"snd": "throne_2",
			"caps": [
				[0.06, 0.47, "There were hundreds of them.  Some of them had the same face."],
				[0.54, 0.92, "You decided not to stare."],
			],
		},
		{
			"d": 13.5,
			"draw": drawThroneScene,
			"snd": "throne_3",
			"caps": [
				[0.05, 0.33, "At the far end sat the Game Master.  Nobody had ever seen under the hood."],
				[0.38, 0.62, "“Welcome, all of you..."],
				[0.66, 0.96, "...to the first day of the League!”"],
			],
		},
		{
			"d": 14,
			"draw": drawGatekeepers,
			"snd": "throne_4",
			"caps": [
				[0.05, 0.44, "“Each leader holds a badge.  Go and win yours."],
				[0.54, 0.95, "Then come and beat me, and all of this is yours.”"],
			],
		},
		{
			"d": 9.5,
			"draw": drawPause,
			"snd": "throne_5",
			"caps": [[0.03, 0.2, "“Now, let us...”"], [0.56, 0.95, "“Where did you get that?”"]],
		},
		{
			"d": 10.5,
			"draw": drawBegin,
			"snd": "throne_6",
			"fadeOut": 1,
			"caps": [[0.08, 0.42, "The bell rang.  Everyone ran."], [0.6, 0.94, "He was still looking at you."]],
		},
	]

# The player's own element once chosen
func heroEl():
	return JS.or_(State.playerElement, "Water")

func nightGround(gy = null):
	CutsceneKit.csFill([[0, "#0a0a2c"], [0.45, "#231a56"], [0.75, "#5a2a63"], [1, "#140a28"]])
	CutsceneKit.csDepth(0.08)
	CutsceneKit.csStars(110, CutsceneKit.csH * 0.6, 0.9)
	CutsceneKit.csMoon(CutsceneKit.csW * (0.78 if JS.t(CutsceneKit.csTall) else 0.84), CutsceneKit.csH * 0.17, 40 * CutsceneKit.csK)
	for i in range(4):
		CutsceneKit.csCloud(((CutsceneKit.csFrac(CutsceneKit.csHash(i + 13) + (CutsceneKit.csSec * 0.005)) * CutsceneKit.csW) * 1.4) - (CutsceneKit.csW * 0.1), CutsceneKit.csH * (0.14 + (i * 0.09)), 460, [110, 80, 160], 0.13)
	CutsceneKit.csDepth(1)
	var _fn1 = func(g = null, w = null, h = null):
		var m = g.createLinearGradient(0, 0, 0, h * 0.7)
		m.addColorStop(0, "#2c2348")
		m.addColorStop(1, "#0a0718")
		g.fillStyle = m
		g.fillRect(0, 6, w, h)
		for r in range(20):
			var y = 8 + ((pow(r / 20.0, 1.7) * h) * 0.9)
			var hw = 46 + ((y / float(h)) * 460)
			var sz = 3 + (r * 1.2)
			for i in range(12):
				g.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([104, 86, 132], [36, 26, 56], CutsceneKit.csHash((r * 13) + i)), 0.75)
				g.fillRect(((w / 2.0) - hw) + ((((i + (CutsceneKit.csHash(r + (i * 5)) * 0.4)) / 12.0) * hw) * 2), y, hw / 7.4, sz)
	CutsceneKit.csArt("yard", (-CutsceneKit.csW) * 0.3, gy - 6, CutsceneKit.csW * 1.6, CutsceneKit.csH * 0.7, _fn1)

# ── 1. The gates ────────────────────────────────────────────────────────────
func drawGates(t = null, s = null):
	var gy = CutsceneKit.csH * (0.56 if JS.t(CutsceneKit.csTall) else 0.66)
	var cs = (0.95 if JS.t(CutsceneKit.csTall) else 1.12)
	CutsceneKit.csCam(0, CutsceneKit.csLerp((-CutsceneKit.csH) * 0.14, 0, CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 4))), CutsceneKit.csLerp(1, 1.18, CutsceneKit.csInOut(t)), 0, 0)
	nightGround(gy)
	CutsceneKit.csCastle(CutsceneKit.csW / 2.0, gy + 4, cs, 1)
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(CutsceneKit.csW / 2.0, gy + 30)
	CutsceneKit.csCtx.scale(1, 0.22)
	CutsceneKit.csGlow(0, 0, 430, [255, 150, 70], 0.55)
	CutsceneKit.csCtx.restore()
	# Competitors stream in from both sides; the hero walks up the middle
	var walkers = []
	for i in range(12):
		var k = CutsceneKit.csFrac((i / 12.0) + (s * 0.055))
		var sd = (1 if JS.t(JS.mod(i, 2)) else -1)
		walkers.append({
			"y": CutsceneKit.csLerp(CutsceneKit.csH * (0.72 if JS.t(CutsceneKit.csTall) else 0.84), gy + 14, k),
			"x": (CutsceneKit.csW / 2.0) + (sd * CutsceneKit.csLerp(CutsceneKit.csW * 0.56, 12, pow(k, 0.8))),
			"px": CutsceneKit.csLerp(4.6, 1.9, k) * CutsceneKit.csK,
			"el": JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(i * 3, 8)).get("el"),
			"k": k,
			"id": "crowd",
		})
	var hk = CutsceneKit.csRange(s, 1, 11)
	walkers.append({
		"y": CutsceneKit.csLerp(CutsceneKit.csH * (0.72 if JS.t(CutsceneKit.csTall) else 0.88), gy + 34, hk),
		"x": CutsceneKit.csW / 2.0,
		"px": CutsceneKit.csLerp(5.6, 2.6, hk) * CutsceneKit.csK,
		"el": heroEl(),
		"k": 0.5,
		"id": "hero",
	})
	JS.sort(walkers, func(a = null, b = null): return a.get("y") - b.get("y"))
	var _arr2 = JS.iter(walkers)
	for i in range(len(_arr2)):
		var w = _arr2[i]
		CutsceneKit.csShadow(w.get("x"), w.get("y"), w.get("px") * 11, 0.4)
		CutsceneKit.csFig(w.id, w.get("el"), OUTSIDE, w.get("x"), w.get("y") + CutsceneKit.csBob(2.6, w.get("px"), true), w.get("px"), {
			"step": CutsceneKit.csStep(5.2, true),
			"flip": w.get("x") > (CutsceneKit.csW / 2.0),
			"a": (1 if w.get("id") == "hero" else CutsceneKit.csRange(1 - w.get("k"), 0, 0.08) * CutsceneKit.csRange(w.get("k"), 0, 0.06)),
		})
	CutsceneKit.csDrift(26, 9, 0, gy - 240, CutsceneKit.csW, 420, 6, -20, [255, 190, 110], 4, 0.8)

# ── The great hall, shared by scenes 2, 3 and 5 ─────────────────────────────
# cold: 0 = warm torchlight, 1 = the torches have turned violet. The far wall is at depth 0.75.
func drawHall(gy = null, cold = null):
	var flame = CutsceneKit.csMix([255, 156, 62], [132, 96, 255], cold)
	CutsceneKit.csFill([[0, "#0c0718"], [0.5, "#1f1432"], [1, "#0a0614"]])
	CutsceneKit.csDepth(0.75)
	var ww = min(CutsceneKit.csW * 1.1, 980)
	var top = gy - (CutsceneKit.csH * 0.78)
	var _fn3 = func(g = null, w = null, h = null):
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
	CutsceneKit.csArt("hallback", (CutsceneKit.csW / 2.0) - (ww / 2.0), top, ww, gy - top, _fn3)
	CutsceneKit.csGlow(CutsceneKit.csW / 2.0, gy - 250, 300, CutsceneKit.csMix([190, 50, 110], [120, 80, 255], cold), 0.35)
	CutsceneKit.csDepth(1)
	# Floor, carpet and steps
	var _fn4 = func(g = null, w = null, h = null):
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
	CutsceneKit.csArt("hallfloor", (-CutsceneKit.csW) * 0.2, gy - 4, CutsceneKit.csW * 1.4, CutsceneKit.csH * 0.6, _fn4)
	var _fn5 = func(g = null, w = null, h = null):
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
	CutsceneKit.csArt("dais", (CutsceneKit.csW / 2.0) - 200, gy - 46, 400, 60, _fn5)
	# Pillars, banners and torches, nearer pairs further out
	var _arr6 = JS.iter([[190, 0.62], [300, 0.85], [450, 1.2], [650, 1.6]])
	for i in range(len(_arr6)):
		var p = _arr6[i]
		var w = 54 * JS.un(JS.idx(p, 1))
		var foot = gy + ((JS.un(JS.idx(p, 1)) - 0.62) * 150)
		var h = CutsceneKit.csH * 1.2
		if (JS.un(JS.idx(p, 0)) - w) > (CutsceneKit.csW * 0.62):
			continue
		var _fn7 = func(g = null, aw = null, ah = null):
			CutsceneKit.csBricks(g, w * 0.5, 0, w, ah - (20 * JS.un(JS.idx(p, 1))), 26 * JS.un(JS.idx(p, 1)), [82, 66, 108], 50 + i)
			var e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0)
			e.addColorStop(0, "rgba(0,0,0,0.6)")
			e.addColorStop(0.6, "rgba(0,0,0,0.05)")
			e.addColorStop(1, "rgba(0,0,0,0.4)")
			g.fillStyle = e
			g.fillRect(w * 0.5, 0, w, ah)
			g.fillStyle = "#4a3a62"
			g.fillRect(w * 0.3, ah - (34 * JS.un(JS.idx(p, 1))), w * 1.4, 34 * JS.un(JS.idx(p, 1)))
		CutsceneKit.csArt("pillar" + JS.s(i), ((CutsceneKit.csW / 2.0) - JS.un(JS.idx(p, 0))) - w, foot - h, w * 2, h + (20 * JS.un(JS.idx(p, 1))), _fn7)
		var _fn8 = func(g = null, aw = null, ah = null):
			CutsceneKit.csBricks(g, w * 0.5, 0, w, ah - (20 * JS.un(JS.idx(p, 1))), 26 * JS.un(JS.idx(p, 1)), [82, 66, 108], 60 + i)
			var e = g.createLinearGradient(w * 0.5, 0, w * 1.5, 0)
			e.addColorStop(0, "rgba(0,0,0,0.4)")
			e.addColorStop(0.4, "rgba(0,0,0,0.05)")
			e.addColorStop(1, "rgba(0,0,0,0.6)")
			g.fillStyle = e
			g.fillRect(w * 0.5, 0, w, ah)
			g.fillStyle = "#4a3a62"
			g.fillRect(w * 0.3, ah - (34 * JS.un(JS.idx(p, 1))), w * 1.4, 34 * JS.un(JS.idx(p, 1)))
		CutsceneKit.csArt("pillarR" + JS.s(i), ((CutsceneKit.csW / 2.0) + JS.un(JS.idx(p, 0))) - w, foot - h, w * 2, h + (20 * JS.un(JS.idx(p, 1))), _fn8)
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
			var _arr9 = JS.iter([[9, 34, flame], [6, 23, CutsceneKit.csMix(flame, [255, 230, 150], 0.6)], [3, 12, [255, 250, 226]]])
			for n in range(len(_arr9)):
				var q = _arr9[n]
				CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(JS.idx(q, 2), 0.95)
				CutsceneKit.csCtx.beginPath()
				CutsceneKit.csCtx.moveTo(x - (JS.un(JS.idx(q, 0)) * z), ty - (4 * z))
				CutsceneKit.csCtx.quadraticCurveTo(x - (JS.un(JS.idx(q, 0)) * z), ty - ((JS.un(JS.idx(q, 1)) * z) * 0.6), x + ((sin(((CutsceneKit.csSec * 7) + i) + n) * 4) * z), ty - ((4 + (JS.un(JS.idx(q, 1)) * f)) * z))
				CutsceneKit.csCtx.quadraticCurveTo(x + (JS.un(JS.idx(q, 0)) * z), ty - ((JS.un(JS.idx(q, 1)) * z) * 0.6), x + (JS.un(JS.idx(q, 0)) * z), ty - (4 * z))
				CutsceneKit.csCtx.closePath()
				CutsceneKit.csCtx.fill()
			CutsceneKit.csDrift(5, (i * 9) + (sd * 3), x - (14 * z), ty - (130 * z), 28 * z, 120 * z, 0, -46, flame, 3 * z, 0.9)

func drawThrone(x = null, y = null, s = null):
	var _fn10 = func(g = null, w = null, h = null):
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
	CutsceneKit.csArt("throne" + JS.s(s), x - (90 * s), y - (214 * s), 180 * s, 216 * s, _fn10)

# Two rows of wizards along the carpet
func drawCrowd(gy = null, part = null, moving = null):
	for r in range(4):
		var px = CutsceneKit.csLerp(2.5, (4 if JS.t(CutsceneKit.csTall) else 4.8), r / 3.0)
		var y = ((gy + 34) + ((r * r) * (13 if JS.t(CutsceneKit.csTall) else 15))) + (r * 10)
		for sd in JS.iter([-1, 1]):
			for i in range(3):
				var x = (CutsceneKit.csW / 2.0) + (sd * (((112 + (r * (22 if JS.t(CutsceneKit.csTall) else 38))) + ((i * px) * 23)) + (part * ((260 + (i * 60)) + (r * 50)))))
				if (x < (-90) or x > (CutsceneKit.csW + 90)):
					continue
				CutsceneKit.csShadow(x, y, px * 10, 0.4)
				CutsceneKit.csFig("crowd", JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(((r * 3) + (i * 2)) + (4 if sd > 0 else 0), 8)).get("el"), (CROWD if sd < 0 else CROWD_L), x, y + CutsceneKit.csBob(2.6, px, moving), px, {
					"flip": (sd < 0 if JS.t(moving) else sd > 0),
					"step": (CutsceneKit.csStep(5.2 + (i * 0.3), true) if JS.t(moving) else 0),
				})

# ── 2. The great hall ───────────────────────────────────────────────────────
func drawHallScene(t = null, s = null):
	var gy = CutsceneKit.csH * (0.48 if JS.t(CutsceneKit.csTall) else 0.53)
	var k = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.6, 9.5))
	CutsceneKit.csCam(0, CutsceneKit.csLerp(-90, 10, CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 4))), CutsceneKit.csLerp(1, 1.16, CutsceneKit.csInOut(t)), 0, 0)
	drawHall(gy, 0)
	drawThrone(CutsceneKit.csW / 2.0, gy - 44, 1)
	CutsceneKit.csGlow(CutsceneKit.csW / 2.0, gy - 130, 130, [10, 2, 16], 0.9)
	drawCrowd(gy, 0, false)
	var moving = (s > 0.6 and s < 9.5)
	var px = CutsceneKit.csLerp((6.4 if JS.t(CutsceneKit.csTall) else 6), 3.4, k)
	var y = CutsceneKit.csLerp(CutsceneKit.csH * (0.7 if JS.t(CutsceneKit.csTall) else 0.86), gy + 62, k)
	CutsceneKit.csShadow(CutsceneKit.csW / 2.0, y, px * 11, 0.45)
	CutsceneKit.csFig("hero", heroEl(), CROWD, CutsceneKit.csW / 2.0, y + CutsceneKit.csBob(2.4, px, moving), px, {"step": CutsceneKit.csStep(4.8, moving)})
	CutsceneKit.csDrift(30, 61, 0, CutsceneKit.csH * 0.1, CutsceneKit.csW, CutsceneKit.csH * 0.7, 4, 9, [255, 206, 150], 3, 0.5)

# ── 3. The throne ───────────────────────────────────────────────────────────
func drawThroneScene(t = null, s = null):
	var gy = CutsceneKit.csH * (0.56 if JS.t(CutsceneKit.csTall) else 0.66)
	var wake = CutsceneKit.csInOut(CutsceneKit.csRange(s, 1.2, 3.4))
	var loop = CutsceneKit.csInOut(CutsceneKit.csRange(s, 8.6, 10.6))
	CutsceneKit.csCam(0, CutsceneKit.csLerp(-20, (-40 if JS.t(CutsceneKit.csTall) else -70), CutsceneKit.csInOut(t)), CutsceneKit.csLerp(1.05, (1.4 if JS.t(CutsceneKit.csTall) else 1.5), CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 12))), 0, 1.6 * wake)
	drawHall(gy, 0)
	var x = CutsceneKit.csW / 2.0
	var y = gy - 44
	CutsceneKit.csDial(x, y - 120, 190, [255, 206, 130], 0.55 * loop, (-CutsceneKit.csSec) * 0.3)
	CutsceneKit.csGlow(x, y - 90, 380, [255, 170, 80], 0.42 * wake)
	drawThrone(x, y, 1.15)
	# He leans out of the shadow, then bows to his guests
	var bow = CutsceneKit.csInOut(CutsceneKit.csRange(s, 5, 5.8)) * (1 - CutsceneKit.csInOut(CutsceneKit.csRange(s, 6.6, 7.6)))
	CutsceneKit.csShaft(x, y - 420, 60, 250, 430, 0, [255, 214, 150], 0.3 * wake)
	CutsceneKit.csFig("dark", "", DARK, x, (y + 2) + (bow * 12), 5.2, {"a": 0.3 + (0.7 * wake), "rot": bow * 0.07})
	CutsceneKit.csDrift(24, 14, x - 230, y - 300, 460, 340, 0, -20, [255, 214, 140], 3, 0.8 * wake)
	# Heads of the crowd in front
	CutsceneKit.csDepth(1.25)
	var fp = (5 if JS.t(CutsceneKit.csTall) else 5.6)
	for i in range(-4, 4 + 1):
		if not JS.t(i):
			continue
		CutsceneKit.csFig("crowd", JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(i + 8, 8)).get("el"), FRONT, (CutsceneKit.csW / 2.0) + ((i * fp) * 25), (CutsceneKit.csH * (0.86 if JS.t(CutsceneKit.csTall) else 1.06)) + (abs(i) * 5), fp, {})

# ── 4. The eight leaders ────────────────────────────────────────────────
# Each one's element, moving around them
func elementFx(e = null, i = null, x = null, y = null, s = null):
	var c = e.get("c")
	var ctx = CutsceneKit.csCtx
	if JS.eq(e.get("el"), "Fire"):
		CutsceneKit.csDrift(22, 100, x - 90, y - 240, 180, 240, 0, -90, [255, 130, 40], 6, 1)
		CutsceneKit.csDrift(10, 130, x - 70, y - 200, 140, 200, 0, -120, [255, 226, 130], 4, 1)
	elif JS.eq(e.get("el"), "Ice"):
		CutsceneKit.csDrift(26, 140, x - 110, y - 280, 220, 280, 12, 42, [226, 246, 255], 5, 1)
		ctx.fillStyle = "rgba(178,232,255,0.75)"
		for k in range(6):
			var sx = (x - 100) + (k * 40)
			var h = 26 + (CutsceneKit.csHash(k) * 44)
			ctx.beginPath()
			ctx.moveTo(sx - 9, y + 6)
			ctx.lineTo(sx + ((CutsceneKit.csHash(k + 4) - 0.5) * 12), y - h)
			ctx.lineTo(sx + 9, y + 6)
			ctx.closePath()
			ctx.fill()
	elif JS.eq(e.get("el"), "Lightning"):
		var n = floori(CutsceneKit.csSec * 7)
		for sd in JS.iter([-1, 1]):
			if CutsceneKit.csHash(n + (sd * 3)) < 0.35:
				continue
			ctx.strokeStyle = "rgba(255,248,190,0.95)"
			ctx.lineWidth = 4
			ctx.beginPath()
			ctx.moveTo(x + (sd * 96), y - 270)
			for k in range(1, 6 + 1):
				ctx.lineTo(x + (sd * (74 + (CutsceneKit.csHash((n + (k * 5)) + sd) * 48))), (y - 270) + (k * 45))
			ctx.stroke()
			CutsceneKit.csGlow(x + (sd * 96), y - 130, 120, c, 0.4)
	elif JS.eq(e.get("el"), "Earth"):
		for k in range(7):
			var a = (((k / 7.0) * PI) * 2) + (CutsceneKit.csSec * 0.7)
			var z = 16 + (CutsceneKit.csHash(k) * 18)
			ctx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix([150, 112, 62], [70, 48, 28], CutsceneKit.csHash(k + 2)), 1)
			ctx.fillRect((x + (cos(a) * 108)) - (z / 2.0), ((y - 110) + (sin(a) * 50)) + (sin((CutsceneKit.csSec * 2) + k) * 7), z, z * 0.8)
	elif JS.eq(e.get("el"), "Water"):
		for k in range(3):
			var a = (CutsceneKit.csSec * 1.7) + (k * 2.1)
			ctx.lineCap = "round"
			ctx.strokeStyle = CutsceneKit.csRgb(([110, 184, 255] if JS.t(k) else [206, 232, 255]), 0.75)
			ctx.lineWidth = 9 - (k * 2)
			ctx.beginPath()
			ctx.ellipse(x, (y - 60) - (k * 46), 106 - (k * 9), 25, 0, a, a + 3.3)
			ctx.stroke()
			ctx.lineCap = "butt"
	elif JS.eq(e.get("el"), "Nature"):
		for k in range(14):
			var v = CutsceneKit.csFrac(CutsceneKit.csHash(k) + (CutsceneKit.csSec * 0.13))
			var a = (k * 1.9) + (CutsceneKit.csSec * 1.1)
			ctx.save()
			ctx.translate(x + (cos(a) * 98), (y - 250) + (v * 250))
			ctx.rotate(a)
			ctx.fillStyle = CutsceneKit.csRgb(([130, 226, 110] if JS.t(JS.mod(k, 2)) else [70, 168, 80]), sin(v * PI))
			ctx.beginPath()
			ctx.ellipse(0, 0, 11, 5, 0, 0, PI * 2)
			ctx.fill()
			ctx.restore()
	elif JS.eq(e.get("el"), "Plasma"):
		for k in range(4):
			var a = (CutsceneKit.csSec * 2.1) + ((k * PI) / 2.0)
			var ox = x + (cos(a) * 104)
			var oy = (y - 110) + (sin(a) * 74)
			CutsceneKit.csGlow(ox, oy, 52, c, 0.95)
			ctx.fillStyle = "#ffe9ff"
			ctx.beginPath()
			ctx.arc(ox, oy, 8, 0, PI * 2)
			ctx.fill()
		CutsceneKit.csRing(x, y - 110, 104, 0.71, c, 0.4, 2)
	else:
		for k in range(6):
			var a = (CutsceneKit.csSec * (2.2 + (k * 0.18))) + (k * 1.4)
			ctx.lineCap = "round"
			ctx.strokeStyle = CutsceneKit.csRgb([222, 244, 250], 0.6)
			ctx.lineWidth = 3
			ctx.beginPath()
			ctx.ellipse(x, (y - 16) - (k * 40), 46 + (k * 15), 11 + (k * 2), 0, a, a + 2.6)
			ctx.stroke()
			ctx.lineCap = "butt"

func drawGatekeepers(t = null, s = null):
	var gap = (430 if JS.t(CutsceneKit.csTall) else 440)
	var gy = CutsceneKit.csH * (0.62 if JS.t(CutsceneKit.csTall) else 0.76)
	var px = (7.6 if JS.t(CutsceneKit.csTall) else 6.6)
	var pos = CutsceneKit.csLerp(-0.35, 7.35, CutsceneKit.csRange(s, 0.2, 13.4))
	# The camera lingers on each one in turn
	var base = floori(pos)
	var eased = base + CutsceneKit.csInOut(CutsceneKit.csInOut(pos - base))
	var camX = (eased * gap if JS.t(CutsceneKit.csTall) else CutsceneKit.csLerp(0.9, 6.1, CutsceneKit.csRange(pos, 0, 7)) * gap)
	var near = CutsceneKit.csClamp(JS.round(pos), 0, 7)
	CutsceneKit.csCam(camX, 0, 1, 0, 0)
	CutsceneKit.csFill([[0, "#0b0718"], [0.6, "#22163a"], [1, "#0a0614"]])
	CutsceneKit.csDepth(0.4)
	var _fn11 = func(g = null, w = null, h = null):
		CutsceneKit.csBricks(g, 0, 0, w, h, 34, [44, 34, 64], 33)
		var m = g.createLinearGradient(0, 0, 0, h)
		m.addColorStop(0, "rgba(6,3,14,0.92)")
		m.addColorStop(1, "rgba(6,3,14,0.35)")
		g.fillStyle = m
		g.fillRect(0, 0, w, h)
	CutsceneKit.csArt("pwall", -40, 0, (CutsceneKit.csW + ((gap * 7) * 0.4)) + 80, gy + 10, _fn11)
	CutsceneKit.csDepth(1)
	var f = CutsceneKit.csCtx.createLinearGradient(0, gy - 10, 0, CutsceneKit.csH)
	f.addColorStop(0, "#382a50")
	f.addColorStop(1, "#0a0614")
	CutsceneKit.csCtx.fillStyle = f
	CutsceneKit.csCtx.fillRect(camX - 60, gy - 10, CutsceneKit.csW + 120, CutsceneKit.csH)
	var _arr12 = JS.iter(CutsceneKit.CS_ELEMENTS)
	for i in range(len(_arr12)):
		var e = _arr12[i]
		var x = (CutsceneKit.csW / 2.0) + (i * gap)
		if abs((x - camX) - (CutsceneKit.csW / 2.0)) > ((CutsceneKit.csW / 2.0) + 260):
			continue
		var on = CutsceneKit.csInOut(CutsceneKit.csRange(pos, i - 0.75, i - 0.2))
		var rgb = e.get("c")
		var y = gy + 26
		var top = (gy - (px * 30)) - 146
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(rgb, [24, 12, 34], 0.62), 1)
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(x - 58, 0)
		CutsceneKit.csCtx.lineTo(x + 58, 0)
		CutsceneKit.csCtx.lineTo(x + 58, top)
		CutsceneKit.csCtx.lineTo(x, top + 44)
		CutsceneKit.csCtx.lineTo(x - 58, top)
		CutsceneKit.csCtx.closePath()
		CutsceneKit.csCtx.fill()
		CutsceneKit.csShaft(x, -20, 90, 330, gy + 50, 0, CutsceneKit.csMix(rgb, [255, 255, 255], 0.35), 0.4 * on)
		CutsceneKit.csGlow(x, y - 100, 240, rgb, 0.12 + (0.42 * on))
		CutsceneKit.csCtx.save()
		CutsceneKit.csCtx.translate(x, y)
		CutsceneKit.csCtx.scale(1, 0.2)
		CutsceneKit.csGlow(0, 0, 220, rgb, 0.7 * on)
		CutsceneKit.csCtx.restore()
		CutsceneKit.csShadow(x, y, 74, 0.5)
		CutsceneKit.csFig("guard", e.get("el"), {
			"id": "g" + JS.s(e.get("el")) + JS.s((1 if on > 0.5 else 0)),
			"shade": [12, 8, 26],
			"k": (0.1 if on > 0.5 else 0.72),
			"rim": CutsceneKit.csMix(rgb, [255, 255, 255], 0.45),
			"side": 1,
		}, x, y, px, {})
		if on > 0.5:
			elementFx(e, i, x, y, s)
		CutsceneKit.csCtx.globalAlpha = on
		CutsceneKit.csCtx.font = "bold 32px 'Cinzel', serif"
		CutsceneKit.csCtx.textAlign = "center"
		CutsceneKit.csCtx.textBaseline = "middle"
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(rgb, [255, 255, 255], 0.35), 1)
		CutsceneKit.csCtx.fillText(e.get("el").to_upper(), x, ((gy - (px * 30)) - 74) + ((46 * (1 - on)) * 0.3))
		CutsceneKit.csCtx.globalAlpha = 1
	# Badge row fills in as each leader is shown
	CutsceneKit.csFlat()
	var _arr13 = JS.iter(CutsceneKit.CS_ELEMENTS)
	for i in range(len(_arr13)):
		var e = _arr13[i]
		var x = (CutsceneKit.csW / 2.0) + ((i - 3.5) * 34)
		var y = CutsceneKit.csH * 0.09
		var on = (i <= near and pos > (i - 0.4))
		if on:
			CutsceneKit.csGlow(x, y, 26, e.get("c"), 0.7)
		CutsceneKit.csCtx.fillStyle = (CutsceneKit.csRgb(e.get("c"), 1) if on else "rgba(120,104,150,0.4)")
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(x, y - 9)
		CutsceneKit.csCtx.lineTo(x + 9, y)
		CutsceneKit.csCtx.lineTo(x, y + 9)
		CutsceneKit.csCtx.lineTo(x - 9, y)
		CutsceneKit.csCtx.closePath()
		CutsceneKit.csCtx.fill()

# ── 5. The pause ────────────────────────────────────────────────────────────
# He raises a hand to start the League, then notices the player's staff
func drawPause(t = null, s = null):
	var gy = CutsceneKit.csH * (0.52 if JS.t(CutsceneKit.csTall) else 0.6)
	var see = 2.4
	var after = s - see
	var cold = CutsceneKit.csInOut(CutsceneKit.csRange(s, see, see + 0.7))
	var push = CutsceneKit.csInOut(CutsceneKit.csRange(s, see + 0.3, 8.4))
	CutsceneKit.csCam(0, CutsceneKit.csLerp(-20, (-gy) * 0.2, push), CutsceneKit.csLerp(1.02, (1.42 if JS.t(CutsceneKit.csTall) else 1.55), push), 0, (5 * exp((-after) * 3) if after > 0 else 0))
	drawHall(gy, cold)
	var x = CutsceneKit.csW / 2.0
	var y = gy - 44
	var p = 4.6
	CutsceneKit.csGlow(x, y - 90, 380, CutsceneKit.csMix([255, 170, 80], [120, 84, 255], cold), 0.45)
	drawThrone(x, y, 1)
	CutsceneKit.csFig("dark", "", DARK, x, y + 2, p, {})
	# His arm goes up, stops, and slowly comes down again. The hand is empty.
	var lift = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.9, 1.9)) * (1 - (0.75 * CutsceneKit.csInOut(CutsceneKit.csRange(s, 4.4, 7))))
	var hx = (x + (9 * p)) + (lift * 46)
	var hy = (y - (13 * p)) - (lift * 84)
	for i in range(0, 8 + 1):
		CutsceneKit.csCtx.fillStyle = ("#d8b498" if i > 6 else ("#33295c" if JS.t(JS.mod(i, 2)) else "#4c3f80"))
		CutsceneKit.csCtx.fillRect(CutsceneKit.csLerp(x + (8 * p), hx, i / 8.0) - (p * 1.4), CutsceneKit.csLerp(y - (14 * p), hy, i / 8.0) - (p * 1.4), p * 2.8, p * 2.8)
	drawCrowd(gy, 0, false)
	# The player at the front, whose staff has started to glow
	var hpx = (5.2 if JS.t(CutsceneKit.csTall) else 5)
	var fy = gy + (118 if JS.t(CutsceneKit.csTall) else 112)
	var ox = x - (hpx * 9)
	var oy = fy - (hpx * 30)
	var lit = CutsceneKit.csInOut(CutsceneKit.csRange(s, see - 0.5, see + 0.2)) * (0.75 + (0.25 * sin(CutsceneKit.csSec * 3)))
	CutsceneKit.csShadow(x, fy, hpx * 11, 0.45)
	CutsceneKit.csFig("hero", heroEl(), CROWD, x, fy, hpx, {})
	CutsceneKit.csGlow(ox, oy, 120, [226, 160, 255], 0.95 * lit)
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([255, 244, 255], lit)
	CutsceneKit.csCtx.fillRect(ox - hpx, oy - hpx, hpx * 2, hpx * 2)
	if after > 0:
		CutsceneKit.csRing(ox, oy, 12 + (CutsceneKit.csOut(after / 1.6) * 420), 1, [236, 200, 255], 0.7 * (1 - CutsceneKit.csRange(after, 0, 1.6)), 5)
	CutsceneKit.csDrift(20, 33, ox - 70, oy - 60, 140, 200, 0, -34, [236, 200, 255], 3, 0.9 * lit)
	CutsceneKit.csFlat()
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([8, 4, 26], 0.34 * cold)
	CutsceneKit.csCtx.fillRect(0, 0, CutsceneKit.csW, CutsceneKit.csH)

# ── 6. The League begins ────────────────────────────────────────────────────
func drawBegin(t = null, s = null):
	var gy = CutsceneKit.csH * (0.56 if JS.t(CutsceneKit.csTall) else 0.66)
	var cs = (0.95 if JS.t(CutsceneKit.csTall) else 1.12)
	var bell = 0.6
	var stop = 6
	var open = CutsceneKit.csOut(CutsceneKit.csRange(s, bell, bell + 0.45))
	CutsceneKit.csCam(0, CutsceneKit.csLerp(0, (-CutsceneKit.csH) * 0.12, CutsceneKit.csInOut(CutsceneKit.csRange(s, stop, 9.4))), CutsceneKit.csLerp(1.16, 1.06, CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 3))) + (0.34 * CutsceneKit.csInOut(CutsceneKit.csRange(s, stop, 9.8))), 0, (10 * exp((-(s - bell)) * 3) if s > bell else 0))
	nightGround(gy)
	CutsceneKit.csCastle(CutsceneKit.csW / 2.0, gy + 4, cs, open)
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(CutsceneKit.csW / 2.0, gy + 34)
	CutsceneKit.csCtx.scale(1, 0.26)
	CutsceneKit.csGlow(0, 0, 460, [255, 150, 70], 0.75 * open)
	CutsceneKit.csCtx.restore()
	# One lit window high in the middle tower, with a hood in it
	var wy = (gy + 4) - (262 * cs)
	var seen = CutsceneKit.csInOut(CutsceneKit.csRange(s, stop - 0.6, stop + 1))
	CutsceneKit.csGlow(CutsceneKit.csW / 2.0, wy - (16 * cs), 120 * cs, [150, 110, 255], 0.75 * seen)
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([206, 180, 255], seen)
	CutsceneKit.csArchPath(CutsceneKit.csCtx, CutsceneKit.csW / 2.0, wy + (8 * cs), 34 * cs, 56 * cs)
	CutsceneKit.csCtx.fill()
	CutsceneKit.csFig("dark", "", {"id": "window", "shade": [14, 8, 34], "k": 0.72, "rim": [150, 120, 220], "side": 1}, CutsceneKit.csW / 2.0, wy + (12 * cs), 1.45 * cs, {"a": seen})
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([42, 36, 58], seen)
	CutsceneKit.csCtx.fillRect((CutsceneKit.csW / 2.0) - (22 * cs), wy + (7 * cs), 44 * cs, 9 * cs)
	# Everyone runs for the road at once
	var run = []
	for i in range(26):
		var k = (((s - bell) - 0.15) - (i * 0.13)) / float((2.5 + (CutsceneKit.csHash(i) * 0.7)))
		if (k <= 0 or k >= 1):
			continue
		var sd = (1 if JS.t(JS.mod(i, 2)) else -1)
		var e = pow(k, 1.5)
		run.append({
			"x": (CutsceneKit.csW / 2.0) + (((sd * e) * CutsceneKit.csW) * (0.34 + (CutsceneKit.csHash(i + 9) * 0.45))),
			"y": CutsceneKit.csLerp(gy + 10, CutsceneKit.csH * (0.86 if JS.t(CutsceneKit.csTall) else 1.12), e),
			"px": CutsceneKit.csLerp(1.9, 7, e) * CutsceneKit.csK,
			"el": JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(i * 3, 8)).get("el"),
			"id": "crowd",
			"flip": sd < 0,
			"move": true,
		})
	var hk = CutsceneKit.csRange(s, bell + 1.7, 4.6)
	var moving = (hk > 0 and hk < 1)
	if hk > 0:
		run.append({
			"x": CutsceneKit.csLerp(CutsceneKit.csW / 2.0, CutsceneKit.csW * (0.36 if JS.t(CutsceneKit.csTall) else 0.38), hk),
			"y": CutsceneKit.csLerp(gy + 10, gy + (CutsceneKit.csH * (0.13 if JS.t(CutsceneKit.csTall) else 0.2)), hk),
			"px": CutsceneKit.csLerp(1.9, 4.6 * CutsceneKit.csK, hk),
			"el": heroEl(),
			"id": "hero",
			"flip": moving,
			"move": moving,
		})
	JS.sort(run, func(a = null, b = null): return a.get("y") - b.get("y"))
	for r in JS.iter(run):
		CutsceneKit.csShadow(r.get("x"), r.get("y"), r.get("px") * 11, 0.4)
		CutsceneKit.csFig(r.id, r.get("el"), OUTSIDE, r.get("x"), r.get("y") + CutsceneKit.csBob(4, r.get("px"), r.get("move")), r.get("px"), {"step": CutsceneKit.csStep(8, r.get("move")), "flip": r.get("flip")})
		if r.get("id") == "hero":
			CutsceneKit.csGlow(r.get("x") + (r.get("px") * (9 if JS.t(r.get("flip")) else -9)), r.get("y") - (r.get("px") * 30), 90, [226, 160, 255], 0.7)
	CutsceneKit.csDust(CutsceneKit.csW / 2.0, gy + 20, (s - bell) - 0.2, 420, [150, 120, 160])
	CutsceneKit.csDust(CutsceneKit.csW / 2.0, gy + 70, (s - bell) - 1.1, 560, [150, 120, 160])
	CutsceneKit.csDrift(24, 9, 0, gy - 240, CutsceneKit.csW, 420, 6, -20, [255, 190, 110], 4, 0.7)

func playThroneRoomCutscene(onComplete = null):
	CutsceneKit.csPlay(SCENES, onComplete)
