# LobbyMap — generated from js/rendering/lobbyMap.js by tools/js2gd.js
extends Node

var LOBBY_LOCATIONS = null
var LOBBY_CROSSINGS = null
var LOBBY_FOUNTAIN = null
var LOBBY_ROADS = null
var LOBBY_RING = null
var _lobbyPlayerX = 0.5
var _lobbyPlayerY = 0.9
# share of the screen
var _lobbyAt = "plaza"
var _lobbyRoute = null
# the crossings still to walk to
var _lobbyWalkDest = null
# the place to open on arrival
var _lobbyFacingLeft = false
var _lobbyStartAt = null
# start here instead of the plaza, after a visit to the tailor
var _lobbyTick = 0
# counts sixtieths of a second
var _lobbyLast = 0
var _lobbyAnimFrame = null
var _lobbyHoveredId = null
var _lobbyCinematic = null
# null | 'castle_enter' | 'castle_teeth' | 'castle_fade'
var _lobbyCinematicTick = 0
var _lobbyNews = null
# which places have something new
var _lobbyNewsAt = 0
var _lobbyStill = null
# the painted land, and what it was painted for
var _lobbyStillKey = ""
var _lobbyL = null

func _boot():
	# ===== lobbyMap.js =====
	# ─── LOBBY MAP — the town the wizard walks around in between runs ─────────────
	# This file holds the layout, walking, taps and the places' panels. The pictures are in lobbyArt.js.
	# Places, with the middle of their door as a share of the screen: [x, y] on a wide screen
	# and on a phone held upright
	LOBBY_LOCATIONS = [
		{"id": "castle", "label": "The castle", "wide": [0.5, 0.5], "tall": [0.5, 0.33]},
		{"id": "archive", "label": "Past runs", "wide": [0.09, 0.67], "tall": [0.17, 0.51]},
		{"id": "guild", "label": "Library", "wide": [0.25, 0.7], "tall": [0.17, 0.69]},
		{"id": "library", "label": "Spell decks", "wide": [0.16, 0.935], "tall": [0.17, 0.88]},
		{"id": "veil", "label": "The Mistgate", "wide": [0.335, 0.9], "tall": [0.5, 0.945]},
		{"id": "talents", "label": "Talent tree", "wide": [0.84, 0.935], "tall": [0.83, 0.88]},
		{"id": "vault", "label": "Staff workshop", "wide": [0.75, 0.7], "tall": [0.83, 0.69]},
		{"id": "tailor", "label": "Your wizard", "wide": [0.91, 0.67], "tall": [0.83, 0.51]},
	]
	# Where roads meet. The places above are part of the same web of roads.
	LOBBY_CROSSINGS = {
		"bridge": {"wide": [0.5, 0.62], "tall": [0.5, 0.4]},
		"fork": {"wide": [0.5, 0.68], "tall": [0.5, 0.445]},
		"top": {"wide": [0.5, 0.745], "tall": [0.5, 0.605]},
		"left": {"wide": [0.405, 0.81], "tall": [0.32, 0.655]},
		"right": {"wide": [0.595, 0.81], "tall": [0.68, 0.655]},
		"plaza": {"wide": [0.5, 0.935], "tall": [0.5, 0.755]},
	}
	LOBBY_FOUNTAIN = {"wide": [0.5, 0.8], "tall": [0.5, 0.66]}
	# Roads to draw: from, to, and how far the bend is from the straight line
	LOBBY_ROADS = {
		"wide": [
			["bridge", "fork", 0],
			["fork", "top", 0],
			["left", "guild", 0.02],
			["guild", "archive", 0.03],
			["left", "veil", 0.01],
			["plaza", "library", 0.06],
			["right", "vault", 0.02],
			["vault", "tailor", 0.03],
			["plaza", "talents", 0.06],
		],
		"tall": [
			["bridge", "fork", 0],
			["fork", "top", 0],
			["fork", "archive", 0.02],
			["left", "guild", 0.02],
			["plaza", "library", 0.02],
			["plaza", "veil", 0],
			["fork", "tailor", 0.02],
			["right", "vault", 0.02],
			["plaza", "talents", 0.02],
		],
	}
	# The ring around the fountain is walked from crossing to crossing
	LOBBY_RING = [["top", "left"], ["top", "right"], ["left", "plaza"], ["right", "plaza"]]
	# the crossing or place the wizard is at, or last passed
	_lobbyRoute = []
	_lobbyNews = {}

# the layout for the present screen size
# ── Layout ────────────────────────────────────────────────────────────────────
# Sizes in cells for a screen of W by H pixels. One cell is p pixels, always whole device pixels.
func _lobbyLayout(W = null, H = null):
	if ((JS.t(_lobbyL) and JS.eq(_lobbyL.get("W"), W)) and JS.eq(_lobbyL.get("H"), H)):
		return _lobbyL
	var tall = H > (W * 1.05)
	var shape = ("tall" if tall else "wide")
	var dpr = JS.or_(window.devicePixelRatio, 1)
	var p = max(1, floori(dpr * (min(W / 180.0, H / 320.0) if tall else min(W / 400.0, H / 165.0)))) / float(dpr)
	var w = ceili(W / float(p))
	var h = ceili(H / float(p))
	var L = {"W": W, "H": H, "p": p, "w": w, "h": h, "tall": tall, "shape": shape}
	L.hy = JS.round(h * (0.305 if tall else 0.47))
	L.gate = JS.round(h * (0.33 if tall else 0.52))
	# the castle's foot
	L.cs = (min((w * 0.66) / 116.0, (JS.un(L.get("gate")) - 6) / 95.0) if tall else min((w * 0.4) / 116.0, (JS.un(L.get("gate")) - 3) / 95.0))
	L.moat = JS.un(L.get("gate")) + 2
	L.moatH = JS.round(h * (0.035 if tall else 0.055)) + 4
	L.bridge = (JS.un(L.get("moat")) + JS.un(L.get("moatH"))) + 3
	L.fx = JS.round(w / 2.0)
	L.fy = JS.round(JS.un(JS.idx(JS.idx(LOBBY_FOUNTAIN, shape), 1)) * h)
	L.ring = [min(34, w * 0.15), 12]
	L.moon = ([0.9, 0.135] if tall else [0.78, 0.11])
	L.far = ([0.08, 0.27, 0.93, 0.8] if tall else [0.07, 0.23, 0.93, 0.79])
	L.farScale = (0.72 if tall else max(0.8, min(1.3, h / 200.0)))
	L.at = {}
	for loc in JS.iter(LOBBY_LOCATIONS):
		L.get("at")[loc.id] = JS.idx(loc, shape)
	for id in JS.iter(JS.keys(LOBBY_CROSSINGS)):
		L.get("at")[id] = JS.idx(JS.idx(LOBBY_CROSSINGS, id), shape)
	L.get("at").castle = [0.5, JS.un(L.get("gate")) / float(h)]
	L.get("at").bridge = [0.5, (L.get("bridge") + 3) / float(h)]
	L.near = {}
	for id in JS.iter(JS.keys(L.get("at"))):
		L.get("near")[id] = []
	var _fn1 = func(a = null, b = null):
		JS.idx(L.get("near"), a).append(b)
		JS.idx(L.get("near"), b).append(a)
	var join = _fn1
	for r in JS.iter(JS.idx(LOBBY_ROADS, shape)):
		join.call(JS.idx(r, 0), JS.idx(r, 1))
	for r in JS.iter(LOBBY_RING):
		join.call(JS.idx(r, 0), JS.idx(r, 1))
	join.call("bridge", "castle")
	# Shown at another shape a moment ago: the roads have moved, so stand on the nearest crossing
	if (JS.t(_lobbyL) and not JS.eq(_lobbyL.get("shape"), shape)):
		_lobbyAt = "plaza"
		_lobbyRoute = []
		_lobbyWalkDest = null
		_lobbyPlayerX = JS.idx(L.get("at").get("plaza"), 0)
		_lobbyPlayerY = JS.idx(L.get("at").get("plaza"), 1)
	_lobbyL = L
	return L

func _lobbyCell(L = null, id = null):
	return [
		JS.round(JS.un(JS.idx(JS.idx(L.get("at"), id), 0)) * L.get("w")),
		JS.round(JS.un(JS.idx(JS.idx(L.get("at"), id), 1)) * L.get("h")),
	]

# ── The still picture ─────────────────────────────────────────────────────────
func _lobbyPaintStill(L = null):
	var planted = (Staffs.staffMeta().get("planted") if Staffs.isNewGamePlus() else 0)
	var dpr = JS.or_(window.devicePixelRatio, 1)
	var key = JS.join([
		L.get("W"),
		L.get("H"),
		dpr,
		planted,
		len(JS.arr(Staffs.STAFF_ORDER).filter(func(id = null): return Staffs.isStaffUnlocked(id))),
		Veil._veilIsUnlocked(),
	], "|")
	if (JS.t(_lobbyStill) and JS.eq(_lobbyStillKey, key)):
		return
	_lobbyStillKey = key
	if not JS.t(_lobbyStill):
		_lobbyStill = document.createElement("canvas")
	_lobbyStill.width = JS.round(L.get("W") * dpr)
	_lobbyStill.height = JS.round(L.get("H") * dpr)
	var g = _lobbyStill.getContext("2d")
	g.setTransform(L.get("p") * dpr, 0, 0, L.get("p") * dpr, 0, 0)
	LobbyArt.laSky(g, L)
	LobbyArt.laFarLands(g, L)
	LobbyArt.laGround(g, L)
	LobbyArt.laCastle(g, L.get("w") / 2.0, L.get("gate"), L.get("cs"))
	LobbyArt.laMoat(g, L)
	LobbyArt.laBridge(g, L)
	for r in JS.iter(JS.idx(LOBBY_ROADS, L.get("shape"))):
		var a = _lobbyCell(L, JS.idx(r, 0))
		var b = _lobbyCell(L, JS.idx(r, 1))
		LobbyArt.laRoad(g, a, [
			(JS.un(JS.idx(a, 0)) + JS.un(JS.idx(b, 0))) / 2.0,
			((JS.un(JS.idx(a, 1)) + JS.un(JS.idx(b, 1))) / 2.0) + (JS.un(JS.idx(r, 2)) * L.get("h")),
		], b, 5)
	LobbyArt.laRoad(g, [L.get("fx"), L.get("fy")], [L.get("fx"), L.get("fy")], _lobbyCell(L, "plaza"), 5)
	LobbyArt.laPlaza(g, L)
	# Trees and rocks stand where there is room, further ones first
	var things = []
	var i = 0
	while (i < 260 and len(things) < (26 if JS.t(L.get("tall")) else 34)):
		var x = JS.round(CutsceneKit.csHash(i + 30) * L.get("w"))
		var y = JS.round((L.get("bridge") + 6) + (CutsceneKit.csHash(i + 330) * (L.get("h") - L.get("bridge"))))
		if (_lobbyRoom(L, x, y) and not JS.some(things, func(o = null): return (abs(JS.un(JS.idx(o, 0)) - x) < 11 and abs(JS.un(JS.idx(o, 1)) - y) < 8))):
			things.append([x, y, i])
		i += 1
	for loc in JS.iter(LOBBY_LOCATIONS):
		if loc.get("id") != "castle":
			things.append(JS.concat(_lobbyCell(L, loc.id), [[-1, loc.id]]))
	things.append([L.get("fx"), L.get("fy"), -1, "square"])
	JS.sort(things, func(a = null, b = null): return JS.un(JS.idx(a, 1)) - JS.un(JS.idx(b, 1)))
	for o in JS.iter(things):
		if JS.eq(JS.idx(o, 3), "square"):
			if JS.t(planted):
				LobbyArt.laStaffTree(g, JS.idx(o, 0), JS.idx(o, 1), planted)
			else:
				LobbyArt.laFountain(g, JS.idx(o, 0), JS.idx(o, 1))
		elif JS.t(JS.idx(o, 3)):
			JS.callm(LobbyArt.LOBBY_BUILDINGS, JS.idx(o, 3), [g, JS.idx(o, 0), JS.idx(o, 1)])
		elif (JS.mod(JS.idx(o, 2), 5)) == 0:
			LobbyArt.laRock(g, JS.idx(o, 0), JS.idx(o, 1))
		elif (JS.mod(JS.idx(o, 2), 5)) == 1:
			LobbyArt.laBush(g, JS.idx(o, 0), JS.idx(o, 1), JS.idx(o, 2))
		else:
			LobbyArt.laTree(g, JS.idx(o, 0), JS.idx(o, 1), 0.8 + (CutsceneKit.csHash(JS.un(JS.idx(o, 2)) + 7) * 0.35), (JS.mod(JS.idx(o, 2), 3)) == 0, JS.idx(o, 2))
	for c in JS.iter(_lobbyLamps(L)):
		LobbyArt.laLamp(g, JS.idx(c, 0), JS.idx(c, 1))

func _lobbyLamps(L = null):
	var x = JS.un(JS.idx(L.get("ring"), 0)) + 8
	return [
		[JS.un(L.get("fx")) - x, JS.un(L.get("fy")) + 8],
		[JS.un(L.get("fx")) + x, JS.un(L.get("fy")) + 8],
		[(JS.un(L.get("fx")) - (15 * JS.un(L.get("cs")))) - 4, L.get("bridge") + 5],
		[(JS.un(L.get("fx")) + (15 * JS.un(L.get("cs")))) + 4, L.get("bridge") + 5],
	]

# Whether a tree at x, y would be clear of the buildings, their names and the roads
func _lobbyRoom(L = null, x = null, y = null):
	if (abs(x - JS.un(L.get("fx"))) < (JS.un(JS.idx(L.get("ring"), 0)) + 18) and y > (JS.un(L.get("fy")) - 34)):
		return false
	if abs(x - JS.un(L.get("fx"))) < 22:
		return false
	var _fn2 = func(loc = null):
		var c = _lobbyCell(L, loc.id)
		return ((abs(x - JS.un(JS.idx(c, 0))) < 33 and y > (JS.un(JS.idx(c, 1)) - 26)) and y < (JS.un(JS.idx(c, 1)) + 36))
	if JS.some(LOBBY_LOCATIONS, _fn2):
		return false
	var _fn3 = func(r = null):
		var a = _lobbyCell(L, JS.idx(r, 0))
		var b = _lobbyCell(L, JS.idx(r, 1))
		var t = 0
		while t <= 1:
			var rx = JS.un(JS.idx(a, 0)) + ((JS.un(JS.idx(b, 0)) - JS.un(JS.idx(a, 0))) * t)
			var ry = (JS.un(JS.idx(a, 1)) + ((JS.un(JS.idx(b, 1)) - JS.un(JS.idx(a, 1))) * t)) + ((((2 * t) * (1 - t)) * JS.un(JS.idx(r, 2))) * L.get("h"))
			if ((abs(x - rx) < 13 and y > (ry - 5)) and y < (ry + 24)):
				return true
			t += 0.1
		return false
	return (not JS.some(JS.idx(LOBBY_ROADS, L.get("shape")), _fn3))

# ── Opening the lobby ─────────────────────────────────────────────────────────
func showBetweenRuns_map():
	var canvas = document.getElementById("lobby-map-canvas")
	if not JS.t(canvas):
		return
	var wrap_ = canvas.parentElement
	var dpr = JS.or_(window.devicePixelRatio, 1)
	var cssW = JS.round(JS.or_(wrap_.get("clientWidth"), window.innerWidth))
	var cssH = JS.round(JS.or_(wrap_.get("clientHeight"), window.innerHeight))
	canvas.width = JS.round(cssW * dpr)
	canvas.height = JS.round(cssH * dpr)
	canvas.style.width = JS.s(cssW) + "px"
	canvas.style.height = JS.s(cssH) + "px"
	_lobbyL = null
	var L = _lobbyLayout(cssW, cssH)
	_lobbyAt = JS.or_(_lobbyStartAt, "plaza")
	_lobbyStartAt = null
	_lobbyPlayerX = JS.idx(JS.idx(L.get("at"), _lobbyAt), 0)
	_lobbyPlayerY = JS.idx(JS.idx(L.get("at"), _lobbyAt), 1)
	_lobbyRoute = []
	_lobbyWalkDest = null
	_lobbyHoveredId = null
	_lobbyCinematic = null
	_lobbyCinematicTick = 0
	_lobbyNewsAt = 0
	canvas.onclick = _lobbyClick
	canvas.onmousemove = _lobbyHover
	canvas.style.cursor = "default"
	renderLobbyHud()
	if JS.t(_lobbyAnimFrame):
		JS.cancelAnimationFrame(_lobbyAnimFrame)
	_lobbyLast = JS.now()
	_lobbyAnimFrame = JS.requestAnimationFrame(_lobbyLoop)
	if JS.t(window.get("_pendingVeilUnlock")):
		window._pendingVeilUnlock = false
		var _fn4 = func():
			Veil.playVeilUnlockAnimation()
		JS.setTimeout(_fn4, 800)

# The wizard's card in the corner, with what the next run starts with, and the button that starts it
func renderLobbyHud():
	var hud = document.getElementById("lobby-hud")
	var go = document.getElementById("lobby-go")
	if (not JS.t(hud) or not JS.t(go)):
		return
	var meta = Artifacts.getMeta()
	var book = JS.idx(Spellbooks.SPELLBOOK_CATALOGUE, meta.get("startingBookId"))
	var mist = Mist.getTotalMist()
	var run = (null if JS.t(Constants.sandboxMode) else RunSave.loadRunSave(Constants.activeSaveSlot))
	hud.innerHTML = "<div class=\"lh-top\"><span class=\"lh-name\"></span><span class=\"lh-phos\">✦ " + JS.s(JS.or_(meta.get("phos"), 0)) + "</span></div>\n    <div class=\"lh-kit\"><span>Deck</span> " + JS.s((book.get("name") if JS.t(book) else "Starter deck")) + "</div>\n    " + ("" if Staffs.isNewGamePlus() else "<div class=\"lh-kit\"><span>Staff</span> " + JS.s(len(JS.arr(Staffs.currentStaff().get("slots")).filter(func(id = null): return JS.t(id)))) + " of 5 parts</div>") + "\n    " + ("<div class=\"lh-kit\"><span>Mist</span> " + JS.s(mist) + "</div>" if JS.t(mist) else "")
	hud.querySelector(".lh-name").textContent = JS.or_(State.playerName, "Wizard")
	go.innerHTML = ("<button class=\"game-btn\" onclick=\"continueSavedRun()\">Continue run<span class=\"menu-note\">" + RunSave.savedRunSummary(run) + "</span></button>\n       <button class=\"game-btn quiet\" onclick=\"lobbyStartRun()\">New run</button>" if JS.t(run) else "<button class=\"game-btn\" onclick=\"lobbyStartRun()\">Begin run</button>")

# ── Every frame ───────────────────────────────────────────────────────────────
func _lobbyLoop(now = null):
	# The same speed on every screen, whether it draws 60 or 120 pictures a second
	var step_ = max(0, min(4, (now - _lobbyLast) * 0.06))
	_lobbyLast = now
	_lobbyTick += step_
	_lobbyCinematicStep(step_)
	if not JS.eq(_lobbyCinematic, "done"):
		_lobbyMovePlayer(step_)
	if JS.eq(_lobbyCinematic, "done"):
		_lobbyCinematic = null
		_lobbyAnimFrame = null
		BetweenRuns.lobbyStartRun()
		return
	_lobbyDraw()
	_lobbyAnimFrame = JS.requestAnimationFrame(_lobbyLoop)

func _lobbyCinematicStep(step_ = null):
	if not JS.t(_lobbyCinematic):
		return
	_lobbyCinematicTick += step_
	var next = null
	if (JS.eq(_lobbyCinematic, "castle_enter") and not JS.t(len(_lobbyRoute))):
		next = "castle_teeth"
	elif (JS.eq(_lobbyCinematic, "castle_teeth") and _lobbyCinematicTick > 46):
		next = "castle_fade"
	elif (JS.eq(_lobbyCinematic, "castle_fade") and _lobbyCinematicTick > 32):
		next = "done"
	if JS.t(next):
		_lobbyCinematic = next
		_lobbyCinematicTick = 0

func _lobbyMovePlayer(step_ = null):
	if (not JS.t(len(_lobbyRoute)) or not JS.t(_lobbyL)):
		return
	var L = _lobbyL
	var to = JS.idx(L.get("at"), JS.idx(_lobbyRoute, 0))
	var dx = (JS.un(JS.idx(to, 0)) - _lobbyPlayerX) * L.get("w")
	var dy = (JS.un(JS.idx(to, 1)) - _lobbyPlayerY) * L.get("h")
	var dist = sqrt((dx * dx) + (dy * dy))
	var speed = (0.55 if JS.eq(_lobbyCinematic, "castle_enter") else 1.5) * step_
	if dist <= (speed + 0.1):
		_lobbyPlayerX = JS.idx(to, 0)
		_lobbyPlayerY = JS.idx(to, 1)
		_lobbyAt = _lobbyRoute.pop_front()
		if (not JS.t(len(_lobbyRoute)) and JS.t(_lobbyWalkDest)):
			var dest = _lobbyWalkDest
			_lobbyWalkDest = null
			_openLobbyLocation(dest)
		return
	if abs(dx) > 1:
		_lobbyFacingLeft = dx < 0
	_lobbyPlayerX += ((dx / float(dist)) * speed) / float(L.get("w"))
	_lobbyPlayerY += ((dy / float(dist)) * speed) / float(L.get("h"))

func _lobbyDraw():
	var canvas = document.getElementById("lobby-map-canvas")
	if not JS.t(canvas):
		return
	var ctx = canvas.getContext("2d")
	var dpr = JS.or_(window.devicePixelRatio, 1)
	var L = _lobbyLayout(JS.round(canvas.width / float(dpr)), JS.round(canvas.height / float(dpr)))
	var t = _lobbyTick
	var k = _lobbyCinematicTick
	_lobbyPaintStill(L)
	if t >= _lobbyNewsAt:
		for loc in JS.iter(LOBBY_LOCATIONS):
			_lobbyNews[loc.id] = _lobbyBuildingHasNotif(loc.id)
		_lobbyNewsAt = t + 60
	# The bars land with a jolt
	var jolt = 0
	if ((JS.eq(_lobbyCinematic, "castle_teeth") and k > 16) and k < 28):
		jolt = JS.round((sin(k * 2.4) * (28 - k)) / 5.0)
	ctx.setTransform(1, 0, 0, 1, 0, jolt * dpr)
	ctx.drawImage(_lobbyStill, 0, 0)
	ctx.setTransform(dpr * L.get("p"), 0, 0, dpr * L.get("p"), 0, jolt * dpr)
	LobbyArt.laStars(ctx, L, t)
	LobbyArt.laLandsAlive(ctx, L, t)
	LobbyArt.laWaterAlive(ctx, L, t)
	var bars = 0
	if JS.eq(_lobbyCinematic, "castle_teeth"):
		bars = min(1, (k * k) / 256.0)
	if JS.eq(_lobbyCinematic, "castle_fade"):
		bars = 1
	LobbyArt.laGate(ctx, L, bars)
	for d in JS.iter([-1, 1]):
		LobbyArt.laTorch(ctx, (L.get("w") / 2.0) + (d * JS.round(18 * JS.un(L.get("cs")))), JS.un(L.get("gate")) - JS.round(12 * JS.un(L.get("cs"))), t, d)
	var _arr5 = JS.iter(_lobbyLamps(L))
	for i in range(len(_arr5)):
		var c = _arr5[i]
		LobbyArt.laGlow(ctx, "255,200,110", JS.idx(c, 0), JS.un(JS.idx(c, 1)) - 16, 13 + sin((t * 0.07) + i), 0.4)
	var at = func(id = null): return _lobbyCell(L, id)
	LobbyArt.laSmoke(ctx, JS.un(JS.idx(at.call("vault"), 0)) + 14, JS.un(JS.idx(at.call("vault"), 1)) - 46, t)
	LobbyArt.laSmoke(ctx, JS.un(JS.idx(at.call("library"), 0)) + 11, JS.un(JS.idx(at.call("library"), 1)) - 48, t + 90)
	var _arr6 = JS.iter(LobbyArt.LOBBY_TREE_LIGHTS)
	for i in range(len(_arr6)):
		var o = _arr6[i]
		var a = 0.55 + (0.4 * sin((t * 0.045) + (i * 1.3)))
		var c = at.call("talents")
		LobbyArt.laGlow(ctx, "220,255,120", JS.un(JS.idx(c, 0)) + JS.un(JS.idx(o, 0)), JS.un(JS.idx(c, 1)) + JS.un(JS.idx(o, 1)), 5, a * 0.7)
		LobbyArt.laOval(ctx, "#f4ffb0", JS.un(JS.idx(c, 0)) + JS.un(JS.idx(o, 0)), JS.un(JS.idx(c, 1)) + JS.un(JS.idx(o, 1)), 1.5, 1.5)
	if Veil._veilIsUnlocked():
		LobbyArt.laPortalAlive(ctx, JS.idx(at.call("veil"), 0), JS.idx(at.call("veil"), 1), t)
	if Staffs.isNewGamePlus():
		for i in range(9):
			var f = JS.mod((t * 0.0024) + (i / 9.0), 1)
			LobbyArt.laR(ctx, "rgba(232,180,255," + JS.toFixed(sin(f * PI), 2) + ")", JS.un(L.get("fx")) + (sin((i * 2.4) + (f * 5)) * 22), (JS.un(L.get("fy")) - 36) + (f * 40), 2, 1)
	else:
		LobbyArt.laFountainAlive(ctx, L.get("fx"), L.get("fy"), t)
	_drawLobbyPlayer(ctx, L)
	LobbyArt.laFireflies(ctx, L, t)
	ctx.setTransform(dpr, 0, 0, dpr, 0, jolt * dpr)
	for loc in JS.iter(LOBBY_LOCATIONS):
		_drawLobbyName(ctx, loc, L)
	if JS.eq(_lobbyCinematic, "castle_fade"):
		ctx.fillStyle = "rgba(6,3,16," + JS.s(min(1, k / 28.0)) + ")"
		ctx.fillRect(0, -9, L.get("W"), L.get("H") + 18)

# A place's name on a small sign, with a dot when there is something new inside
func _drawLobbyName(ctx = null, loc = null, L = null):
	var hot = (JS.eq(_lobbyHoveredId, loc.id) or JS.eq(_lobbyWalkDest, loc.id))
	var c = _lobbyCell(L, loc.id)
	var castle = loc.get("id") == "castle"
	var text = ("Ruined portal" if (loc.get("id") == "veil" and not Veil._veilIsUnlocked()) else loc.get("label"))
	var size = (12 if (JS.t(L.get("tall")) or L.get("H") < 520) else max(13, JS.round(L.get("p") * 4.6)))
	ctx.font = "bold " + JS.s(size) + "px 'Cinzel', serif"
	ctx.textAlign = "center"
	ctx.textBaseline = "middle"
	var w = ceili(ctx.measureText(text).width) + (size * 1.1)
	var h = JS.round(size * 1.65)
	var x = JS.round(min((L.get("W") - (w / 2.0)) - 3, max((w / 2.0) + 3, JS.un(JS.idx(c, 0)) * L.get("p"))))
	# Under the door, but never off the bottom. The castle's sign hangs over its gate.
	var y = (JS.round((JS.un(L.get("gate")) - (47 * JS.un(L.get("cs")))) * L.get("p")) if castle else JS.round(min((L.get("H") - (h / 2.0)) - (12 if JS.t(L.get("tall")) else 2), ((JS.un(JS.idx(c, 1)) + 5) * L.get("p")) + (h / 2.0))))
	ctx.fillStyle = ("#ffe2a0" if hot else "#8a6430")
	ctx.beginPath()
	ctx.roundRect((x - (w / 2.0)) - 1.5, (y - (h / 2.0)) - 1.5, w + 3, h + 3, 6)
	ctx.fill()
	ctx.fillStyle = ("#4a301c" if hot else "#20140e")
	ctx.beginPath()
	ctx.roundRect(x - (w / 2.0), y - (h / 2.0), w, h, 5)
	ctx.fill()
	ctx.fillStyle = ("#fff2cc" if hot else "#f0d8a4")
	ctx.fillText(text, x, y + 1)
	if JS.t(JS.idx(_lobbyNews, loc.id)):
		var r = max(4.5, size * 0.38)
		ctx.fillStyle = "#20140e"
		ctx.beginPath()
		ctx.arc((x + (w / 2.0)) - 1, (y - (h / 2.0)) + 1, r + 1.5, 0, PI * 2)
		ctx.fill()
		ctx.fillStyle = "#ff6a4a"
		ctx.beginPath()
		ctx.arc((x + (w / 2.0)) - 1, (y - (h / 2.0)) + 1, r, 0, PI * 2)
		ctx.fill()
	# An arrow over the place under the pointer
	if hot:
		var top = ((y - (h / 2.0)) - 6 if castle else ((JS.un(JS.idx(c, 1)) - 50) * L.get("p")) + (sin(_lobbyTick * 0.12) * 4))
		var a = size * 0.7
		ctx.fillStyle = "#20140e"
		ctx.beginPath()
		ctx.moveTo((x - a) - 3, (top - a) - 2)
		ctx.lineTo((x + a) + 3, (top - a) - 2)
		ctx.lineTo(x, top + 4)
		ctx.closePath()
		ctx.fill()
		ctx.fillStyle = "#ffd878"
		ctx.beginPath()
		ctx.moveTo(x - a, top - a)
		ctx.lineTo(x + a, top - a)
		ctx.lineTo(x, top)
		ctx.closePath()
		ctx.fill()

func _drawLobbyPlayer(ctx = null, L = null):
	if (JS.eq(_lobbyCinematic, "castle_teeth") or JS.eq(_lobbyCinematic, "castle_fade")):
		return
	var walking = len(_lobbyRoute) > 0
	var x = JS.round(_lobbyPlayerX * L.get("w"))
	var y = JS.round(_lobbyPlayerY * L.get("h")) + 3
	var _archId = (Characters._wizBuild.get("archetype") if (true and JS.t(Characters._wizBuild)) else "arcanist")
	var rows = Sprites.getPlayerCharSprite(_archId)
	# Fades into the dark of the gate
	var inside = (1 - min(1, max(0, (_lobbyPlayerY - JS.un(JS.idx(L.get("at").get("castle"), 1))) / float((JS.un(JS.idx(L.get("at").get("bridge"), 1)) - JS.un(JS.idx(L.get("at").get("castle"), 1)))))) if (JS.eq(_lobbyCinematic, "castle_enter") and len(_lobbyRoute) == 1) else 0)
	ctx.save()
	ctx.globalAlpha = 1 - (inside * inside)
	LobbyArt.laShade(ctx, x, y, 8)
	if (walking and JS.t(JS.mod(floori(_lobbyTick / 7.0), 2))):
		y -= 1
	var sx = x - 12
	var sy = y - len(rows)
	if JS.t(_lobbyFacingLeft):
		ctx.translate(x * 2, 0)
		ctx.scale(-1, 1)
	var colorMap = _lobbyBuildColorMap()
	if JS.t(colorMap):
		JS.drawPixelRows(ctx, rows, sx, sy, 1, colorMap, 24)
	else:
		Sprites.drawSprite(ctx, rows, sx, sy, 1, _lobbyGetPlayerPal(), 24)
	ctx.restore()

func _lobbyGetPlayerPal():
	var b = Characters._wizBuild
	if not JS.t(b):
		return ["#aa6622", "#cc8833", "#eebb55", "#ffdd88"]
	var outfit = JS.find(Characters.WIZ_OUTFIT_COLORS, func(o = null): return JS.eq(o.id, b.get("outfit")))
	if JS.t(outfit):
		return [outfit.get("p0"), outfit.get("p1"), outfit.get("p2"), outfit.get("p3")]
	return ["#aa6622", "#cc8833", "#eebb55", "#ffdd88"]

func _lobbyBuildColorMap():
	var b = Characters._wizBuild
	if not JS.t(b):
		return null
	var hatClr = JS.find(Characters.WIZ_HAT_COLORS, func(c = null): return JS.eq(c.id, b.get("hatColor")))
	var outClr = JS.find(Characters.WIZ_OUTFIT_COLORS, func(c = null): return JS.eq(c.id, b.get("outfit")))
	var beardClr = JS.find(Characters.WIZ_BEARD_COLORS, func(c = null): return JS.eq(c.id, b.get("beardColor")))
	var staffClr = JS.find(Characters.WIZ_STAFF_COLORS, func(c = null): return JS.eq(c.id, b.get("staffColor")))
	var glowClr = JS.find(Characters.WIZ_STAFF_GLOWS, func(g = null): return JS.eq(g.id, b.get("staffGlow")))
	var eyeClr = JS.find(Characters.WIZ_EYE_COLORS, func(e = null): return JS.eq(e.id, b.get("eyeColor")))
	var showBeard = not JS.eq(b.get("beardStyle"), "none")
	return Staffs.withStaffTints({
		".": null,
		"1": (outClr.get("p0") if JS.t(outClr) else "#aa6622"),
		"2": (outClr.get("p1") if JS.t(outClr) else "#cc8833"),
		"3": (outClr.get("p2") if JS.t(outClr) else "#eebb55"),
		"4": (outClr.get("p3") if JS.t(outClr) else "#ffdd88"),
		"h": (hatClr.get("color") if JS.t(hatClr) else "#5f7dd7"),
		"s": SpriteData.SKIN_C,
		"e": (eyeClr.get("color") if JS.t(eyeClr) else "#ff2222"),
		"b": SpriteData.BOOT_C,
		"w": (beardClr.get("color") if (showBeard and JS.t(beardClr)) else null),
		"f": (staffClr.get("color") if JS.t(staffClr) else "#b87739"),
		"g": (glowClr.get("color") if JS.t(glowClr) else null),
	})

func _lobbyBuildingHasNotif(id = null):
	var meta = Artifacts.getMeta()
	var phos = JS.or_(meta.get("phos"), 0)
	if JS.eq(id, "vault"):
		return Staffs.hasUnseenPart()
	if JS.eq(id, "library"):
		if len(JS.or_(meta.get("unseenBookIds"), [])) > 0:
			return true
		var bul = JS.or_(meta.get("bookUpgradeLevels"), {})
		var bsl = JS.or_(meta.get("bookSlotUpgrades"), {})
		for bid in JS.iter(JS.or_(meta.get("ownedBookIds"), [])):
			var cat = Spellbooks.SPELLBOOK_CATALOGUE[bid]
			if not JS.t(cat):
				continue
			var lvl = JS.or_(JS.idx(bul, bid), 0)
			if (lvl < 4 and phos >= (JS.or_(JS.idx(JS.or_(cat.get("upgradeCosts"), []), lvl), 0))):
				return true
			var ps = JS.or_(JS.idx(bsl, bid), {})
			if ((JS.or_(ps.get("spellSlots"), 0)) < 3 and phos >= (((JS.or_(ps.get("spellSlots"), 0)) + 1) * 10)):
				return true
		var def = JS.or_(JS.idx(bsl, "default"), {})
		if ((JS.or_(def.get("spellSlots"), 0)) < 3 and phos >= (((JS.or_(def.get("spellSlots"), 0)) + 1) * 10)):
			return true
		return false
	if JS.eq(id, "talents"):
		# Something in the tree can be bought
		var cards = JS.concat(KnowledgeTree.KT_GENERAL_CARDS, [JS.flat(JS.values(KnowledgeTree.KT_ELEMENTAL_CARDS))])
		var owned = JS.or_(meta.get("ktUnlocked"), [])
		var _fn7 = func(c = null):
			if JS.indexOf(owned, c.id) < 0:
				return phos >= c.get("phosCost")
			var lvl = KnowledgeTree.ktGetCardLevel(meta, c.id)
			return (lvl < c.get("maxLevel") and phos >= JS.un(JS.idx(c.get("levelCosts"), lvl)))
		if JS.some(cards, _fn7):
			return true
		return JS.some(["ktBudgetGeneralLevel", "ktBudgetElementalLevel"], func(k = null): return ((JS.or_(JS.idx(meta, k), 0)) < len(KnowledgeTree.KT_BUDGET_UPGRADE_COSTS) and phos >= JS.un(JS.idx(KnowledgeTree.KT_BUDGET_UPGRADE_COSTS, JS.or_(JS.idx(meta, k), 0)))))
	return false

# ── Taps ──────────────────────────────────────────────────────────────────────
func _lobbyPlaceUnder(e = null):
	var hit = [null]
	var best = [null]
	var canvas = document.getElementById("lobby-map-canvas")
	if (not JS.t(canvas) or not JS.t(_lobbyL)):
		return null
	var L = _lobbyL
	var r = canvas.getBoundingClientRect()
	var x = ((e.clientX - r.get("left")) / float(r.width)) * L.get("w")
	var y = ((e.clientY - r.get("top")) / float(r.height)) * L.get("h")
	hit[0] = null
	best[0] = INF
	for loc in JS.iter(LOBBY_LOCATIONS):
		if loc.get("id") == "castle":
			continue
		var c = _lobbyCell(L, loc.id)
		var dx = abs(x - JS.un(JS.idx(c, 0)))
		var dy = y - JS.un(JS.idx(c, 1))
		if ((dx > 28 or dy < (-46)) or dy > 16):
			continue
		var d = dx + abs(dy + 15)
		if d < best[0]:
			best[0] = d
			hit[0] = loc.id
	if (((not JS.t(hit[0]) and abs(x - (L.get("w") / 2.0)) < (50 * JS.un(L.get("cs")))) and y > (JS.un(L.get("gate")) - (90 * JS.un(L.get("cs"))))) and y < L.get("bridge")):
		hit[0] = "castle"
	return hit[0]

func _lobbyHover(e = null):
	var canvas = document.getElementById("lobby-map-canvas")
	if not JS.t(canvas):
		return
	_lobbyHoveredId = (null if JS.t(_lobbyCinematic) else _lobbyPlaceUnder(e))
	canvas.style.cursor = ("pointer" if JS.t(_lobbyHoveredId) else "default")

# The shortest way along the roads, without the starting point
func _lobbyPath(from = null, to = null):
	var near = _lobbyL.get("near")
	var seen = [from]
	var queue = [[from]]
	while len(queue) > 0:
		var path = queue.pop_front()
		var last = JS.idx(path, len(path) - 1)
		if JS.eq(last, to):
			return JS.slice(path, 1)
		for id in JS.iter(JS.idx(near, last)):
			if JS.indexOf(seen, id) >= 0:
				continue
			seen.append(id)
			queue.append(JS.concat(path, [[id]]))
	return [to]

func _lobbyClick(e = null):
	# A tap on the way into the castle skips to the end of it
	if JS.t(_lobbyCinematic):
		_lobbyRoute = []
		_lobbyCinematic = "castle_fade"
		_lobbyCinematicTick = 24
		return
	var id = _lobbyPlaceUnder(e)
	if not JS.t(id):
		return
	var stop = ("bridge" if JS.eq(id, "castle") else id)
	# A second tap on the same place goes straight there
	if JS.eq(_lobbyWalkDest, id):
		_lobbyRoute = []
		_lobbyWalkDest = null
		_lobbyAt = stop
		_lobbyPlayerX = JS.idx(JS.idx(_lobbyL.get("at"), stop), 0)
		_lobbyPlayerY = JS.idx(JS.idx(_lobbyL.get("at"), stop), 1)
		_openLobbyLocation(id)
		return
	# Between two crossings the wizard carries on to the next one first, unless the way is back
	var route = (JS.concat([JS.idx(_lobbyRoute, 0)], [_lobbyPath(JS.idx(_lobbyRoute, 0), stop)]) if JS.t(len(_lobbyRoute)) else _lobbyPath(_lobbyAt, stop))
	if (JS.t(len(_lobbyRoute)) and JS.eq(JS.idx(route, 1), _lobbyAt)):
		route = JS.slice(route, 1)
	if not JS.t(len(route)):
		_openLobbyLocation(id)
		return
	_lobbyRoute = route
	_lobbyWalkDest = id

func _openLobbyLocation(id = null):
	if JS.eq(id, "castle"):
		# The wizard walks into the gate, and the bars drop behind them
		_lobbyCinematic = "castle_enter"
		_lobbyCinematicTick = 0
		_lobbyRoute = ["castle"]
		_lobbyWalkDest = null
		return
	if JS.eq(id, "tailor"):
		_lobbyStartAt = "tailor"
		stopLobbyMap()
		Characters._wizBuilderFromLobby = true
		Characters.showCharacterScreen()
		return
	var panel = document.getElementById("lobby-panel")
	var content = document.getElementById("lobby-panel-content")
	if (not JS.t(panel) or not JS.t(content)):
		return
	var meta = Artifacts.getMeta()
	var loc = JS.find(LOBBY_LOCATIONS, func(l = null): return JS.eq(l.id, id))
	var title = (loc.get("label") if JS.t(loc) else "")
	var phosLabel = "<div class=\"lobby-phos-bar\">✦ " + JS.s(JS.or_(meta.get("phos"), 0)) + " Phos available</div>"
	if JS.eq(id, "archive"):
		var history = JS.or_(meta.get("runHistory"), [])
		var html = "<div class=\"lobby-panel-title\">" + JS.s(title) + "</div>"
		if not JS.t(len(history)):
			html += "<div class=\"brun-empty\">No runs recorded yet.</div>"
		else:
			html += JS.join(JS.arr(history).map(func(r = null): return "\n        <div class=\"brun-hist-row\">\n          <div class=\"brun-hist-el\">" + (JS.or_(r.get("emoji"), "⚔")) + " " + (JS.or_(r.get("element"), "?")) + " <span style=\"color:#688bae;font-size:.66rem;margin-left:.3rem;\">" + ("→ " + JS.s(r.get("zone")) + " Zone" if (JS.t(r.get("zone")) and not JS.eq(r.get("zone"), r.get("element"))) else "") + "</span></div>\n          <div class=\"brun-hist-stats\">\n            <span>" + JS.s(JS.or_(r.get("battles"), 0)) + " battles</span>\n            <span style=\"color:#c8a830\">" + JS.s(JS.or_(r.get("gold"), 0)) + "g</span>\n            <span style=\"color:#a080ff\">" + JS.s(JS.or_(r.get("phos"), 0)) + "✦</span>\n          </div>\n          <div style=\"display:flex;gap:.8rem;font-size:.66rem;color:#838383;margin-top:.2rem;\">\n            <span>⚔ " + JS.s(JS.or_(r.get("dmgDealt"), 0)) + " dealt</span><span>🛡 " + JS.s(JS.or_(r.get("dmgTaken"), 0)) + " taken</span>\n          </div>\n          <div class=\"brun-hist-date\">" + (JS.or_(r.get("date"), "")) + "</div>\n        </div>"), "")
		content.innerHTML = html
		panel.style.display = "block"
	elif JS.eq(id, "vault"):
		StaffWorkshop.openStaffWorkshop(content, title)
		panel.style.display = "block"
	elif JS.eq(id, "library"):
		Artifacts.markBooksSeen()
		content.innerHTML = "<div class=\"lobby-panel-title\">" + JS.s(title) + "</div>"
		BetweenRuns.renderBookUpgradesTab(content, meta)
		panel.style.display = "block"
	elif JS.eq(id, "talents"):
		content.innerHTML = "<div class=\"lobby-panel-title\">" + JS.s(title) + "</div>"
		BetweenRuns.renderKnowledgeTreeTab(content, meta)
		panel.style.display = "block"
	elif JS.eq(id, "guild"):
		closeLobbyPanel()
		Library.showLibrary()
	elif JS.eq(id, "veil"):
		Veil._renderVeilContent(content)
		panel.style.display = "block"

func closeLobbyPanel():
	var panel = document.getElementById("lobby-panel")
	if JS.t(panel):
		panel.style.display = "none"
	renderLobbyHud()
	# the deck, staff or Phos may have changed
	# Resume map loop
	if not JS.t(_lobbyAnimFrame):
		_lobbyLast = JS.now()
		_lobbyAnimFrame = JS.requestAnimationFrame(_lobbyLoop)

func stopLobbyMap():
	if JS.t(_lobbyAnimFrame):
		JS.cancelAnimationFrame(_lobbyAnimFrame)
		_lobbyAnimFrame = null
	var canvas = document.getElementById("lobby-map-canvas")
	if JS.t(canvas):
		canvas.onclick = null
		canvas.onmousemove = null
