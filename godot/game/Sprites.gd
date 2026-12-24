# Sprites — generated from js/rendering/sprites.js by tools/js2gd.js
extends Node

# ═══ POSITIONS ════════════════════════════════════════════════════════════════
# Pixels per sprite pixel. _fitBattle picks them for the size of the screen.
var P_SCALE = 4
var E_SCALE = 3
var S_SCALE = 3
var _playerFeet = 0
# y of the ground under the player
var _enemyFeet = 0
var SPRITE_TREANT_FOE = null
# ═══ MAIN RENDER ══════════════════════════════════════════════════════════════
var _battleFrame = 0
# ═══ LOOP ══════════════════════════════════════════════════════════════════════
var _battleRAF = null

func _boot():
	# Treants on the enemy side stand as tall as a wizard, so the small summon sprite is doubled
	SPRITE_TREANT_FOE = JS.flat(JS.map(SpriteData.SPRITE_TREANT, SPRITE_TREANT_FOE_2))

# ===== sprites.js =====
# ─── SPRITES.JS — Pixel art battlefield canvas ────────────────────────────────
# Pokemon-style battlefield: player back-left, enemies front-right.
# Canvas renders continuously via rAF loop.
# Static sprite data lives in js/data/sprite_data.js (loaded first).
# ═══ PALETTE LOOKUPS ══════════════════════════════════════════════════════════
func getElemPal(element = null):
	var el = (JS.idx(JS.split(element, JS.re("[\\/\\s]", "")), 0) if JS.t(element) else "Neutral")
	return JS.or_(JS.idx(SpriteData.EL_PAL, el), SpriteData.EL_PAL.get("Neutral"))

func getBGTone(element = null):
	var el = (JS.idx(JS.split(element, JS.re("[\\/\\s]", "")), 0) if JS.t(element) else "Neutral")
	return JS.or_(JS.idx(SpriteData.BG_TONES, el), SpriteData.BG_TONES.get("Neutral"))

func getElemHatSprite(element = null):
	return JS.or_(JS.idx(SpriteData.ELEM_HAT_SPRITES, element), SpriteData.ELEM_HAT_SPRITES.get("Fire"))

# ═══ DRAWING ══════════════════════════════════════════════════════════════════
func charToColor(c = null, pal = null):
	match c:
		"1":
			return JS.idx(pal, 0)
		"2":
			return JS.idx(pal, 1)
		"3":
			return JS.idx(pal, 2)
		"4":
			return JS.idx(pal, 3)
		"h":
			return JS.idx(pal, 1)
		"s":
			return SpriteData.SKIN_C
		"e":
			return SpriteData.EYE_C
		"b":
			return SpriteData.BOOT_C
		"w":
			return SpriteData.BEARD_C
		"f":
			# white beard
			return SpriteData.STAFF_C
		"g":
			# wooden staff
			return JS.idx(pal, 3)
		"A", "B", "C", "D", "E", "F", "G", "V", "W", "X", "Y", "Z":
			# staff glow — matches element highlight
			return Staffs.staffTint(c, SpriteData.STAFF_C)
		_:
			# staff parts
			return null

# Hand-optimised: sprites are cached as textures instead of being drawn pixel by pixel each frame.
func drawSprite(ctx = null, rows = null, x = null, y = null, scale_ = null, pal = null, cols = null, flipH = null):
	cols = JS.or_(cols, 12)
	var key = hash([pal, Staffs.currentStaff().slots])   # staff parts have their own tints
	var colors = _sprite_pal_cache.get(key)
	if colors == null:
		colors = {}
		for ch in ["1", "2", "3", "4", "h", "s", "e", "b", "w", "f", "g", "A", "B", "C", "D", "E", "F", "G", "V", "W", "X", "Y", "Z"]:
			var c = charToColor(ch, pal)
			if JS.t(c): colors[ch] = c
		if _sprite_pal_cache.size() > 200: _sprite_pal_cache.clear()
		_sprite_pal_cache[key] = colors
	ctx.drawPixelRows(rows, x, y, scale_, colors, cols, JS.t(flipH))

# ═══ BACKGROUND ══════════════════════════════════════════════════════════════
# Where the ground meets the sky in a battle, as a part of the height
func _horizonFrac():
	return 0.36

# ═══ CHARACTER SPRITE SELECTOR ════════════════════════════════════════════════
# The wizard as drawn, before the staff's parts are added
func _plainCharSprite(id = null):
	if (JS.eq(id, "battlemage") or JS.eq(id, "warrior")):
		return SpriteData.SPRITE_CHAR_WARRIOR
	if (JS.eq(id, "hexblade") or JS.eq(id, "rogue")):
		return SpriteData.SPRITE_CHAR_ROGUE
	return SpriteData.SPRITE_CHAR_MAGE

func getPlayerCharSprite(charId = null):
	var id = (charId if charId != null else Characters.playerCharId)
	return Staffs.staffSprite(_plainCharSprite(id), (JS.eq(id, "hexblade") or JS.eq(id, "rogue")))

# y of the ground under the back row of enemies
# The player stands close, just above their own panel. Enemies stand further back, below the turn
# order. Several enemies fan out sideways, every other one a little closer.
func _fitBattle(W = null, H = null, count = null):
	if (W < 700 and H > W):
		# phone held upright
		P_SCALE = (3 if H < 720 else 4)
		E_SCALE = (3 if (count > 2 or H < 720) else 4)
		_enemyFeet = JS.round(H * 0.41)
		_playerFeet = H - 306
	elif H < 520:
		# phone held sideways
		P_SCALE = 3
		E_SCALE = 3
		_enemyFeet = JS.round(H * 0.5)
		_playerFeet = H - 104
	else:
		P_SCALE = max(4, min(8, JS.round(H / 125.0)))
		E_SCALE = max(3, P_SCALE - (2 if count > 2 else 1))
		_enemyFeet = JS.round(H * 0.5)
		_playerFeet = H - 168
	S_SCALE = max(3, P_SCALE - 2)

func playerSpritePos(W = null, H = null):
	_fitBattle(W, H, len(JS.or_(State.combat.get("enemies"), [])))
	var rows = getPlayerCharSprite()
	var sw = 24 * P_SCALE
	var sh = len(rows) * P_SCALE
	return {"x": JS.round((W * 0.05 if W < 700 else W * 0.17)), "y": _playerFeet - sh, "w": sw, "h": sh}

func getEnemySprite(e = null):
	if (JS.t(e) and JS.t(e.get("isTreant"))):
		return SPRITE_TREANT_FOE
	var el = JS.or_((e.get("element") if JS.t(e) else e), "")
	if (el == "Fire" or el == "Lightning"):
		return SpriteData.SPRITE_WIZ_A
	if (el == "Water" or el == "Ice"):
		return SpriteData.SPRITE_WIZ_B
	if (el == "Earth" or el == "Nature"):
		return SpriteData.SPRITE_WIZ_C
	if (el == "Plasma" or el == "Air"):
		return SpriteData.SPRITE_WIZ_D
	return SpriteData.SPRITE_WIZ_A

func enemySpritePos(idx = null, allEnemies = null, W = null, H = null):
	var n = len(allEnemies)
	_fitBattle(W, H, n)
	var e = JS.idx(allEnemies, idx)
	var rows = getEnemySprite(e)
	var sw = 24 * E_SCALE
	var sh = len(rows) * E_SCALE
	var narrow = W < 700
	var areaX = W * ((0.42 if narrow else 0.5) if n <= 1 else (0.1 if narrow else max(0.3, 0.46 - ((n - 1) * 0.06))))
	var areaW = W * (0.36 if n <= 1 else (0.8 if narrow else min(0.62, 0.3 + ((n - 1) * 0.12))))
	var xFrac = (0.5 if n <= 1 else idx / float(max(n - 1, 1)))
	# Alternate depth: even-idx slightly further back (higher Y), odd slightly closer
	var depthOffset = ((0 if (JS.mod(idx, 2)) == 0 else JS.round(H * 0.05)) if n > 1 else 0)
	var groundBottom = _enemyFeet + depthOffset
	return {"x": JS.round(areaX + (xFrac * (areaW - sw))), "y": groundBottom - sh, "w": sw, "h": sh, "rows": rows}

func summonSpritePos(idx = null, W = null, H = null):
	# Summons stand just to the right of the player
	var pp = playerSpritePos(W, H)
	var sw = 12 * S_SCALE
	var sh = len(SpriteData.SPRITE_TREANT) * S_SCALE
	return {"x": ((pp.get("x") + pp.get("w")) + 8) + (idx * (sw + 6)), "y": _playerFeet - sh, "w": sw, "h": sh}

# The staff held by a wizard who carries a part you can win
func _drawCarriedStaff(ctx = null, x = null, y = null, rows = null, partId = null, t = null):
	var part = JS.idx(Staffs.STAFF_PARTS, partId)
	var s = E_SCALE
	var h = len(rows) * s
	# In place of the staff they already hold, if they have one
	var own = JS.indexOf(JS.idx(rows, 3), "f")
	var top = (y if own >= 0 else y + (s * 4))
	var cx = x + ((own if own >= 0 else 1) * s)
	ctx.fillStyle = SpriteData.STAFF_C
	ctx.fillRect(cx, top + s, s, ((y + h) - top) - s)
	ctx.save()
	ctx.globalAlpha = 0.28 + (0.12 * sin(t * 0.08))
	ctx.fillStyle = JS.idx(Staffs.STAFF_COLORS, part.get("color")).get("hex")
	ctx.beginPath()
	ctx.arc(cx + (s / 2.0), top + (s * 2), s * 4.5, 0, PI * 2)
	ctx.fill()
	ctx.restore()
	# The part sits in the wooden fork at the top
	var colors = {
		"B": part.get("tint"),
		"W": StaffArt.saShade(part.get("tint"), -0.45),
		"G": "#fff4d0",
		"f": SpriteData.STAFF_C,
		"F": StaffArt.saShade(SpriteData.STAFF_C, -0.35),
	}
	var _arr1 = JS.iter(["f.B.F", "fBGWF", "ffWFF", ".ffF."])
	for r in range(len(_arr1)):
		var line = _arr1[r]
		for c in range(5):
			if JS.eq(JS.idx(line, c), "."):
				continue
			ctx.fillStyle = JS.idx(colors, line[c])
			ctx.fillRect(cx + ((c - 2) * s), top + (r * s), s, s)

# ═══ HIT FLASH ════════════════════════════════════════════════════════════════
func triggerHitFlash(defenderSide = null, enemyIdx = null):
	if not JS.t(State.combat.get("hitFlashes")):
		State.combat.hitFlashes = []
	State.combat.get("hitFlashes").append({
		"side": defenderSide,
		"idx": (enemyIdx if enemyIdx != null else State.combat.get("activeEnemyIdx")),
		"frames": 10,
		"color": ("#FF3322" if JS.eq(defenderSide, "player") else "#FFAA33"),
	})

# ═══ FLOATING AURA (deck mode) ════════════════════════════════════════════════
# Drawn beneath the enemy sprite when they're levitating above the horizon.
func _drawFloatAura(ctx = null, cx = null, cy = null, r = null, element = null, t = null):
	var el = JS.idx(JS.split(JS.or_(element, ""), "/"), 0)
	ctx.save()
	match el:
		"Fire":
			# Pulsing ember ring
			var pulse = 0.55 + (0.3 * sin(t * 0.11))
			var g = ctx.createRadialGradient(cx, cy, r * 0.1, cx, cy, r)
			g.addColorStop(0, "rgba(255,120,0," + JS.s(pulse) + ")")
			g.addColorStop(0.55, "rgba(220,50,0," + JS.s(pulse * 0.6) + ")")
			g.addColorStop(1, "rgba(180,20,0,0)")
			ctx.fillStyle = g
			ctx.beginPath()
			ctx.ellipse(cx, cy, r, r * 0.28, 0, 0, PI * 2)
			ctx.fill()
			# Ember sparks orbiting
			for i in range(5):
				var a = JS.mod((t * 0.04) + (i * 1.26), PI * 2)
				var sx = cx + ((cos(a) * r) * 0.8)
				var sy = cy + ((sin(a) * r) * 0.22)
				var bright = 0.5 + (0.5 * sin((t * 0.09) + (i * 1.7)))
				ctx.fillStyle = "rgba(255," + JS.s(JS.round(80 + (80 * bright))) + ",0," + JS.toFixed(bright, 2) + ")"
				ctx.fillRect(JS.round(sx), JS.round(sy), 2, 2)
		"Water":
			# Rippling water rings
			for ring in range(3):
				var phase = JS.mod((t * 0.05) + (ring * 0.7), 1)
				var rr = r * (0.4 + (phase * 0.6))
				var alpha = (1 - phase) * 0.55
				ctx.strokeStyle = "rgba(80,180,220," + JS.toFixed(alpha, 2) + ")"
				ctx.lineWidth = 1.5
				ctx.beginPath()
				ctx.ellipse(cx, cy, rr, rr * 0.25, 0, 0, PI * 2)
				ctx.stroke()
		"Ice":
			# Snowflake arms radiating out
			var numArms = 6
			ctx.strokeStyle = "rgba(180,230,255,0.7)"
			ctx.lineWidth = 1
			for i in range(ceili(numArms)):
				var a = (((i / float(numArms)) * PI) * 2) + (t * 0.012)
				var x1 = cx + ((cos(a) * r) * 0.15)
				var y1 = cy + ((sin(a) * r) * 0.04)
				var x2 = cx + ((cos(a) * r) * 0.9)
				var y2 = cy + ((sin(a) * r) * 0.24)
				ctx.beginPath()
				ctx.moveTo(x1, y1)
				ctx.lineTo(x2, y2)
				ctx.stroke()
				# crossbars
				var mx = cx + ((cos(a) * r) * 0.55)
				var my = cy + ((sin(a) * r) * 0.15)
				var pa = a + (PI * 0.5)
				ctx.beginPath()
				ctx.moveTo(mx + ((cos(pa) * r) * 0.12), my + ((sin(pa) * r) * 0.03))
				ctx.lineTo(mx - ((cos(pa) * r) * 0.12), my - ((sin(pa) * r) * 0.03))
				ctx.stroke()
			# Glow disk
			var ig = ctx.createRadialGradient(cx, cy, 0, cx, cy, r * 0.5)
			ig.addColorStop(0, "rgba(200,240,255,0.35)")
			ig.addColorStop(1, "rgba(160,210,255,0)")
			ctx.fillStyle = ig
			ctx.beginPath()
			ctx.ellipse(cx, cy, r * 0.5, r * 0.13, 0, 0, PI * 2)
			ctx.fill()
		"Lightning":
			# Electric arc ring with crackling spokes
			var arcAlpha = 0.5 + (0.4 * sin(t * 0.18))
			ctx.strokeStyle = "rgba(180,160,255," + JS.toFixed(arcAlpha, 2) + ")"
			ctx.lineWidth = 1.5
			ctx.beginPath()
			ctx.ellipse(cx, cy, r, r * 0.26, 0, 0, PI * 2)
			ctx.stroke()
			# Lightning spokes
			for i in range(6):
				if (JS.mod(t + (i * 7), 12)) > 4:
					continue
				var a = (((i / 6.0) * PI) * 2) + (t * 0.03)
				ctx.strokeStyle = "rgba(220,210,255,0.85)"
				ctx.lineWidth = 1
				ctx.beginPath()
				ctx.moveTo(cx + ((cos(a) * r) * 0.2), cy + ((sin(a) * r) * 0.05))
				ctx.lineTo(cx + ((cos(a + 0.15) * r) * 0.7), cy + ((sin(a + 0.15) * r) * 0.18))
				ctx.lineTo(cx + ((cos(a) * r) * 0.95), cy + ((sin(a) * r) * 0.25))
				ctx.stroke()
		"Earth":
			# Floating stone disk
			var eg = ctx.createRadialGradient(cx, cy, r * 0.1, cx, cy, r)
			eg.addColorStop(0, "rgba(110,70,30,0.75)")
			eg.addColorStop(0.6, "rgba(80,50,20,0.5)")
			eg.addColorStop(1, "rgba(60,35,10,0)")
			ctx.fillStyle = eg
			ctx.beginPath()
			ctx.ellipse(cx, cy, r, r * 0.27, 0, 0, PI * 2)
			ctx.fill()
			# Rock cracks
			ctx.strokeStyle = "rgba(50,30,8,0.6)"
			ctx.lineWidth = 1
			for i in range(4):
				var a = (((i / 4.0) * PI) * 2) + 0.4
				ctx.beginPath()
				ctx.moveTo(cx + ((cos(a) * r) * 0.15), cy + ((sin(a) * r) * 0.04))
				ctx.lineTo(cx + ((cos(a + 0.3) * r) * 0.7), cy + ((sin(a + 0.3) * r) * 0.19))
				ctx.stroke()
		"Nature":
			# Vine/leaf circle
			var ng = ctx.createRadialGradient(cx, cy, 0, cx, cy, r)
			ng.addColorStop(0, "rgba(60,160,40,0.4)")
			ng.addColorStop(1, "rgba(30,100,15,0)")
			ctx.fillStyle = ng
			ctx.beginPath()
			ctx.ellipse(cx, cy, r, r * 0.26, 0, 0, PI * 2)
			ctx.fill()
			# Leaf pips orbiting
			for i in range(6):
				var a = JS.mod((t * 0.025) + (i * 1.047), PI * 2)
				var lx = cx + ((cos(a) * r) * 0.78)
				var ly = cy + ((sin(a) * r) * 0.21)
				ctx.fillStyle = ("rgba(80,180,40,0.75)" if (JS.mod(i, 2)) == 0 else "rgba(50,140,25,0.6)")
				ctx.fillRect(JS.round(lx) - 1, JS.round(ly) - 1, 3, 3)
		"Plasma":
			# Rotating dual-ring
			for ring in range(2):
				var spin = t * (0.05 if ring == 0 else -0.03)
				var rr = r * (1.0 if ring == 0 else 0.55)
				var alpha = 0.5 + (0.3 * sin((t * 0.1) + ring))
				ctx.strokeStyle = ("rgba(180,60,255," + JS.toFixed(alpha, 2) + ")" if ring == 0 else "rgba(120,220,255," + JS.toFixed(alpha, 2) + ")")
				ctx.lineWidth = (2 if ring == 0 else 1)
				ctx.beginPath()
				ctx.ellipse(cx + (cos(spin) * 2), cy + ((sin(spin) * r) * 0.04), rr, rr * 0.25, spin * 0.1, 0, PI * 2)
				ctx.stroke()
		"Air":
			# Swirling wind spiral
			for i in range(4):
				var a = JS.mod((t * 0.06) + (i * 1.57), PI * 2)
				var rr = r * (0.3 + (i * 0.18))
				var alpha = 0.2 + (0.15 * sin((t * 0.08) + i))
				ctx.strokeStyle = "rgba(200,220,240," + JS.toFixed(alpha, 2) + ")"
				ctx.lineWidth = 1
				ctx.beginPath()
				ctx.ellipse(cx, cy, rr, rr * 0.25, a, 0, PI * 1.4)
				ctx.stroke()
		_:
			# Neutral: simple soft glow
			var dg = ctx.createRadialGradient(cx, cy, 0, cx, cy, r)
			dg.addColorStop(0, "rgba(200,180,120,0.45)")
			dg.addColorStop(1, "rgba(160,130,80,0)")
			ctx.fillStyle = dg
			ctx.beginPath()
			ctx.ellipse(cx, cy, r, r * 0.26, 0, 0, PI * 2)
			ctx.fill()
	ctx.restore()

func renderBattlefield():
	if JS.hooks.has("renderBattlefield"):
		return JS.run_hook("renderBattlefield", [])
	var canvas = document.getElementById("battle-canvas")
	if (not JS.t(canvas) or not JS.t(canvas.get("width"))):
		return
	var ctx = canvas.getContext("2d")
	var W = canvas.width
	var H = canvas.height
	_battleFrame += 1
	var t = _battleFrame
	ctx.clearRect(0, 0, W, H)
	BattleArena.drawBattleArena(ctx, W, H)
	var allE = JS.or_(State.combat.get("enemies"), [])
	BattleFx.battleFxGround(ctx, W, H)
	# ── Player idle animation ──
	# Gentle bob + very subtle lean (breathe cycle ~2s at 60fps)
	var playerBob = JS.round(sin(t * 0.055) * 2)
	# ±2px vertical
	var playerLean = JS.round(sin(t * 0.028) * 1)
	# ±1px horizontal drift
	var pp = playerSpritePos(W, H)
	var px = (pp.get("x") + playerLean) + BattleFx.battleFxShift("player", 0)
	var py = pp.get("y") + playerBob
	ctx.save()
	ctx.globalAlpha = 0.28 - (abs(playerBob) * 0.02)
	ctx.fillStyle = "#000"
	ctx.beginPath()
	ctx.ellipse(px + (pp.get("w") / 2.0), (pp.get("y") + pp.get("h")) + 3, pp.get("w") * 0.38, 5, 0, 0, PI * 2)
	ctx.fill()
	ctx.restore()
	var rows = getPlayerCharSprite()
	var colorMap = Characters.getWizColorMap()
	JS.drawPixelRows(ctx, rows, px, py, P_SCALE, colorMap, 24)
	# ── Enemies ──
	var _arr2 = JS.iter(allE)
	for i in range(len(_arr2)):
		var e = _arr2[i]
		var ep = enemySpritePos(i, allE, W, H)
		var ePal = getElemPal(JS.or_(e.get("element"), "Neutral"))
		# Enemy sway — out of phase with player, slightly faster, each enemy offset
		var phaseOff = i * 1.3
		var enemyBob = (JS.round(sin((t * 0.07) + phaseOff) * 2) if JS.t(e.get("alive")) else 0)
		var enemySway = (JS.round(sin((t * 0.04) + phaseOff) * 1) if JS.t(e.get("alive")) else 0)
		var ex = (ep.get("x") + enemySway) + BattleFx.battleFxShift("enemy", i)
		var ey = ep.get("y") + enemyBob
		if JS.t(e.get("alive")):
			ctx.save()
			ctx.globalAlpha = 0.22
			ctx.fillStyle = "#000"
			ctx.beginPath()
			ctx.ellipse(ep.get("x") + (ep.get("w") / 2.0), (ep.get("y") + ep.get("h")) + 3, ep.get("w") * 0.36, 4, 0, 0, PI * 2)
			ctx.fill()
			ctx.restore()
		ctx.save()
		if not JS.t(e.get("alive")):
			ctx.globalAlpha = BattleFx.battleFxGhost(i)
		drawSprite(ctx, getEnemySprite(e), ex, ey, E_SCALE, ePal, 24)
		if JS.t(e.get("_staffPart")):
			_drawCarriedStaff(ctx, ex, ey, getEnemySprite(e), e.get("_staffPart"), t)
		ctx.restore()
		if JS.t(e.get("alive")):
			if (JS.eq(i, State.combat.get("targetIdx")) and JS.t(State.combat.get("playerTurn"))):
				BattleFx.battleFxTarget(ctx, ep.get("x") + (ep.get("w") / 2.0), ep.get("y"))
	# ── Summons ──
	var _arr3 = JS.iter(JS.arr(JS.or_(State.combat.get("summons"), [])).filter(func(s = null): return s.get("hp") > 0))
	for i in range(len(_arr3)):
		var sp = summonSpritePos(i, W, H)
		ctx.save()
		ctx.globalAlpha = 0.22
		ctx.fillStyle = "#000"
		ctx.beginPath()
		ctx.ellipse(sp.get("x") + (sp.get("w") / 2.0), (sp.get("y") + sp.get("h")) + 3, sp.get("w") * 0.32, 4, 0, 0, PI * 2)
		ctx.fill()
		ctx.restore()
		drawSprite(ctx, SpriteData.SPRITE_TREANT, sp.get("x"), sp.get("y"), S_SCALE, getElemPal("Nature"))
	# ── Hit flashes ──
	if (JS.t(State.combat.get("hitFlashes")) and JS.t(len(State.combat.get("hitFlashes")))):
		for flash in JS.iter(State.combat.get("hitFlashes")):
			if flash.get("frames") <= 0:
				continue
			var rect = (playerSpritePos(W, H) if JS.eq(flash.get("side"), "player") else enemySpritePos(flash.get("idx"), allE, W, H))
			ctx.save()
			ctx.globalAlpha = (flash.get("frames") / 10.0) * 0.6
			ctx.fillStyle = flash.get("color")
			ctx.fillRect(rect.get("x"), rect.get("y"), rect.get("w"), rect.get("h"))
			ctx.restore()
			flash.frames -= 1
		State.combat.hitFlashes = JS.arr(State.combat.get("hitFlashes")).filter(func(f = null): return f.get("frames") > 0)
	# ── Spell / effect animations ──
	Animations.tickAnims(ctx, W, H)
	BattleFx.battleFxTick(ctx, W, H)

func startBattleLoop():
	if JS.t(_battleRAF):
		JS.cancelAnimationFrame(_battleRAF)
	var loop = [null]
	var _fn4 = func():
		renderBattlefield()
		_battleRAF = JS.requestAnimationFrame(loop[0])
	loop[0] = _fn4
	loop[0].call()

func stopBattleLoop():
	if JS.t(_battleRAF):
		JS.cancelAnimationFrame(_battleRAF)
		_battleRAF = null

func initBattleCanvas():
	var canvas = document.getElementById("battle-canvas")
	if not JS.t(canvas):
		return
	var arena = canvas.parentElement
	var w = JS.or_((arena.offsetWidth if JS.t(arena) else 0), 480)
	var h = JS.orf((arena.offsetHeight if JS.t(arena) else 0), func(): return JS.round(w * 0.38))
	canvas.width = w
	canvas.height = max(160, h)
	# Stretch canvas CSS to fill the arena
	canvas.style.width = "100%"
	canvas.style.height = "100%"
	# Re-size on container resize (mobile orientation change, browser bar show/hide)
	if (JS.t(arena) and not JS.t(arena.get("_battleResizeObserver"))):
		var _fn5 = func():
			var nw = JS.or_(arena.get("offsetWidth"), 480)
			var nh = max(160, (arena.get("offsetHeight") if JS.t(arena.get("offsetHeight")) else JS.round(nw * 0.38)))
			if (nw != canvas.width or nh != canvas.height):
				canvas.width = nw
				canvas.height = nh
				UI.renderEnemyCards()
		arena._battleResizeObserver = JSResizeObserver.new(_fn5)
		arena.get("_battleResizeObserver").observe(arena)

func SPRITE_TREANT_FOE_2(row = null):
	var wide = JS.join(JS.arr(JS.split(row, "")).map(func(c = null): return c + c), "")
	return [wide, wide]

var _sprite_pal_cache := {}
