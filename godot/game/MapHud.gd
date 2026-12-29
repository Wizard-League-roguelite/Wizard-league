# MapHud — generated from js/ui/mapHud.js by tools/js2gd.js
extends Node

# ===== mapHud.js =====
# ─── MAP HUD — progress to the gym, which paths are open, and the card for a picked stop ──
var _znPicked = -1

func _boot():
	pass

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
	var off = JS.round(x + (((a - floori(a)) - 0.5) * min(w * 0.09, 90)))
	return {"x": max(48, min(w - 48, off)), "y": JS.round(y + (((b - floori(b)) - 0.5) * 44))}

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
			ctx.strokeStyle = "rgba(255,206,100,0.62)"
			ctx.lineWidth = 5
		elif now:
			ctx.strokeStyle = "rgba(255,236,180,0.42)"
			ctx.lineWidth = 12
		elif JS.t(live):
			ctx.restore()
			continue
		else:
			ctx.strokeStyle = "rgba(8,4,16,0.46)"
			ctx.lineWidth = 17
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
