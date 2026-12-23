# PartDiscovery — generated from js/ui/partDiscovery.js by tools/js2gd.js
extends Node

# ── 2. Meeting the carrier ────────────────────────────────────────────────────
var _meetTimer = 0
# ── 3. The find ───────────────────────────────────────────────────────────────
var _foundDone = null
# The part rises out of the dark into turning rays of light, with sparks around it
var FOUND_W = 68
var FOUND_H = 52

func _boot():
	pass

# ===== partDiscovery.js =====
# ─── FINDING STAFF PARTS — the sighting on the map, the meeting, and the find ─
# 1. On the map, a wizard who carries a part is marked, and a button leads to them. A part you
# have never met shows only as an outline.
# 2. When their battle starts, a banner shows what the part is and what it does.
# 3. After the win, the part rises into view and can go on your staff at once.
# ── 1. On the map ─────────────────────────────────────────────────────────────
func partMapName(id = null):
	var p = JS.idx(Staffs.STAFF_PARTS, id)
	if not Staffs.isPartKnown(id):
		return "Unknown " + JS.s(p.get("color")) + " part"
	var level = Staffs.ownedPartLevel(id)
	return (JS.s(p.get("name")) + ", level " + JS.s(min(Staffs.STAFF_PART_MAX, level + 1)) if JS.t(level) else p.get("name"))

# The node of this zone's carrier, if the player can still walk to it
func _reachableCarrier():
	if not JS.t(State._zoneGraph):
		return null
	var node = JS.find(State._zoneGraph.get("nodes"), func(n = null): return (JS.t(n.get("enc")) and JS.t(n.get("enc").get("_staffPart"))))
	if (not JS.t(node) or State._completedNodeIds.has(node.id)):
		return null
	var ahead = JS.arr(MapCanvas._znAvailableIds())
	var seen = []
	while JS.t(len(ahead)):
		var id = ahead.pop_back()
		if JS.eq(id, node.id):
			return node
		if JS.indexOf(seen, id) >= 0:
			continue
		seen.append(id)
		for e in JS.iter(State._zoneGraph.get("edges")):
			if JS.eq(JS.idx(e, 0), id):
				ahead.append(JS.idx(e, 1))
	return null

# The button at the bottom of the map. Called each time the map is drawn.
func drawPartSighting():
	var btn = document.getElementById("part-sighting")
	if not JS.t(btn):
		return
	var node = _reachableCarrier()
	btn.style.display = ("flex" if JS.t(node) else "none")
	if not JS.t(node):
		return
	var id = node.get("enc").get("_staffPart")
	btn.innerHTML = StaffArt.partArtHTML(id, StaffArt.partHome(id), 1, (not Staffs.isPartKnown(id))) + "<div><div class=\"sighting-title\">A wizard here carries a staff</div>\n    <div class=\"sighting-part\">" + JS.s(partMapName(id)) + ". Tap to look</div></div>"

# Scrolls the map to the carrier
func showPartSighting():
	var step_ = [null]
	var node = _reachableCarrier()
	var overlay = document.getElementById("zone-map-overlay")
	if (not JS.t(node) or not JS.t(overlay)):
		return
	var y = MapCanvas._znTierToY(node.get("tier"), (MapCanvas.ZN_TIERS * MapCanvas.ZN_TIER_H) + (MapCanvas.ZN_PAD * 2))
	var from = overlay.scrollTop
	var to = max(0, y - (overlay.clientHeight * 0.45))
	var start = JS.now()
	var _fn1 = func():
		var k = min(1, (JS.now() - start) / 500.0)
		overlay.scrollTop = from + ((((to - from) * k) * k) * (3 - (2 * k)))
		if k < 1:
			JS.requestAnimationFrame(step_[0])
	step_[0] = _fn1
	JS.requestAnimationFrame(step_[0])
	MapHud.pickMapNode(node.id)

func showPartMeeting(id = null):
	var first = (not Staffs.isPartKnown(id))
	var level = Staffs.ownedPartLevel(id)
	Staffs.notePartsMet([id])
	hidePartMeeting()
	var box = document.createElement("div")
	box.id = "part-meeting"
	box.innerHTML = "<div class=\"staff-part-pic\">" + StaffArt.partArtHTML(id, StaffArt.partHome(id), (1 if JS.eq(StaffArt.partHome(id), 0) else 2), false) + "</div><div>\n    <div class=\"sighting-title\">" + ("You have never seen this before" if first else "Their staff holds") + "</div>\n    <div class=\"staff-part-name\">" + JS.s(JS.idx(Staffs.STAFF_PARTS, id).get("name")) + "</div>\n    <div class=\"staff-part-text\">" + JS.s(Staffs.partText(id, level + 1)) + "</div>\n    <div class=\"staff-part-note\">" + ("Win to raise yours to level " + JS.s(min(Staffs.STAFF_PART_MAX, level + 1)) if JS.t(level) else "Win to take it") + "</div></div>"
	document.body.appendChild(box)
	StaffArt.paintStaffArt()
	_meetTimer = JS.setTimeout(hidePartMeeting, 3800)

func hidePartMeeting():
	JS.clearTimeout(_meetTimer)
	var old = document.getElementById("part-meeting")
	if JS.t(old):
		old.remove()

# won: {id, level} from takeStaffReward
func showPartFound(won = null, onDone = null):
	_foundDone = onDone
	var id = won.id
	var p = JS.idx(Staffs.STAFF_PARTS, id)
	var hex = JS.idx(Staffs.STAFF_COLORS, p.get("color")).get("hex")
	var fresh = JS.eq(won.get("level"), 1)
	var slots = State.player.get("_staff").get("slots")
	var fits = Staffs.partFits(id)
	var on = JS.indexOf(slots, id)
	var box = StaffWorkshop._staffOverlay("part-found-overlay")
	var change = (Staffs.partText(id, 1) if fresh else "<span class=\"found-old\">" + JS.s(Staffs.partText(id, JS.un(won.get("level")) - 1)) + "</span> › " + JS.s(Staffs.partText(id, won.get("level"))))
	# Empty places first
	var places = JS.concat(JS.arr(fits).filter(func(i = null): return not JS.t(JS.idx(slots, i))), [JS.arr(fits).filter(func(i = null): return not (not JS.t(JS.idx(slots, i))))])
	var note = ("It is already on your " + JS.s(JS.idx(Staffs.STAFF_COMPONENTS, on)) + ", so it works from now on." if on >= 0 else ("Fit it now, or keep it for later." if JS.t(len(places)) else "It is waiting in your workshop."))
	box.innerHTML = "<div class=\"found\">\n    <canvas id=\"part-found-canvas\" class=\"staff-art\" width=\"" + JS.s(FOUND_W * 4) + "\" height=\"" + JS.s(FOUND_H * 4) + "\" style=\"width:" + JS.s(FOUND_W * 4) + "px;height:" + JS.s(FOUND_H * 4) + "px;\"></canvas>\n    <div class=\"sighting-title\">" + ("New part found" if fresh else "Level " + JS.s(won.get("level"))) + "</div>\n    <div class=\"found-name\">" + JS.s(p.get("name")) + "</div>\n    <div class=\"staff-comp-text\">" + StaffWorkshop._levelPips(won.get("level"), hex) + "</div>\n    <div class=\"found-text\">" + JS.s(change) + "</div>\n    <div class=\"staff-sub\">" + note + "</div>\n    " + JS.join(JS.arr(places).map(func(i = null): return "<button class=\"staff-btn found-fit\" onclick=\"partFoundFit('" + JS.s(id) + "', " + JS.s(i) + ")\">Fit on the " + JS.s(JS.idx(Staffs.STAFF_COMPONENTS, i)) + (", replacing " + JS.s(JS.idx(Staffs.STAFF_PARTS, JS.idx(slots, i)).get("name")) if JS.t(JS.idx(slots, i)) else "") + "</button>"), "") + "\n    <button class=\"staff-btn quiet found-fit\" onclick=\"partFoundClose()\">" + ("Keep it for later" if JS.t(len(places)) else "Continue") + "</button></div>"
	_drawFound(StaffArt._partRuns(id, StaffArt.partHome(id)), JS.idx(StaffArt.SA_BANDS, StaffArt.partHome(id)), hex, JS.now())

func partFoundFit(id = null, i = null):
	Staffs.fitPart(id, i)
	UI.updateStatsUI()
	partFoundClose()

func partFoundClose():
	StaffWorkshop._closeStaffOverlay("part-found-overlay")
	var done = _foundDone
	_foundDone = null
	if JS.t(done):
		done.call()

func _drawFound(runs = null, band = null, hex = null, start = null):
	var canvas = document.getElementById("part-found-canvas")
	if not JS.t(canvas):
		return
	# closed
	var ctx = canvas.getContext("2d")
	var sec = (JS.now() - start) / 1000.0
	var px = 4
	var cx = FOUND_W / 2.0
	var cy = FOUND_H / 2.0
	var rise = 1 - pow(1 - min(1, sec / 0.9), 3)
	var lit = min(1, max(0, (sec - 0.35) / 0.6))
	ctx.clearRect(0, 0, canvas.width, canvas.height)
	var _fn2 = func(x = null, y = null, a = null, color = null):
		ctx.globalAlpha = a
		ctx.fillStyle = color
		ctx.fillRect(JS.round(x) * px, JS.round(y) * px, px, px)
	var cell = _fn2
	# Rays, in the same large pixels as the part
	for ray in range(10):
		var a = (((ray / 10.0) * PI) * 2) + (sec * 0.25)
		var d = 12
		while d < 34:
			var x = cx + (cos(a) * d)
			var y = cy + ((sin(a) * d) * 0.8)
			if (((x < 0 or x >= FOUND_W) or y < 0) or y >= FOUND_H):
				break
			cell.call(x, y, (lit * 0.5) * (1 - ((d - 12) / 22.0)), (hex if JS.t(JS.mod(ray, 2)) else "#ffe2a0"))
			d += 1.5
	for i in range(14):
		var k = JS.mod((sec * 0.45) + StaffArt._saHash(i, 1), 1)
		var a = (StaffArt._saHash(i, 2) * PI) * 2
		var d = 8 + (k * 20)
		cell.call(cx + (cos(a) * d), (cy + ((sin(a) * d) * 0.7)) - (k * 6), lit * (1 - k), ("#ffe9b8" if JS.t(JS.mod(i, 3)) else hex))
	# The part itself: only an outline until the light reaches it
	var x0 = JS.round(cx - (JS.un(JS.idx(band, 2)) / 2.0)) - JS.un(JS.idx(band, 0))
	var y0 = JS.round(((cy - (JS.un(JS.idx(band, 3)) / 2.0)) + ((1 - rise) * 16)) + ((sin(sec * 2) * 0.8) * lit)) - JS.un(JS.idx(band, 1))
	ctx.globalAlpha = min(1, sec * 3)
	for r in JS.iter(runs):
		ctx.fillStyle = ("#0b0706" if lit < 0.35 else ("#fff4d8" if lit < 0.55 else JS.idx(r, 3)))
		ctx.fillRect((JS.un(JS.idx(r, 0)) + x0) * px, (JS.un(JS.idx(r, 1)) + y0) * px, JS.un(JS.idx(r, 2)) * px, px)
	ctx.globalAlpha = 1
	JS.requestAnimationFrame(func(): return _drawFound(runs, band, hex, start))
