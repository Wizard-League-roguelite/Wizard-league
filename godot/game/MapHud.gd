# MapHud — generated from js/ui/mapHud.js by tools/js2gd.js
extends Node

# ===== mapHud.js =====
# ─── MAP HUD — progress to the gym, which paths are open, and the card for a picked stop ──
var _znPicked = -1
var MAP_LAND = null

func _boot():
	# ── The land under the paths ──────────────────────────────────────────────────
	# far, near: the ground from the horizon to the start. spot: patches on it. pool: what lies in the hollows.
	MAP_LAND = {
		"Fire": {
			"far": "#3a1410",
			"near": "#190908",
			"spot": ["#48190f", "#140606"],
			"rim": "#5c1a08",
			"pool": "#d8480c",
			"shine": "#ffb040",
			"rock": ["#5a3a34", "#2c1a18"],
			"tree": "dead",
		},
		"Water": {
			"far": "#1c5a70",
			"near": "#0c2c44",
			"spot": ["#23687e", "#0b2840"],
			"rim": "#c8b078",
			"pool": "#2a8ab0",
			"shine": "#a0e4f4",
			"rock": ["#5a7484", "#283c4a"],
			"tree": "palm",
		},
		"Ice": {
			"far": "#a4c4dc",
			"near": "#5a80a4",
			"spot": ["#bcd8ea", "#6c92b4"],
			"rim": "#e4f2fa",
			"pool": "#4a90c0",
			"shine": "#c8f0ff",
			"rock": ["#c0d4e4", "#5c7c98"],
			"tree": "snow",
		},
		"Lightning": {
			"far": "#38305c",
			"near": "#17132c",
			"spot": ["#443a6e", "#130f26"],
			"rim": "#4c4478",
			"pool": "#7a6ad0",
			"shine": "#ffe870",
			"rock": ["#6a6088", "#2c2744"],
			"tree": "singed",
		},
		"Earth": {
			"far": "#7a5228",
			"near": "#3a2410",
			"spot": ["#8a6032", "#301c0c"],
			"rim": "#9a7040",
			"pool": "#5a3816",
			"shine": "#c89858",
			"rock": ["#a08058", "#54391e"],
			"tree": "scrub",
		},
		"Nature": {
			"far": "#3c7a30",
			"near": "#17401c",
			"spot": ["#4a8c38", "#143818"],
			"rim": "#6a7c3c",
			"pool": "#2c7c98",
			"shine": "#a4e0ec",
			"rock": ["#7c887c", "#38443c"],
			"tree": "pine",
		},
		"Plasma": {
			"far": "#4a1c60",
			"near": "#1c0a30",
			"spot": ["#5a2474", "#180828"],
			"rim": "#7a2c88",
			"pool": "#d040c0",
			"shine": "#ffb0ff",
			"rock": ["#7c5890", "#34204a"],
			"tree": "spire",
		},
		"Air": {
			"far": "#6484a8",
			"near": "#263c60",
			"spot": ["#7898ba", "#223656"],
			"rim": "#a8c4dc",
			"pool": "#c4dcf0",
			"shine": "#ffffff",
			"rock": ["#a4b8cc", "#506884"],
			"tree": "cloud",
		},
	}

# the stop whose card is open
# ── Positions ─────────────────────────────────────────────────────────────────
# Stops stand a little off the grid, so the paths look walked and not ruled
func znNodePos(node = null, w = null, h = null):
	var x = MapCanvas._znColToX(node.get("col"), w)
	var y = MapCanvas._znTierToY(node.get("tier"), h)
	if (node.get("type") == "gym" or JS.eq(node.get("tier"), 1)):
		return {"x": x, "y": y}
	var a = sin((node.id * 12.9) + 4.1) * 43758.5
	var b = sin((node.id * 78.2) + 1.7) * 43758.5
	return {
		"x": JS.round(x + (((a - floori(a)) - 0.5) * min(w * 0.09, 90))),
		"y": JS.round(y + (((b - floori(b)) - 0.5) * 44)),
	}

# How far down the screen the player stands. Low on a phone held sideways, to show the road ahead.
func mapEyeLine(h = null):
	return (h * 0.76 if h < 520 else h * 0.6)

# The bend of a path. The road, the walk along it and the lights all use this one.
func znPathBend(fromId = null, toId = null, f = null, t = null):
	var dx = t.get("x") - f.get("x")
	var dy = t.get("y") - f.get("y")
	var dist = JS.or_(sqrt((dx * dx) + (dy * dy)), 1)
	var perp = min(dist * 0.12, 28) * (1 if (JS.mod((fromId * 7) + (toId * 13), 2)) == 0 else -1)
	return {
		"x": ((f.get("x") + t.get("x")) * 0.5) - ((dy / float(dist)) * perp),
		"y": ((f.get("y") + t.get("y")) * 0.5) + ((dx / float(dist)) * perp),
	}

func znPathPoint(f = null, c = null, t = null, k = null):
	var m = 1 - k
	return {
		"x": (((m * m) * f.get("x")) + (((2 * m) * k) * c.get("x"))) + ((k * k) * t.get("x")),
		"y": (((m * m) * f.get("y")) + (((2 * m) * k) * c.get("y"))) + ((k * k) * t.get("y")),
	}

# ── What can still be reached ─────────────────────────────────────────────────
func znReachable():
	var ahead = JS.arr(MapCanvas._znAvailableIds())
	var seen = {}
	while JS.t(len(ahead)):
		var id = ahead.pop_back()
		if JS.t(JS.idx(seen, id)):
			continue
		seen[id] = true
		for e in JS.iter(State._zoneGraph.get("edges")):
			if JS.eq(JS.idx(e, 0), id):
				ahead.append(JS.idx(e, 1))
	return seen

# Colours the roads: gold where the player walked, bright where they can go now,
# dark where they can no longer go
func drawPathStates(ctx = null, pos = null):
	var open = MapCanvas._znAvailableIds()
	var reach = znReachable()
	for e in JS.iter(State._zoneGraph.get("edges")):
		var f = JS.idx(pos, JS.idx(e, 0))
		var t = JS.idx(pos, JS.idx(e, 1))
		if (not JS.t(f) or not JS.t(t)):
			continue
		var c = znPathBend(JS.idx(e, 0), JS.idx(e, 1), f, t)
		var walked = (State._completedNodeIds.has(JS.idx(e, 0)) and State._completedNodeIds.has(JS.idx(e, 1)))
		var now = (JS.eq(JS.idx(e, 0), State._playerNodeId) and open.has(JS.idx(e, 1)))
		var live = (now if JS.t(now) else (JS.idx(reach, JS.idx(e, 1)) if JS.t(JS.idx(reach, JS.idx(e, 0))) else JS.idx(reach, JS.idx(e, 0))))
		ctx.save()
		ctx.lineCap = "round"
		ctx.beginPath()
		ctx.moveTo(f.get("x"), f.get("y"))
		ctx.quadraticCurveTo(c.get("x"), c.get("y"), t.get("x"), t.get("y"))
		if walked:
			ctx.strokeStyle = "rgba(255,196,90,0.55)"
			ctx.lineWidth = 6
		elif now:
			ctx.strokeStyle = "rgba(255,236,180,0.40)"
			ctx.lineWidth = 12
		elif JS.t(live):
			ctx.strokeStyle = "rgba(236,216,184,0.30)"
			ctx.lineWidth = 11
		else:
			ctx.strokeStyle = "rgba(4,3,10,0.62)"
			ctx.lineWidth = 15
		ctx.stroke()
		ctx.restore()

# Small lights that run along the paths the player can take now
func drawPathLights(ctx = null, w = null, h = null):
	if ((not JS.t(State._zoneGraph) or State._playerNodeId < 0) or JS.t(MapCanvas._znTravelling)):
		return
	var from = JS.find(State._zoneGraph.get("nodes"), func(n = null): return JS.eq(n.id, State._playerNodeId))
	if not JS.t(from):
		return
	var f = znNodePos(from, w, h)
	var open = MapCanvas._znAvailableIds()
	var clock = JS.now() / 1500.0
	for n in JS.iter(State._zoneGraph.get("nodes")):
		if not open.has(n.id):
			continue
		var t = znNodePos(n, w, h)
		var c = znPathBend(from.id, n.id, f, t)
		for i in range(4):
			var k = JS.mod(clock + (i / 4.0), 1)
			var p = znPathPoint(f, c, t, k)
			ctx.globalAlpha = sin(k * PI)
			ctx.fillStyle = "#fff0b8"
			ctx.beginPath()
			ctx.arc(p.get("x"), p.get("y"), (5 if JS.eq(n.id, _znPicked) else 3.5), 0, PI * 2)
			ctx.fill()
	ctx.globalAlpha = 1

# ── Progress ──────────────────────────────────────────────────────────────────
func drawMapProgress():
	var el = document.getElementById("map-progress")
	if (not JS.t(el) or not JS.t(State._zoneGraph)):
		return
	var here = JS.find(State._zoneGraph.get("nodes"), func(n = null): return JS.eq(n.id, State._playerNodeId))
	var tier = (here.get("tier") if JS.t(here) else 0)
	var gym = Encounters.currentGymDef()
	var html = ""
	for t in range(1, ceili(MapCanvas.ZN_TIERS)):
		html += "<span class=\"mp-step" + (" done" if t < tier else (" here" if t == tier else "")) + "\"></span>"
	html += "<span class=\"mp-gym\">" + MapCanvas._nodeIcon("crown", (gym.get("color") if JS.t(gym) else "#e8c060"), 18) + "</span>"
	el.innerHTML = html
	var left = MapCanvas.ZN_TIERS - tier
	el.title = JS.s(left) + " " + ("stop" if left == 1 else "stops") + " to the Badge Trial"

# ── The card for a stop ───────────────────────────────────────────────────────
func _znNodeInfo(node = null):
	var gym = Encounters.currentGymDef()
	match node.type:
		"gym":
			return {
				"kind": "Badge Trial",
				"title": (gym.get("name") if JS.t(gym) else "Badge Trial"),
				"text": (JS.or_((JS.or_(Encounters.gymBuildFor(gym), gym)).get("signature"), "") if JS.t(gym) else ""),
				"go": "Challenge",
			}
		"rival":
			return {
				"kind": "Rival",
				"title": Encounters.RIVAL.get("name"),
				"text": "Beat your rival to earn a passive ability.",
				"go": "Fight",
			}
		"campfire":
			return {"kind": "Campfire", "title": "A place to rest", "text": "Heal before you go on.", "go": "Rest"}
		"shop":
			return {"kind": "Shop", "title": "Travelling shop", "text": "Spend your gold.", "go": "Visit"}
	var enc = JS.or_(node.get("enc"), {})
	var who = (JS.arr(enc.get("members")).map(func(m = null): return m.get("name")) if JS.t(enc.get("isPack")) else [JS.or_(enc.get("name"), "Wizard")])
	var els = (JS.arr(enc.get("members")).map(func(m = null): return m.get("element")) if JS.t(enc.get("isPack")) else [JS.or_(enc.get("element"), "Neutral")])
	var kinds = []
	for el in JS.iter(els):
		if JS.indexOf(kinds, el) < 0:
			kinds.append(el)
	return {
		"kind": ("Battle against " + JS.s(len(who)) if JS.t(enc.get("isPack")) else "Battle"),
		"title": ((enc.get("packName") if JS.t(enc.get("packName")) else JS.join(who, ", ")) if JS.t(enc.get("isPack")) else JS.idx(who, 0)),
		"text": "",
		"enemies": kinds,
		"reward": MapCanvas._znNodeCfg(node, gym),
		"gold": JS.or_(enc.get("gold"), 0),
		"go": "Fight",
	}

func pickMapNode(nodeId = null):
	if JS.t(MapCanvas._znTravelling):
		return
	var node = JS.find(State._zoneGraph.get("nodes"), func(n = null): return JS.eq(n.id, nodeId))
	if not JS.t(node):
		return
	var open = MapCanvas._znAvailableIds().has(nodeId)
	if (open and JS.eq(_znPicked, nodeId)):
		goToPickedNode()
		return
	# a second tap goes there
	_znPicked = nodeId
	for el in JS.iter(document.querySelectorAll(".zn-node")):
		el.classList.toggle("zn-picked", JS.eq(el.dataset.get("node"), JS.s(nodeId)))
	var cfg = MapCanvas._znNodeCfg(node, Encounters.currentGymDef())
	var info = _znNodeInfo(node)
	var rows = []
	if JS.t(info.get("enemies")):
		rows.append(JS.join(JS.arr(info.get("enemies")).map(func(el = null): return "<span class=\"zp-chip\">" + Encounters.elemHatSVG(el, 14) + " " + JS.s(el) + "</span>"), ""))
	if JS.t(info.get("reward")):
		rows.append("<span class=\"zp-chip\">" + MapCanvas._nodeIcon(info.get("reward").get("iconType"), info.get("reward").get("color"), 16) + " " + JS.s(info.get("reward").get("label")) + "</span>")
	if JS.t(info.get("gold")):
		rows.append("<span class=\"zp-chip\">💰 " + JS.s(info.get("gold")) + " gold</span>")
	if (JS.t(node.get("enc")) and JS.t(node.get("enc").get("_staffPart"))):
		rows.append("<span class=\"zp-chip zp-part\">🪄 " + JS.s(PartDiscovery.partMapName(node.get("enc").get("_staffPart"))) + "</span>")
	var foot = ""
	if open:
		foot = "<button type=\"button\" class=\"game-btn\" onclick=\"goToPickedNode()\">" + JS.s(info.get("go")) + "</button>"
	elif JS.eq(nodeId, State._playerNodeId):
		foot = "<div class=\"zp-note\">You are here</div>"
	elif State._completedNodeIds.has(nodeId):
		foot = "<div class=\"zp-note\">Done</div>"
	else:
		foot = "<div class=\"zp-note\">" + ("Further along your path" if JS.t(JS.idx(znReachable(), nodeId)) else "You can no longer reach this") + "</div>"
	var card = document.getElementById("zn-preview")
	card.innerHTML = "<div class=\"zp-icon\" style=\"border-color:" + JS.s(cfg.get("color")) + ";\">" + MapCanvas._nodeIcon(cfg.get("iconType"), cfg.get("color"), 34) + "</div>\n    <div class=\"zp-body\"><div class=\"zp-kind\" style=\"color:" + JS.s(cfg.get("color")) + ";\">" + JS.s(info.get("kind")) + "</div><div class=\"zp-title\">" + JS.s(info.title) + "</div>\n    " + ("<div class=\"zp-text\">" + JS.s(info.get("text")) + "</div>" if JS.t(info.get("text")) else "") + "<div class=\"zp-chips\">" + JS.join(rows, "") + "</div></div>\n    <div class=\"zp-foot\">" + foot + "</div>"
	card.style.display = "flex"
	document.getElementById("map-screen").classList.add("has-pick")
	# Keep the stop itself in view above its card
	var overlay = document.getElementById("zone-map-overlay")
	var stage = document.getElementById("zone-map-stage")
	var y = znNodePos(node, stage.offsetWidth, stage.offsetHeight).get("y")
	var floor_ = (overlay.clientHeight - card.offsetHeight) - 90
	if (y - overlay.scrollTop) > floor_:
		overlay.scrollTop = y - floor_

func closeMapCard():
	_znPicked = -1
	var card = document.getElementById("zn-preview")
	if JS.t(card):
		card.style.display = "none"
	document.getElementById("map-screen").classList.remove("has-pick")
	for el in JS.iter(document.querySelectorAll(".zn-picked")):
		el.classList.remove("zn-picked")

func goToPickedNode():
	var id = _znPicked
	if (id < 0 or JS.t(MapCanvas._znTravelling)):
		return
	closeMapCard()
	MapCanvas._startNodeEncounter(id)

func _mapDeadTree(ctx = null, x = null, y = null, s = null):
	var u = max(2, JS.round(s * 2.4))
	ctx.fillStyle = "#0e0605"
	for r in JS.iter([
		[-1, -13, 2, 13],
		[1, -9, 4, 1],
		[4, -13, 1, 5],
		[-5, -7, 4, 1],
		[-5, -11, 1, 5],
		[-2, -16, 1, 4],
		[1, -15, 1, 3],
	]):
		ctx.fillRect(x + (JS.un(JS.idx(r, 0)) * u), y + (JS.un(JS.idx(r, 1)) * u), JS.un(JS.idx(r, 2)) * u, JS.un(JS.idx(r, 3)) * u)
	ctx.fillStyle = "#e0561a"
	ctx.fillRect(x - u, y - (3 * u), u, 2 * u)

func _mapTree(ctx = null, kind = null, x = null, y = null, s = null):
	match kind:
		"dead":
			_mapDeadTree(ctx, x, y, s)
		"palm":
			Progression._palmTree(ctx, x, y, s)
		"snow":
			Progression._snowPine(ctx, x, y, s)
		"singed":
			Progression._lightningTree(ctx, x, y, s)
		"scrub":
			Progression._scrubTree(ctx, x, y, s)
		"spire":
			Progression._crystalSpire(ctx, x, y, s, 0, x)
		"cloud":
			Progression._cloudPlatform(ctx, x, y, JS.round(46 * s), JS.round(16 * s), true)
		_:
			Progression._drawPine(ctx, x, y, s)

# A rough round patch, built from square pixels
func _mapBlob(ctx = null, x = null, y = null, rx = null, ry = null, color = null, seed_ = null):
	var u = 4
	ctx.fillStyle = color
	var dy = -ry
	while dy < ry:
		var k = dy / float(ry)
		var w = sqrt(max(0, 1 - (k * k))) * rx
		var left = JS.round(((x - w) - ((sin((dy * 0.31) + seed_) * rx) * 0.13)) / float(u)) * u
		var right = JS.round(((x + w) + ((sin((dy * 0.23) + (seed_ * 2)) * rx) * 0.13)) / float(u)) * u
		ctx.fillRect(left, JS.round((y + dy) / float(u)) * u, max(u, right - left), u)
		dy += u

func _mapRock(ctx = null, x = null, y = null, s = null, land = null):
	_mapBlob(ctx, x, y + 4, 15 * s, 7 * s, "rgba(0,0,0,0.35)", x)
	_mapBlob(ctx, x, y - (3 * s), 12 * s, 9 * s, JS.idx(land.get("rock"), 1), x)
	_mapBlob(ctx, x - (2 * s), y - (6 * s), 8 * s, 5 * s, JS.idx(land.get("rock"), 0), x + 1)

func _mapPool(ctx = null, x = null, y = null, s = null, land = null):
	_mapBlob(ctx, x, y, 58 * s, 25 * s, land.get("rim"), x)
	_mapBlob(ctx, x, y + 3, 49 * s, 19 * s, land.get("pool"), x)
	ctx.fillStyle = land.get("shine")
	for i in range(5):
		ctx.fillRect(JS.round((x - (30 * s)) + ((i * 13) * s)), JS.round((y - (6 * s)) + (((JS.mod(i * 7, 4)) * 5) * s)), JS.round(10 * s), 3)

func drawMapLand(ctx = null, W = null, H = null, horizY = null, pos = null, edges = null):
	var land = JS.or_(JS.idx(MAP_LAND, State.currentZoneElement), MAP_LAND.get("Earth"))
	var _fn1 = func(i = null):
		var v = sin(((i * 127.1) + (State.currentGymIdx * 31.7)) + 9.2) * 43758.5
		return v - floori(v)
	var rnd = _fn1
	# Mountains behind it, the far range paler than the near one
	for range_ in range(3):
		ctx.fillStyle = land.get("far")
		var high = horizY * (0.52 - (range_ * 0.13))
		var wide = 210 - (range_ * 45)
		ctx.globalAlpha = 0.3 + (range_ * 0.22)
		for x in range(0, ceili(W), 4):
			var at = (x + (range_ * 97)) / float(wide)
			var i = floori(at)
			var k = at - i
			var from = 0.25 + (rnd.call(i + (range_ * 50)) * 0.75)
			var to = 0.25 + (rnd.call((i + 1) + (range_ * 50)) * 0.75)
			var dip = abs(k - 0.5) * 2
			# 1 at a peak, 0 in the valley between two
			var top = ((high * (from if k < 0.5 else to)) * (0.35 + (0.65 * dip))) + (sin((x * 0.13) + range_) * 4)
			var y = JS.round((horizY - top) / 4.0) * 4
			ctx.fillRect(x, y, 4, (horizY + 14) - y)
	ctx.globalAlpha = 1
	# The ground, with a rolling edge against the sky
	var g = ctx.createLinearGradient(0, horizY, 0, H)
	g.addColorStop(0, land.get("far"))
	g.addColorStop(0.55, land.get("near"))
	g.addColorStop(1, land.get("near"))
	ctx.fillStyle = g
	ctx.fillRect(0, horizY + 14, W, (H - horizY) - 14)
	ctx.fillStyle = land.get("far")
	for x in range(0, ceili(W), 4):
		var top = JS.round(((horizY + (sin(x * 0.011) * 8)) + (sin((x * 0.031) + 2) * 4)) / 4.0) * 4
		ctx.fillRect(x, top, 4, (horizY + 14) - top)
	# Everything stays off the paths and the stops
	var taken = []
	for e in JS.iter(edges):
		var f = JS.idx(pos, JS.idx(e, 0))
		var t = JS.idx(pos, JS.idx(e, 1))
		var c = znPathBend(JS.idx(e, 0), JS.idx(e, 1), f, t)
		var k = 0
		while k <= 1.001:
			taken.append(znPathPoint(f, c, t, k))
			k += 0.1
	var room = func(x = null, y = null, r = null): return JS.every(taken, func(p = null): return (abs(p.get("x") - x) > (r + 14) or abs(p.get("y") - y) > ((r * 0.6) + 26)))
	var patches = JS.round((W * H) / 42000.0)
	ctx.globalAlpha = 0.34
	for i in range(ceili(patches)):
		var r = 40 + (rnd.call(i + 900) * 90)
		_mapBlob(ctx, rnd.call(i + 300) * W, (horizY + 50) + (rnd.call(i + 600) * ((H - horizY) - 50)), r, r * 0.36, JS.idx(land.get("spot"), JS.mod(i, 2)), i)
	ctx.globalAlpha = 1
	var things = []
	var _fn2 = func(count = null, seed_ = null, r = null, kind = null):
		for i in range(ceili(count)):
			var x = JS.round(rnd.call(seed_ + (i * 3)) * W)
			var y = JS.round((horizY + 60) + (rnd.call((seed_ + (i * 3)) + 1) * ((H - horizY) - 80)))
			if not JS.t(room.call(x, y, r)):
				continue
			if JS.some(things, func(o = null): return (abs(o.get("x") - x) < (r + o.get("r")) and abs(o.get("y") - y) < ((r + o.get("r")) * 0.6))):
				continue
			things.append({"x": x, "y": y, "r": r, "kind": kind, "s": 0.8 + (rnd.call((seed_ + (i * 3)) + 2) * 0.5)})
	var place = _fn2
	var many = (W * H) / 1000000.0
	place.call(JS.round(12 * many), 2000, 60, "pool")
	place.call(JS.round((50 if JS.eq(land.get("tree"), "cloud") else 110) * many), 3000, 20, "tree")
	place.call(JS.round(60 * many), 5000, 14, "rock")
	JS.sort(things, func(a = null, b = null): return a.get("y") - b.get("y"))
	for o in JS.iter(things):
		if JS.eq(o.get("kind"), "pool"):
			_mapPool(ctx, o.get("x"), o.get("y"), o.get("s"), land)
		elif JS.eq(o.get("kind"), "rock"):
			_mapRock(ctx, o.get("x"), o.get("y"), o.get("s"), land)
		else:
			_mapTree(ctx, land.get("tree"), o.get("x"), o.get("y"), o.get("s"))
	# Darker towards the sides, so the paths stand out
	var v = ctx.createLinearGradient(0, 0, W, 0)
	v.addColorStop(0, "rgba(6,3,10,0.5)")
	v.addColorStop(0.2, "rgba(6,3,10,0)")
	v.addColorStop(0.8, "rgba(6,3,10,0)")
	v.addColorStop(1, "rgba(6,3,10,0.5)")
	ctx.fillStyle = v
	ctx.fillRect(0, 0, W, H)
