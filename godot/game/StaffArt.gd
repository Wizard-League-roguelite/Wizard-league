# StaffArt — generated from js/ui/staffArt.js by tools/js2gd.js
extends Node

# ===== staffArt.js =====
# ─── STAFF ART — the pixel pictures of staffs and their parts ────────────────
# A staff is painted from the top down onto a small grid: a crown whose two arms hold the orb,
# the wrapped grip, a piece set into the shaft, and the foot. Each part is made of something
# (STAFF_PART_MADE_OF), and every component has a shape for each of those materials, so a part
# looks different on the crown than on the foot. Light comes from the upper left.
# 
# staffArtHTML(slots, px, shadow, light)  a canvas with the whole staff
# partArtHTML(partId, i, px, shadow)      a canvas with one part, as it looks on component i
# paintStaffArt()                         call after the HTML is on the page
var SA_W = 44
var SA_H = 136
var SA_CX = 22
var SA_BANDS = null
var STAFF_PART_MADE_OF = null
var STAFF_PART_MARKS = null
var _saGrid = null
var _saCache = null
var _saQueue = null
# canvases waiting for paintStaffArt
var _saNext = 0

func _boot():
	# The cut-out of the grid that shows one component: [left, top, width, height]
	SA_BANDS = [[0, 0, 44, 42], [10, 13, 24, 25], [9, 54, 28, 36], [8, 83, 28, 28], [10, 109, 24, 27]]
	STAFF_PART_MADE_OF = {
		"iron_will": "metal",
		"focus_lens": "crystal",
		"storm_core": "crystal",
		"battle_rhythm": "metal",
		"quick_hands": "cloth",
		"hardy_soul": "crystal",
		"iron_skin": "metal",
		"ember_heart": "ember",
		"survivors_grit": "leaf",
		"bulwark": "crystal",
		"gold_hoard": "metal",
		"warlords_banner": "cloth",
		"loaded_dice": "bone",
		"scavenger": "leather",
		"keen_eye": "crystal",
	}
	# A mark on the orb of some parts. '#' light, 'o' dark.
	STAFF_PART_MARKS = {
		"storm_core": ["...#", "..#.", ".##.", "..##", "..#.", ".#.."],
		"keen_eye": [".o.", "ooo", "ooo", "ooo", ".o."],
		"loaded_dice": ["o...o", ".....", "..o..", ".....", "o...o"],
		"bulwark": [".#.", "###", ".#."],
		"gold_hoard": [".o.", "o.o", ".o."],
	}
	_saGrid = []
	# colors of the grid being painted, null where empty
	_saCache = {}
	# finished pictures: key -> [[x, y, length, color], ...]
	_saQueue = []

# ── Color and shape helpers ───────────────────────────────────────────────────
# Two hex digits for a value from 0 to 255
func _saHex(v = null):
	return JS.charAt("0123456789abcdef", floori(v / 16.0)) + JS.charAt("0123456789abcdef", JS.mod(v, 16))

# k below 0 goes toward a cool shadow, above 0 toward warm light
func saShade(hex = null, k = null):
	var to = ([22, 12, 34] if k < 0 else [255, 246, 220])
	var a = abs(k)
	var out = "#"
	for i in range(3):
		var c = JS.parseInt(JS.substr(hex, 1 + (i * 2), 2), 16)
		out += _saHex(JS.round(c + ((to[i] - c) * a)))
	return out

# Real metal and cloth are duller than the bright colors used on the small wizard
func _saMute(hex = null):
	var c = JS.arr([1, 3, 5]).map(func(i = null): return JS.parseInt(JS.substr(hex, i, 2), 16))
	var mean = ((JS.un(JS.idx(c, 0)) + JS.un(JS.idx(c, 1))) + JS.un(JS.idx(c, 2))) / 3.0
	return "#" + JS.join(JS.arr(c).map(func(v = null): return _saHex(JS.round((v + ((mean - v) * 0.2)) * 0.95))), "")

# Five steps from shadow to shine
func _saRamp(hex = null):
	return [
		saShade(hex, -0.72),
		saShade(hex, -0.45),
		saShade(hex, -0.12),
		saShade(hex, 0.25),
		saShade(hex, 0.7),
	]

func _saHash(x = null, y = null):
	var v = sin((x * 127.1) + (y * 311.7)) * 43758.5453
	return v - floori(v)

func _saDot(x = null, y = null, color = null):
	x = JS.round(x)
	y = JS.round(y)
	if (((x >= 0 and x < SA_W) and y >= 0) and y < SA_H):
		_saGrid[(y * SA_W) + x] = color

# Step of a ramp for light l from 0 to 1
func _saStep(l = null):
	return max(0, min(4, floori(l * 5)))

# A round blob, lit from the upper left
func _saBall(x = null, y = null, r = null, ramp = null):
	var j = -ceili(r)
	while j <= ceili(r):
		var i = -ceili(r)
		while i <= ceili(r):
			if ((i * i) + (j * j)) > ((r * r) + 0.3):
				i += 1
				continue
			_saDot(x + i, y + j, JS.idx(ramp, _saStep(0.5 - ((((i * 0.62) + (j * 0.78)) / float((r + 0.6))) * 0.48))))
			i += 1
		j += 1

# A tapering branch through three points, from thick (r0) to thin (r1)
func _saBranch(a = null, b = null, c = null, r0 = null, r1 = null, ramp = null):
	for n in range(0, 40 + 1):
		var t = n / 40.0
		var u = 1 - t
		_saBall((((u * u) * JS.un(JS.idx(a, 0))) + (((2 * u) * t) * JS.un(JS.idx(b, 0)))) + ((t * t) * JS.un(JS.idx(c, 0))), (((u * u) * JS.un(JS.idx(a, 1))) + (((2 * u) * t) * JS.un(JS.idx(b, 1)))) + ((t * t) * JS.un(JS.idx(c, 1))), r0 + ((r1 - r0) * t), ramp)

# Rows of a turned shape around the pole. widths: half width of each row
func _saTurned(y = null, widths = null, ramp = null):
	var _arr1 = JS.iter(widths)
	for j in range(len(_arr1)):
		var w = _arr1[j]
		# Edges that face up catch the light and edges that face down are in shadow
		var cx = _saPole(y + j)
		var up = (0.12 if (j > 0 and JS.un(JS.idx(widths, j - 1)) < w) else 0)
		var down = (0.24 if ((j + 1) < len(widths) and JS.un(JS.idx(widths, j + 1)) < w) else 0)
		var i = -w
		while i <= w:
			_saDot(cx + i, y + j, JS.idx(ramp, _saStep(((0.52 - ((i / float((w + 1))) * 0.5)) + up) - down)))
			i += 1

# A cut stone: a long hexagon whose faces each catch the light differently
func _saGem(x = null, y = null, hw = null, hh = null, ramp = null):
	var j = -hh
	while j <= hh:
		var w = JS.round(hw * min(1, ((1 - (abs(j) / float(hh))) * 1.9) + 0.12))
		var i = -w
		while i <= w:
			var s = (3 if i < 0 else 1)
			if abs(i) <= (hw * 0.36):
				s = (3 if j < 0 else 2)
			if (abs(i) == w and i > 0):
				s = 0
			if ((j < 0 and i < 0) and (i + j) < ((-hh) * 0.75)):
				s = 4
			_saDot(x + i, y + j, JS.idx(ramp, s))
			i += 1
		j += 1

func _saLeaf(x = null, y = null, dir = null, size = null, ramp = null):
	for i in range(ceili(size)):
		var h = JS.round((sin(((i + 0.6) / float(size)) * PI) * size) * 0.3)
		var j = -h
		while j <= h:
			_saDot(x + (dir * i), (y - (i * 0.5)) + j, JS.idx(ramp, (3 if j < 0 else (4 if j == 0 else 2))))
			j += 1

# Middle of the pole on a row. Real wood is never quite straight.
func _saPole(y = null):
	return SA_CX + JS.round(sin((y * 0.055) + 0.7) * 1.1)

# ── The wood ──────────────────────────────────────────────────────────────────
func _saWood(from = null, to = null, wood = null):
	var ramp = _saRamp(wood)
	var y = from
	while y <= to:
		var cx = _saPole(y)
		var knot = max(0, 1 - (abs(y - 50) / 4.0)) + max(0, 1 - (abs(y - 107) / 3.0))
		var l = 2 + (1 if knot > 0.4 else 0)
		var r = 2 + (1 if knot > 0.7 else 0)
		var i = -l
		while i <= r:
			var s = (3 if i == (-l) else (2 if i <= 0 else (0 if i == r else 1)))
			# Grain: long thin streaks
			if _saHash(i + 7, floori((y + (i * 5)) / 7.0)) > 0.7:
				s = max(0, s - 1)
			_saDot(cx + i, y, JS.idx(ramp, s))
			i += 1
		y += 1
	# A knot, and the stub of a twig with its last leaf
	if from < 50:
		_saDot(_saPole(50), 49, JS.idx(ramp, 0))
		_saDot(_saPole(50) - 1, 50, JS.idx(ramp, 0))
		_saDot(_saPole(50), 51, JS.idx(ramp, 0))
		_saDot(_saPole(50), 50, JS.idx(ramp, 1))
		_saBranch([_saPole(47) + 2, 47], [_saPole(47) + 5, 46], [_saPole(47) + 6, 43], 1, 0.4, ramp)
		_saLeaf(_saPole(47) + 6, 43, 1, 5, _saRamp("#6f9a4a"))

# ── The five components ───────────────────────────────────────────────────────
# Two arms that grow out of the pole and curl around the orb
func _saCrown(made = null, tint = null, wood = null):
	var bark = _saRamp(wood)
	var own = _saRamp(tint)
	var ramp = (bark if ((JS.eq(made, "cloth") or JS.eq(made, "leather")) or not JS.t(made)) else own)
	var x = SA_CX
	var tipY = (5 if JS.t(made) else 15)
	var thick = (2.2 if JS.eq(made, "metal") else 2.6)
	if not JS.t(made):
		# bare wood: two short stubs
		_saBranch([x, 39], [x - 8, 36], [x - 9, 27], 2.6, 1, ramp)
		_saBranch([x, 39], [x + 9, 37], [x + 10, 30], 2.6, 1, ramp)
		return
	_saBranch([x, 39], [x - 17, 35], [x - 14, 19], thick, 1.9, ramp)
	_saBranch([x - 14, 19], [x - 12, 10], [x - 5, tipY], 1.9, 0.5, ramp)
	_saBranch([x, 39], [x + 18, 36], [x + 14, 20], thick, 1.9, ramp)
	_saBranch([x + 14, 20], [x + 13, 12], [x + 7, tipY + 3], 1.9, 0.5, ramp)
	if JS.eq(made, "metal"):
		for p in JS.iter([[-17, 21, -20, 13], [18, 23, 20, 15], [-14, 32, -19, 29], [15, 33, 19, 30]]):
			_saBranch([(x + JS.un(JS.idx(p, 0))) + (2 if JS.un(JS.idx(p, 0)) < 0 else -2), JS.idx(p, 1)], [x + JS.un(JS.idx(p, 2)), JS.idx(p, 1)], [x + JS.un(JS.idx(p, 2)), JS.idx(p, 3)], 1.3, 0.4, own)
		_saTurned(36, [4, 5, 4, 5, 4], own)
	elif JS.eq(made, "crystal"):
		for p in JS.iter([[-15, 22, 3, 8], [16, 25, 3, 7], [-11, 34, 2, 5], [12, 11, 2, 6], [-9, 9, 2, 6]]):
			_saGem(x + JS.un(JS.idx(p, 0)), JS.idx(p, 1), JS.idx(p, 2), JS.idx(p, 3), own)
		_saTurned(37, [3, 4, 4], bark)
	elif JS.eq(made, "ember"):
		# Charred arms with the fire still in the cracks
		var char_ = _saRamp("#4a342c")
		_saBranch([x, 39], [x - 17, 35], [x - 14, 19], 2.6, 1.9, char_)
		_saBranch([x, 39], [x + 18, 36], [x + 14, 20], 2.6, 1.9, char_)
		for p in JS.iter([
			[-9, 34],
			[-13, 29],
			[-14, 28],
			[-15, 24],
			[-14, 23],
			[11, 34],
			[14, 30],
			[15, 29],
			[15, 25],
			[14, 24],
			[-4, 37],
			[5, 37],
		]):
			_saDot(x + JS.un(JS.idx(p, 0)), JS.idx(p, 1), JS.idx(own, 3))
			_saDot(x + JS.un(JS.idx(p, 0)), JS.un(JS.idx(p, 1)) + 1, JS.idx(own, 2))
	elif JS.eq(made, "leaf"):
		for p in JS.iter([[-15, 27, -1, 6], [-13, 14, -1, 7], [-6, 6, -1, 5], [16, 29, 1, 6], [14, 17, 1, 7], [8, 9, 1, 5]]):
			_saLeaf(x + JS.un(JS.idx(p, 0)), JS.idx(p, 1), JS.idx(p, 2), JS.idx(p, 3), own)
	elif JS.eq(made, "bone"):
		_saBranch([x - 14, 24], [x - 19, 22], [x - 19, 15], 1.4, 0.4, own)
		_saBranch([x + 14, 25], [x + 19, 23], [x + 19, 17], 1.4, 0.4, own)
		_saTurned(37, [3, 4, 3], _saRamp("#6a4a30"))
	else:
		# Cloth or leather bound around the arms, with an end hanging loose
		for p in JS.iter([[-15, 23], [-15, 27], [15, 24], [15, 28]]):
			_saBall(x + JS.un(JS.idx(p, 0)), JS.idx(p, 1), 2.4, own)
		_saTurned(35, [4, 5, 5, 4, 5, 4], own)
		if JS.eq(made, "cloth"):
			_saRibbon(x + 15, 29, 1, 13, own)
			_saRibbon(x - 16, 28, -1, 9, own)

# A strip of cloth hanging from a point, moving a little in the wind
func _saRibbon(x = null, y = null, dir = null, len_ = null, ramp = null):
	for j in range(ceili(len_)):
		var sx = x + (dir * ((j * 0.3) + (sin(j * 0.55) * 1.1)))
		var w = (1 if j > (len_ - 3) else 2)
		for i in range(0, floori(w) + 1):
			_saDot(sx + i, y + j, JS.idx(ramp, ((3 if i == 0 else 2) if sin(j * 0.55) > 0.2 else (0 if i == w else 1))))

func _saOrb(id = null, made = null, tint = null):
	var x = SA_CX
	var y = 26
	var r = 9
	var ramp = _saRamp(tint)
	if JS.eq(made, "crystal"):
		# Cut faces around a flat middle
		var j = -r
		while j <= r:
			var i = -r
			while i <= r:
				var d = sqrt((i * i) + (j * j))
				if d > (r + 0.3):
					i += 1
					continue
				var face = floori((atan2(j, i) + PI) / float((PI / 4.0)))
				# 0 is the left, going clockwise
				var lit = JS.idx([3, 4, 3, 2, 1, 0, 1, 2, 3], face)
				_saDot(x + i, y + j, JS.idx(ramp, ((3 if (i + j) < (-1) else 2) if d < (r * 0.55) else lit)))
				i += 1
			j += 1
		_saDot(x - 3, y - 3, "#ffffff")
		_saDot(x - 4, y - 3, "#ffffff")
		_saDot(x - 3, y - 4, "#ffffff")
	elif JS.eq(made, "ember"):
		# A coal that is brightest inside
		var j = -r
		while j <= r:
			var i = -r
			while i <= r:
				var d = sqrt((i * i) + (j * j))
				if d > (r + 0.3):
					i += 1
					continue
				var crack = _saHash(floori((i + (j * 0.4)) / 2.2), floori((j - (i * 0.3)) / 2.6))
				_saDot(x + i, y + j, (("#fff0b0" if d < 3.5 else JS.idx(ramp, 3)) if crack > (0.52 + (d * 0.045)) else (JS.idx(ramp, (2 if d < 5 else 1)) if crack > 0.3 else saShade("#4a2a24", (0 if d < 6 else -0.4)))))
				i += 1
			j += 1
	elif JS.eq(made, "leaf"):
		# A seed with its leaves still closed around it
		_saBall(x, y, r, _saRamp("#a8793e"))
		for j in range(-2, floori(r) + 1):
			var i = -r
			while i <= r:
				if (((i * i) + (j * j)) > ((r * r) + 0.3) or j < (abs((JS.mod(i + 20, 6)) - 3) - 1)):
					i += 1
					continue
				_saDot(x + i, y + j, JS.idx(ramp, (1 if (JS.mod(i + 20, 6)) == 0 else (3 if i < (-1) else (2 if i < 4 else 1)))))
				i += 1
		_saLeaf(x + 1, y - r, 1, 5, ramp)
		_saLeaf(x - 1, y - r, -1, 4, ramp)
	elif (JS.eq(made, "cloth") or JS.eq(made, "leather")):
		# A tied pouch
		_saBall(x, y + 1, r - 0.6, ramp)
		for p in JS.iter([[-3, 0], [-3, 3], [2, -1], [2, 2], [1, 5], [-1, -3]]):
			_saDot(x + JS.un(JS.idx(p, 0)), y + JS.un(JS.idx(p, 1)), JS.idx(ramp, 1))
			_saDot(x + JS.un(JS.idx(p, 0)), (y + JS.un(JS.idx(p, 1))) + 1, JS.idx(ramp, 1))
		for i in range(-3, 3 + 1):
			_saDot(x + i, y - 6, "#e0c080")
			_saDot(x + i, y - 5, "#9a7440")
			_saDot(x + i, (y - 8) + (JS.mod(abs(i), 2)), JS.idx(ramp, 3))
			_saDot(x + i, y - 7, JS.idx(ramp, (1 if i > 1 else 2)))
	else:
		_saBall(x, y, r, ramp)
		if JS.eq(made, "metal"):
			# Two riveted bands
			var i = -r
			while i <= r:
				var d = JS.round(sqrt(max(0, (r * r) - (i * i))) * 0.3)
				_saDot(x + i, y + d, JS.idx(ramp, 0))
				_saDot(x + i, (y + d) + 1, JS.idx(ramp, (4 if i < 0 else 2)))
				i += 1
			_saDot(x - 4, y - 4, "#ffffff")
			_saDot(x - 3, y - 5, "#ffffff")
			_saDot(x - 5, y - 3, JS.idx(ramp, 4))
	var mark = JS.idx(STAFF_PART_MARKS, id)
	if JS.t(mark):
		var _arr2 = JS.iter(mark)
		for j in range(len(_arr2)):
			var line = _arr2[j]
			for i in range(len(line)):
				if not JS.eq(JS.idx(line, i), "."):
					_saDot((x + i) - floori(len(line) / 2.0), (y + j) - floori(len(mark) / 2.0), ("#fffbe6" if JS.eq(JS.idx(line, i), "#") else JS.idx(ramp, 0)))

func _saGrip(made = null, tint = null):
	var hide = ("#6b4630" if ((JS.eq(made, "crystal") or JS.eq(made, "ember")) or JS.eq(made, "metal")) else tint)
	var ramp = _saRamp(hide)
	var own = _saRamp(tint)
	# A strap wound around the pole, each turn lying over the last
	for y in range(59, 78 + 1):
		var cx = _saPole(y)
		var end = (y == 59 or y == 78)
		for i in range(-4, 4 + 1):
			var turn = JS.mod(((y - 59) * 2) + (i + 4), 9)
			if ((end or turn == 0) and abs(i) == 4):
				continue
			var s = (3 if i < (-2) else (2 if i < 1 else (1 if i < 3 else 0)))
			if turn < 2:
				s = max(0, s - 2)
			elif (turn == 2 and i < 2):
				s = min(4, s + 1)
			_saDot(cx + i, y, JS.idx(ramp, s))
	if (JS.eq(made, "crystal") or JS.eq(made, "ember")):
		for y in JS.iter([62, 69, 76]):
			_saBall(_saPole(y), y, 1.6, own)
			_saDot(_saPole(y) - 1, y - 1, "#ffffff")
	elif JS.eq(made, "metal"):
		_saTurned(57, [4, 5, 4], own)
		_saTurned(68, [4, 4], own)
		_saTurned(78, [4, 5, 4], own)
	elif JS.eq(made, "leaf"):
		_saLeaf(_saPole(63) + 4, 63, 1, 6, own)
		_saLeaf(_saPole(72) - 4, 72, -1, 6, own)
	elif JS.eq(made, "bone"):
		for y in JS.iter([61, 64, 67, 70, 73, 76]):
			_saDot(_saPole(y) - 1, y, JS.idx(ramp, 0))
			_saDot(_saPole(y), y, JS.idx(ramp, 0))
	else:
		_saRibbon(_saPole(77) + 4, 76, 1, 11, ramp)
		_saRibbon(_saPole(77) + 2, 77, 1, 7, ramp)

func _saShaft(made = null, tint = null, wood = null):
	var own = _saRamp(tint)
	var bark = _saRamp(wood)
	var y = 96
	var x = _saPole(y)
	if JS.eq(made, "metal"):
		_saTurned(y - 8, [4, 5, 5, 3, 3, 5, 7, 7, 7, 5, 3, 3, 5, 5, 4], own)
	elif (JS.eq(made, "crystal") or JS.eq(made, "ember")):
		# The wood has grown around the stone
		_saTurned(y - 10, [3, 3, 4, 5, 6, 7, 8, 8, 8, 9, 9, 9, 8, 8, 8, 7, 6, 5, 4, 3, 3], bark)
		_saGem(x, y, 6, 8, own)
		_saDot(x - 2, y - 4, "#ffffff")
		_saDot(x - 3, y - 3, "#ffffff")
		if JS.eq(made, "ember"):
			for j in range(-4, 4 + 1):
				_saDot(x + (JS.mod(abs(j), 2)), y + j, "#fff0b0")
	elif JS.eq(made, "leaf"):
		_saTurned(y - 4, [3, 4, 4, 4, 4, 3], bark)
		for p in JS.iter([[-3, 92, -1, 8], [3, 95, 1, 9], [-3, 101, -1, 6], [3, 103, 1, 5]]):
			_saLeaf(x + JS.un(JS.idx(p, 0)), JS.idx(p, 1), JS.idx(p, 2), JS.idx(p, 3), own)
	elif JS.eq(made, "bone"):
		# Teeth on a cord
		_saTurned(y - 6, [4, 4], _saRamp("#6a4a30"))
		for p in JS.iter([[-5, 8], [0, 11], [5, 8]]):
			_saBranch([x + JS.un(JS.idx(p, 0)), y - 4], [(x + JS.un(JS.idx(p, 0))) - 1, y], [(x + JS.un(JS.idx(p, 0))) + 1, (y - 4) + JS.un(JS.idx(p, 1))], 1.9, 0.4, own)
	else:
		# A knotted sash
		_saRibbon(x - 3, y, -1, 12, own)
		_saRibbon(x + 1, y, 1, 10, own)
		_saTurned(y - 5, [4, 5, 5, 4], own)
		_saBall(x, y - 2, 2.6, own)

func _saFoot(made = null, tint = null, wood = null):
	var own = _saRamp(tint)
	var x = _saPole(118)
	var char_ = _saRamp("#4a342c")
	if JS.eq(made, "metal"):
		_saTurned(113, [4, 5, 5, 4, 4, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2, 1, 1, 1, 0, 0], own)
	elif JS.eq(made, "crystal"):
		_saGem(x - 4, 121, 2, 6, own)
		_saGem(x + 4, 122, 2, 5, own)
		_saGem(x, 123, 4, 10, own)
		_saTurned(112, [3, 4, 4, 3], _saRamp(wood))
	elif JS.eq(made, "ember"):
		_saTurned(112, [3, 3, 4, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2, 1, 1, 0], char_)
		for j in range(13):
			_saDot(x + (1 if _saHash(j, 3) > 0.5 else 0), 115 + j, JS.idx(own, (4 if j > 6 else 3)))
			if (JS.mod(j, 3)) == 0:
				_saDot(x - 2, 115 + j, JS.idx(own, 2))
	elif JS.eq(made, "leaf"):
		# Roots, ready to go back into the ground
		for p in JS.iter([[-9, 133], [-4, 135], [2, 134], [8, 132]]):
			_saBranch([x, 113], [x + (JS.un(JS.idx(p, 0)) * 0.2), 124], [x + JS.un(JS.idx(p, 0)), JS.idx(p, 1)], 2.4, 0.6, _saRamp(wood))
		_saLeaf(x + 3, 117, 1, 6, own)
		_saLeaf(x - 3, 121, -1, 5, own)
	elif JS.eq(made, "bone"):
		_saBranch([x, 114], [x - 2, 124], [x + 4, 134], 3.6, 0.4, own)
		_saTurned(112, [4, 4, 4], _saRamp("#6a4a30"))
	else:
		_saTurned(124, [3, 3, 2, 2, 1, 1, 0], _saRamp(wood))
		for y in range(112, 124):
			_saTurned(y, [(3 if (JS.mod(y, 4)) == 0 else 4)], (_saRamp(saShade(tint, -0.4)) if (JS.mod(y, 4)) == 0 else own))
		if JS.eq(made, "cloth"):
			_saRibbon(x + 4, 121, 1, 9, own)

# ── Putting a picture together ────────────────────────────────────────────────
func _saPart(i = null, id = null, wood = null):
	var made = JS.idx(STAFF_PART_MADE_OF, id)
	var tint = _saMute(JS.idx(Staffs.STAFF_PARTS, id).get("tint"))
	if JS.eq(i, 0):
		_saCrown(made, tint, wood)
	elif JS.eq(i, 1):
		_saOrb(id, made, tint)
	elif JS.eq(i, 2):
		_saGrip(made, tint)
	elif JS.eq(i, 3):
		_saShaft(made, tint, wood)
	else:
		_saFoot(made, tint, wood)

# Turns the grid into runs of one color, with a dark edge around everything
func _saRuns():
	var at = func(x = null, y = null): return (null if (((x < 0 or y < 0) or x >= SA_W) or y >= SA_H) else JS.idx(_saGrid, (y * SA_W) + x))
	var runs = []
	for y in range(ceili(SA_H)):
		var from = 0
		var last = null
		for x in range(0, floori(SA_W) + 1):
			var c = null
			if x < SA_W:
				c = JS.orf(at.call(x, y), func(): return ("#120a0c" if (((JS.t(at.call(x - 1, y)) or JS.t(at.call(x + 1, y))) or JS.t(at.call(x, y - 1))) or JS.t(at.call(x, y + 1))) else null))
			if JS.eq(c, last):
				continue
			if JS.t(last):
				runs.append([from, y, x - from, last])
			from = x
			last = c
	return runs

func _saClear():
	_saGrid = []
	for i in range(ceili(SA_W * SA_H)):
		_saGrid.append(null)

# The wood your wizard's staff is made of. Very dark woods are lifted so that their grain shows.
func staffWood():
	var found = JS.or_(JS.find(Characters.WIZ_STAFF_COLORS, func(c = null): return JS.eq(c.id, Characters._wizBuild.get("staffColor"))), JS.idx(Characters.WIZ_STAFF_COLORS, 0))
	return JS.or_(JS.idx({"dark": "#5a3c26", "ebony": "#4a3a40"}, found.id), found.get("color"))

func _staffRuns(slots = null):
	var wood = staffWood()
	var key = "staff " + JS.s(wood) + JS.join(JS.arr(slots).map(func(id = null): return JS.or_(id, "-")), ",")
	if JS.t(JS.idx(_saCache, key)):
		return JS.idx(_saCache, key)
	_saClear()
	_saWood(38, 126, wood)
	if not JS.t(JS.idx(slots, 4)):
		_saTurned(127, [2, 1, 1], _saRamp(wood))
	if JS.t(JS.idx(slots, 4)):
		for y in range(114, ceili(SA_H)):
			for x in range(ceili(SA_W)):
				_saGrid[(y * SA_W) + x] = null
	# The orb goes first, so the crown closes around it
	if JS.t(JS.idx(slots, 1)):
		_saPart(1, JS.idx(slots, 1), wood)
	if JS.t(JS.idx(slots, 0)):
		_saPart(0, JS.idx(slots, 0), wood)
	else:
		_saCrown(null, wood, wood)
	for i in JS.iter([2, 3, 4]):
		if JS.t(JS.idx(slots, i)):
			_saPart(i, JS.idx(slots, i), wood)
	_saCache[key] = _saRuns()
	return JS.idx(_saCache, key)

func _partRuns(id = null, i = null):
	var wood = staffWood()
	var key = "part " + JS.s(wood) + JS.s(id) + JS.s(i)
	if JS.t(JS.idx(_saCache, key)):
		return JS.idx(_saCache, key)
	_saClear()
	# The grip and the shaft piece sit on a short length of the pole
	if JS.eq(i, 2):
		_saWood(56, 81, wood)
	if JS.eq(i, 3):
		_saWood(85, 107, wood)
	_saPart(i, id, wood)
	_saCache[key] = _saRuns()
	return JS.idx(_saCache, key)

# ── Canvases ──────────────────────────────────────────────────────────────────
# box: the cut-out of the grid to show. shadow: draw it all in one dark color
# light: [top, height] of the rows to put a soft light behind, or null
func _saCanvas(runs = null, box = null, px = null, shadow = null, light = null):
	var _t3 = _saNext
	_saNext += 1
	var id = "staff-art-" + JS.s(_t3)
	var w = JS.un(JS.idx(box, 2)) * px
	var h = JS.un(JS.idx(box, 3)) * px
	_saQueue.append({"id": id, "runs": runs, "box": box, "px": px, "shadow": shadow, "light": light})
	return "<canvas id=\"" + id + "\" class=\"staff-art\" width=\"" + JS.s(w) + "\" height=\"" + JS.s(h) + "\" style=\"width:" + JS.s(w) + "px;height:" + JS.s(h) + "px;\"></canvas>"

func staffArtHTML(slots = null, px = null, shadow = null, light = null):
	return _saCanvas(_staffRuns(slots), [0, 0, SA_W, SA_H], px, (not (not JS.t(shadow))), JS.or_(light, null))

func partArtHTML(id = null, i = null, px = null, shadow = null):
	return _saCanvas(_partRuns(id, i), JS.idx(SA_BANDS, i), px, (not (not JS.t(shadow))), null)

# The component to show a part on when none is chosen: the first open one of its color
func partHome(id = null):
	var slots = JS.idx(Staffs.STAFF_LAYOUTS, Staffs.currentStaff().id).get("slots")
	for i in range(5):
		if (JS.eq(slots[i], JS.idx(Staffs.STAFF_PARTS, id).get("color")) and Staffs.isComponentOpen(i)):
			return i
	return 1

# Lamplight behind the chosen component, in the same large pixels as the staff
func _saLight(ctx = null, light = null, px = null):
	var mid = JS.un(JS.idx(light, 0)) + (JS.un(JS.idx(light, 1)) / 2.0)
	ctx.fillStyle = "rgba(255,206,120,0.075)"
	for ring in range(6):
		var hw = (SA_W / 2.0) - (ring * 2.6)
		var hh = (JS.un(JS.idx(light, 1)) * 0.72) - ((ring * JS.un(JS.idx(light, 1))) * 0.09)
		var y = max(0, ceili(mid - hh))
		while y < min(SA_H, mid + hh):
			var u = (y - mid) / float(hh)
			var w = JS.round(hw * sqrt(max(0, 1 - (u * u))))
			if w > 0:
				ctx.fillRect((SA_CX - w) * px, y * px, (w * 2) * px, px)
			y += 1

func paintStaffArt():
	var queue = _saQueue
	_saQueue = []
	for q in JS.iter(queue):
		var canvas = document.getElementById(q.id)
		if not JS.t(canvas):
			continue
		var ctx = canvas.getContext("2d")
		if JS.t(q.get("light")):
			_saLight(ctx, q.get("light"), q.get("px"))
		for r in JS.iter(q.get("runs")):
			ctx.fillStyle = ("#0b0706" if JS.t(q.get("shadow")) else JS.idx(r, 3))
			ctx.fillRect((JS.un(JS.idx(r, 0)) - JS.un(JS.idx(q.get("box"), 0))) * q.get("px"), (JS.un(JS.idx(r, 1)) - JS.un(JS.idx(q.get("box"), 1))) * q.get("px"), JS.un(JS.idx(r, 2)) * q.get("px"), q.get("px"))
