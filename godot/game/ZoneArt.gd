# ZoneArt — generated from js/rendering/zoneArt.js by tools/js2gd.js
extends Node

var ZONE_LOOK = null

func _boot():
	# ===== zoneArt.js =====
	# ─── ZONE ART — the look of each zone, shared by its map (zoneLand.js) and its arena (battleArena.js) ──
	# 
	# Everything here is painted in "cells": the canvas is scaled first, so one cell is a square of
	# 2 to 4 screen pixels. Scenes are painted once and kept. Only what moves is drawn every frame.
	# Colours come in threes, [lit, middle, dark], with the light falling from the upper left.
	ZONE_LOOK = {
		"Fire": {
			"sky": ["#14060f", "#4a1018", "#b03a18"],
			"far": ["#5a2024", "#3c141c", "#260c14"],
			"ground": ["#64302a", "#4a2420", "#331719"],
			"cliff": ["#7c3c2a", "#40201c", "#241012"],
			"road": ["#a08a7c", "#6c5852", "#2a1a1a"],
			"liquid": ["#ffd458", "#f4761e", "#a83010"],
			"shore": "#241012",
			"rock": ["#86685e", "#503c3a", "#2a1c1e"],
			"leaf": ["#ff9a3c", "#c84a1c", "#5c1c14"],
			"wood": ["#4c302c", "#2c1a1c", "#180c10"],
			"accent": "#ff7a30",
			"stone": ["#8c7068", "#5e4844", "#34262a"],
			"trees": ["dead", "dead", "spike"],
			"cover": "ember",
		},
		"Water": {
			"sky": ["#061230", "#123c68", "#3c88a0"],
			"far": ["#2c6c88", "#1c4c6c", "#143a58"],
			"ground": ["#ecd49c", "#d0b078", "#a48458"],
			"cliff": ["#b08c60", "#7c6044", "#4c3c34"],
			"road": ["#c89a64", "#946a40", "#4c3424"],
			"liquid": ["#a4e4ec", "#2c7c9c", "#1a5478"],
			"shore": "#6cc0cc",
			"rock": ["#8ca0a8", "#586c78", "#34444e"],
			"leaf": ["#7cc85c", "#3c8c44", "#1e5834"],
			"wood": ["#a87c4c", "#7c5834", "#4c3422"],
			"accent": "#58d4f4",
			"stone": ["#a8bcc0", "#748c94", "#445860"],
			"trees": ["palm", "palm", "rock"],
			"cover": "shell",
			"isles": true,
		},
		"Ice": {
			"sky": ["#081030", "#1c3868", "#6c9cc4"],
			"far": ["#a8c8e4", "#7ca4cc", "#5880b0"],
			"ground": ["#e8f2fa", "#c4daec", "#98b8d8"],
			"cliff": ["#a8cce8", "#6c98c4", "#44709c"],
			"road": ["#a8b4c8", "#74849c", "#46546c"],
			"liquid": ["#f0fcff", "#84c8e8", "#4c94c4"],
			"shore": "#f4faff",
			"rock": ["#b4c8dc", "#7890ac", "#4c6480"],
			"leaf": ["#eef6fc", "#3e7078", "#1e4454"],
			"wood": ["#7c6050", "#543e38", "#342628"],
			"accent": "#7ce8ff",
			"stone": ["#cce0f0", "#8cacc8", "#587898"],
			"trees": ["snowpine", "snowpine", "spike"],
			"cover": "snow",
		},
		"Lightning": {
			"sky": ["#0a0a20", "#221e4c", "#5c4c90"],
			"far": ["#3a3668", "#28254e", "#1a1836"],
			"ground": ["#504e7a", "#3c3a62", "#282648"],
			"cliff": ["#5e5a8c", "#343058", "#1e1c38"],
			"road": ["#a09cb8", "#6c6888", "#2a283e"],
			"liquid": ["#f0f4ff", "#809cf4", "#4050a4"],
			"shore": "#282648",
			"rock": ["#8c88ac", "#58547c", "#302e4a"],
			"leaf": ["#fff08c", "#e8c030", "#8c6c24"],
			"wood": ["#4c4668", "#302c48", "#1a182c"],
			"accent": "#ffe050",
			"stone": ["#9490b4", "#645f88", "#383552"],
			"trees": ["dead", "rod", "crystal"],
			"cover": "spark",
			"crystal": ["#f0f4ff", "#809cf4", "#4050a4"],
		},
		"Earth": {
			"sky": ["#140c20", "#4c2c30", "#b87c4c"],
			"far": ["#a0643e", "#744630", "#4e2e26"],
			"ground": ["#bc8a54", "#9c6e42", "#74502f"],
			"cliff": ["#c8844c", "#8c5432", "#543020"],
			"road": ["#e4c898", "#b89868", "#6c5034"],
			"liquid": ["#a8dcc8", "#4c9490", "#2c5c64"],
			"shore": "#6c8848",
			"rock": ["#c49468", "#8c6242", "#54382a"],
			"leaf": ["#8cac50", "#5c7c3c", "#36502c"],
			"wood": ["#7c5434", "#543824", "#342218"],
			"accent": "#ffc060",
			"stone": ["#d0a878", "#987250", "#5c4232"],
			"trees": ["cactus", "mesa", "rock"],
			"cover": "dry",
		},
		"Nature": {
			"sky": ["#081028", "#143a50", "#3c7c78"],
			"far": ["#2c645c", "#1e4c48", "#143638"],
			"ground": ["#609848", "#467c38", "#30602e"],
			"cliff": ["#8c7850", "#5c4c34", "#362c20"],
			"road": ["#c4aa7c", "#98805a", "#54422e"],
			"liquid": ["#b8ecf0", "#3c98b8", "#1e5c88"],
			"shore": "#8ca058",
			"rock": ["#98a494", "#647066", "#3a443e"],
			"leaf": ["#84c454", "#3e8a3a", "#1e5630"],
			"wood": ["#7c5a38", "#543a26", "#342418"],
			"accent": "#a4f06c",
			"stone": ["#a8ac98", "#747c6c", "#444c42"],
			"trees": ["oak", "oak", "pine"],
			"cover": "flower",
		},
		"Plasma": {
			"sky": ["#0a0420", "#34104c", "#8c2c8c"],
			"far": ["#642c80", "#461c60", "#2c1044"],
			"ground": ["#62387c", "#4a2864", "#301848"],
			"cliff": ["#7c4494", "#46205c", "#280f3a"],
			"road": ["#b498c8", "#7c6094", "#34223f"],
			"liquid": ["#ffdcff", "#e458dc", "#80289c"],
			"shore": "#301848",
			"rock": ["#94709c", "#604470", "#382644"],
			"leaf": ["#ffc0ff", "#bc54e4", "#602894"],
			"wood": ["#5c3c6c", "#3c2448", "#22122c"],
			"accent": "#ff80f0",
			"stone": ["#a084b4", "#6c5080", "#3c2a4c"],
			"trees": ["crystal", "crystal", "spike"],
			"cover": "spark",
		},
		"Air": {
			"sky": ["#0e1838", "#2c4c80", "#88a8d0"],
			"far": ["#7c9cc4", "#5c7cac", "#446494"],
			"ground": ["#a4cc84", "#78a868", "#508060"],
			"cliff": ["#aca8b8", "#787490", "#4c4a64"],
			"road": ["#dcc498", "#a88c64", "#5c4a3c"],
			"liquid": ["#eef4fc", "#a4bcdc", "#7898c4"],
			"shore": "#c4d8f0",
			"rock": ["#c0c0cc", "#8888a0", "#565670"],
			"leaf": ["#d8f0b0", "#7cb878", "#4c8464"],
			"wood": ["#a08060", "#705644", "#44362e"],
			"accent": "#c8f4ff",
			"stone": ["#dce4ec", "#a4b0c4", "#6c7890"],
			"trees": ["oak", "pine", "rock"],
			"cover": "flower",
			"isles": true,
		},
	}

func zoneLook(el = null):
	return JS.or_(JS.idx(ZONE_LOOK, el), ZONE_LOOK.get("Earth"))

# ── Cells ─────────────────────────────────────────────────────────────────────
func zaR(g = null, col = null, x = null, y = null, w = null, h = null):
	g.fillStyle = col
	g.fillRect(JS.round(x), JS.round(y), JS.round(w), JS.round(h))

func zaMix(a = null, b = null, k = null):
	return "#" + JS.join(JS.arr(CutsceneKit.csMix(CutsceneKit.csHex(a), CutsceneKit.csHex(b), k)).map(func(v = null): return StaffArt._saHex(v)), "")

# A lump, lit from the upper left: a rock, a bush, the crown of a tree
func zaLump(g = null, x = null, y = null, rx = null, ry = null, cols = null, seed_ = null):
	for tone in range(3):
		var k = [1, 0.8, 0.46][tone]
		var ox = ((-rx) * 0.16) * tone
		var oy = ((-ry) * 0.2) * tone
		g.fillStyle = JS.idx(cols, 2 - tone)
		var h = max(1, JS.round(ry * k))
		var dy = -h
		while dy < h:
			var at = (dy + 0.5) / float(h)
			var half = (sqrt(1 - (at * at)) * rx) * k
			var rough = (CutsceneKit.csHash((seed_ + (dy * 3.7)) + (tone * 19)) - 0.5) * min(3, rx * 0.35)
			var from = JS.round(((x + ox) - half) - rough)
			var to = JS.round(((x + ox) + half) + (rough * 0.6))
			if to > from:
				g.fillRect(from, JS.round((y + oy) + dy), to - from, 1)
			dy += 1

# A flat patch on the ground
func zaPatch(g = null, x = null, y = null, rx = null, ry = null, col = null, seed_ = null):
	g.fillStyle = col
	var dy = -ry
	while dy < ry:
		var at = (dy + 0.5) / float(ry)
		var half = sqrt(max(0, 1 - (at * at))) * rx
		var l = JS.round((x - half) - ((sin((dy * 1.3) + seed_) * rx) * 0.1))
		var r = JS.round((x + half) + ((sin((dy * 0.9) + (seed_ * 2)) * rx) * 0.1))
		if r > l:
			g.fillRect(l, JS.round(y + dy), r - l, 1)
		dy += 1

func zaShade(g = null, x = null, y = null, rx = null):
	zaPatch(g, x, y, rx, max(1, JS.round(rx * 0.3)), "rgba(8,4,16,0.34)", x)

# ── Things that stand on the ground. x, y is the middle of the foot, s is the size (1 = a tree on the map) ──
func _zaOak(g = null, x = null, y = null, s = null, look = null, seed_ = null):
	var h = JS.round(9 * s)
	var w = max(2, JS.round(2.4 * s))
	var r = 7 * s
	zaShade(g, x + (2 * s), y, 7 * s)
	zaR(g, JS.idx(look.get("wood"), 1), x - (w / 2.0), y - h, w, h)
	zaR(g, JS.idx(look.get("wood"), 0), x - (w / 2.0), y - h, max(1, w / 3.0), h)
	zaLump(g, x + (3.6 * s), (y - h) - (1 * s), r * 0.7, r * 0.6, look.get("leaf"), seed_ + 1)
	zaLump(g, x - (3.4 * s), (y - h) - (2 * s), r * 0.74, r * 0.62, look.get("leaf"), seed_ + 2)
	zaLump(g, x, (y - h) - (5.4 * s), r * 0.86, r * 0.74, look.get("leaf"), seed_ + 3)

func _zaPine(g = null, x = null, y = null, s = null, look = null, seed_ = null, snow = null):
	var steps = 4
	var th = max(2, JS.round(3 * s))
	zaShade(g, x + (2 * s), y, 6 * s)
	zaR(g, JS.idx(look.get("wood"), 1), x - s, y - th, max(2, 2 * s), th)
	for i in range(ceili(steps)):
		var wide = (7 - (i * 1.45)) * s
		var high = JS.round(6.4 * s)
		var base = JS.round((y - th) - ((i * 4.2) * s))
		for r in range(ceili(high)):
			var half = max(0.5, (wide * (1 - (r / float(high)))) + (0.6 if (JS.mod(r, 3)) == 0 else 0))
			var l = JS.round(x - half)
			var w = max(1, JS.round(half * 2))
			zaR(g, JS.idx(look.get("leaf"), 2), l, base - r, w, 1)
			zaR(g, JS.idx(look.get("leaf"), 1), l, base - r, max(1, JS.round(w * 0.62)), 1)
			if (JS.t(snow) and r >= (high * 0.45)):
				zaR(g, JS.idx(look.get("leaf"), 0), l, base - r, max(1, JS.round(w * 0.7)), 1)
			elif ((not JS.t(snow) and r > 0) and (JS.mod(r, 2)) == 0):
				zaR(g, JS.idx(look.get("leaf"), 0), l + 1, base - r, max(1, JS.round(w * 0.16)), 1)

func _zaPalm(g = null, x = null, y = null, s = null, look = null, seed_ = null):
	var h = JS.round(15 * s)
	var lean = ((CutsceneKit.csHash(seed_) - 0.5) * 8) * s
	zaShade(g, x + (2 * s), y, 6 * s)
	for i in range(ceili(h)):
		var k = i / float(h)
		var px = x + ((lean * k) * k)
		zaR(g, (JS.idx(look.get("wood"), 2) if (JS.mod(i, 3)) == 0 else JS.idx(look.get("wood"), 1)), px - (s * 0.8), y - i, max(2, 1.8 * s), 1)
		zaR(g, JS.idx(look.get("wood"), 0), px - (s * 0.8), y - i, 1, 1)
	var tx = x + lean
	var ty = y - h
	for f in range(7):
		var a = PI * (0.02 + (f * 0.16))
		var len_ = 9 * s
		for i in range(ceili(len_)):
			var k = i / float(len_)
			var px = tx - (cos(a) * i)
			var py = (ty - ((sin(a) * i) * 0.62)) + (((k * k) * 7) * s)
			zaR(g, JS.idx(look.get("leaf"), (0 if (JS.mod(f, 3)) == 0 else 1)), px, py, max(1, s), max(1, (1.8 - k) * s))
			if (JS.mod(i, 2)) == 0:
				zaR(g, JS.idx(look.get("leaf"), 2), px, py + s, max(1, s), max(1, 1.4 * s))
	zaR(g, JS.idx(look.get("wood"), 2), tx - s, ty, max(2, 2 * s), max(1, 1.5 * s))

# A bare tree. The tips glow in the zone's colour.
func _zaDead(g = null, x = null, y = null, s = null, look = null, seed_ = null):
	var h = JS.round(15 * s)
	var w = max(2, JS.round(2.2 * s))
	zaShade(g, x + (2 * s), y, 5 * s)
	for i in range(ceili(h)):
		var tw = max(1, JS.round(w * (1 - ((i / float(h)) * 0.6))))
		zaR(g, JS.idx(look.get("wood"), 1), (x - (tw / 2.0)) + ((sin((i * 0.4) + seed_) * s) * 0.6), y - i, tw, 1)
		zaR(g, JS.idx(look.get("wood"), 0), (x - (tw / 2.0)) + ((sin((i * 0.4) + seed_) * s) * 0.6), y - i, 1, 1)
	for b in range(5):
		var from = h * (0.42 + (b * 0.13))
		var side = (1 if JS.t(JS.mod(b, 2)) else -1)
		var len_ = (6.5 - (b * 0.8)) * s
		for i in range(ceili(len_)):
			zaR(g, JS.idx(look.get("wood"), 1), x + (side * i), (y - from) - (i * 0.75), max(1, s), max(1, s))
		if CutsceneKit.csHash(seed_ + b) > 0.4:
			zaR(g, JS.idx(look.get("leaf"), JS.mod(b, 2)), x + (side * len_), ((y - from) - (len_ * 0.75)) - s, max(1, s), max(1, s))

# A sharp stone, ice or crystal point
func _zaPoint(g = null, x = null, y = null, w = null, h = null, lean = null, cols = null):
	for r in range(ceili(h)):
		var k = r / float(h)
		var half = max(0.5, w * (1 - k))
		var cx = x + (lean * k)
		var l = JS.round(cx - half)
		var wide = max(1, JS.round(half * 2))
		zaR(g, JS.idx(cols, 1), l, y - r, wide, 1)
		zaR(g, JS.idx(cols, 0), l, y - r, max(1, JS.round(wide * 0.34)), 1)
		if wide > 2:
			zaR(g, JS.idx(cols, 2), (l + wide) - max(1, JS.round(wide * 0.3)), y - r, max(1, JS.round(wide * 0.3)), 1)

func _zaSpikes(g = null, x = null, y = null, s = null, cols = null, seed_ = null):
	zaShade(g, x + s, y, 7 * s)
	_zaPoint(g, x - (4 * s), y, 2.2 * s, (6 + (CutsceneKit.csHash(seed_) * 5)) * s, (-3) * s, cols)
	_zaPoint(g, x + (4 * s), y, 2 * s, (5 + (CutsceneKit.csHash(seed_ + 1) * 5)) * s, 3 * s, cols)
	_zaPoint(g, x, y + s, 2.8 * s, (12 + (CutsceneKit.csHash(seed_ + 2) * 6)) * s, ((CutsceneKit.csHash(seed_ + 3) - 0.5) * 3) * s, cols)

func _zaRock(g = null, x = null, y = null, s = null, look = null, seed_ = null):
	zaShade(g, x + s, y, 7 * s)
	zaLump(g, x, y - (2.6 * s), 6 * s, 3.6 * s, look.get("rock"), seed_)
	if CutsceneKit.csHash(seed_ + 5) > 0.45:
		zaLump(g, x + (5 * s), y - (1.2 * s), 3 * s, 2 * s, look.get("rock"), seed_ + 3)

# A tall flat-topped rock, in layers
func _zaMesa(g = null, x = null, y = null, s = null, look = null, seed_ = null):
	var h = JS.round((11 + (CutsceneKit.csHash(seed_) * 7)) * s)
	var w = (6 + (CutsceneKit.csHash(seed_ + 1) * 3)) * s
	zaShade(g, x + (3 * s), y, w * 1.4)
	for r in range(ceili(h)):
		var k = r / float(h)
		var half = (w * ((1.25 - (k * 0.5)) + (0.08 if (JS.mod(r, 5)) == 0 else 0))) + (s if k > 0.86 else 0)
		var l = JS.round(x - half)
		var wide = JS.round(half * 2)
		zaR(g, (JS.idx(look.get("cliff"), 2) if (JS.mod(r, 5)) == 0 else JS.idx(look.get("cliff"), 1)), l, y - r, wide, 1)
		zaR(g, JS.idx(look.get("cliff"), 0), l, y - r, max(1, JS.round(wide * 0.3)), 1)
		zaR(g, JS.idx(look.get("cliff"), 2), l + JS.round(wide * 0.78), y - r, max(1, JS.round(wide * 0.22)), 1)
	zaR(g, JS.idx(look.get("ground"), 0), x - (w * 0.88), y - h, w * 1.76, max(1, s))

func _zaCactus(g = null, x = null, y = null, s = null, look = null):
	var h = JS.round(11 * s)
	var w = max(2, JS.round(2.6 * s))
	zaShade(g, x + s, y, 4 * s)
	var _fn1 = func(px = null, base = null, tall = null, wide = null):
		zaR(g, JS.idx(look.get("leaf"), 1), px, base - tall, wide, tall)
		zaR(g, JS.idx(look.get("leaf"), 0), px, base - tall, max(1, wide / 3.0), tall)
		zaR(g, JS.idx(look.get("leaf"), 2), (px + wide) - 1, (base - tall) + 1, 1, tall - 1)
	var post = _fn1
	post.call(x - (w / 2.0), y, h, w)
	zaR(g, JS.idx(look.get("leaf"), 1), x - (4 * s), y - (5 * s), 4 * s, max(1, 1.6 * s))
	post.call(x - (4.6 * s), y - (4 * s), 4.6 * s, max(1, 1.8 * s))
	zaR(g, JS.idx(look.get("leaf"), 1), x, y - (6.5 * s), 4 * s, max(1, 1.6 * s))
	post.call(x + (3 * s), y - (5.4 * s), 4 * s, max(1, 1.8 * s))

# An iron mast that catches lightning
func _zaRod(g = null, x = null, y = null, s = null, look = null):
	var h = JS.round(20 * s)
	var u = max(1, JS.round(s))
	zaShade(g, x + s, y, 5 * s)
	zaR(g, JS.idx(look.get("stone"), 2), x - (3 * s), y - (2 * s), 6 * s, 2 * s)
	zaR(g, JS.idx(look.get("stone"), 1), x - (2 * s), y - (4 * s), 4 * s, 2 * s)
	zaR(g, JS.idx(look.get("stone"), 2), x - u, y - h, u * 2, h - (3 * s))
	zaR(g, JS.idx(look.get("stone"), 0), x - u, y - h, u, h - (3 * s))
	for i in range(3):
		var w = (4 - i) * s
		zaR(g, "#b87c3c", x - w, y - ((9 + (i * 3.4)) * s), w * 2, u)
		zaR(g, "#f0b860", x - w, y - ((9 + (i * 3.4)) * s), w * 0.6, u)
	zaR(g, look.get("accent"), x - (1.6 * s), (y - h) - (2.4 * s), 3.2 * s, 3 * s)
	zaR(g, "#fffce0", x - (0.8 * s), (y - h) - (1.8 * s), max(1, 1.4 * s), max(1, 1.4 * s))

func zaProp(g = null, kind = null, x = null, y = null, s = null, look = null, seed_ = null):
	match kind:
		"oak":
			_zaOak(g, x, y, s, look, seed_)
		"pine":
			_zaPine(g, x, y, s, look, seed_, false)
		"snowpine":
			_zaPine(g, x, y, s, look, seed_, true)
		"palm":
			_zaPalm(g, x, y, s, look, seed_)
		"dead":
			_zaDead(g, x, y, s, look, seed_)
		"crystal":
			_zaSpikes(g, x, y, s, JS.or_(look.get("crystal"), look.get("leaf")), seed_)
		"spike":
			_zaSpikes(g, x, y, s, look.get("cliff"), seed_)
		"mesa":
			_zaMesa(g, x, y, s, look, seed_)
		"cactus":
			_zaCactus(g, x, y, s, look)
		"rod":
			_zaRod(g, x, y, s, look)
		_:
			_zaRock(g, x, y, s, look, seed_)

# The small things between them: grass, flowers, cracks, shells
func zaCover(g = null, x = null, y = null, s = null, look = null, seed_ = null):
	var u = max(1, JS.round(s))
	var pick = CutsceneKit.csHash(seed_)
	var _fn2 = func(col = null, tip = null):
		zaR(g, col, x - (2 * u), y - u, u, u * 2)
		zaR(g, col, x, y - (2 * u), u, u * 3)
		zaR(g, col, x + (2 * u), y - u, u, u * 2)
		zaR(g, tip, x, y - (2 * u), u, u)
	var tuft = _fn2
	match look.get("cover"):
		"flower":
			tuft.call(JS.idx(look.get("ground"), 2), JS.idx(look.get("ground"), 0))
			if pick > 0.5:
				var col = JS.idx(["#ffd860", "#ffa8c8", "#f4f0ff", "#c4a0ff"], JS.mod(floori(pick * 40), 4))
				zaR(g, col, x + (3 * u), y - (2 * u), 3 * u, u)
				zaR(g, col, x + (4 * u), y - (3 * u), u, 3 * u)
				zaR(g, "#fff4c0", x + (4 * u), y - (2 * u), u, u)
		"ember", "spark":
			zaR(g, JS.idx(look.get("ground"), 2), x - (3 * u), y, 4 * u, u)
			zaR(g, JS.idx(look.get("ground"), 2), x, y + u, 4 * u, u)
			if pick > 0.55:
				zaR(g, (JS.idx(look.get("liquid"), 1) if JS.eq(look.get("cover"), "ember") else look.get("accent")), x - u, y, 2 * u, u)
				zaR(g, JS.idx(look.get("liquid"), 0), x, y, u, u)
		"snow":
			zaR(g, JS.idx(look.get("ground"), 2), x - (3 * u), y + u, 7 * u, u)
			zaR(g, "#ffffff", x - (2 * u), y, 5 * u, u)
		"shell":
			if pick > 0.6:
				zaR(g, "#fff0e0", x, y, 2 * u, u)
				zaR(g, "#f0a890", x, y + u, 2 * u, u)
			else:
				zaR(g, JS.idx(look.get("ground"), 2), x - (2 * u), y, 4 * u, u)
		_:
			tuft.call((JS.idx(look.get("leaf"), 1) if pick > 0.5 else JS.idx(look.get("ground"), 2)), JS.idx(look.get("ground"), 0))

# ── Built things ──────────────────────────────────────────────────────────────
func zaBricks(g = null, x = null, y = null, w = null, h = null, cols = null, seed_ = null):
	zaR(g, JS.idx(cols, 1), x, y, w, h)
	for r in range(0, ceili(h), 3):
		zaR(g, JS.idx(cols, 2), x, (y + r) + 2, w, 1)
		var c = (3 if JS.t(JS.mod(r / 3.0, 2)) else 0)
		while c < w:
			zaR(g, JS.idx(cols, 2), x + c, y + r, 1, 2)
			if CutsceneKit.csHash((seed_ + (r * 7)) + c) > 0.62:
				zaR(g, JS.idx(cols, 0), (x + c) + 1, y + r, min(4, (w - c) - 1), 1)
			c += 6

func zaBanner(g = null, x = null, y = null, w = null, h = null, col = null):
	zaR(g, "#2a1a14", x - 1, y - 1, w + 2, 1)
	zaR(g, col, x, y, w, h - 2)
	zaR(g, "rgba(0,0,0,0.28)", (x + w) - max(1, w / 4.0), y, max(1, w / 4.0), h - 2)
	zaR(g, col, x, (y + h) - 2, w / 3.0, 2)
	zaR(g, col, (x + w) - (w / 3.0), (y + h) - 2, w / 3.0, 2)
	zaR(g, "#fff0c0", (x + (w / 2.0)) - 1, y + (h * 0.3), 2, 2)

# A stone bowl on a post. The flame is drawn over it every frame by zaFlame.
func zaBrazier(g = null, x = null, y = null, s = null, look = null):
	zaShade(g, x + s, y, 4 * s)
	zaR(g, JS.idx(look.get("stone"), 2), x - s, y - (8 * s), 2 * s, 8 * s)
	zaR(g, JS.idx(look.get("stone"), 1), x - s, y - (8 * s), s, 8 * s)
	zaR(g, JS.idx(look.get("stone"), 1), x - (2.4 * s), y - s, 4.8 * s, s)
	zaR(g, JS.idx(look.get("stone"), 2), x - (3 * s), y - (10 * s), 6 * s, 2.4 * s)
	zaR(g, JS.idx(look.get("stone"), 0), x - (3 * s), y - (10 * s), 6 * s, max(1, s * 0.7))

func zaFlame(g = null, x = null, y = null, s = null, t = null, seed_ = null):
	var beat = (sin((t * 9) + (seed_ * 5)) * 0.5) + (sin((t * 15) + (seed_ * 3)) * 0.3)
	var h = (6 + (beat * 1.6)) * s
	for f in JS.iter([["#e0501c", 2.6, 1], ["#ff9a30", 1.8, 0.74], ["#ffe890", 0.9, 0.44]]):
		var r = 0
		while r < (h * JS.un(JS.idx(f, 2))):
			var half = (JS.un(JS.idx(f, 1)) * s) * (1 - (r / float((h * JS.un(JS.idx(f, 2))))))
			var sway = (sin(((t * 7) + seed_) + (r * 0.5)) * r) * 0.12
			zaR(g, JS.idx(f, 0), (x - half) + sway, y - r, max(1, half * 2), max(1, s))
			r += max(1, s * 0.8)

# The leader's hall: a gate between towers, in the zone's stone, with the leader's colours.
# Its foot is at x, y. It is 74 cells wide at s = 1.
func zaHall(g = null, x = null, y = null, s = null, look = null, color = null, seed_ = null):
	var n = func(v = null): return JS.round(v * s)
	var wall = look.get("stone")
	var roof = [color, zaMix(color, "#140a18", 0.36), zaMix(color, "#140a18", 0.64)]
	zaPatch(g, x, y, n.call(44), n.call(6), "rgba(8,4,16,0.4)", 3)
	var _fn3 = func(tx = null, w = null, h = null):
		zaBricks(g, tx - n.call(w / 2.0), y - n.call(h), n.call(w), n.call(h), wall, seed_ + tx)
		zaR(g, JS.idx(wall, 0), tx - n.call(w / 2.0), y - n.call(h), max(1, n.call(1.4)), n.call(h))
		zaR(g, JS.idx(wall, 2), (tx + n.call(w / 2.0)) - n.call(2), y - n.call(h), n.call(2), n.call(h))
		zaR(g, JS.idx(wall, 0), (tx - n.call(w / 2.0)) - 1, y - n.call(h), n.call(w) + 2, max(1, n.call(1.6)))
		var rh = n.call(w * 1.25)
		for r in range(ceili(rh)):
			var half = (n.call(w / 2.0) + 2) * (1 - (r / float(rh)))
			var yy = ((y - n.call(h)) - 1) - r
			zaR(g, JS.idx(roof, 1), tx - half, yy, half * 2, 1)
			zaR(g, JS.idx(roof, 0), tx - half, yy, half * 0.6, 1)
			zaR(g, JS.idx(roof, 2), tx + (half * 0.45), yy, half * 0.55, 1)
		zaR(g, "#ffe09a", tx - 1, ((y - n.call(h)) - rh) - 3, 2, 3)
		for k in JS.iter([0.34, 0.66]):
			if (h * k) > 12:
				zaR(g, "#1c1018", (tx - n.call(1.5)) - 1, (y - n.call(h * k)) - 1, n.call(3) + 2, n.call(5) + 1)
				zaR(g, "#ffce68", tx - n.call(1.5), y - n.call(h * k), n.call(3), n.call(5))
	var tower = _fn3
	tower.call(x - n.call(20), 13, 38)
	tower.call(x + n.call(20), 13, 38)
	# The gate wall
	zaBricks(g, x - n.call(15), y - n.call(30), n.call(30), n.call(30), wall, seed_)
	for c in range(-15, 15, 5):
		zaR(g, JS.idx(wall, 0), x + n.call(c), y - n.call(33), n.call(3), n.call(3))
	var _fn4 = func(w = null, h = null, col = null):
		var r = 0
		while r < n.call(h):
			var k = max(0, (r - (n.call(h) * 0.55)) / float((n.call(h) * 0.45)))
			var half = n.call(w / 2.0) * sqrt(1 - (k * k))
			zaR(g, col, x - half, y - r, half * 2, 1)
			r += 1
	var arch = _fn4
	arch.call(22, 25, JS.idx(wall, 0))
	arch.call(19, 23, "#160c18")
	arch.call(15, 20, zaMix(color, "#160c18", 0.55))
	zaBanner(g, x - n.call(29), y - n.call(27), n.call(5), n.call(14), JS.idx(roof, 0))
	zaBanner(g, x + n.call(24), y - n.call(27), n.call(5), n.call(14), JS.idx(roof, 0))
	# The outer walls run off to the sides, lower and lower
	for side in JS.iter([-1, 1]):
		for i in range(3):
			var w = n.call(9)
			var wx = ((x - n.call(27)) - (w * (i + 1)) if side < 0 else (x + n.call(27)) + (w * i))
			var h = n.call(15 - (i * 4))
			zaBricks(g, wx, y - h, w, h, wall, (seed_ + (i * 11)) + side)
			zaR(g, JS.idx(wall, 0), wx, (y - h) - n.call(2), n.call(4), n.call(2))

# ── The sky and what stands on the horizon ────────────────────────────────────
func zaSky(g = null, W = null, hz = null, look = null, seed_ = null):
	var bands = max(6, JS.round(hz / 5.0))
	var sky = look.get("sky")
	for i in range(ceili(bands)):
		var k = i / float((bands - 1))
		var col = (zaMix(JS.idx(sky, 0), JS.idx(sky, 1), k / 0.55) if k < 0.55 else zaMix(JS.idx(sky, 1), JS.idx(sky, 2), (k - 0.55) / 0.45))
		var y = JS.round((hz * i) / float(bands))
		var end = JS.round((hz * (i + 1)) / float(bands))
		zaR(g, col, 0, y, W, (end - y) + 1)
		if JS.t(i):
			var x = JS.mod(i, 2)
			while x < W:
				zaR(g, col, x, y - 1, 1, 1)
				x += 2
	for i in range(ceili((W * hz) / 260.0)):
		var y = (CutsceneKit.csHash(seed_ + (i * 2.3)) * hz) * 0.62
		var big = CutsceneKit.csHash(i + 40) > 0.93
		zaR(g, ("#fff0d0" if CutsceneKit.csHash(i + 80) > 0.6 else "#a8b4e0"), CutsceneKit.csHash(seed_ + (i * 5.1)) * W, y, (2 if big else 1), (2 if big else 1))

func zaMoon(g = null, x = null, y = null, r = null, look = null):
	var col = zaMix("#f4f0e0", JS.idx(look.get("sky"), 2), 0.16)
	var low = zaMix("#c0bcc8", JS.idx(look.get("sky"), 2), 0.3)
	zaPatch(g, x, y, r + 5, r + 5, "rgba(255,250,230,0.05)", 0)
	zaPatch(g, x, y, r + 2, r + 2, "rgba(255,250,230,0.09)", 0)
	var dy = -r
	while dy < r:
		var half = sqrt((r * r) - ((dy + 0.5) * (dy + 0.5)))
		zaR(g, low, x - half, y + dy, half * 2, 1)
		zaR(g, col, x - half, y + dy, half * 1.5, 1)
		dy += 1
	for c in JS.iter([[-0.4, -0.3, 0.2], [0.1, 0.25, 0.24], [-0.3, 0.45, 0.13], [0.25, -0.4, 0.12]]):
		zaR(g, low, x + (JS.un(JS.idx(c, 0)) * r), y + (JS.un(JS.idx(c, 1)) * r), max(1, (JS.un(JS.idx(c, 2)) * r) * 2), max(1, (JS.un(JS.idx(c, 2)) * r) * 1.5))

func zaCloud(g = null, x = null, y = null, w = null, cols = null, seed_ = null):
	var n = 4 + JS.round(w / 16.0)
	for i in range(ceili(n)):
		var k = (i + 0.5) / float(n)
		var r = (w * (0.09 + (CutsceneKit.csHash(seed_ + i) * 0.09))) * (1.35 - (abs(k - 0.5) * 1.4))
		zaLump(g, x + ((k - 0.5) * w), y - (r * 0.4), r * 1.5, max(2, r * 0.7), cols, seed_ + (i * 3))

# One range of hills or peaks across the picture. sharp: 1 = mountains, 0 = hills.
func zaRange(g = null, W = null, hz = null, high = null, wide = null, col = null, lit = null, sharp = null, seed_ = null, cap = null):
	for x in range(ceili(W)):
		var at = (x / float(wide)) + seed_
		var i = floori(at)
		var k = at - i
		var a = 0.35 + (CutsceneKit.csHash(i) * 0.65)
		var b = 0.35 + (CutsceneKit.csHash(i + 1) * 0.65)
		var soft = (k * k) * (3 - (2 * k))
		var peak = abs(k - 0.5) * 2
		var top = ((high * ((a if k < 0.5 else b) * (0.3 + (0.7 * peak)) if JS.t(sharp) else a + ((b - a) * soft))) + (sin(x * 0.7) * 0.6)) + (sin((x * 0.23) + seed_) * 0.8)
		var y = JS.round(hz - top)
		var rising = (k >= 0.5 if JS.t(sharp) else b > a)
		zaR(g, col, x, y, 1, (hz - y) + 2)
		zaR(g, lit, x, y, 1, (max(1, JS.round(top * 0.16)) if rising else 1))
		if (JS.t(cap) and top > (high * 0.5)):
			zaR(g, cap, x, y, 1, max(1, JS.round((top - (high * 0.5)) * (0.7 if rising else 0.45))))

# The one big thing on each zone's horizon. at: where, from 0 to 1. s: 1 = about 60 cells wide.
func zaLandmark(g = null, el = null, W = null, hz = null, at = null, s = null, look = null, seed_ = null):
	var x = JS.round(W * at)
	var n = func(v = null): return JS.round(v * s)
	match el:
		"Fire":
			# a volcano, running over
			var h = n.call(40)
			var top = n.call(9)
			var foot = n.call(52)
			for r in range(ceili(h)):
				var k = r / float(h)
				var half = top + ((foot - top) * pow(1 - k, 1.7))
				var y = hz - r
				zaR(g, JS.idx(look.get("far"), 2), x - half, y, half * 2, 1)
				zaR(g, JS.idx(look.get("far"), 1), x - half, y, half * 1.1, 1)
				zaR(g, JS.idx(look.get("far"), 0), x - half, y, half * 0.36, 1)
			var _arr5 = JS.iter([[-0.34, 1], [0.1, 0.72], [0.5, 0.9]])
			for i in range(len(_arr5)):
				var run = _arr5[i]
				var r = 0
				while r < (h * JS.un(JS.idx(run, 1))):
					var spread = 1 + (r * 0.05)
					var lx = ((x + (JS.un(JS.idx(run, 0)) * top)) + ((JS.un(JS.idx(run, 0)) * r) * 0.7)) + ((sin((r * 0.45) + (i * 2)) * s) * 1.5)
					zaR(g, JS.idx(look.get("liquid"), 2), lx - 1, (hz - h) + r, spread + 2, 1)
					zaR(g, JS.idx(look.get("liquid"), (0 if (JS.mod(r, 5)) < 2 else 1)), lx, (hz - h) + r, spread, 1)
					r += 1
			zaR(g, JS.idx(look.get("liquid"), 1), x - top, (hz - h) - 1, top * 2, n.call(2))
			zaR(g, JS.idx(look.get("liquid"), 0), x - (top * 0.6), (hz - h) - 1, top * 1.2, 1)
			for i in range(6):
				zaLump(g, x + n.call(2 + ((i * i) * 1.3)), (hz - h) - n.call(5 + (i * 4.4)), n.call(4 + (i * 1.7)), n.call(3 + i), ["#7c3830", "#4c2028", "#30141e"], seed_ + i)
		"Nature":
			# a tree older than the forest
			var h = n.call(34)
			var wood = [JS.idx(look.get("far"), 0), JS.idx(look.get("far"), 1), JS.idx(look.get("far"), 2)]
			for r in range(ceili(h)):
				var half = n.call(3.4) + (pow(1 - (r / float(h)), 4) * n.call(9))
				zaR(g, JS.idx(wood, 2), x - half, hz - r, half * 2, 1)
				zaR(g, JS.idx(wood, 1), x - half, hz - r, half * 0.9, 1)
			var crown = ["#5ca070", "#34745c", "#1e4e48"]
			var _arr6 = JS.iter([[-17, 27, 12], [17, 28, 12], [-8, 34, 13], [9, 36, 13], [0, 43, 12]])
			for i in range(len(_arr6)):
				var c = _arr6[i]
				zaLump(g, x + n.call(JS.idx(c, 0)), hz - n.call(JS.idx(c, 1)), n.call(JS.idx(c, 2)) * 1.2, n.call(JS.idx(c, 2)) * 0.7, crown, seed_ + (i * 4))
			for i in range(14):
				zaR(g, "#f8f0a0", x + n.call((CutsceneKit.csHash(i + 3) - 0.5) * 46), hz - n.call(22 + (CutsceneKit.csHash(i + 9) * 24)), 1, 1)
		"Lightning":
			# a storm over a tower of masts
			var _arr7 = JS.iter([-13, 0, 14])
			for i in range(len(_arr7)):
				var o = _arr7[i]
				_zaRod(g, x + n.call(o), hz + 1, s * (1.7 if JS.eq(i, 1) else 1.15), look)
			zaCloud(g, x, hz - n.call(46), n.call(92), ["#6c64a0", "#443e74", "#2a264e"], seed_)
			var i = 0
			var bx = x
			var y = hz - n.call(44)
			while y < (hz - n.call(36)):
				bx += (CutsceneKit.csHash(i + seed_) - 0.5) * 6
				zaR(g, "#fff8c0", bx, y, 2, 2)
				i += 1
				y += 2
		"Ice":
			# a glacier wall with the northern lights over it
			for c in range(ceili(W)):
				var wave = (sin((c * 0.045) + seed_) * 5) + (sin(c * 0.021) * 7)
				g.fillStyle = "rgba(110,240,190,0.13)"
				g.fillRect(c, JS.round((hz * 0.24) + wave), 1, JS.round(hz * 0.2))
				g.fillStyle = "rgba(130,200,255,0.10)"
				g.fillRect(c, JS.round((hz * 0.36) + (wave * 0.7)), 1, JS.round(hz * 0.2))
			for p in JS.iter([[-22, 26, 9], [-7, 42, 12], [11, 33, 10], [25, 21, 8]]):
				_zaPoint(g, x + n.call(JS.idx(p, 0)), hz + 1, n.call(JS.idx(p, 2)), n.call(JS.idx(p, 1)), n.call(3), ["#eef8ff", "#a4cce8", "#6c9cc8"])
		"Earth":
			# flat-topped mountains
			var _arr8 = JS.iter([[-26, 24, 13], [2, 38, 17], [31, 19, 11]])
			for i_2 in range(len(_arr8)):
				var m = _arr8[i_2]
				var h = n.call(JS.idx(m, 1))
				var w = n.call(JS.idx(m, 2))
				for r in range(ceili(h)):
					var k = r / float(h)
					var half = w * (1.7 - (k * 1.75) if k < 0.4 else 1)
					var l = (x + n.call(JS.idx(m, 0))) - half
					var band = JS.mod(floori(r / float(max(2, n.call(3)))), 3)
					zaR(g, JS.idx(look.get("cliff"), (2 if band == 0 else 1)), l, hz - r, half * 2, 1)
					zaR(g, JS.idx(look.get("cliff"), 0), l, hz - r, half * 0.5, 1)
					zaR(g, JS.idx(look.get("cliff"), 2), l + (half * 1.5), hz - r, half * 0.5, 1)
		"Water":
			# a lighthouse on the far shore
			zaLump(g, x, hz, n.call(20), n.call(7), look.get("rock"), seed_)
			var r = 0
			while r < n.call(32):
				var half = n.call(4.4) - (r * 0.05)
				zaR(g, ("#d8d0c8" if JS.t(JS.mod(floori(r / float(max(2, n.call(5)))), 2)) else "#b04848"), x - half, (hz - n.call(5)) - r, half * 2, 1)
				zaR(g, "rgba(8,8,30,0.3)", x + (half * 0.3), (hz - n.call(5)) - r, half * 0.7, 1)
				r += 1
			zaR(g, "#2c2430", x - n.call(5), hz - n.call(38), n.call(10), n.call(1.6))
			zaR(g, "#fff0a0", x - n.call(2.6), hz - n.call(43), n.call(5.2), n.call(5))
			zaR(g, "#8c3440", x - n.call(3.6), hz - n.call(46), n.call(7.2), n.call(3))
			var i_2 = 0
			while i_2 < n.call(60):
				g.fillStyle = CutsceneKit.csRgb([255, 240, 170], 0.2 * (1 - (i_2 / float(n.call(60)))))
				g.fillRect((x + n.call(3)) + i_2, JS.round((hz - n.call(41)) - (i_2 * 0.12)), 1, max(2, JS.round(2 + (i_2 * 0.16))))
				i_2 += 1
		"Plasma":
			# a ringed world and black spires
			zaMoon(g, x, JS.round(hz * 0.42), n.call(13), {"sky": ["#c040d8", "#c040d8", "#c040d8"]})
			var a = 0
			while a < 6.283:
				var rx = cos(a) * n.call(24)
				var ry = (sin(a) * n.call(5)) + (cos(a) * n.call(5))
				if (sin(a) > (-0.2) or abs(rx) > n.call(13)):
					zaR(g, "#ffb4f8", x + rx, (hz * 0.42) + ry, 1, 1)
				a += 0.03
			for p in JS.iter([[-24, 24, 4], [-15, 34, 5], [16, 29, 5], [27, 18, 4]]):
				_zaPoint(g, x + n.call(JS.idx(p, 0)), hz + 1, n.call(JS.idx(p, 2)), n.call(JS.idx(p, 1)), 0, look.get("far"))
		_:
			# Air: islands that hang in the sky
			var _arr9 = JS.iter([[-20, 30, 15], [14, 44, 11], [31, 22, 9]])
			for i_3 in range(len(_arr9)):
				var p = _arr9[i_3]
				var w = n.call(JS.idx(p, 2))
				var y_2 = hz - n.call(JS.idx(p, 1))
				for r_2 in range(ceili(w)):
					var half = (w * pow(1 - (r_2 / float(w)), 0.7)) + (sin((r_2 * 1.7) + i_3) * 1.2)
					zaR(g, JS.idx(look.get("cliff"), 1), (x + n.call(JS.idx(p, 0))) - half, y_2 + r_2, half * 2, 1)
					zaR(g, JS.idx(look.get("cliff"), 0), (x + n.call(JS.idx(p, 0))) - half, y_2 + r_2, half * 0.5, 1)
					zaR(g, JS.idx(look.get("cliff"), 2), (x + n.call(JS.idx(p, 0))) + (half * 0.5), y_2 + r_2, half * 0.5, 1)
				zaR(g, JS.idx(look.get("ground"), 0), (x + n.call(JS.idx(p, 0))) - w, y_2 - 1, w * 2, 1)
				zaR(g, JS.idx(look.get("ground"), 1), (x + n.call(JS.idx(p, 0))) - w, y_2, w * 2, n.call(2))
				_zaOak(g, (x + n.call(JS.idx(p, 0))) - (w * 0.3), y_2, s * 0.62, look, seed_ + i_3)
				zaR(g, "#e8f4ff", (x + n.call(JS.idx(p, 0))) + (w * 0.45), y_2, max(1, n.call(1.4)), n.call(JS.un(JS.idx(p, 1)) * 0.7))

# Sky, landmark and hills down to the line hz. The map and the arena of a zone share it.
func zaBackdrop(g = null, el = null, W = null, hz = null, at = null, s = null, seed_ = null):
	var look = zoneLook(el)
	zaSky(g, W, hz, look, seed_)
	if not JS.eq(el, "Plasma"):
		zaMoon(g, JS.round(W * (0.84 if at < 0.5 else 0.16)), JS.round(hz * 0.34), max(5, JS.round(8 * s)), look)
	var haze = [
		zaMix(JS.idx(look.get("sky"), 1), JS.idx(look.get("sky"), 0), 0.1),
		zaMix(JS.idx(look.get("sky"), 1), JS.idx(look.get("sky"), 0), 0.4),
		zaMix(JS.idx(look.get("sky"), 1), JS.idx(look.get("sky"), 0), 0.6),
	]
	zaCloud(g, W * 0.56, hz * 0.4, 46 * s, haze, seed_ + 5)
	zaCloud(g, W * 0.06, hz * 0.6, 38 * s, haze, seed_ + 9)
	var sharp = (0 if ((JS.eq(el, "Nature") or JS.eq(el, "Earth")) or JS.eq(el, "Water")) else 1)
	var cap = ("#f4faff" if JS.eq(el, "Ice") else "")
	var back = zaMix(JS.idx(look.get("far"), 0), JS.idx(look.get("sky"), 2), 0.45)
	var backLit = zaMix(JS.idx(look.get("far"), 0), JS.idx(look.get("sky"), 2), 0.2)
	if not JS.eq(el, "Air"):
		zaRange(g, W, hz, hz * 0.42, 34 * s, back, backLit, sharp, seed_, cap)
	zaLandmark(g, el, W, hz, at, s, look, seed_)
	if JS.eq(el, "Air"):
		for i in range(6):
			zaCloud(g, (W * (i + 0.4)) / 6.0, hz + 1, W * 0.26, [JS.idx(look.get("far"), 0), JS.idx(look.get("far"), 1), JS.idx(look.get("far"), 2)], seed_ + i)
	else:
		zaRange(g, W, hz, hz * 0.17, 40 * s, JS.idx(look.get("far"), 1), JS.idx(look.get("far"), 0), 0, seed_ + 3, "")

# ── What drifts in the air. Drawn every frame, in screen pixels, over a view of w by h that starts at top. ──
func drawZoneAir(ctx = null, el = null, w = null, h = null, top = null, u = null, t = null, count = null):
	var look = zoneLook(el)
	for i in range(ceili(count)):
		var a = CutsceneKit.csHash((i * 3) + 1)
		var b = CutsceneKit.csHash((i * 3) + 2)
		var c = CutsceneKit.csHash((i * 3) + 3)
		var pace = 0.6 + (c * 0.8)
		var x = a
		var y = b
		var col = look.get("accent")
		var sw = u
		var sh = u
		var fade = 1
		match el:
			"Fire":
				y = 1 - CutsceneKit.csFrac(b + ((t * 0.05) * pace))
				x = a + (sin((t * pace) + i) * 0.012)
				col = JS.idx(look.get("liquid"), JS.mod(i, 2))
				fade = y
			"Ice":
				y = CutsceneKit.csFrac(b + ((t * 0.045) * pace))
				x = CutsceneKit.csFrac((a + (t * 0.012)) + (sin((t * 0.6) + i) * 0.01))
				col = "#ffffff"
				sh = (u if JS.t(JS.mod(i, 4)) else u * 2)
				sw = sh
			"Nature":
				y = CutsceneKit.csFrac(b + (sin(((t * 0.3) * pace) + i) * 0.03))
				x = CutsceneKit.csFrac(a + (cos(((t * 0.24) * pace) + (i * 2)) * 0.03))
				col = "#f4ff90"
				fade = max(0, sin(((t * 1.6) * pace) + (i * 3)))
			"Air":
				x = CutsceneKit.csFrac(a + ((t * 0.05) * pace))
				sw = u * (6 + JS.round(c * 9))
				col = "#ffffff"
				fade = 0.34
			"Water":
				x = CutsceneKit.csFrac(a + ((t * 0.006) * pace))
				sw = u * 4
				col = "#d8fbff"
				fade = max(0, sin(((t * 1.2) * pace) + (i * 2))) * 0.6
				y = 0.4 + (b * 0.6)
			"Lightning":
				y = CutsceneKit.csFrac(b + ((t * 0.9) * pace))
				x = CutsceneKit.csFrac(a - (t * 0.1))
				sh = u * 5
				col = "#a0b4f4"
				fade = 0.42
			"Earth":
				x = CutsceneKit.csFrac(a + ((t * 0.03) * pace))
				y = CutsceneKit.csFrac(b + (sin((t * 0.7) + i) * 0.012))
				sw = u * 2
				col = "#f0d0a0"
				fade = 0.5
			_:
				y = 1 - CutsceneKit.csFrac(b + ((t * 0.03) * pace))
				col = JS.idx(look.get("leaf"), JS.mod(i, 2))
				fade = 0.45 + (0.55 * sin(((t * 2) * pace) + i))
		if fade <= 0.04:
			continue
		ctx.globalAlpha = min(1, fade)
		ctx.fillStyle = col
		ctx.fillRect(JS.round(x * w), JS.round(top + (y * h)), sw, sh)
	ctx.globalAlpha = 1
