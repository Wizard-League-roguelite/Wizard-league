# MainMenu — generated from js/ui/mainMenu.js by tools/js2gd.js
extends Node

var MENU_SCREENS = null
var _menuRaf = 0
var _menuLast = 0
var HALL_SCREENS = null
var _hallRaf = 0
var _hallLast = 0
var _hallStill = null
var _hallKey = ""

func _boot():
	# ===== mainMenu.js =====
	# ─── MAIN MENU — the moving picture behind the title, save files and new save screens ──
	# The picture is the meadow and castle from the opening, drawn with the cutscene kit
	# (cutsceneKit.js), on its own canvas. It stops as soon as another screen opens.
	MENU_SCREENS = ["title-screen", "save-select-screen", "hub-screen"]
	# ── The castle hall, behind the screens that set up a run ─────────────────────
	HALL_SCREENS = ["element-screen", "passive-screen"]
	# The title is already on screen when the page loads
	drawTitleMenu()
	startMenuScene()

func _menuResize(canvas = null):
	var w = window.innerWidth
	var h = window.innerHeight
	if (JS.eq(canvas.width, w) and JS.eq(canvas.height, h)):
		return
	canvas.width = w
	canvas.height = h
	CutsceneKit.csTall = h > (w * 1.1)
	CutsceneKit.csU = min(h / 720.0, w / 560.0)
	CutsceneKit.csW = w / float(CutsceneKit.csU)
	CutsceneKit.csH = h / float(CutsceneKit.csU)
	CutsceneKit.csK = (1.25 if JS.t(CutsceneKit.csTall) else 1)
	CutsceneKit._csLayers = {}

func _menuDraw():
	# Beside the menu on a wide screen, above it on a phone held upright
	CutsceneKit.csCam((0 if JS.t(CutsceneKit.csTall) else (-CutsceneKit.csW) * 0.17), (CutsceneKit.csH * 0.03 if JS.t(CutsceneKit.csTall) else 0), 1 + (0.015 * sin(CutsceneKit.csSec * 0.12)), 0, 0)
	CutsceneKit.csFlat()
	CutsceneKit.csCtx.clearRect(0, 0, CutsceneKit.csW, CutsceneKit.csH)
	CutsceneSets.csVeil(0.4, CutsceneKit.csSec * 0.03)
	var d = CutsceneSets.csDialAt(CutsceneSets.csVeilGy())
	var gy = CutsceneSets.csVeilGy()
	CutsceneKit.csDepth(0.08)
	var _arr1 = JS.iter(CutsceneKit.CS_ELEMENTS)
	for i in range(len(_arr1)):
		var e = _arr1[i]
		var a = (((-PI) / 2.0) + ((i * PI) / 4.0)) + (CutsceneKit.csSec * 0.05)
		var x = d.get("x") + ((cos(a) * d.get("r")) * 1.02)
		var y = d.get("y") + ((sin(a) * d.get("r")) * 1.02)
		CutsceneKit.csGlow(x, y, 58 + (10 * sin((CutsceneKit.csSec * 1.1) + i)), e.get("c"), 0.8)
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(CutsceneKit.csMix(e.get("c"), [255, 255, 255], 0.5), 1)
		CutsceneKit.csCtx.beginPath()
		CutsceneKit.csCtx.arc(x, y, 7, 0, PI * 2)
		CutsceneKit.csCtx.fill()
	CutsceneKit.csDepth(1)
	# The player's wizard, looking up at the castle
	var px = (3.2 if JS.t(CutsceneKit.csTall) else 4) * CutsceneKit.csK
	var x = CutsceneKit.csW / 2.0
	var y = gy + (CutsceneKit.csH * 0.13 if JS.t(CutsceneKit.csTall) else CutsceneKit.csH * 0.25)
	CutsceneKit.csShadow(x, y, px * 11, 0.45)
	CutsceneKit.csGlow(x - (px * 9), y - (px * 27), 90, [206, 150, 255], 0.55 + (0.15 * sin(CutsceneKit.csSec * 1.7)))
	CutsceneKit.csFig("menu", "Water", {"id": "veil", "shade": [24, 12, 58], "k": 0.3, "rim": [226, 160, 255], "side": -1}, x, y, px, {})
	CutsceneKit.csDrift(26, 7, 0, gy - 40, CutsceneKit.csW, CutsceneKit.csH * 0.5, 10, -14, [230, 200, 255], 3, 0.6)

func _menuTick(now = null):
	_menuRaf = 0
	var on = JS.some(MENU_SCREENS, func(id = null): return document.getElementById(id).classList.contains("active"))
	var canvas = document.getElementById("menu-canvas")
	if ((not on or JS.t(CutsceneKit._csPlaying)) or not JS.t(canvas)):
		stopMenuScene()
		return
	# 30 pictures a second is plenty here, and is easy on a phone's battery
	if (now - _menuLast) >= 31:
		CutsceneKit.csSec += min(0.1, (now - _menuLast) / 1000.0)
		_menuLast = now
		CutsceneKit.csCtx = canvas.getContext("2d")
		_menuResize(canvas)
		_menuDraw()
	_menuRaf = JS.requestAnimationFrame(_menuTick)

func startMenuScene():
	var canvas = document.getElementById("menu-canvas")
	if (not JS.t(canvas) or JS.t(_menuRaf)):
		return
	canvas.style.display = "block"
	canvas.width = 1
	# lays the picture out again
	_menuLast = JS.now()
	_menuRaf = JS.requestAnimationFrame(_menuTick)

func stopMenuScene():
	if JS.t(_menuRaf):
		JS.cancelAnimationFrame(_menuRaf)
	_menuRaf = 0
	CutsceneKit._csLayers = {}
	CutsceneKit._csFigs = {}
	CutsceneKit._csFigLast = {}
	var canvas = document.getElementById("menu-canvas")
	if JS.t(canvas):
		canvas.style.display = "none"

# ── Continue ──────────────────────────────────────────────────────────────────
# The save file played last, or the first one that has a wizard in it. -1 when there is none.
func lastPlayedSlot():
	var last = JS.parseInt(localStorage.getItem("wizard_league_last_slot"), 10)
	var tryOrder = [last, 0, 1, 2]
	for i in range(len(tryOrder)):
		var data = (Main.loadSlot(tryOrder[i]) if (tryOrder[i] >= 0 and tryOrder[i] < 3) else null)
		if (JS.t(data) and JS.t(data.get("playerName"))):
			return tryOrder[i]
	return -1

func noteLastSlot(slot = null):
	localStorage.setItem("wizard_league_last_slot", JS.s(slot))

func drawTitleMenu():
	var slot = lastPlayedSlot()
	var go = document.getElementById("title-continue")
	if slot >= 0:
		go.innerHTML = "Continue<span class=\"menu-note\">" + JS.s(Main.loadSlot(slot).get("playerName")) + "</span>"
		go.onclick = func(): return Main.selectSaveSlot(slot)
	else:
		go.textContent = "New game"
		go.onclick = func(): return Main.selectSaveSlot(0)

func _hallTick(now = null):
	_hallRaf = 0
	var canvas = document.getElementById("hall-canvas")
	if not JS.some(HALL_SCREENS, func(id = null): return document.getElementById(id).classList.contains("active")):
		canvas.style.display = "none"
		_hallStill = null
		_hallKey = ""
		return
	if (now - _hallLast) >= 60:
		_hallLast = now
		var W = window.innerWidth
		var H = window.innerHeight
		var p = max(2, JS.round(min(W, H) / 230.0))
		var w = ceili(W / float(p))
		var h = ceili(H / float(p))
		var color = JS.or_(State.playerColor, "#7844a4")
		var key = JS.join([W, H, color], "|")
		if not JS.eq(_hallKey, key):
			_hallKey = key
			if (not JS.eq(canvas.width, W) or not JS.eq(canvas.height, H)):
				canvas.width = W
				canvas.height = H
			if not JS.t(_hallStill):
				_hallStill = document.createElement("canvas")
			_hallStill.width = W
			_hallStill.height = H
			var g = _hallStill.getContext("2d")
			g.setTransform(p, 0, 0, p, 0, 0)
			LobbyArt.laHall(g, w, h, color)
		var ctx = canvas.getContext("2d")
		ctx.setTransform(1, 0, 0, 1, 0, 0)
		ctx.drawImage(_hallStill, 0, 0)
		ctx.setTransform(p, 0, 0, p, 0, 0)
		var _arr2 = JS.iter(LobbyArt.laHallPillars(w))
		for i in range(len(_arr2)):
			var x = _arr2[i]
			LobbyArt.laGlow(ctx, "255,170,80", x, h * 0.52, 46, 0.3)
			LobbyArt.laTorch(ctx, x, JS.round(h * 0.52), now * 0.06, i * 2)
	_hallRaf = JS.requestAnimationFrame(_hallTick)

# Called by showScreen
func menuForScreen(id = null):
	if JS.eq(id, "title-screen"):
		drawTitleMenu()
	if JS.indexOf(HALL_SCREENS, id) >= 0:
		document.getElementById("hall-canvas").style.display = "block"
		if not JS.t(_hallRaf):
			_hallLast = 0
			_hallRaf = JS.requestAnimationFrame(_hallTick)
	if JS.indexOf(MENU_SCREENS, id) >= 0:
		startMenuScene()
