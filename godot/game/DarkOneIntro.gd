# DarkOneIntro — generated from js/rendering/dark_one_intro.js by tools/js2gd.js
extends Node

var RISEN = null
var SCENES = null

func _boot():
	# ===== dark_one_intro.js =====
	# Short intro before the Dark One fight: the torches die → he rises → his eyes.
	# Player, camera and drawing helpers are in cutsceneKit.js.
	RISEN = {"id": "risen", "shade": [16, 3, 12], "k": 0.15, "rim": [255, 66, 44], "side": 1}
	SCENES = [
		{
			"d": 3,
			"draw": drawName,
			"snd": "dark_1",
			"fadeIn": 0.3,
			"fadeOut": 0.25,
			"caps": [[0.42, 0.97, "The architect of the time loop."]],
		},
		{
			"d": 3.4,
			"draw": drawRising,
			"snd": "dark_2",
			"fadeIn": 0.3,
			"fadeOut": 0.2,
			"caps": [[0.36, 0.97, "The source of all suffering."]],
		},
		{
			"d": 2.8,
			"draw": drawEyes,
			"snd": "dark_3",
			"fadeIn": 0.05,
			"fadeOut": 0.35,
			"caps": [[0.24, 0.86, "He has been waiting."]],
		},
	]

func drawName(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var cy = CutsceneKit.csH * 0.42
	var slam = CutsceneKit.csOut(CutsceneKit.csRange(s, 0.9, 1.25))
	var after = s - 1.2
	CutsceneKit.csCam(0, 0, 1 + (0.06 * t), 0, (17 * exp((-after) * 4) if after > 0 else 0))
	CutsceneKit.csFill([[0, "#050106"], [0.45, "#2a040c"], [1, "#050106"]])
	CutsceneKit.csDepth(1)
	CutsceneKit.csGlow(cx, cy, CutsceneKit.csW * 0.55, [190, 14, 20], 0.3 + (0.4 * slam))
	CutsceneKit.csDial(cx, cy, min(CutsceneKit.csW * 0.45, CutsceneKit.csH * 0.36), [255, 60, 44], 0.32 * CutsceneKit.csRange(s, 0, 1), (-CutsceneKit.csSec) * 0.4)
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
	var _arr2 = JS.iter((["THE", "DARK ONE"] if JS.t(CutsceneKit.csTall) else ["THE DARK ONE"]))
	for i in range(len(_arr2)):
		var l = _arr2[i]
		var y = cy + ((i - 0.6) * 92 if JS.t(CutsceneKit.csTall) else 0)
		var size = (52 if (JS.t(CutsceneKit.csTall) and JS.eq(i, 0)) else 108)
		CutsceneKit.csTitle(l, y + 6, size, 0.86, "#1c0206", "rgba(0,0,0,0)", slam, 0)
		CutsceneKit.csTitle(l, y, size, 0.86, "#ff4a34", "#ff1a10", slam, 34)
	CutsceneKit.csCtx.restore()
	CutsceneKit.csBurst(cx, cy, after, 60, 500, 900, 80, 1.6, [255, 96, 50], 7)
	CutsceneKit.csDrift(40, 21, 0, CutsceneKit.csH * 0.2, CutsceneKit.csW, CutsceneKit.csH * 0.8, 6, -70, [255, 84, 40], 4, 0.9)

func drawRising(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var foot = CutsceneKit.csH * (0.68 if JS.t(CutsceneKit.csTall) else 0.82)
	var up = CutsceneKit.csInOut(CutsceneKit.csRange(s, 0.3, 2))
	var px = (13 if JS.t(CutsceneKit.csTall) else 12.5)
	CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1, 1.14, CutsceneKit.csInOut(t)), 0, 3 + (4 * up))
	CutsceneKit.csFill([[0, "#0a0208"], [0.55, "#3a0612"], [1, "#090106"]])
	CutsceneKit.csDepth(0.6)
	CutsceneKit.csGlow(cx, foot - 220, CutsceneKit.csH * 0.7, [220, 20, 26], 0.65 * up)
	CutsceneKit.csDial(cx, foot - 250, min(CutsceneKit.csW * 0.47, CutsceneKit.csH * 0.4), [255, 74, 54], 0.6 * up, (-CutsceneKit.csSec) * 0.5)
	CutsceneKit.csDepth(1)
	# Shadow tendrils
	CutsceneKit.csCtx.lineCap = "round"
	for i in range(12):
		var a = PI + (((i + 0.5) / 12.0) * PI)
		var l = ((CutsceneKit.csH * 0.62) * up) * (0.7 + (CutsceneKit.csHash(i) * 0.4))
		var w = sin((CutsceneKit.csSec * 1.6) + (i * 2)) * 70
		var ex = cx + (cos(a) * l)
		var ey = (foot - 90) + (sin(a) * l)
		for p in JS.iter([[30, [14, 2, 10], 0.85], [4, [255, 50, 40], 0.4]]):
			CutsceneKit.csCtx.strokeStyle = CutsceneKit.csRgb(JS.idx(p, 1), JS.un(JS.idx(p, 2)) * up)
			CutsceneKit.csCtx.lineWidth = JS.un(JS.idx(p, 0)) * (0.5 + (CutsceneKit.csHash(i + 5) * 0.6))
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.moveTo(cx, foot - 90)
			CutsceneKit.csCtx.quadraticCurveTo((cx + ((cos(a) * l) * 0.5)) + w, ((foot - 90) + ((sin(a) * l) * 0.5)) - w, ex, ey)
			CutsceneKit.csCtx.stroke()
	CutsceneKit.csCtx.lineCap = "butt"
	CutsceneKit.csFig("dark", "", RISEN, cx, foot + (((1 - up) * px) * 14), px, {"a": CutsceneKit.csRange(s, 0.2, 1.2)})
	var f = up * (0.85 + (0.15 * sin(CutsceneKit.csSec * 9)))
	var ey = (foot + (((1 - up) * px) * 14)) - (22.5 * px)
	for sd in JS.iter([-1, 1]):
		CutsceneKit.csGlow(cx + ((sd * 3.4) * px), ey, 64, [255, 66, 20], f * 0.6)
	# Darkness pooling at his feet hides the lower edge
	var g = CutsceneKit.csCtx.createLinearGradient(0, foot - 60, 0, foot + 60)
	g.addColorStop(0, "rgba(6,1,5,0)")
	g.addColorStop(1, "rgba(6,1,5,1)")
	CutsceneKit.csCtx.fillStyle = g
	CutsceneKit.csCtx.fillRect(-CutsceneKit.csW, foot - 60, CutsceneKit.csW * 3, 121)
	CutsceneKit.csCtx.fillStyle = "#060105"
	CutsceneKit.csCtx.fillRect(-CutsceneKit.csW, foot + 60, CutsceneKit.csW * 3, CutsceneKit.csH)
	CutsceneKit.csDrift(50, 41, 0, CutsceneKit.csH * 0.1, CutsceneKit.csW, CutsceneKit.csH * 0.8, 8, -90, [255, 90, 44], 5, 1)

func drawEyes(t = null, s = null):
	var cx = CutsceneKit.csW / 2.0
	var cy = CutsceneKit.csH * 0.42
	var open = CutsceneKit.csOut(CutsceneKit.csRange(s, 0.35, 0.75))
	var sep = min(CutsceneKit.csW * 0.21, 210)
	var w = sep * 0.66
	CutsceneKit.csCam(0, 0, 1 + (0.16 * CutsceneKit.csInOut(t)), 0, 2 + (5 * CutsceneKit.csRange(s, 1.4, 2.4)))
	CutsceneKit.csFill([[0, "#030103"], [0.45, "#160308"], [1, "#030103"]])
	CutsceneKit.csDepth(1)
	for sd in JS.iter([-1, 1]):
		var x = cx + (sd * sep)
		CutsceneKit.csGlow(x, cy, sep * 1.7, [255, 34, 14], 0.8 * open)
		for l in JS.iter([[1, [255, 58, 20]], [0.72, [255, 156, 60]], [0.4, [255, 240, 190]]]):
			var q = w * JS.un(JS.idx(l, 0))
			var h = ((w * 0.42) * JS.un(JS.idx(l, 0))) * open
			CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(JS.idx(l, 1), open)
			CutsceneKit.csCtx.beginPath()
			CutsceneKit.csCtx.moveTo(x - (sd * q), cy + (h * 0.55))
			CutsceneKit.csCtx.quadraticCurveTo(x + ((sd * q) * 0.2), cy - (h * 0.35), x + (sd * q), cy - (h * 1.05))
			CutsceneKit.csCtx.quadraticCurveTo(x + ((sd * q) * 0.5), cy + (h * 0.9), x - (sd * q), cy + (h * 0.55))
			CutsceneKit.csCtx.closePath()
			CutsceneKit.csCtx.fill()
		CutsceneKit.csCtx.fillStyle = "#1c0204"
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.ellipse(x, cy + 2, w * 0.07, (w * 0.25) * open, 0, 0, PI * 2)
		CutsceneKit.csCtx.fill()
	CutsceneKit.csDrift(44, 51, 0, CutsceneKit.csH * 0.1, CutsceneKit.csW, CutsceneKit.csH * 0.85, 6, -80, [255, 76, 36], 4, 0.9)

func playDarkOneIntro(onComplete = null):
	CutsceneKit.csPlay(SCENES, onComplete)
