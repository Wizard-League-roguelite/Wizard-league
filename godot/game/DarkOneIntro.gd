# DarkOneIntro — generated from js/rendering/dark_one_intro.js by tools/js2gd.js
extends Node

var RISEN = null
var SCENES = null

func _boot():
	# ===== dark_one_intro.js =====
	# Short intro before the Game Master fight: the torches die → he stands → under the hood.
	# Player, camera and drawing helpers are in cutsceneKit.js.
	RISEN = {"id": "risen", "shade": [12, 8, 34], "k": 0.12, "rim": [255, 210, 140], "side": 1}
	SCENES = [
		{
			"d": 4,
			"draw": drawName,
			"snd": "dark_1",
			"fadeIn": 0.3,
			"fadeOut": 0.25,
			"caps": [[0.312, 0.988, "He never carries a staff."]],
		},
		{
			"d": 3.4,
			"draw": drawRising,
			"snd": "dark_2",
			"fadeIn": 0.3,
			"fadeOut": 0.2,
			"caps": [[0.309, 0.985, "You know why now."]],
		},
		{
			"d": 6,
			"draw": drawHood,
			"snd": "dark_3",
			"fadeIn": 0.05,
			"fadeOut": 0.35,
			"caps": [[0.092, 0.965, "“I threw that staff away so I would never have to meet you.”"]],
		},
	]

func drawName(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var cy = CutsceneKit.csH * 0.42
	var slam = CutsceneKit.csOut(CutsceneKit.csRange(s, 0.9, 1.25))
	var after = s - 1.2
	CutsceneKit.csCam(0, 0, 1 + (0.06 * t), 0, (17 * exp((-after) * 4) if after > 0 else 0))
	CutsceneKit.csFill([[0, "#050106"], [0.45, "#1b1040"], [1, "#050106"]])
	CutsceneKit.csDepth(1)
	CutsceneKit.csGlow(cx, cy, CutsceneKit.csW * 0.55, [110, 70, 240], 0.3 + (0.4 * slam))
	CutsceneKit.csDial(cx, cy, min(CutsceneKit.csW * 0.45, CutsceneKit.csH * 0.36), [255, 206, 130], 0.32 * CutsceneKit.csRange(s, 0, 1), (-CutsceneKit.csSec) * 0.4)
	# The torches go out from the edges inward
	for sd in JS.iter([-1, 1]):
		var _arr1 = JS.iter([0.44, 0.33, 0.22])
		for i in range(len(_arr1)):
			var f = _arr1[i]
			var live = 1 - CutsceneKit.csRange(s, 0.2 + (i * 0.22), 0.34 + (i * 0.22))
			var x = cx + ((sd * CutsceneKit.csW) * f)
			var y = CutsceneKit.csH * 0.66
			CutsceneKit.csGlow(x, y, 120, [255, 140, 50], 0.8 * live)
			CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb([255, 214, 130], live)
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.ellipse(x, y, 7, 17 + (sin((CutsceneKit.csSec * 20) + i) * 3), 0, 0, PI * 2)
			CutsceneKit.csCtx.fill()
			CutsceneKit.csDrift((5 if live < 1 else 0), i * 7, x - 10, y - 130, 20, 130, 0, -50, [120, 96, 110], 5, 0.5)
	CutsceneKit.csCtx.save()
	var z = CutsceneKit.csLerp(2.4, 1, slam)
	CutsceneKit.csCtx.translate(cx, cy)
	CutsceneKit.csCtx.scale(z, z)
	CutsceneKit.csCtx.translate(-cx, -cy)
	var _arr2 = JS.iter((["THE GAME", "MASTER"] if JS.t(CutsceneKit.csTall) else ["THE GAME MASTER"]))
	for i in range(len(_arr2)):
		var l = _arr2[i]
		var y = cy + ((i - 0.5) * 96 if JS.t(CutsceneKit.csTall) else 0)
		var size = 100
		CutsceneKit.csTitle(l, y + 6, size, 0.86, "#1a1030", "rgba(0,0,0,0)", slam, 0)
		CutsceneKit.csTitle(l, y, size, 0.86, "#ffd98c", "#9a5cff", slam, 34)
	CutsceneKit.csCtx.restore()
	CutsceneKit.csBurst(cx, cy, after, 60, 500, 900, 80, 1.6, [255, 214, 140], 7)
	CutsceneKit.csDrift(40, 21, 0, CutsceneKit.csH * 0.2, CutsceneKit.csW, CutsceneKit.csH * 0.8, 6, -70, [206, 160, 255], 4, 0.9)

func drawRising(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var foot = CutsceneKit.csH * (0.68 if JS.t(CutsceneKit.csTall) else 0.82)
	var up = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.3, 2))
	var px = (13 if JS.t(CutsceneKit.csTall) else 12.5)
	CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1, 1.14, CutsceneKit.csInOut(t)), 0, 3 + (4 * up))
	CutsceneKit.csFill([[0, "#0a0208"], [0.55, "#21134e"], [1, "#090106"]])
	CutsceneKit.csDepth(0.6)
	CutsceneKit.csGlow(cx, foot - 220, CutsceneKit.csH * 0.7, [120, 80, 255], 0.6 * up)
	CutsceneKit.csDial(cx, foot - 250, min(CutsceneKit.csW * 0.47, CutsceneKit.csH * 0.4), [255, 206, 130], 0.55 * up, (-CutsceneKit.csSec) * 0.5)
	CutsceneKit.csDepth(1)
	# The lights of all eight elements circle him
	var _arr3 = JS.iter(CutsceneKit.CS_ELEMENTS)
	for i in range(len(_arr3)):
		var e = _arr3[i]
		var a = (((i / 8.0) * PI) * 2) + (CutsceneKit.csSec * 0.7)
		var r = min(CutsceneKit.csW * 0.4, CutsceneKit.csH * 0.36) * up
		var x = cx + (cos(a) * r)
		var y = (foot - 250) + (sin(a) * r)
		CutsceneKit.csGlow(x, y, 80, e.get("c"), 0.85 * up)
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(e.get("c"), [255, 255, 255], 0.55), up)
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.arc(x, y, 9, 0, PI * 2)
		CutsceneKit.csCtx.fill()
	CutsceneKit.csFig("dark", "", RISEN, cx, foot + (((1 - up) * px) * 14), px, {"a": CutsceneKit.csRange(s, 0.2, 1.2)})
	# Darkness pooling at his feet hides the lower edge
	var g = CutsceneKit.csCtx.createLinearGradient(0, foot - 60, 0, foot + 60)
	g.addColorStop(0, "rgba(6,1,5,0)")
	g.addColorStop(1, "rgba(6,1,5,1)")
	CutsceneKit.csCtx.fillStyle = g
	CutsceneKit.csCtx.fillRect(-CutsceneKit.csW, foot - 60, CutsceneKit.csW * 3, 121)
	CutsceneKit.csCtx.fillStyle = "#060105"
	CutsceneKit.csCtx.fillRect(-CutsceneKit.csW, foot + 60, CutsceneKit.csW * 3, CutsceneKit.csH)
	CutsceneKit.csDrift(50, 41, 0, CutsceneKit.csH * 0.1, CutsceneKit.csW, CutsceneKit.csH * 0.8, 8, -90, [214, 170, 255], 5, 1)

func drawHood(t = null, s = null):
	# Close on the hood. There is no face in it, only the glow of the staff you are holding.
	var cx = CutsceneKit.csW / 2.0
	var cy = CutsceneKit.csH * 0.44
	var px = (34 if JS.t(CutsceneKit.csTall) else 38)
	var lit = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.5, 1.8))
	CutsceneKit.csCam(0, 0, 1 + (0.22 * CutsceneKit.csInOut(t)), 0, 1 + (2 * lit))
	CutsceneKit.csFill([[0, "#05030f"], [0.45, "#1d1244"], [1, "#05030f"]])
	CutsceneKit.csDepth(0.6)
	CutsceneKit.csDial(cx, cy, min(CutsceneKit.csW * 0.6, CutsceneKit.csH * 0.52), [196, 160, 255], 0.3, (-CutsceneKit.csSec) * 0.5)
	CutsceneKit.csDepth(1)
	CutsceneKit.csFig("dark", "", {"id": "close", "shade": [12, 8, 34], "k": 0.28, "rim": [255, 210, 140], "side": 1}, cx, cy + (px * 21.5), px, {})
	var pulse = lit * (0.8 + (0.2 * sin(CutsceneKit.csSec * 4)))
	CutsceneKit.csGlow(cx, cy + (px * 1.4), px * 5, [206, 140, 255], 0.5 * pulse)
	CutsceneKit.csGlow(cx, cy + (px * 1.4), px * 1.2, [255, 240, 255], 0.9 * pulse)
	CutsceneKit.csDrift(34, 51, 0, CutsceneKit.csH * 0.1, CutsceneKit.csW, CutsceneKit.csH * 0.85, 4, -40, [214, 170, 255], 4, 0.8)

func playDarkOneIntro(onComplete = null):
	CutsceneKit.csPlay(SCENES, onComplete)
