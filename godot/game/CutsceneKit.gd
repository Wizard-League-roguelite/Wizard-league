# CutsceneKit — generated from js/rendering/cutsceneKit.js by tools/js2gd.js
extends Node

# ===== cutsceneKit.js =====
# Shared player and drawing helpers for the cutscenes (cutscene.js, castle_cutscene.js,
# dark_one_intro.js and the Veil unlock in veil.js).
# 
# Scenes are drawn in "units", not pixels: the short side of the picture is always about the
# same number of units, so one layout works on a wide monitor and on a phone held upright.
# Everything that moves is a function of the scene clock, so scenes look the same at any
# frame rate and can be jumped to directly.
# 
# csPlay(scenes, onDone)   scenes: [{ d: seconds, caps: [[from, to, text]], draw(t, s) }]
# t = 0..1 through the scene, s = seconds into the scene
# optional: snd (its clip, see cutsceneAudio.js),
# keep: true when it carries on in the same place as the scene before
# One scene cuts straight to the next. There are no fades, on purpose.
# Tap, click or any key: next scene.  Skip button or Escape: end the cutscene.
var csCtx = null
var csW = 1280
var csH = 720
# picture size in units
var csU = 1
# canvas pixels per unit
var csK = 1
# figure scale: larger on upright phones
var csTall = false
var csSec = 0
# seconds since the cutscene started
var _csCanvas = null
var _csScreen = null
var _csSkipEl = null
var _csScenes = null
var _csIdx = 0
var _csT = 0
var _csLast = 0
var _csRaf = 0
var _csOld = null
# the scene before a cut, held for one frame while the next one's art is made
var _csOnDone = null
var _csPlaying = false
var _csCalm = false
var _csLayers = null
var _csFigs = null
var _csFigLast = null
var _csCamX = 0
var _csCamY = 0
var _csZoom = 1
var _csRot = 0
var _csShk = 0
var CS_RUNES = null
var CS_DARK_HALF = null
var CS_HOST_HEAD = null
var CS_DARK_COL = null
var CS_ELEMENTS = null

func _boot():
	_csScenes = []
	_csLayers = {}
	_csFigs = {}
	_csFigLast = {}
	CS_RUNES = ["ᚠ", "ᚢ", "ᚦ", "ᚨ", "ᚱ", "ᚲ", "ᚷ", "ᚹ", "ᚾ", "ᛁ", "ᛃ", "ᛇ", "ᛈ", "ᛉ", "ᛊ", "ᛏ"]
	# ── Figures ───────────────────────────────────────────────────────────────────
	# The game's own pixel sprites, relit for each scene.
	# look: { id, shade: [r,g,b], k: 0..1 how far into shadow, rim: [r,g,b], side: -1 | 1 where the light is }
	# o:    { flip, rot, a, step: 0 | 1 | 2 walking frame, bare: true for no staff }
	# The Game Master: an empty hood, a gold-edged robe and bare hands
	CS_DARK_HALF = [
		"............k",
		"...........kk",
		"..........kkk",
		".........kkkk",
		"........kkkkk",
		".......kkkkkk",
		"......kkkkkkk",
		".....kkkkrrrr",
		".....kkkrxxxx",
		".....kkrxxxxx",
		".....kkrxxxxx",
		".....kkrxxxxx",
		".....dkrxxxxx",
		"......dkrxxxx",
		"...mm.dkkrrxx",
		"..mmmmddkkkrr",
		".mmmmmmdkkkrk",
		".mmmdddkkkkrk",
		"..ddkkkkkkkrk",
		"..dkkdkkkkkrk",
		"..dkkdkkkkkrk",
		".ddkkdkkddddc",
		".dkkkdkkkkkrk",
		".dkkkddkkkkrk",
		"ddkkdkdkkkkrk",
		"sskkdkkkkkkrk",
		"s.dkkdkkdkkrk",
		"..dkkkkkdkkrk",
		".ddkkdkkkkrrk",
		".dkkkdkkkkrdk",
		"ddkkkkdkkkrdk",
		"rrrrrrrrrrrrr",
	]
	# The same man with the hood down: white hair, a beard and an ordinary face
	CS_HOST_HEAD = [
		".............",
		".............",
		".............",
		".............",
		".........hhhh",
		".......hhhhhh",
		"......hhhhhhh",
		"......hhsssss",
		"......hsssess",
		"......hsssess",
		"......hssssss",
		"......hhsshhh",
		".....khhhhhhh",
		"....kkhhhhhhh",
		"...mm.dkhhhhh",
		"..mmmmddkhhhh",
		".mmmmmmdkkkhh",
	]
	CS_DARK_COL = {
		"h": "#d9d4e4",
		"e": "#1d1626",
		"c": "#f0c870",
		"k": "#33295c",
		"d": "#1d1738",
		"x": "#040208",
		"r": "#c2923e",
		"m": "#4c3f80",
		"s": "#d8b498",
	}
	CS_ELEMENTS = [
		{"el": "Fire", "c": [255, 96, 40]},
		{"el": "Ice", "c": [140, 218, 255]},
		{"el": "Lightning", "c": [255, 222, 70]},
		{"el": "Earth", "c": [190, 142, 72]},
		{"el": "Water", "c": [56, 138, 255]},
		{"el": "Nature", "c": [84, 206, 98]},
		{"el": "Plasma", "c": [206, 92, 255]},
		{"el": "Air", "c": [186, 230, 240]},
	]

# ── Maths ─────────────────────────────────────────────────────────────────────
func csClamp(v = null, a = null, b = null):
	return max(a, min(b, v))

func csLerp(a = null, b = null, t = null):
	return a + ((b - a) * csClamp(t, 0, 1))

func csRange(t = null, a = null, b = null):
	return csClamp((t - a) / float((b - a)), 0, 1)

func csOut(t = null):
	var u = 1 - csClamp(t, 0, 1)
	return 1 - ((u * u) * u)

func csInOut(t = null):
	var u = csClamp(t, 0, 1)
	return (u * u) * (3 - (2 * u))

func csFrac(v = null):
	return v - floori(v)

func csHash(n = null):
	return csFrac(sin((n * 127.1) + 11.7) * 43758.5453)

func csMix(a = null, b = null, k = null):
	return [
		JS.round(JS.un(JS.idx(a, 0)) + ((JS.un(JS.idx(b, 0)) - JS.un(JS.idx(a, 0))) * k)),
		JS.round(JS.un(JS.idx(a, 1)) + ((JS.un(JS.idx(b, 1)) - JS.un(JS.idx(a, 1))) * k)),
		JS.round(JS.un(JS.idx(a, 2)) + ((JS.un(JS.idx(b, 2)) - JS.un(JS.idx(a, 2))) * k)),
	]

func csRgb(c = null, a = null):
	return "rgba(" + JS.s(JS.idx(c, 0)) + "," + JS.s(JS.idx(c, 1)) + "," + JS.s(JS.idx(c, 2)) + "," + JS.s(JS.round(csClamp(a, 0, 1) * 1000) / 1000.0) + ")"

func csHex(h = null):
	return [
		JS.parseInt(JS.slice(h, 1, 3), 16),
		JS.parseInt(JS.slice(h, 3, 5), 16),
		JS.parseInt(JS.slice(h, 5, 7), 16),
	]

# ── Camera ────────────────────────────────────────────────────────────────────
# Set once per frame, then draw each layer at a depth: 0 = fixed sky, 1 = the actors, above 1 = foreground.
func csCam(x = null, y = null, zoom = null, rot = null, shake = null):
	_csCamX = x
	_csCamY = y
	_csZoom = JS.or_(zoom, 1)
	_csRot = JS.or_(rot, 0)
	_csShk = (0 if JS.t(_csCalm) else JS.or_(shake, 0))

func csDepth(d = null):
	var ctx = csCtx
	var z = 1 + ((_csZoom - 1) * d)
	var jx = (sin(csSec * 61) * _csShk) * d
	var jy = (cos(csSec * 53) * _csShk) * d
	ctx.setTransform(csU, 0, 0, csU, 0, 0)
	ctx.translate((csW / 2.0) + jx, (csH / 2.0) + jy)
	ctx.rotate(_csRot * d)
	ctx.scale(z, z)
	ctx.translate(((-csW) / 2.0) - (_csCamX * d), ((-csH) / 2.0) - (_csCamY * d))

func csFlat():
	csCtx.setTransform(csU, 0, 0, csU, 0, 0)

# ── Cached artwork ────────────────────────────────────────────────────────────
# Detailed art (bricks, tree lines) is painted once per scene and then only copied.
func csArt(key = null, x = null, y = null, w = null, h = null, paint = null):
	var c = JS.idx(_csLayers, key)
	if not JS.t(c):
		c = document.createElement("canvas")
		c.width = max(1, ceili(w * csU))
		c.height = max(1, ceili(h * csU))
		var g = c.getContext("2d")
		g.setTransform(csU, 0, 0, csU, 0, 0)
		paint.call(g, w, h)
		_csLayers[key] = c
	csCtx.drawImage(c, x, y, w, h)

# ── Light and atmosphere ──────────────────────────────────────────────────────
func csFill(stops = null):
	var g = csCtx.createLinearGradient(0, 0, 0, csH)
	for s in JS.iter(stops):
		g.addColorStop(JS.idx(s, 0), JS.idx(s, 1))
	csCtx.fillStyle = g
	csCtx.fillRect(0, 0, csW, csH)

func csGlow(x = null, y = null, r = null, col = null, a = null):
	if (a <= 0.004 or r <= 0):
		return
	var g = csCtx.createRadialGradient(x, y, 0, x, y, r)
	g.addColorStop(0, csRgb(col, a))
	g.addColorStop(0.35, csRgb(col, a * 0.42))
	g.addColorStop(0.7, csRgb(col, a * 0.1))
	g.addColorStop(1, csRgb(col, 0))
	csCtx.fillStyle = g
	csCtx.fillRect(x - r, y - r, r * 2, r * 2)

func csHaze(y = null, h = null, col = null, a = null):
	var g = csCtx.createLinearGradient(0, y, 0, y + h)
	g.addColorStop(0, csRgb(col, 0))
	g.addColorStop(0.5, csRgb(col, a))
	g.addColorStop(1, csRgb(col, 0))
	csCtx.fillStyle = g
	csCtx.fillRect(-csW, y, csW * 3, h)

# Light shaft from (x, y), width w0 at the top and w1 at the bottom, len long
func csShaft(x = null, y = null, w0 = null, w1 = null, len_ = null, lean = null, col = null, a = null):
	var g = csCtx.createLinearGradient(0, y, 0, y + len_)
	g.addColorStop(0, csRgb(col, a))
	g.addColorStop(1, csRgb(col, 0))
	csCtx.fillStyle = g
	csCtx.beginPath()
	csCtx.moveTo(x - (w0 / 2.0), y)
	csCtx.lineTo(x + (w0 / 2.0), y)
	csCtx.lineTo((x + lean) + (w1 / 2.0), y + len_)
	csCtx.lineTo((x + lean) - (w1 / 2.0), y + len_)
	csCtx.closePath()
	csCtx.fill()

func csStars(n = null, maxY = null, a = null):
	for i in range(ceili(n)):
		var big = csHash(i + 900) > 0.88
		var tw = 0.55 + (0.45 * sin((csSec * (0.7 + csHash(i + 50))) + (i * 1.9)))
		csCtx.fillStyle = csRgb(([255, 240, 214] if big else [205, 212, 255]), (a * tw) * (1 if big else 0.7))
		var sz = (3 if big else 1.8)
		csCtx.fillRect(csHash(i) * csW, csHash(i + 300) * maxY, sz, sz)

func csMoon(x = null, y = null, r = null):
	csGlow(x, y, r * 5.5, [150, 160, 235], 0.42)
	csCtx.fillStyle = "#e9e4f4"
	csCtx.beginPath()
	csCtx.arc(x, y, r, 0, PI * 2)
	csCtx.fill()
	csCtx.fillStyle = "rgba(160,156,200,0.45)"
	for m in JS.iter([[-0.32, -0.22, 0.24], [0.28, 0.16, 0.3], [-0.12, 0.46, 0.17], [0.4, -0.4, 0.12]]):
		csCtx.beginPath()
		csCtx.arc(x + (JS.un(JS.idx(m, 0)) * r), y + (JS.un(JS.idx(m, 1)) * r), JS.un(JS.idx(m, 2)) * r, 0, PI * 2)
		csCtx.fill()

func csCloud(x = null, y = null, w = null, col = null, a = null):
	for i in range(5):
		csCtx.fillStyle = csRgb(col, a)
		csCtx.beginPath()
		csCtx.ellipse(x + (((i - 2) * w) * 0.2), y + ((sin(i * 2.3) * w) * 0.02), w * (0.24 - (abs(i - 2) * 0.045)), w * 0.045, 0, 0, PI * 2)
		csCtx.fill()

# ── Particles ─────────────────────────────────────────────────────────────────
# Endless drift inside a box. vx / vy are in units per second.
func csDrift(n = null, seed_ = null, x = null, y = null, w = null, h = null, vx = null, vy = null, col = null, size = null, a = null):
	for i in range(ceili(n)):
		var k = seed_ + (i * 7.3)
		var sp = 0.5 + csHash(k + 3)
		var px = (x + (csFrac(csHash(k) + (((csSec * vx) * sp) / float(w))) * w)) + (sin((csSec * 0.9) + i) * 8)
		var v = csFrac(csHash(k + 1) + (((csSec * vy) * sp) / float(h)))
		var sz = size * (0.6 + (csHash(k + 2) * 0.8))
		csCtx.fillStyle = csRgb(col, (a * sin(v * PI)) * (0.6 + (0.4 * sin((csSec * 3) + (i * 2)))))
		csCtx.fillRect(px, y + (v * h), sz, sz)

# One explosion, s seconds after it went off
func csBurst(x = null, y = null, s = null, n = null, seed_ = null, speed = null, grav = null, life = null, col = null, size = null):
	if (s <= 0 or s >= life):
		return
	for i in range(ceili(n)):
		var a = (csHash(seed_ + i) * PI) * 2
		var v = speed * (0.35 + (csHash((seed_ + i) + 40) * 0.75))
		var k = (csOut(s / float(life)) * life) * 0.6
		var sz = size * (0.6 + (csHash((seed_ + i) + 80) * 0.9))
		csCtx.fillStyle = csRgb(col, 1 - (s / float(life)))
		csCtx.fillRect(x + ((cos(a) * v) * k), (y + ((sin(a) * v) * k)) + ((grav * s) * s), sz, sz)

# Low dust cloud spreading along the ground
func csDust(x = null, y = null, s = null, w = null, col = null):
	if (s <= 0 or s >= 1.6):
		return
	for i in range(14):
		var side = (1 if JS.t(JS.mod(i, 2)) else -1)
		var k = csOut(s / 1.6)
		csGlow(x + (((side * w) * k) * (0.2 + (csHash(i) * 0.8))), y - ((csHash(i + 9) * 26) * k), 26 + (34 * k), col, 0.42 * (1 - (s / 1.6)))

func csRing(x = null, y = null, r = null, squash = null, col = null, a = null, width = null):
	if (a <= 0.004 or r <= 0):
		return
	csCtx.strokeStyle = csRgb(col, a)
	csCtx.lineWidth = width
	csCtx.beginPath()
	csCtx.ellipse(x, y, r, r * squash, 0, 0, PI * 2)
	csCtx.stroke()

# The loop: a slowly turning rune dial. It hangs over The Veil and behind the throne.
func csDial(x = null, y = null, r = null, col = null, a = null, turn = null):
	if a <= 0.004:
		return
	var ctx = csCtx
	csRing(x, y, r, 1, col, a, 3)
	csRing(x, y, r * 0.8, 1, col, a * 0.7, 1.5)
	csRing(x, y, r * 0.42, 1, col, a * 0.5, 1.5)
	ctx.strokeStyle = csRgb(col, a * 0.7)
	ctx.lineWidth = 2
	for i in range(48):
		var an = (((i / 48.0) * PI) * 2) - (turn * 0.5)
		var r0 = (0.95 if JS.t(JS.mod(i, 4)) else 0.9)
		ctx.beginPath()
		ctx.moveTo(x + ((cos(an) * r) * r0), y + ((sin(an) * r) * r0))
		ctx.lineTo(x + (cos(an) * r), y + (sin(an) * r))
		ctx.stroke()
	ctx.font = JS.s(JS.round(r * 0.13)) + "px serif"
	ctx.textAlign = "center"
	ctx.textBaseline = "middle"
	ctx.fillStyle = csRgb(col, min(1, a * 1.5))
	for i in range(16):
		var an = (((i / 16.0) * PI) * 2) + turn
		ctx.save()
		ctx.translate(x + ((cos(an) * r) * 0.87), y + ((sin(an) * r) * 0.87))
		ctx.rotate(an + (PI / 2.0))
		ctx.fillText(CS_RUNES[i], 0, 0)
		ctx.restore()
	# Two hands, running backwards
	ctx.lineCap = "round"
	for hd in JS.iter([[(-turn) * 4, 0.74, 4], [(-turn) * 0.9, 0.5, 6]]):
		ctx.strokeStyle = csRgb(col, a)
		ctx.lineWidth = JS.idx(hd, 2)
		ctx.beginPath()
		ctx.moveTo(x, y)
		ctx.lineTo(x + ((cos(JS.idx(hd, 0)) * r) * JS.un(JS.idx(hd, 1))), y + ((sin(JS.idx(hd, 0)) * r) * JS.un(JS.idx(hd, 1))))
		ctx.stroke()
	ctx.lineCap = "butt"

func _csRows(id = null, el = null, bare = null):
	if (JS.eq(id, "dark") or JS.eq(id, "host")):
		return JS.arr((CS_DARK_HALF if JS.eq(id, "dark") else JS.concat(CS_HOST_HEAD, [JS.slice(CS_DARK_HALF, 17)]))).map(func(r = null): return JS.s(r) + JS.join(JS.reverse(JS.split(r, "")), ""))
	if JS.eq(id, "hero"):
		return (Sprites._plainCharSprite(Characters.playerCharId) if JS.t(bare) else Sprites.getPlayerCharSprite())
	if JS.eq(id, "young"):
		return SpriteData.SPRITE_CHAR_MAGE
	return Sprites.getEnemySprite({"element": el})

func _csFigArt(id = null, el = null, look = null, step_ = null, bare = null):
	var key = JS.s(id) + "|" + JS.s(el) + "|" + JS.s(look.id) + "|" + JS.s(step_) + "|" + JS.s((1 if JS.t(bare) else 0))
	if JS.t(JS.idx(_csFigs, key)):
		return JS.idx(_csFigs, key)
	var rows = _csRows(id, el, bare)
	var pal = Sprites.getElemPal(el)
	var robe = (JS.eq(id, "dark") or JS.eq(id, "host"))
	# drawn in the Game Master's own colours
	var cols = (26 if robe else 24)
	var cell = 8
	var n = len(rows)
	# Faces have see-through gaps in the battle sprites. Close them so scene light does not shine
	# through, and give the Arcanist two eyes: up close the gaps read as eyes and the middle as one.
	var _fn2 = func(row = null):
		var s0 = JS.indexOf(row, "s")
		var s1 = row.rfind("s")
		if ((robe or s0 < 0) or JS.indexOf(row, "e") < 0):
			return row
		var wide = JS.indexOf(row, "..ee..") >= 0
		var _fn1 = func(ch = null, c = null):
			if (c < s0 or c > s1):
				return ch
			return (("e" if wide else "s") if JS.eq(ch, ".") else ("s" if (wide and JS.eq(ch, "e")) else ch))
		return JS.join(JS.map(JS.split(row, ""), _fn1), "")
	var face = JS.arr(rows).map(_fn2)
	var _fn3 = func(r = null, c = null):
		if (((r < 0 or r >= n) or c < 0) or c >= cols):
			return "."
		if ((JS.t(step_) and r == (n - 1)) and (c < 10 if JS.eq(step_, 1) else c >= 10)):
			return "."
		var ch = JS.or_(JS.idx(JS.idx(face, r), c), ".")
		return ("." if (JS.t(bare) and JS.indexOf(Staffs.STAFF_CHARS, ch) >= 0) else ch)
	var at = _fn3
	var cv = document.createElement("canvas")
	cv.width = cols * cell
	cv.height = n * cell
	var g = cv.getContext("2d")
	for r in range(ceili(n)):
		for c in range(ceili(cols)):
			var ch = at.call(r, c)
			var hex = (JS.idx(CS_DARK_COL, ch) if robe else Sprites.charToColor(ch, pal))
			if not JS.t(hex):
				continue
			if (JS.eq(ch, "e") and not robe):
				hex = (JS.idx(pal, 3) if JS.eq(id, "guard") else "#1d1626")
			var col = csHex(hex)
			if not (JS.eq(ch, "e") and (robe or JS.eq(id, "guard"))):
				col = csMix(col, look.get("shade"), look.get("k"))
				if JS.eq(ch, "f"):
					col = csMix(col, look.get("rim"), 0.15)
				elif JS.eq(at.call(r, c + look.get("side")), "."):
					col = csMix(col, look.get("rim"), 0.72)
				elif JS.eq(at.call(r - 1, c), "."):
					col = csMix(col, look.get("rim"), 0.36)
				elif JS.eq(at.call(r, c - look.get("side")), "."):
					col = csMix(col, look.get("shade"), 0.35)
			g.fillStyle = csRgb(col, 1)
			g.fillRect(c * cell, r * cell, cell, cell)
	# prev: the last pose that was already on screen before this frame
	var last = JS.idx(_csFigLast, JS.s(id) + "|" + JS.s(el))
	var art = {
		"cv": cv,
		"cols": cols,
		"rows": n,
		"born": csSec,
		"prev": (last.get("prev") if (JS.t(last) and JS.eq(last.get("born"), csSec)) else last),
	}
	_csFigs[key] = art
	_csFigLast[JS.s(id) + "|" + JS.s(el)] = art
	return art

# Draws a figure standing at (x, y); px = size of one sprite pixel in units
func csFig(id = null, el = null, look = null, x = null, y = null, px = null, o = null):
	var op = JS.or_(o, {})
	var fresh = _csFigArt(id, el, look, JS.or_(op.get("step"), 0), (not (not JS.t(op.get("bare")))))
	# In the Godot build new artwork is blank until the next frame, so show the previous pose for one frame
	var art = (fresh.get("prev") if (JS.eq(fresh.get("born"), csSec) and JS.t(fresh.get("prev"))) else fresh)
	var w = art.get("cols") * px
	var h = art.get("rows") * px
	var ctx = csCtx
	ctx.save()
	if op.get("a") != null:
		ctx.globalAlpha = csClamp(op.get("a"), 0, 1)
	ctx.translate(x, y)
	if JS.t(op.get("rot")):
		ctx.translate(0, (-h) * 0.4)
		ctx.rotate(op.get("rot"))
		ctx.translate(0, h * 0.4)
	if JS.t(op.get("flip")):
		ctx.scale(-1, 1)
	ctx.drawImage(art.get("cv"), (-w) * 0.48, -h, w, h)
	ctx.restore()

# Walking frame and bob for a given walking speed (steps per second); amount 0 = standing still
func csStep(rate = null, moving = null):
	return ((JS.mod(floori(csSec * rate), 2)) + 1 if JS.t(moving) else 0)

func csBob(rate = null, px = null, moving = null):
	return (((-abs(sin((csSec * rate) * PI))) * px) * 1.4 if JS.t(moving) else 0)

func csShadow(x = null, y = null, w = null, a = null):
	csCtx.fillStyle = "rgba(0,0,0," + JS.s(a) + ")"
	csCtx.beginPath()
	csCtx.ellipse(x, y, w, w * 0.2, 0, 0, PI * 2)
	csCtx.fill()

# ── Scenery ───────────────────────────────────────────────────────────────────
func csBricks(g = null, x = null, y = null, w = null, h = null, bh = null, base = null, seed_ = null):
	g.fillStyle = csRgb(csMix(base, [0, 0, 0], 0.45), 1)
	g.fillRect(x, y, w, h)
	var bw = bh * 2.1
	var r = 0
	while (r * bh) < h:
		var c = -1
		while (c * bw) < w:
			var x0 = max(x, ((x + (c * bw)) + (bw / 2.0 if JS.t(JS.mod(r, 2)) else 0)) + 1)
			var x1 = min(x + w, ((x + ((c + 1) * bw)) + (bw / 2.0 if JS.t(JS.mod(r, 2)) else 0)) - 1)
			var y0 = (y + (r * bh)) + 1
			var y1 = min(y + h, (y + ((r + 1) * bh)) - 1)
			if ((x1 - x0) < 1 or (y1 - y0) < 1):
				c += 1
				continue
			var v = csHash((seed_ + (r * 31)) + (c * 7))
			g.fillStyle = csRgb((csMix(base, [255, 255, 255], (v - 0.5) * 0.14) if v > 0.5 else csMix(base, [0, 0, 0], (0.5 - v) * 0.5)), 1)
			g.fillRect(x0, y0, x1 - x0, y1 - y0)
			c += 1
		r += 1

func csArchPath(g = null, x = null, base = null, w = null, h = null):
	g.beginPath()
	g.moveTo(x - (w / 2.0), base)
	g.lineTo(x - (w / 2.0), (base - h) + (w / 2.0))
	g.arc(x, (base - h) + (w / 2.0), w / 2.0, PI, 0)
	g.lineTo(x + (w / 2.0), base)
	g.closePath()

func csPine(g = null, x = null, base = null, h = null, col = null, lit = null):
	g.fillStyle = csRgb(csMix(col, [0, 0, 0], 0.3), 1)
	g.fillRect(x - (h * 0.025), base - (h * 0.16), h * 0.05, h * 0.16)
	for i in range(5):
		var top = base - (h * (0.52 + (i * 0.12)))
		var bot = base - (h * (0.1 + (i * 0.155)))
		var hw = h * (0.24 - (i * 0.04))
		g.fillStyle = csRgb(col, 1)
		g.beginPath()
		g.moveTo(x, top)
		g.lineTo(x - hw, bot)
		g.lineTo(x - (hw * 0.4), bot - (h * 0.025))
		g.lineTo(x, bot + (h * 0.01))
		g.lineTo(x + (hw * 0.4), bot - (h * 0.025))
		g.lineTo(x + hw, bot)
		g.closePath()
		g.fill()
		if JS.t(lit):
			g.fillStyle = csRgb(lit, 0.5)
			g.beginPath()
			g.moveTo(x, top)
			g.lineTo(x + hw, bot)
			g.lineTo(x + (hw * 0.62), bot - (h * 0.012))
			g.closePath()
			g.fill()

# The great castle, 520 wide and 400 tall, standing on (x, base). open: 0 = gate shut, 1 = open
func csCastle(x = null, base = null, s = null, open = null):
	var ctx = csCtx
	csGlow(x, base - (230 * s), 520 * s, [190, 24, 60], 0.5 + (0.07 * sin(csSec * 0.8)))
	var _fn6 = func(g = null, w = null, h = null):
		g.scale(s, s)
		var stone = [66, 58, 84]
		var _fn4 = func(wx = null, wy = null, ww = null, seed_ = null, shade = null):
			csBricks(g, wx, wy, ww, 420 - wy, 11, csMix(stone, [12, 8, 24], shade), seed_)
			var i = 0
			while (i * 18) < (ww - 6):
				csBricks(g, wx + (i * 18), wy - 12, 11, 12, 11, csMix(stone, [12, 8, 24], shade), seed_ + i)
				i += 1
			var e = g.createLinearGradient(wx, 0, wx + ww, 0)
			e.addColorStop(0, "rgba(0,0,0,0.42)")
			e.addColorStop(0.35, "rgba(0,0,0,0)")
			e.addColorStop(1, "rgba(0,0,0,0.5)")
			g.fillStyle = e
			g.fillRect(wx, wy, ww, 420 - wy)
		var wall = _fn4
		var _fn5 = func(rx = null, ry = null, rw = null, rh = null):
			g.fillStyle = "#4c1a36"
			g.beginPath()
			g.moveTo(rx, ry - rh)
			g.lineTo(rx - (rw / 2.0), ry)
			g.lineTo(rx + (rw / 2.0), ry)
			g.closePath()
			g.fill()
			g.fillStyle = "rgba(0,0,0,0.35)"
			g.beginPath()
			g.moveTo(rx, ry - rh)
			g.lineTo(rx - (rw / 2.0), ry)
			g.lineTo(rx - (rw * 0.08), ry)
			g.closePath()
			g.fill()
		var roof = _fn5
		wall.call(10, 300, 90, 3, 0.35)
		wall.call(440, 300, 90, 5, 0.35)
		wall.call(234, 86, 72, 11, 0.3)
		roof.call(270, 78, 92, 72)
		wall.call(168, 190, 204, 17, 0.1)
		wall.call(92, 124, 84, 23, 0)
		roof.call(134, 114, 104, 84)
		wall.call(364, 124, 84, 29, 0)
		roof.call(406, 114, 104, 84)
		# Banners
		for b in JS.iter([[208, 214], [332, 214]]):
			g.fillStyle = "#8c1a34"
			g.beginPath()
			g.moveTo(JS.un(JS.idx(b, 0)) - 11, JS.idx(b, 1))
			g.lineTo(JS.un(JS.idx(b, 0)) + 11, JS.idx(b, 1))
			g.lineTo(JS.un(JS.idx(b, 0)) + 11, JS.un(JS.idx(b, 1)) + 62)
			g.lineTo(JS.idx(b, 0), JS.un(JS.idx(b, 1)) + 50)
			g.lineTo(JS.un(JS.idx(b, 0)) - 11, JS.un(JS.idx(b, 1)) + 62)
			g.closePath()
			g.fill()
			g.fillStyle = "#d9a441"
			g.fillRect(JS.un(JS.idx(b, 0)) - 3, JS.un(JS.idx(b, 1)) + 16, 6, 14)
		g.fillStyle = "#120a18"
		csArchPath(g, 270, 420, 84, 128)
		g.fill()
	csArt("castle" + JS.s(s), x - (270 * s), base - (420 * s), 540 * s, 420 * s, _fn6)
	# Windows
	var _arr7 = JS.iter([
		[134, 190, 20],
		[406, 190, 20],
		[270, 130, 16],
		[134, 270, 14],
		[406, 270, 14],
		[250, 236, 12],
		[290, 236, 12],
	])
	for i in range(len(_arr7)):
		var n = _arr7[i]
		var f = 0.8 + (0.2 * sin((csSec * (1.3 + (i * 0.23))) + (i * 2)))
		var wx = x + ((JS.un(JS.idx(n, 0)) - 270) * s)
		var wy = base + ((JS.un(JS.idx(n, 1)) - 420) * s)
		csGlow(wx, wy - ((JS.un(JS.idx(n, 2)) * 0.6) * s), (JS.un(JS.idx(n, 2)) * 3) * s, [255, 160, 60], 0.42 * f)
		ctx.fillStyle = csRgb([255, 196, 96], f)
		csArchPath(ctx, wx, wy, JS.un(JS.idx(n, 2)) * s, (JS.un(JS.idx(n, 2)) * 1.7) * s)
		ctx.fill()
	# Gate
	if open > 0:
		csGlow(x, base - (40 * s), 190 * s, [255, 150, 60], 0.55 * open)
		ctx.fillStyle = csRgb([255, 178, 92], 0.92 * open)
		csArchPath(ctx, x, base, 76 * s, 122 * s)
		ctx.fill()
	if open < 1:
		var dw = (38 * s) * (1 - open)
		var dh = 92 * s
		ctx.fillStyle = "#2c1a14"
		ctx.fillRect(x - (38 * s), base - dh, dw, dh)
		ctx.fillRect((x + (38 * s)) - dw, base - dh, dw, dh)
		ctx.fillStyle = "#6d5030"
		for k in JS.iter([0.2, 0.7]):
			ctx.fillRect(x - (38 * s), base - (dh * k), dw, 5 * s)
			ctx.fillRect((x + (38 * s)) - dw, base - (dh * k), dw, 5 * s)

# The Veil portal: a rune arch h tall standing on (x, base). power: 0 = dead stone, 1 = fully lit
func csPortal(x = null, base = null, h = null, power = null, vines = null):
	var ctx = csCtx
	var w = h * 0.74
	var pw = w * 0.17
	var inW = w - (pw * 2)
	var inH = h - pw
	var cy = base - (inH * 0.5)
	csGlow(x, cy, h * 1.25, [130, 60, 245], 0.55 * power)
	# Opening
	var g = ctx.createRadialGradient(x, cy, 0, x, cy, inH * 0.62)
	g.addColorStop(0, csRgb(csMix([14, 9, 24], [246, 222, 255], power), 1))
	g.addColorStop(0.25, csRgb(csMix([12, 8, 22], [188, 104, 255], power), 1))
	g.addColorStop(0.65, csRgb(csMix([9, 6, 18], [88, 28, 196], power), 1))
	g.addColorStop(1, csRgb(csMix([6, 4, 12], [28, 6, 76], power), 1))
	ctx.fillStyle = g
	csArchPath(ctx, x, base, inW + 4, inH + 2)
	ctx.fill()
	# Swirl
	if power > 0.05:
		ctx.lineCap = "round"
		for i in range(16):
			var k = csFrac((i / 16.0) - (csSec * 0.12))
			var a0 = (i * 2.4) + (csSec * (1.1 + (1 - k)))
			ctx.strokeStyle = csRgb(([214, 150, 255] if JS.t(JS.mod(i, 3)) else [255, 236, 255]), (power * sin(k * PI)) * 0.75)
			ctx.lineWidth = 1.5 + (k * 3.5)
			ctx.beginPath()
			ctx.ellipse(x, cy, (inW * 0.45) * k, (inH * 0.43) * k, 0, a0, a0 + 1.7)
			ctx.stroke()
		ctx.lineCap = "butt"
	# Stone
	var _fn8 = func(c = null, aw = null, ah = null):
		var mx = aw / 2.0
		var r = (w - pw) / 2.0
		var ay = (ah - h) + (w / 2.0)
		var stone = [84, 74, 104]
		for sd in JS.iter([-1, 1]):
			csBricks(c, (mx + (sd * r)) - (pw / 2.0), ay, pw, ah - ay, pw * 0.5, stone, 40 + (sd * 9))
			csBricks(c, (mx + (sd * r)) - (pw * 0.72), ah - (pw * 0.55), pw * 1.44, pw * 0.55, pw * 0.55, csMix(stone, [255, 255, 255], 0.08), 70 + sd)
			csBricks(c, (mx + (sd * r)) - (pw * 0.64), ay - (pw * 0.1), pw * 1.28, pw * 0.36, pw * 0.36, csMix(stone, [255, 255, 255], 0.12), 80 + sd)
		var n = 13
		for i in range(ceili(n)):
			var a0 = (PI + ((PI * i) / float(n))) + 0.012
			var a1 = (PI + ((PI * (i + 1)) / float(n))) - 0.012
			var v = csHash(i + 5)
			c.fillStyle = csRgb(csMix(stone, ([255, 255, 255] if i == 6 else [0, 0, 0]), (0.18 if i == 6 else v * 0.35)), 1)
			var ro = r + (pw * (0.72 if i == 6 else 0.5))
			var ri = r - (pw * 0.5)
			c.beginPath()
			c.moveTo(mx + (cos(a0) * ri), ay + (sin(a0) * ri))
			c.lineTo(mx + (cos(a0) * ro), ay + (sin(a0) * ro))
			c.lineTo(mx + (cos(a1) * ro), ay + (sin(a1) * ro))
			c.lineTo(mx + (cos(a1) * ri), ay + (sin(a1) * ri))
			c.closePath()
			c.fill()
		if JS.t(vines):
			c.lineCap = "round"
			for i in range(9):
				var sd = (1 if JS.t(JS.mod(i, 2)) else -1)
				var x0 = mx + (sd * (r + (((csHash(i) - 0.5) * pw) * 1.3)))
				c.strokeStyle = ("#24382c" if JS.t(JS.mod(i, 3)) else "#3a2a22")
				c.lineWidth = pw * (0.09 + (csHash(i + 3) * 0.12))
				c.beginPath()
				c.moveTo(x0, ah)
				c.quadraticCurveTo(x0 + ((sd * pw) * 0.7), ah - (h * 0.2), x0 - ((sd * pw) * 0.2), ah - (h * (0.25 + (csHash(i + 8) * 0.35))))
				c.stroke()
			c.lineCap = "butt"
	csArt("portal" + JS.s(h), x - (w * 0.62), base - (h * 1.06), w * 1.24, h * 1.06, _fn8)
	# Runes light up one after another
	var r = (w - pw) / 2.0
	var ay = (base - h) + (w / 2.0)
	ctx.font = "bold " + JS.s(JS.round(pw * 0.62)) + "px serif"
	ctx.textAlign = "center"
	ctx.textBaseline = "middle"
	for i in range(13):
		if i == 6:
			continue
		var an = PI + ((PI * (i + 0.5)) / 13.0)
		var lit = csRange(power, i / 16.0, (i / 16.0) + 0.2)
		var rx = x + (cos(an) * r)
		var ry = ay + (sin(an) * r)
		csGlow(rx, ry, pw * 0.9, [190, 110, 255], lit * 0.55)
		ctx.save()
		ctx.translate(rx, ry)
		ctx.rotate(an + (PI / 2.0))
		ctx.fillStyle = csRgb(csMix([40, 32, 54], [240, 214, 255], lit), 0.55 + ((0.45 * lit) * (0.75 + (0.25 * sin((csSec * 2) + i)))))
		ctx.fillText(CS_RUNES[i], 0, 0)
		ctx.restore()
	var ky = (base - h) - (pw * 0.08)
	csGlow(x, ky, pw * 1.6, [214, 130, 255], power * 0.8)
	ctx.fillStyle = csRgb(csMix([58, 46, 72], [236, 176, 255], power), 1)
	ctx.beginPath()
	ctx.moveTo(x, ky - (pw * 0.3))
	ctx.lineTo(x + (pw * 0.2), ky)
	ctx.lineTo(x, ky + (pw * 0.3))
	ctx.lineTo(x - (pw * 0.2), ky)
	ctx.closePath()
	ctx.fill()

# The staff on its own, standing with its foot at (x, y) before it is turned. len: its full length.
# rot turns it around its middle. The orb glows; glow: 0..1; col: the orb's colour, violet if left out
func csStaff(x = null, y = null, len_ = null, rot = null, glow = null, col = null):
	var u = len_ / 29.0
	var ctx = csCtx
	var c = (col if JS.t(col) else [220, 150, 255])
	ctx.save()
	ctx.translate(x, y - (len_ / 2.0))
	ctx.rotate(JS.or_(rot, 0))
	if glow > 0:
		csGlow(0, ((-len_) / 2.0) - u, u * 26, c, glow)
	ctx.fillStyle = "#8a5a2c"
	ctx.fillRect((-u) / 2.0, (-len_) / 2.0, u, len_)
	ctx.fillStyle = "#c98e4e"
	ctx.fillRect((-u) / 2.0, (-len_) / 2.0, u * 0.35, len_)
	ctx.fillStyle = csRgb(csMix(c, [255, 255, 255], 0.45), 1)
	ctx.fillRect(-u, ((-len_) / 2.0) - (u * 2), u * 2, u * 2)
	ctx.fillStyle = "#fff4ff"
	ctx.fillRect((-u) * 0.5, ((-len_) / 2.0) - (u * 1.5), u, u)
	ctx.restore()

# Title text that always fits the screen width
func csTitle(text = null, y = null, maxPx = null, frac = null, col = null, glow = null, a = null, blur = null):
	var ctx = csCtx
	ctx.save()
	ctx.globalAlpha = csClamp(a, 0, 1)
	ctx.textAlign = "center"
	ctx.textBaseline = "middle"
	var fs = maxPx
	ctx.font = "bold " + JS.s(fs) + "px 'Cinzel', serif"
	var w = ctx.measureText(text).width
	if w > (csW * frac):
		fs = floori(((fs * csW) * frac) / float(w))
		ctx.font = "bold " + JS.s(fs) + "px 'Cinzel', serif"
	ctx.shadowColor = glow
	ctx.shadowBlur = blur * csU
	ctx.fillStyle = col
	ctx.fillText(text, csW / 2.0, y)
	ctx.restore()
	return fs

# ── Captions ──────────────────────────────────────────────────────────────────
func _csWrap(text = null, maxW = null):
	var cur = [null]
	var rows = []
	cur[0] = ""
	for w in JS.iter(JS.split(text, " ")):
		if not JS.t(w):
			continue
		var next = (JS.s(cur[0]) + " " + JS.s(w) if JS.t(cur[0]) else w)
		if (JS.t(cur[0]) and csCtx.measureText(next).width > maxW):
			rows.append(cur[0])
			cur[0] = w
		else:
			cur[0] = next
	rows.append(cur[0])
	return rows

func _csCaption(caps = null, t = null, d = null):
	var line = JS.find(JS.or_(caps, []), func(c = null): return (t >= JS.un(JS.idx(c, 0)) and t <= JS.un(JS.idx(c, 1))))
	if not JS.t(line):
		return
	var ctx = csCtx
	var a = min(csRange((t - JS.un(JS.idx(line, 0))) * d, 0, 0.5), csRange((JS.un(JS.idx(line, 1)) - t) * d, 0, 0.45))
	# Sized in screen pixels so it stays readable on any device
	var px = csU / float(_csDpr())
	var fs = csClamp(window.innerHeight * 0.03, 16, 27) / float(px)
	var maxW = min(csW * 0.88, 1000 / float(px))
	var lh = fs * 1.42
	ctx.font = JS.s(fs) + "px 'Cinzel', serif"
	var rows = _csWrap(JS.idx(line, 2), maxW)
	# Even out the lines so the last one is not a single word
	if len(rows) > 1:
		var full = ctx.measureText(JS.idx(line, 2)).width / float(len(rows))
		var k = 1.05
		while k < 1.5:
			var even = _csWrap(JS.idx(line, 2), min(maxW, full * k))
			if len(even) == len(rows):
				rows = even
				break
			k += 0.07
	var bottom = csH - (csH * 0.1 if JS.t(csTall) else csH * 0.075)
	var top = bottom - (lh * len(rows))
	var g = ctx.createLinearGradient(0, top - (lh * 2), 0, csH)
	g.addColorStop(0, "rgba(3,2,10,0)")
	g.addColorStop(0.45, csRgb([3, 2, 10], 0.7 * a))
	g.addColorStop(1, csRgb([3, 2, 10], 0.9 * a))
	ctx.fillStyle = g
	ctx.fillRect(0, top - (lh * 2), csW, (csH - top) + (lh * 2))
	ctx.textAlign = "center"
	ctx.textBaseline = "middle"
	var _arr9 = JS.iter(rows)
	for i in range(len(_arr9)):
		var r = _arr9[i]
		var y = (top + (lh * (i + 0.5))) + ((1 - csOut(a)) * 6)
		ctx.fillStyle = csRgb([0, 0, 0], a * 0.8)
		ctx.fillText(r, csW / 2.0, y + (1.5 / float(px)))
		ctx.fillStyle = csRgb([240, 226, 190], a)
		ctx.fillText(r, csW / 2.0, y)

# ── Player ────────────────────────────────────────────────────────────────────
func _csDpr():
	return min(JS.or_(window.devicePixelRatio, 1), 2)

func _csResize():
	var w = window.innerWidth
	var h = window.innerHeight
	var dpr = _csDpr()
	var cw = max(1, JS.round(w * dpr))
	var ch = max(1, JS.round(h * dpr))
	if (_csCanvas.width == cw and _csCanvas.height == ch):
		return
	_csCanvas.width = cw
	_csCanvas.height = ch
	csTall = h > (w * 1.1)
	csU = min(ch / 720.0, cw / 560.0)
	csW = cw / float(csU)
	csH = ch / float(csU)
	csK = (1.25 if JS.t(csTall) else 1)
	_csLayers = {}

func _csTick(now = null):
	if not JS.t(_csPlaying):
		return
	# Clamped so that switching away and back does not jump ahead
	var dt = csClamp((now - _csLast) / 1000.0, 0, 0.1)
	_csLast = now
	_csT += dt
	csSec += dt
	CutsceneAudio.csaSync(_csT)
	if _csT >= JS.idx(_csScenes, _csIdx).get("d"):
		if (_csIdx + 1) >= len(_csScenes):
			csEnd()
			return
		_csGoto(_csIdx + 1)
	_csResize()
	_csPaint(JS.idx(_csScenes, _csIdx), _csT)
	# In the Godot build new artwork is blank until the next frame. So on the frame of a cut the new
	# scene is painted once to make its art, and the old one goes on top of it.
	if JS.t(_csOld):
		var art = _csLayers
		var old = _csOld
		_csOld = null
		if JS.t(old.get("scene")):
			_csLayers = old.get("art")
			_csPaint(old.get("scene"), old.get("sec"))
			_csLayers = art
		else:
			csCtx.fillStyle = "#000"
			csCtx.fillRect(0, 0, csW, csH)
	_csRaf = JS.requestAnimationFrame(_csTick)

func _csPaint(sc = null, sec = null):
	var t = csClamp(sec / float(sc.get("d")), 0, 1)
	csFlat()
	csCtx.globalAlpha = 1
	csCtx.clearRect(0, 0, csW, csH)
	csCam(0, 0, 1, 0, 0)
	JS.callm(sc, "draw", [t, sec])
	csFlat()
	csCtx.globalAlpha = 1
	# Soft vignette, thin film bars
	var v = csCtx.createRadialGradient(csW / 2.0, csH / 2.0, min(csW, csH) * 0.35, csW / 2.0, csH / 2.0, max(csW, csH) * 0.72)
	v.addColorStop(0, "rgba(2,1,8,0)")
	v.addColorStop(1, "rgba(2,1,8,0.62)")
	csCtx.fillStyle = v
	csCtx.fillRect(0, 0, csW, csH)
	csCtx.fillStyle = "#000"
	csCtx.fillRect(0, 0, csW, csH * 0.045)
	csCtx.fillRect(0, csH * 0.955, csW, csH * 0.045)
	_csCaption(sc.get("caps"), t, sc.get("d"))

func _csGoto(i = null):
	_csOld = {"scene": JS.idx(_csScenes, _csIdx), "sec": min(_csT, JS.idx(_csScenes, _csIdx).get("d")), "art": _csLayers}
	_csIdx = i
	_csT = 0
	if not JS.t(JS.idx(_csScenes, i).get("keep")):
		_csLayers = {}
	CutsceneAudio.csaScene(JS.idx(_csScenes, i).get("snd"))

func _csNext():
	if (not JS.t(_csPlaying) or csSec < 0.35):
		return
	# ignore the tap that opened the cutscene
	if (_csIdx + 1) >= len(_csScenes):
		csEnd()
	else:
		_csGoto(_csIdx + 1)

func _csKey(e = null):
	if e.get("key") == "Escape":
		csEnd()
	elif not JS.t(e.get("repeat")):
		_csNext()

func _csSkip(e = null):
	e.stopPropagation()
	csEnd()

func csEnd():
	if not JS.t(_csPlaying):
		return
	_csPlaying = false
	JS.cancelAnimationFrame(_csRaf)
	_csLayers = {}
	_csFigs = {}
	_csFigLast = {}
	_csScreen.removeEventListener("click", _csNext)
	document.removeEventListener("keydown", _csKey)
	if JS.t(_csSkipEl):
		_csSkipEl.removeEventListener("click", _csSkip)
	var done = _csOnDone
	_csOnDone = null
	CutsceneAudio.csaClose((not JS.t(done)))
	# with a callback, whatever opens next starts its own music
	_csScreen.style.display = "none"
	if JS.t(done):
		done.call()

func csPlay(scenes = null, onDone = null):
	_csScreen = document.getElementById("cutscene-screen")
	_csCanvas = document.getElementById("cutscene-canvas")
	if (not JS.t(_csScreen) or not JS.t(_csCanvas)):
		if JS.t(onDone):
			onDone.call()
		return
	_csOnDone = JS.or_(onDone, null)
	_csScenes = scenes
	_csIdx = 0
	_csT = 0
	csSec = 0
	_csOld = {"scene": null, "sec": 0, "art": null}
	_csLayers = {}
	_csFigs = {}
	_csFigLast = {}
	_csCalm = (not (not JS.t(window.matchMedia("(prefers-reduced-motion: reduce)").get("matches"))))
	_csScreen.style.display = "block"
	csCtx = _csCanvas.getContext("2d")
	_csCanvas.width = 1
	# forces _csResize to lay the picture out again
	_csResize()
	# The label in the corner becomes a real Skip button
	_csSkipEl = _csScreen.lastElementChild
	if (JS.t(_csSkipEl) and not JS.eq(_csSkipEl, _csCanvas)):
		_csSkipEl.textContent = "SKIP  »"
		_csSkipEl.style.cssText = "position:absolute;top:calc(10px + env(safe-area-inset-top, 0px));right:12px;padding:12px 18px;color:#e8dcc0;background:rgba(10,6,24,0.55);border:1px solid rgba(200,170,255,0.35);border-radius:6px;font-size:.8rem;font-family:'Cinzel',serif;letter-spacing:.12em;cursor:pointer;"
		_csSkipEl.addEventListener("click", _csSkip)
	_csScreen.addEventListener("click", _csNext)
	document.addEventListener("keydown", _csKey)
	_csPlaying = true
	CutsceneAudio.csaOpen(JS.arr(JS.arr(scenes).filter(func(sc = null): return JS.t(sc.get("snd")))).map(func(sc = null): return sc.get("snd")))
	CutsceneAudio.csaScene(JS.idx(scenes, 0).get("snd"))
	_csLast = JS.now()
	_csRaf = JS.requestAnimationFrame(_csTick)
