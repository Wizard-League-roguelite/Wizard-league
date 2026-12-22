# EndingCutscene — generated from js/rendering/ending_cutscene.js by tools/js2gd.js
extends Node

var HALL = null
var NIGHT = null
var DAWN = null
var TAKING = 14.6
# length of scene 4
var SLAM = 4.6
var GOLD = null
var TAKERS = null
var TAKE = null
var SCENES = null

func _boot():
	# ===== ending_cutscene.js =====
	# The ending where the player plants the staff: the offer → the planting → the tree grows and
	# morning comes → wizards take their staffs, and the door is open → the last one.
	# Plays after the Game Master is beaten, until there is a choice between this and taking the throne.
	# Places are in cutsceneSets.js; the player, camera and drawing helpers are in cutsceneKit.js.
	HALL = {"id": "endhall", "shade": [18, 12, 44], "k": 0.46, "rim": [196, 170, 255], "side": 1}
	NIGHT = {"id": "endnight", "shade": [24, 12, 58], "k": 0.34, "rim": [226, 160, 255], "side": -1}
	DAWN = {"id": "enddawn", "shade": [70, 40, 70], "k": 0.14, "rim": [255, 232, 176], "side": 1}
	# second of scene 2 at which the staff goes into the ground
	GOLD = [255, 214, 120]
	# ── The staffs on the tree. Number 3 is the player's. ────────────────────────
	TAKERS = ["Fire", "Nature", "Lightning", "", "Water", "host"]
	# the last is the old Game Master
	TAKE = [3, 7.4, 5.2, 0, 4.1, 10.6]
	SCENES = [
		{
			"d": 13.4,
			"draw": drawThroneLeft,
			"snd": "ending_1",
			"caps": [
				[0.049, 0.482, "“You won.  The throne is yours now.  That has always been the rule.”"],
				[0.549, 0.911, "You thought about it for longer than you would like to admit."],
			],
		},
		{
			"d": 8.6,
			"draw": drawPlanting,
			"snd": "ending_2",
			"caps": [[0.076, 0.721, "Instead, you walked outside, and planted the staff in the ground."]],
		},
		{
			"d": 14.4,
			"draw": drawGrowing,
			"snd": "ending_3",
			"keep": true,
			"caps": [
				[0.052, 0.364, "It had been a tree once.  It remembered how."],
				[0.483, 0.757, "Morning came.  The bell did not ring."],
				[0.76, 0.997, "For the first time, it was tomorrow."],
			],
		},
		{
			"d": 14.6,
			"draw": drawTaking,
			"snd": "ending_4",
			"keep": true,
			"caps": [
				[0.051, 0.288, "They came from all over the Veil."],
				[0.353, 0.619, "There was a staff for every one of them."],
				[0.777, 0.947, "Even him."],
			],
		},
		{
			"d": 15.8,
			"draw": drawLast,
			"snd": "ending_5",
			"keep": true,
			"caps": [
				[0.028, 0.302, "The door had come back.  You could have gone home."],
				[0.313, 0.649, "But there was one staff left, and it was not like the last one."],
				[0.68, 0.997, "Nobody knew what would happen next.  That was the best part."],
			],
		},
	]

func heroEl():
	return JS.or_(State.playerElement, "Water")

# ── 1. The empty throne ─────────────────────────────────────────────────────
func drawThroneLeft(t = null, s = null):
	var gy = CutsceneKit.csH * (0.52 if JS.t(CutsceneKit.csTall) else 0.6)
	var x = CutsceneKit.csW / 2.0
	var y = gy - 44
	var away = CutsceneKit.csInOut(CutsceneKit.csRange(s, 11.2, 13.8))
	CutsceneKit.csCam(0, CutsceneKit.csLerp(-60, (-gy) * 0.1, CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 6))), CutsceneKit.csLerp(1.02, 1.2, CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 9))), 0, 0)
	CutsceneSets.csHall(gy, 1)
	CutsceneKit.csDial(x, y - 120, 170, [214, 190, 255], 0.3 + (0.1 * sin(CutsceneKit.csSec * 1.7)), (-CutsceneKit.csSec) * 0.12)
	CutsceneKit.csShaft(x, y - 420, 50, 230, 430, 0, [226, 210, 255], 0.34)
	CutsceneSets.csThrone(x, y, 1.1)
	# He has stood up from it, with his hood down, and holds out a hand to the empty seat
	var gp = 4.6
	var gx = x + (128 if JS.t(CutsceneKit.csTall) else 150)
	var gy2 = gy + 22
	var off = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.6, 1.8))
	CutsceneKit.csShadow(gx, gy2, gp * 12, 0.4)
	CutsceneKit.csFig("host", "", {"id": "host", "shade": [18, 12, 44], "k": 0.2, "rim": [226, 210, 255], "side": -1}, gx, gy2, gp, {})
	for i in range(0, 7 + 1):
		CutsceneKit.csCtx.fillStyle = ("#d8b498" if i > 5 else ("#33295c" if JS.t(JS.mod(i, 2)) else "#4c3f80"))
		CutsceneKit.csCtx.fillRect(((gx - (8 * gp)) - ((i * 6) * off)) - (gp * 1.3), ((gy2 - (14 * gp)) + (i * (6 - (8 * off)))) - (gp * 1.3), gp * 2.6, gp * 2.6)
	# The player, looking at it, then turning and walking out past the camera
	var px = CutsceneKit.csLerp((5 if JS.t(CutsceneKit.csTall) else 4.8), 11, away)
	var fy = CutsceneKit.csLerp(gy + 108, CutsceneKit.csH * 1.32, away)
	var hx = x + ((away * CutsceneKit.csW) * 0.1)
	CutsceneKit.csShadow(hx, fy, px * 11, 0.45)
	CutsceneKit.csFig("hero", heroEl(), HALL, hx, fy + CutsceneKit.csBob(2.6, px, away > 0), px, {"step": CutsceneKit.csStep(5.2, away > 0)})
	CutsceneKit.csGlow(hx - (px * 9), fy - (px * 30), 130, [226, 160, 255], 0.8)
	CutsceneKit.csDrift(26, 61, 0, CutsceneKit.csH * 0.1, CutsceneKit.csW, CutsceneKit.csH * 0.7, 4, 9, [206, 190, 255], 3, 0.5)
	CutsceneKit.csFlat()
	CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([8, 4, 26], 0.2)
	CutsceneKit.csCtx.fillRect(0, 0, CutsceneKit.csW, CutsceneKit.csH)

# Scenes 2 to 5 are one long shot in the meadow. The dial and the tree stay where they are.
func root():
	return {
		"x": CutsceneKit.csW / 2.0,
		"y": CutsceneSets.csVeilGy() + (CutsceneKit.csH * (0.09 if JS.t(CutsceneKit.csTall) else 0.13)),
		"px": (4.6 if JS.t(CutsceneKit.csTall) else 4.4),
	}

func handOff(px = null, flip = null):
	return (9 if JS.t(flip) else -9) * px

# Cracks of light in the ground around the staff
func veins(r = null, after = null, show = null):
	if show <= 0:
		return
	for i in range(9):
		var a = (((i / 9.0) * PI) * 2) + 0.3
		var l = CutsceneKit.csOut(after / 2.4) * (130 + (CutsceneKit.csHash(i) * 150))
		CutsceneKit.csCtx.strokeStyle = CutsceneKit.csRgb([244, 214, 255], (0.75 - (0.3 * sin((CutsceneKit.csSec * 3) + i))) * show)
		CutsceneKit.csCtx.lineWidth = 3
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.moveTo(r.get("x"), r.get("y") + 6)
		for k in range(1, 5 + 1):
			CutsceneKit.csCtx.lineTo(r.get("x") + (((cos(a + ((CutsceneKit.csHash((i * 7) + k) - 0.5) * 0.5)) * l) * k) / 5.0), (r.get("y") + 6) + ((((sin(a + ((CutsceneKit.csHash((i * 7) + k) - 0.5) * 0.5)) * l) * k) / 5.0) * 0.24))
		CutsceneKit.csCtx.stroke()

# ── 2. The planting ─────────────────────────────────────────────────────────
func drawPlanting(t = null, s = null):
	var r = root()
	var px = r.get("px") * 1.15
	var len_ = px * 29
	var after = s - SLAM
	var near = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 4.4)) * (1 - CutsceneKit.csInOut(CutsceneKit.csRange(s, 5.6, 8)))
	CutsceneKit.csCam(0, (50 if JS.t(CutsceneKit.csTall) else 60) * near, 1 + ((0.25 if JS.t(CutsceneKit.csTall) else 0.5) * near), 0, (13 * exp((-after) * 3.4) if after > 0 else 0))
	# The dial turns until the staff goes in, then stops
	CutsceneSets.csVeil(0.5, 1 + (min(s, SLAM) * 0.09))
	var walk = CutsceneKit.csRange(s, 0, 2.6)
	var moving = s < 2.6
	var hx = CutsceneKit.csLerp(r.get("x") - (CutsceneKit.csW * 0.42), r.get("x"), walk) - handOff(px, false)
	var raise = CutsceneKit.csInOut(CutsceneKit.csRange(s, 3.1, 4)) * (1 if s < (SLAM - 0.16) else 1 - CutsceneKit.csRange(s, SLAM - 0.16, SLAM))
	if after > 0:
		# Light runs out through the ground
		CutsceneKit.csCtx.save()
		CutsceneKit.csCtx.translate(r.get("x"), r.get("y") + 6)
		CutsceneKit.csCtx.scale(1, 0.24)
		CutsceneKit.csGlow(0, 0, 120 + (330 * CutsceneKit.csOut(after / 2.0)), [220, 160, 255], 0.7)
		CutsceneKit.csCtx.restore()
		veins(r, after, 1)
		CutsceneKit.csRing(r.get("x"), r.get("y"), 20 + (CutsceneKit.csOut(after / 1.4) * 520), 0.24, [240, 206, 255], 0.9 * (1 - CutsceneKit.csRange(after, 0, 1.4)), 8)
		CutsceneKit.csDust(r.get("x"), r.get("y"), after, 200, [170, 140, 210])
		CutsceneKit.csBurst(r.get("x"), r.get("y") - 8, after, 36, 260, 520, 170, 1.5, [240, 206, 255], 6)
	CutsceneKit.csShadow(hx, r.get("y"), px * 11, 0.45)
	CutsceneKit.csFig("hero", heroEl(), NIGHT, hx, r.get("y") + CutsceneKit.csBob(2.6, px, moving), px, {"bare": true, "step": CutsceneKit.csStep(5.2, moving)})
	CutsceneKit.csStaff(r.get("x") + ((hx + handOff(px, false)) - r.get("x") if walk < 1 else 0), ((r.get("y") - (raise * 52)) + (10 if after > 0 else 0)) + CutsceneKit.csBob(2.6, px, moving), len_, 0, 0.75 + (0.25 * CutsceneKit.csRange(after, 0, 0.3)))
	CutsceneKit.csDrift(34, 31, 0, CutsceneSets.csVeilGy() - 260, CutsceneKit.csW, 520, (0.5 if after > 0 else 5), (-34 if after > 0 else -16), [236, 190, 255], 4, 0.75)

# ── 3. The tree ─────────────────────────────────────────────────────────────
func field(day = null, brk = null):
	CutsceneSets.csVeil(0.5, 1 + (SLAM * 0.09), {"day": day, "brk": brk})

func drawGrowing(t = null, s = null):
	var r = root()
	var h = CutsceneSets.csTreeH()
	var day = CutsceneKit.csInOut(CutsceneKit.csRange(s, 6.4, 11.5))
	var g = CutsceneKit.csRange(s, 0.8, 10.5)
	CutsceneKit.csCam(0, CutsceneKit.csLerp(0, (-30 if JS.t(CutsceneKit.csTall) else -40), CutsceneKit.csInOut(CutsceneKit.csRange(s, 1, 9))), CutsceneKit.csLerp(1, 0.94, CutsceneKit.csInOut(CutsceneKit.csRange(s, 2, 10))), 0, (5 * CutsceneKit.csRange(s, 0.8, 2)) * (1 - CutsceneKit.csRange(s, 7, 9.5)))
	field(day, max(0, s - 4))
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(r.get("x"), r.get("y") + 6)
	CutsceneKit.csCtx.scale(1, 0.24)
	CutsceneKit.csGlow(0, 0, 450, [220, 160, 255], 0.7 * (1 - day))
	CutsceneKit.csCtx.restore()
	veins(r, 9, 1 - CutsceneKit.csRange(s, 1, 4))
	CutsceneKit.csShadow(r.get("x"), r.get("y") + 6, (h * 0.34) * CutsceneKit.csRange(g, 0.2, 0.9), 0.3)
	drawDoor(CutsceneKit.csInOut(CutsceneKit.csRange(s, 10, 12.6)))
	CutsceneSets.csTree(r.get("x"), r.get("y") + 10, h, g, day)
	# The staff goes up with the top of the tree until the leaves close over it
	var px = r.get("px") * 1.15
	var len_ = px * 29
	var lift = CutsceneKit.csLerp(0, h * 0.68, CutsceneKit.csOut(CutsceneKit.csRange(g, 0.08, 0.75)))
	var show = 1 - CutsceneKit.csRange(g, 0.6, 0.8)
	if show > 0:
		CutsceneKit.csCtx.save()
		CutsceneKit.csCtx.globalAlpha = show
		CutsceneKit.csStaff(r.get("x"), (r.get("y") + 10) - (lift * 0.8), len_, 0, show)
		CutsceneKit.csCtx.restore()
	CutsceneKit.csGlow(r.get("x"), (r.get("y") - len_) - (lift * 0.8), 90 + (60 * sin(CutsceneKit.csSec * 2)), [240, 200, 255], 0.5 * (1 - day))
	var _arr1 = JS.iter([0.8, 4, 6.6])
	for i in range(len(_arr1)):
		var at = _arr1[i]
		CutsceneKit.csRing(r.get("x"), r.get("y") - (h * 0.4), 30 + (CutsceneKit.csOut((s - at) / 1.6) * 640), 0.9, ([255, 240, 214] if JS.eq(i, 1) else [230, 190, 255]), (0.6 * (1 - CutsceneKit.csRange(s, at, at + 1.6)) if s > at else 0), 6)
	# The player steps back to watch
	var back = CutsceneKit.csRange(s, 0.7, 2.6)
	var moving = (back > 0 and back < 1)
	var hx = (r.get("x") - handOff(px, false)) + (back * (110 if JS.t(CutsceneKit.csTall) else 190))
	CutsceneKit.csShadow(hx, r.get("y") + (back * 26), px * 11, 0.4)
	CutsceneKit.csFig("hero", heroEl(), (DAWN if day > 0.5 else NIGHT), hx, (r.get("y") + (back * 26)) + CutsceneKit.csBob(2.6, px, moving), px, {"bare": true, "step": CutsceneKit.csStep(5.2, moving), "flip": true})
	CutsceneKit.csDrift(44, 71, r.get("x") - (h * 0.7), r.get("y") - h, h * 1.4, h, 6, 22, CutsceneKit.csMix([240, 200, 255], [255, 230, 170], day), 5, 0.9 * CutsceneKit.csRange(s, 5, 8))
	# Staffs grow like fruit
	for i in range(len(CutsceneSets.CS_HOOKS)):
		hanging(i, CutsceneKit.csOut(CutsceneKit.csRange(s, 9.4 + (i * 0.35), 10.4 + (i * 0.35))))

# ── The door he came in by, back again now that a day has ended ──────────────
func door():
	return {
		"x": (CutsceneKit.csW / 2.0) - (CutsceneKit.csW * (0.33 if JS.t(CutsceneKit.csTall) else 0.36)),
		"y": CutsceneSets.csVeilGy() + (34 if JS.t(CutsceneKit.csTall) else 30),
		"h": (170 if JS.t(CutsceneKit.csTall) else 200),
	}

func drawDoor(power = null):
	if power <= 0:
		return
	var d = door()
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.globalAlpha = CutsceneKit.csRange(power, 0, 0.3)
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(d.get("x"), d.get("y") + 4)
	CutsceneKit.csCtx.scale(1, 0.22)
	CutsceneKit.csGlow(0, 0, 170, [190, 120, 255], 0.6 * power)
	CutsceneKit.csCtx.restore()
	CutsceneKit.csPortal(d.get("x"), d.get("y"), d.get("h"), power, true)
	CutsceneKit.csCtx.restore()

# second of scene 4 at which each one is taken
func takerEl(i = null):
	return ("Plasma" if JS.eq(JS.idx(TAKERS, i), heroEl()) else JS.idx(TAKERS, i))

# nobody looks like the player
func fruit(i = null):
	return (GOLD if JS.eq(i, 3) else ([220, 150, 255] if JS.eq(i, 5) else JS.find(CutsceneKit.CS_ELEMENTS, func(e = null): return JS.eq(e.get("el"), takerEl(i))).get("c")))

func hanging(i = null, k = null):
	if k <= 0:
		return
	var r = root()
	var h = CutsceneSets.csTreeH()
	var p = CutsceneSets.csHook(i, r.get("x"), r.get("y") + 10, h)
	var len_ = (r.get("px") * 29) * k
	var sway = sin((CutsceneKit.csSec * 1.2) + (i * 1.7)) * 0.035
	CutsceneKit.csCtx.strokeStyle = "#5a7a44"
	CutsceneKit.csCtx.lineWidth = 3
	CutsceneKit.csCtx.beginPath()
	CutsceneKit.csCtx.moveTo(p.get("x"), p.get("y") - 26)
	CutsceneKit.csCtx.lineTo(p.get("x"), p.get("y"))
	CutsceneKit.csCtx.stroke()
	CutsceneKit.csStaff(p.get("x"), p.get("y") + len_, len_, sway, (0.6 * k) + (0.12 * sin((CutsceneKit.csSec * 2.4) + i)), fruit(i))

# A staff on its way from the branch to a hand; k: 0..1
func falling(i = null, k = null, handX = null, footY = null):
	var r = root()
	var h = CutsceneSets.csTreeH()
	var p = CutsceneSets.csHook(i, r.get("x"), r.get("y") + 10, h)
	var len_ = r.get("px") * 29
	var e = CutsceneKit.csInOut(k)
	CutsceneKit.csStaff(CutsceneKit.csLerp(p.get("x"), handX, e), CutsceneKit.csLerp(p.get("y") + len_, footY, e), len_, sin(k * PI) * 0.18, 0.75, fruit(i))

# One wizard: walks in, stops under a staff, it comes down to them, and they walk off with it
func taker(i = null, s = null):
	var r = root()
	var h = CutsceneSets.csTreeH()
	var px = r.get("px")
	var at = JS.idx(TAKE, i)
	var sd = (-1 if JS.un(JS.idx(JS.idx(CutsceneSets.CS_HOOKS, i), 0)) < 0 else 1)
	var hook = CutsceneSets.csHook(i, r.get("x"), 0, h).get("x")
	var flipIn = sd > 0
	var stand = hook - handOff(px, flipIn)
	var y = (r.get("y") + 34) + ((JS.mod(i, 3)) * 13)
	var come = CutsceneKit.csRange(s, at - 3.4, at - 0.7)
	# Three of them go home through the door, and so does he. The other two stay.
	var home = not JS.eq(i, 4)
	var go = (CutsceneKit.csRange(s, at + 2.4, at + 8.4) if JS.eq(i, 5) else CutsceneKit.csRange(s, at + 1.6, at + 6.2))
	if go >= 1:
		return null
	var x0 = CutsceneKit.csLerp(stand + ((sd * CutsceneKit.csW) * 0.6), stand, come)
	var d = door()
	var left = (home or sd < 0)
	return {
		"i": i,
		"x": (CutsceneKit.csLerp(x0, d.get("x"), go) if home else x0 + ((go * CutsceneKit.csW) * 0.75)),
		"y": (CutsceneKit.csLerp(y, d.get("y") + 4, go) if home else y + (go * 60)),
		"px": px * (CutsceneKit.csLerp(1, 0.62, go) if home else 1 + (go * 0.25)),
		"a": (1 - CutsceneKit.csRange(go, 0.93, 1) if home else 1),
		"moving": (go > 0 or (come > 0 and come < 1)),
		"flip": (left if go > 0 else flipIn),
		"got": s >= (at + 0.6),
		"k": CutsceneKit.csRange(s, at, at + 0.6),
		"since": (s - at) - 0.6,
	}

func drawTaker(w = null, s = null):
	var hop = (sin(w.get("k") * PI) * 12 if (w.get("k") > 0 and w.get("k") < 1) else 0)
	CutsceneKit.csShadow(w.get("x"), w.get("y"), w.get("px") * 10, 0.3)
	var y = (w.get("y") - hop) + CutsceneKit.csBob(2.6, w.get("px"), w.get("moving"))
	var o = {
		"bare": (not JS.t(w.get("got"))),
		"step": CutsceneKit.csStep(5.2, w.get("moving")),
		"flip": w.get("flip"),
		"a": w.get("a"),
	}
	if JS.eq(w.get("i"), 5):
		CutsceneKit.csFig("host", "", {"id": "freed", "shade": [70, 40, 70], "k": 0.1, "rim": [255, 232, 176], "side": 1}, w.get("x"), y, w.get("px"), {"flip": w.get("flip"), "a": w.get("a")})
		if (JS.t(w.get("got")) and w.get("a") > 0.5):
			CutsceneKit.csStaff(w.get("x") + (handOff(w.get("px"), w.get("flip")) * 1.25), y, w.get("px") * 29, 0, 0.5)
	else:
		CutsceneKit.csFig("crowd", takerEl(w.get("i")), DAWN, w.get("x"), y, w.get("px"), o)
	var hx = w.get("x") + handOff(w.get("px"), w.get("flip"))
	var top = w.get("y") - (w.get("px") * 30)
	if (w.get("k") > 0 and not JS.t(w.get("got"))):
		falling(w.get("i"), w.get("k"), hx, w.get("y"))
	if JS.t(w.get("got")):
		CutsceneKit.csGlow(hx, top, 80, fruit(w.get("i")), 0.7 * w.get("a"))
		CutsceneKit.csRing(hx, top, 8 + (CutsceneKit.csOut(w.get("since") / 0.9) * 150), 1, fruit(w.get("i")), 0.9 * (1 - CutsceneKit.csRange(w.get("since"), 0, 0.9)), 5)
		CutsceneKit.csBurst(hx, top, w.get("since"), 18, 500 + (w.get("i") * 40), 260, 90, 1.1, CutsceneKit.csMix(fruit(w.get("i")), [255, 255, 255], 0.4), 5)

func morning():
	var r = root()
	var h = CutsceneSets.csTreeH()
	field(1, 99)
	drawDoor(1)
	CutsceneKit.csShadow(r.get("x"), r.get("y") + 6, h * 0.34, 0.3)
	CutsceneSets.csTree(r.get("x"), r.get("y") + 10, h, 1, 1)
	CutsceneKit.csDrift(44, 71, r.get("x") - (h * 0.7), r.get("y") - h, h * 1.4, h, 6, 22, [255, 230, 170], 5, 0.9)

# More of them on their way, far off by the castle
func farCrowd(s = null):
	for i in range(10):
		var k = CutsceneKit.csFrac((i / 10.0) + (s * 0.03))
		var sd = (1 if JS.t(JS.mod(i, 2)) else -1)
		var px = CutsceneKit.csLerp(1.2, 2.5, k)
		var x = (CutsceneKit.csW / 2.0) + (sd * CutsceneKit.csLerp(20, CutsceneKit.csW * 0.4, k))
		var y = CutsceneSets.csVeilGy() + CutsceneKit.csLerp(12, 40, k)
		CutsceneKit.csFig("crowd", JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(i * 3, 8)).get("el"), DAWN, x, y + CutsceneKit.csBob(2.6, px, true), px, {
			"bare": true,
			"step": CutsceneKit.csStep(5.2, true),
			"flip": sd < 0,
			"a": CutsceneKit.csRange(k, 0, 0.1) * CutsceneKit.csRange(1 - k, 0, 0.1),
		})

# Where the player waits while the others choose
func waitX():
	return (root().get("x") - handOff(root().get("px") * 1.15, false)) + (110 if JS.t(CutsceneKit.csTall) else 190)

# and where they step to, so the old Game Master has room
func asideX():
	return (root().get("x") - handOff(root().get("px") * 1.15, false)) + (0 if JS.t(CutsceneKit.csTall) else 30)

# ── 4. Everyone takes a staff ───────────────────────────────────────────────
func drawTaking(t = null, s = null):
	var r = root()
	CutsceneKit.csCam(0, CutsceneKit.csLerp((-30 if JS.t(CutsceneKit.csTall) else -40), 0, CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 3))), CutsceneKit.csLerp(0.94, (1.02 if JS.t(CutsceneKit.csTall) else 1.14), CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 5))), 0, 0)
	morning()
	farCrowd(s)
	for i in range(len(CutsceneSets.CS_HOOKS)):
		if (i == 3 or s < TAKE[i]):
			hanging(i, 1)
	var px = r.get("px") * 1.15
	var list = []
	for i in JS.iter([0, 1, 2, 4, 5]):
		var w = taker(i, s)
		if JS.t(w):
			list.append(w)
	JS.sort(list, func(a = null, b = null): return a.get("y") - b.get("y"))
	var step_ = CutsceneKit.csRange(s, 7.9, 9.2)
	var moving = (step_ > 0 and step_ < 1)
	var hx = CutsceneKit.csLerp(waitX(), asideX(), step_)
	CutsceneKit.csShadow(hx, r.get("y") + 26, px * 11, 0.35)
	CutsceneKit.csFig("hero", heroEl(), DAWN, hx, (r.get("y") + 26) + CutsceneKit.csBob(2.6, px, moving), px, {"bare": true, "flip": (step_ < 1 or s > 12.6), "step": CutsceneKit.csStep(5.2, moving)})
	for w in JS.iter(list):
		drawTaker(w, s)

# ── 5. The last one ─────────────────────────────────────────────────────────
func drawLast(t = null, s = null):
	var r = root()
	var h = CutsceneSets.csTreeH()
	var px = r.get("px") * 1.15
	var take = 7.4
	var z0 = (1.02 if JS.t(CutsceneKit.csTall) else 1.14)
	var rise = CutsceneKit.csInOut(CutsceneKit.csRange(s, 10.4, 15.6))
	var look = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0, 1.6)) * (1 - CutsceneKit.csInOut(CutsceneKit.csRange(s, 4.4, 6.6)))
	var near = CutsceneKit.csInOut(CutsceneKit.csRange(s, 4.4, 7)) * (1 - rise)
	var hook = CutsceneSets.csHook(3, r.get("x"), 0, h).get("x")
	var stand = hook - handOff(px, false)
	var walk = CutsceneKit.csRange(s, 5, 6.8)
	var moving = (walk > 0 and walk < 1)
	# First to the door, where the old Game Master is leaving, then to the last staff
	CutsceneKit.csCam((((hook - (CutsceneKit.csW / 2.0)) * 0.6) * near) - ((CutsceneKit.csW * (0.16 if JS.t(CutsceneKit.csTall) else 0.12)) * look), CutsceneKit.csLerp(((40 if JS.t(CutsceneKit.csTall) else 50) * near) + (14 * look), (-CutsceneKit.csH) * 0.3, rise), CutsceneKit.csLerp(CutsceneKit.csLerp(z0, (1.4 if JS.t(CutsceneKit.csTall) else 1.7), near), 1, rise) + (0.2 * look), 0, 0)
	morning()
	farCrowd(s + TAKING)
	var old = taker(5, s + TAKING)
	if JS.t(old):
		drawTaker(old, s)
	var x = CutsceneKit.csLerp(asideX(), stand, walk)
	var y = r.get("y") + 26
	var k = CutsceneKit.csRange(s, take, take + 0.8)
	var got = k >= 1
	var since = (s - take) - 0.8
	var hx = x + handOff(px, false)
	var top = y - (px * 30)
	if k <= 0:
		hanging(3, 1)
	CutsceneKit.csShadow(x, y, px * 11, 0.35)
	CutsceneKit.csFig("hero", heroEl(), DAWN, x, y + CutsceneKit.csBob(2.6, px, moving), px, {
		"bare": (not got),
		"step": CutsceneKit.csStep(5.2, moving),
		"flip": (walk < 1 and (s < 4.6 or stand < asideX())),
	})
	if (k > 0 and not got):
		falling(3, k, hx, y)
	if got:
		for i in range(12):
			var a = (((i / 12.0) * PI) * 2) + (CutsceneKit.csSec * 0.14)
			var l = 520 * CutsceneKit.csOut(since / 0.8)
			CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([255, 236, 176], 0.24 * (1 - CutsceneKit.csRange(since, 1.2, 3)))
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.moveTo(hx, top)
			CutsceneKit.csCtx.lineTo(hx + (cos(a) * l), top + (sin(a) * l))
			CutsceneKit.csCtx.lineTo(hx + (cos(a + 0.16) * l), top + (sin(a + 0.16) * l))
			CutsceneKit.csCtx.closePath()
			CutsceneKit.csCtx.fill()
		CutsceneKit.csRing(hx, top, 14 + (CutsceneKit.csOut(since / 1.1) * 520), 1, GOLD, 0.9 * (1 - CutsceneKit.csRange(since, 0, 1.1)), 7)
		CutsceneKit.csBurst(hx, top, since, 36, 800, 460, 110, 1.6, [255, 236, 170], 6)
		CutsceneKit.csGlow(hx, top, 130, GOLD, 0.9)
		CutsceneKit.csCtx.fillStyle = "#fffbe8"
		CutsceneKit.csCtx.fillRect(hx - px, top - px, px * 2, px * 2)

func playEndingCutscene(onComplete = null):
	CutsceneKit.csPlay(SCENES, onComplete)
