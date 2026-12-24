# LobbyArt — generated from js/rendering/lobbyArt.js by tools/js2gd.js
extends Node

var LA = null
var LOBBY_BUILDINGS = null
var LOBBY_TREE_LIGHTS = null

func _boot():
	# ===== lobbyArt.js =====
	# ─── LOBBY ART — the castle, the town and the land around them ───────────────
	# 
	# Everything is painted in "cells": the canvas is scaled first, so one cell is a square of 2 or
	# more screen pixels. lobbyMap.js paints the still parts once and keeps them; the functions
	# under "What moves" run every frame. Colours come in threes, [lit, middle, dark], with the
	# light falling from the upper left.
	LA = {
		"sky": ["#0d0a2c", "#1a1148", "#321a62", "#582878", "#8c3c80", "#c0607c"],
		"far": ["#4c2a6c", "#38205a", "#281848"],
		"grass": ["#4e8a54", "#3a7048", "#2a563c"],
		"road": ["#ccb08a", "#a08464", "#5a4438"],
		"water": ["#a8e4f4", "#3c88bc", "#24548c"],
		"stone": ["#a49cbc", "#746c94", "#484068"],
		"dark": ["#7c7498", "#565074", "#342e50"],
		"wood": ["#b07c4c", "#80552f", "#4c301e"],
		"roof": ["#c04858", "#8c2c48", "#581c38"],
		"slate": ["#6c8cc0", "#466498", "#2c4070"],
		"plum": ["#a868d0", "#7844a4", "#4c2a74"],
		"moss": ["#8cb058", "#5e8440", "#3a5a30"],
		"leaf": ["#7cc060", "#428c48", "#245c3c"],
		"pine": ["#4c9468", "#2c6c54", "#1a4640"],
		"gold": ["#ffe8a0", "#e8b040", "#94601c"],
		"glass": "#ffd070",
		"ink": "#1c1230",
	}
	LOBBY_BUILDINGS = {
		"archive": LOBBY_BUILDINGS__archive,
		"guild": LOBBY_BUILDINGS__guild,
		"library": LOBBY_BUILDINGS__library,
		"vault": LOBBY_BUILDINGS__vault,
		"tailor": LOBBY_BUILDINGS__tailor,
		"talents": LOBBY_BUILDINGS__talents,
		"veil": LOBBY_BUILDINGS__veil,
	}
	# Where the lights hang in the talent tree
	LOBBY_TREE_LIGHTS = [[-14, -26], [13, -27], [-5, -38], [6, -35], [-9, -31], [17, -31], [2, -27]]

# ── Cells ─────────────────────────────────────────────────────────────────────
func laR(g = null, col = null, x = null, y = null, w = null, h = null):
	g.fillStyle = col
	g.fillRect(JS.round(x), JS.round(y), max(1, JS.round(w)), max(1, JS.round(h)))

# A filled oval made of whole rows
func laOval(g = null, col = null, cx = null, cy = null, rx = null, ry = null):
	g.fillStyle = col
	var top = JS.round(cy - ry)
	var n = max(1, JS.round(ry * 2))
	for i in range(ceili(n)):
		var v = (((i + 0.5) / float(n)) * 2) - 1
		var half = JS.round(sqrt(1 - (v * v)) * rx)
		if half > 0:
			g.fillRect(JS.round(cx) - half, top + i, half * 2, 1)

func laGlow(g = null, rgb = null, cx = null, cy = null, r = null, a = null):
	var light = g.createRadialGradient(cx, cy, 0, cx, cy, r)
	light.addColorStop(0, "rgba(" + JS.s(rgb) + "," + JS.toFixed(a, 3) + ")")
	light.addColorStop(1, "rgba(" + JS.s(rgb) + ",0)")
	g.fillStyle = light
	g.fillRect(cx - r, cy - r, r * 2, r * 2)

func laShade(g = null, x = null, y = null, rx = null):
	laOval(g, "rgba(12,8,36,0.38)", x, y, rx, max(1, rx * 0.2))

func laBricks(g = null, x = null, y = null, w = null, h = null, cols = null, seed_ = null):
	laR(g, JS.idx(cols, 1), x, y, w, h)
	for r in range(0, ceili(h), 4):
		laR(g, JS.idx(cols, 2), x, y + min(h - 1, r + 3), w, 1)
		var c = (4 if JS.t(JS.mod(r / 4.0, 2)) else 0)
		while c < w:
			var bh = min(3, h - r)
			laR(g, JS.idx(cols, 2), x + c, y + r, 1, bh)
			if CutsceneKit.csHash((seed_ + (r * 7)) + c) > 0.6:
				laR(g, JS.idx(cols, 0), (x + c) + 1, y + r, min(6, (w - c) - 1), 1)
			c += 8
	laR(g, JS.idx(cols, 0), x, y, 1, h)
	laR(g, "rgba(20,10,48,0.3)", (x + w) - max(2, w * 0.16), y, max(2, w * 0.16), h)

func laPlanks(g = null, x = null, y = null, w = null, h = null, cols = null):
	laR(g, JS.idx(cols, 1), x, y, w, h)
	for c in range(0, ceili(w), 4):
		laR(g, JS.idx(cols, 2), x + c, y, 1, h)
		if (JS.mod(c, 8)) == 0:
			laR(g, JS.idx(cols, 0), (x + c) + 1, y, 1, h)
	laR(g, "rgba(20,10,48,0.3)", (x + w) - (w * 0.18), y, w * 0.18, h)

# A roof seen from the front: rows of shingles from a wide foot to a narrower top
func laRoof(g = null, cx = null, foot = null, half = null, top = null, h = null, cols = null, seed_ = null):
	for r in range(ceili(h)):
		var w = JS.round(top + ((half - top) * (1 - (r / float(h)))))
		var y = (foot - r) - 1
		laR(g, (JS.idx(cols, 2) if (JS.mod(r, 4)) == 0 else JS.idx(cols, 1)), cx - w, y, w * 2, 1)
		if (JS.mod(r, 4)) == 3:
			laR(g, JS.idx(cols, 0), cx - w, y, w * 1.3, 1)
		if (JS.mod(r, 4)) != 0:
			var c = (2 if JS.t(JS.mod(r >> 2, 2)) else 5)
			while c < (w * 2):
				laR(g, JS.idx(cols, 2), (cx - w) + c, y, 1, 1)
				c += 6
		laR(g, JS.idx(cols, 0), cx - w, y, 1, 1)
	laR(g, JS.idx(cols, 2), (cx - half) - 1, foot - 1, (half * 2) + 2, 1)

# A pointed tower roof with a flag pole ball
func laCone(g = null, cx = null, foot = null, half = null, h = null, cols = null):
	for r in range(ceili(h)):
		var w = max(1, JS.round(half * (1 - (r / float(h)))))
		var y = (foot - r) - 1
		laR(g, JS.idx(cols, 1), cx - w, y, w * 2, 1)
		laR(g, JS.idx(cols, 0), cx - w, y, max(1, w * 0.5), 1)
		laR(g, JS.idx(cols, 2), cx + (w * 0.4), y, max(1, w * 0.6), 1)
	laR(g, JS.idx(cols, 2), cx - half, foot - 1, half * 2, 1)
	laR(g, JS.idx(LA.get("gold"), 1), cx - 1, (foot - h) - 2, 2, 2)

func laArch(g = null, col = null, cx = null, foot = null, w = null, h = null):
	var r = w / 2.0
	laR(g, col, cx - r, (foot - h) + r, w, h - r)
	for i in range(ceili(r)):
		var half = JS.round(sqrt(max(0, 1 - (pow(((r - i) - 0.5) / float(r), 2)))) * r)
		if half > 0:
			laR(g, col, cx - half, (foot - h) + i, half * 2, 1)

func laWindow(g = null, cx = null, foot = null, w = null, h = null):
	laArch(g, LA.get("ink"), cx, foot + 1, w + 2, h + 2)
	laArch(g, LA.get("glass"), cx, foot, w, h)
	laR(g, "#fff2c0", cx - (w / 2.0), foot - (h * 0.45), w / 2.0, 1)
	laR(g, "#a8642c", cx - (0.5 if w > 4 else 0), foot - h, 1, h)

func laDoor(g = null, cx = null, foot = null, w = null, h = null):
	laArch(g, LA.get("ink"), cx, foot, w + 2, h + 1)
	laArch(g, JS.idx(LA.get("wood"), 1), cx, foot, w, h)
	laR(g, JS.idx(LA.get("wood"), 2), cx, (foot - h) + 1, 1, h - 1)
	laR(g, JS.idx(LA.get("gold"), 1), (cx + (w / 2.0)) - 2, foot - (h * 0.4), 1, 1)

func laTooth(g = null, x = null, y = null, w = null, cols = null, step_ = null):
	var c = 0
	while c < (w - 1):
		laR(g, JS.idx(cols, 1), x + c, y - step_, min(step_, w - c), step_)
		laR(g, JS.idx(cols, 0), x + c, y - step_, min(step_, w - c), 1)
		c += step_ * 2

func laBanner(g = null, x = null, y = null, w = null, h = null, col = null):
	laR(g, JS.idx(LA.get("gold"), 2), x - 1, y - 1, w + 2, 1)
	laR(g, col, x, y, w, h - 2)
	laR(g, "rgba(0,0,0,0.28)", (x + w) - 1, y, 1, h - 2)
	laR(g, col, x, (y + h) - 2, w / 3.0, 2)
	laR(g, col, (x + w) - (w / 3.0), (y + h) - 2, w / 3.0, 2)
	laR(g, JS.idx(LA.get("gold"), 0), (x + (w / 2.0)) - 1, y + (h * 0.3), 2, 2)

# ── Nature ────────────────────────────────────────────────────────────────────
func laTree(g = null, x = null, y = null, s = null, pine = null, seed_ = null):
	laShade(g, x + 2, y, 8 * s)
	laR(g, JS.idx(LA.get("wood"), 2), x - 1, y - (6 * s), 3, 6 * s)
	laR(g, JS.idx(LA.get("wood"), 1), x - 1, y - (6 * s), 1, 6 * s)
	if JS.t(pine):
		for k in range(3):
			var foot = y - ((4 + (k * 6)) * s)
			var half = (8 - (k * 2)) * s
			var h = 9 * s
			for r in range(ceili(h)):
				var w = max(1, JS.round(half * (1 - (r / float(h)))))
				laR(g, (JS.idx(LA.get("pine"), 2) if r < 1 else JS.idx(LA.get("pine"), 1)), x - w, foot - r, w * 2, 1)
				if r > 0:
					laR(g, JS.idx(LA.get("pine"), 0), x - w, foot - r, max(1, w * 0.4), 1)
		return
	for b in JS.iter([[2, -10, 8, 2], [-5, -10, 6, 1], [5, -12, 6, 1], [0, -16, 7, 1], [-4, -16, 4, 0], [1, -19, 3, 0]]):
		laOval(g, JS.idx(LA.get("leaf"), JS.idx(b, 3)), x + (JS.un(JS.idx(b, 0)) * s), y + (JS.un(JS.idx(b, 1)) * s), JS.un(JS.idx(b, 2)) * s, (JS.un(JS.idx(b, 2)) * s) * 0.85)
	for i in range(9):
		var a = CutsceneKit.csHash(seed_ + i) * 6.3
		var r = (CutsceneKit.csHash((seed_ + i) + 40) * 7) * s
		laR(g, (JS.idx(LA.get("leaf"), 2) if JS.t(JS.mod(i, 3)) else JS.idx(LA.get("leaf"), 0)), x + (cos(a) * r), (y - (14 * s)) + ((sin(a) * r) * 0.8), 2, 1)

func laBush(g = null, x = null, y = null, seed_ = null):
	laShade(g, x + 1, y, 6)
	laOval(g, JS.idx(LA.get("leaf"), 2), x, y - 2, 6, 3)
	laOval(g, JS.idx(LA.get("leaf"), 1), x - 1, y - 3, 5, 3)
	laOval(g, JS.idx(LA.get("leaf"), 0), x - 2, y - 4, 2, 1)
	var c = JS.idx(["#ff9cc0", "#ffe080", "#c8a0ff"], floori(CutsceneKit.csHash(seed_) * 3))
	laR(g, c, x - 3, y - 2, 1, 1)
	laR(g, c, x + 2, y - 3, 1, 1)
	laR(g, c, x, y - 1, 1, 1)

func laRock(g = null, x = null, y = null):
	laOval(g, JS.idx(LA.get("dark"), 2), x, y - 1, 5, 3)
	laOval(g, JS.idx(LA.get("dark"), 1), x - 1, y - 2, 4, 2)
	laR(g, JS.idx(LA.get("dark"), 0), x - 3, y - 4, 3, 1)

func laLamp(g = null, x = null, y = null):
	laShade(g, x, y, 3)
	laR(g, LA.get("ink"), x - 1, y - 14, 2, 14)
	laR(g, JS.idx(LA.get("dark"), 1), x - 1, y - 14, 1, 14)
	laR(g, LA.get("ink"), x - 2, y - 19, 5, 5)
	laR(g, LA.get("glass"), x - 1, y - 18, 3, 3)
	laR(g, LA.get("ink"), x - 1, y - 20, 3, 1)

# ── The land ──────────────────────────────────────────────────────────────────
func laSky(g = null, L = null):
	var h = JS.un(L.get("hy")) + 2
	var n = len(LA.get("sky"))
	laR(g, JS.idx(LA.get("sky"), 0), 0, 0, L.get("w"), h)
	for i in range(1, ceili(n)):
		var y = JS.round(h * (0.1 + ((0.9 * i) / float(n))))
		laR(g, LA.get("sky")[i], 0, y, L.get("w"), h - y)
		# A dithered edge between two bands
		for x in range(0, ceili(L.get("w")), 2):
			laR(g, LA.get("sky")[i], x, y - 1, 1, 1)
			if (JS.mod(x, 4)) == 0:
				laR(g, LA.get("sky")[i], x + 1, y - 3, 1, 1)
	# The moon
	var mx = JS.un(JS.idx(L.get("moon"), 0)) * L.get("w")
	var my = JS.un(JS.idx(L.get("moon"), 1)) * L.get("h")
	laGlow(g, "230,216,255", mx, my, 26, 0.24)
	laOval(g, "#f4ecd8", mx, my, 9, 9)
	laOval(g, "#d4c4c4", mx + 3, my + 2, 5, 5)
	laOval(g, "#f4ecd8", mx + 1, my, 5, 5)
	laOval(g, "#d4c4c4", mx - 4, my - 3, 2, 1.5)
	laOval(g, "#d4c4c4", mx - 2, my + 5, 2, 1)
	# Two rows of hills
	for row in JS.iter([[0.17, JS.idx(LA.get("far"), 0), 3], [0.09, JS.idx(LA.get("far"), 1), 9]]):
		for x in range(0, ceili(L.get("w")), 2):
			var u = (x / 60.0) + JS.un(JS.idx(row, 2))
			var up = (JS.un(JS.idx(row, 0)) * JS.un(L.get("hy"))) * (((0.75 + (0.45 * sin(u))) + (0.25 * sin((u * 2.7) + 1))) + (0.1 * sin(u * 7)))
			laR(g, JS.idx(row, 1), x, JS.un(L.get("hy")) - up, 2, up + 3)

# The four lands a run passes through, far off on the horizon
func laFarLands(g = null, L = null):
	var x = [null]
	var y = L.get("hy")
	var k = L.get("farScale")
	var at = func(i = null): return JS.round(JS.un(JS.idx(L.get("far"), i)) * L.get("w"))
	# Fire: a volcano
	x[0] = at.call(0)
	for r in range(ceili(34 * k)):
		var w = (7 * k) + (((34 * k) - r) * 0.75)
		laR(g, "#4a1e3c", x[0] - w, y - r, w * 2, 1)
		laR(g, "#6c2c44", x[0] - w, y - r, w * 0.5, 1)
	laR(g, "#ff9a3c", x[0] - (6 * k), y - (34 * k), 12 * k, 2)
	for s in JS.iter([[-3, 16], [1, 24], [4, 12]]):
		var r = 0
		while r < (JS.un(JS.idx(s, 1)) * k):
			laR(g, ("#ffc050" if r < 6 else "#e8602c"), (x[0] + (JS.un(JS.idx(s, 0)) * k)) + (sin(r * 0.5) * 1.5), (y - (33 * k)) + r, 2, 2)
			r += 2
	# Nature: the great tree
	x[0] = at.call(1)
	laR(g, "#2a2448", x[0] - (3 * k), y - (22 * k), 6 * k, 23 * k)
	for b in JS.iter([
		[0, -26, 17, 8, "#1e4c54"],
		[-9, -23, 9, 5, "#286058"],
		[8, -27, 10, 6, "#286058"],
		[-2, -31, 11, 5, "#3a7c60"],
		[-6, -33, 5, 2, "#58a070"],
	]):
		laOval(g, JS.idx(b, 4), x[0] + (JS.un(JS.idx(b, 0)) * k), y + (JS.un(JS.idx(b, 1)) * k), JS.un(JS.idx(b, 2)) * k, JS.un(JS.idx(b, 3)) * k)
	# Lightning: storm spires
	x[0] = at.call(2)
	for s in JS.iter([[-9, 22], [0, 34], [9, 18]]):
		var r = 0
		while r < (JS.un(JS.idx(s, 1)) * k):
			laR(g, ("#5a4c90" if (JS.mod(r, 6)) < 1 else "#2c2458"), (x[0] + (JS.un(JS.idx(s, 0)) * k)) - (((1 - (r / float((JS.un(JS.idx(s, 1)) * k)))) * 5) * k), y - r, (((1 - (r / float((JS.un(JS.idx(s, 1)) * k)))) * 10) * k) + 1, 1)
			r += 1
		laR(g, "#ffe050", x[0] + (JS.un(JS.idx(s, 0)) * k), (y - (JS.un(JS.idx(s, 1)) * k)) - 2, 2, 3)
	# Air: floating islands
	x[0] = at.call(3)
	for s in JS.iter([[0, -40, 13], [-17, -27, 7], [15, -24, 6]]):
		var ix = x[0] + (JS.un(JS.idx(s, 0)) * k)
		var iy = y + (JS.un(JS.idx(s, 1)) * k)
		var r = JS.un(JS.idx(s, 2)) * k
		for i in range(ceili(r * 0.8)):
			laR(g, ("#5c5488" if JS.t(JS.mod(i, 3)) else "#443c70"), ix - (r * (1 - (i / float(r)))), iy + i, (r * 2) * (1 - (i / float(r))), 1)
		laOval(g, "#58987c", ix, iy, r, max(1.5, 2 * k))
		laR(g, "#88c898", ix - (r * 0.6), iy - 1, r * 0.8, 1)
		laOval(g, "#2c6c5c", ix + (r * 0.2), iy - (4 * k), 3 * k, 3 * k)

func laGround(g = null, L = null):
	laR(g, JS.idx(LA.get("grass"), 2), 0, L.get("hy"), L.get("w"), L.get("h") - JS.un(L.get("hy")))
	var depth = L.get("h") - JS.un(L.get("hy"))
	laR(g, JS.idx(LA.get("grass"), 1), 0, JS.un(L.get("hy")) + (depth * 0.22), L.get("w"), depth)
	for x in range(0, ceili(L.get("w")), 2):
		if CutsceneKit.csHash(x) > 0.4:
			laR(g, JS.idx(LA.get("grass"), 1), x, ((JS.un(L.get("hy")) + (depth * 0.22)) - 1) - (CutsceneKit.csHash(x + 3) * 3), 2, 4)
	for i in range(ceili((L.get("w") * L.get("h")) / 1500.0)):
		var x = CutsceneKit.csHash(i + 500) * L.get("w")
		var y = JS.un(L.get("hy")) + (depth * (0.16 + (0.84 * CutsceneKit.csHash(i + 900))))
		var r = 8 + (CutsceneKit.csHash(i + 70) * 18)
		laOval(g, ("rgba(98,160,92,0.2)" if JS.t(JS.mod(i, 2)) else "rgba(20,52,52,0.2)"), x, y, r, r * 0.22)
	# Tufts and flowers
	for i in range(ceili((L.get("w") * depth) / 130.0)):
		var x = CutsceneKit.csHash(i + 2000) * L.get("w")
		var y = JS.un(L.get("hy")) + (depth * (0.2 + (0.8 * CutsceneKit.csHash(i + 3000))))
		var k = CutsceneKit.csHash(i + 4000)
		if k > 0.9:
			laR(g, JS.idx(["#ffd0e4", "#ffe890", "#d0b8ff"], JS.mod(i, 3)), x, y, 1, 1)
			laR(g, JS.idx(LA.get("grass"), 2), x, y + 1, 1, 1)
		else:
			laR(g, (JS.idx(LA.get("grass"), 0) if k > 0.45 else JS.idx(LA.get("grass"), 2)), x, y - 1, 1, 2)
			laR(g, (JS.idx(LA.get("grass"), 0) if k > 0.45 else JS.idx(LA.get("grass"), 2)), x + 2, y, 1, 1)

# Where the moat's far edge is at column x
func laMoatTop(L = null, x = null):
	return JS.un(L.get("moat")) + JS.round((1.6 * sin((x * 0.045) + 1)) + sin(x * 0.11))

func laMoat(g = null, L = null):
	for x in range(ceili(L.get("w"))):
		var y = laMoatTop(L, x)
		laR(g, "#241c3c", x, y - 2, 1, 2)
		laR(g, JS.idx(LA.get("water"), 2), x, y, 1, L.get("moatH"))
		laR(g, JS.idx(LA.get("water"), 1), x, y + 3, 1, JS.un(L.get("moatH")) - 5)
		laR(g, "#6c9468", x, y + JS.un(L.get("moatH")), 1, 1)
		laR(g, JS.idx(LA.get("grass"), 2), x, (y + JS.un(L.get("moatH"))) + 1, 1, 2)

func laBridge(g = null, L = null):
	var w = 24 * JS.un(L.get("cs"))
	var top = L.get("gate")
	var h = (L.get("bridge") - top) + 2
	var x = (L.get("w") / 2.0) - (w / 2.0)
	laR(g, "rgba(10,8,36,0.5)", x - 1, JS.un(L.get("moat")) + 3, w + 2, JS.un(L.get("moatH")) - 2)
	for r in range(0, ceili(h), 3):
		laR(g, (JS.idx(LA.get("wood"), 1) if JS.t(JS.mod(r, 2)) else "#94663a"), x, top + r, w, 3)
		laR(g, JS.idx(LA.get("wood"), 2), x, (top + r) + 2, w, 1)
	for px in JS.iter([x - 1, (x + w) - 1]):
		laR(g, JS.idx(LA.get("wood"), 2), px, top + 2, 2, h - 2)
		for r in range(4, ceili(h), 8):
			laR(g, JS.idx(LA.get("wood"), 0), px, (top + r) - 4, 2, 6)
			laR(g, JS.idx(LA.get("gold"), 1), px, (top + r) - 5, 2, 1)

# A road from a to b, bent through c. Points are in cells.
func laRoad(g = null, a = null, c = null, b = null, w = null):
	var len_ = JS.hypot([JS.un(JS.idx(b, 0)) - JS.un(JS.idx(a, 0)), JS.un(JS.idx(b, 1)) - JS.un(JS.idx(a, 1))]) * 1.2
	var n = max(4, ceili(len_))
	var _fn1 = func(i = null):
		var t = i / float(n)
		var m = 1 - t
		return [
			(((m * m) * JS.un(JS.idx(a, 0))) + (((2 * m) * t) * JS.un(JS.idx(c, 0)))) + ((t * t) * JS.un(JS.idx(b, 0))),
			(((m * m) * JS.un(JS.idx(a, 1))) + (((2 * m) * t) * JS.un(JS.idx(c, 1)))) + ((t * t) * JS.un(JS.idx(b, 1))),
		]
	var at = _fn1
	for i in range(0, floori(n) + 1):
		var p = at.call(i)
		laOval(g, JS.idx(LA.get("road"), 2), JS.idx(p, 0), JS.un(JS.idx(p, 1)) + 1, w + 1, (w * 0.5) + 1)
	for i in range(0, floori(n) + 1):
		var p = at.call(i)
		laOval(g, JS.idx(LA.get("road"), 1), JS.idx(p, 0), JS.idx(p, 1), w, w * 0.5)
	for i in range(ceili(n)):
		var p = at.call(i)
		var k = CutsceneKit.csHash((i * 3) + JS.un(JS.idx(a, 0)))
		laR(g, (JS.idx(LA.get("road"), 0) if k > 0.5 else "#86694e"), JS.un(JS.idx(p, 0)) + (((CutsceneKit.csHash(i + (JS.un(JS.idx(a, 1)) * 7)) - 0.5) * w) * 1.6), JS.un(JS.idx(p, 1)) + (((k - 0.5) * w) * 0.7), 2 + (1 if k > 0.8 else 0), 1)

func laPlaza(g = null, L = null):
	var x = L.get("fx")
	var y = L.get("fy")
	var rx = JS.idx(L.get("ring"), 0)
	var ry = JS.idx(L.get("ring"), 1)
	laOval(g, JS.idx(LA.get("road"), 2), x, y + 1, rx + 7, ry + 5)
	laOval(g, JS.idx(LA.get("road"), 1), x, y, rx + 6, ry + 4)
	for k in range(3):
		var r = 1.12 - (k * 0.24)
		var n = JS.round(((38 * r) * rx) / 34.0)
		for i in range(ceili(n)):
			var a = (((i + ((JS.mod(k, 2)) * 0.5)) / float(n)) * PI) * 2
			laR(g, (JS.idx(LA.get("road"), 0) if JS.t(JS.mod(i + k, 3)) else "#86694e"), (x + ((cos(a) * rx) * r)) - 1, y + ((sin(a) * ry) * r), 3, 1)

# ── The castle ────────────────────────────────────────────────────────────────
# Its foot is at x, y. It is 116 cells wide and 92 high at s = 1.
func laCastle(g = null, x = null, y = null, s = null):
	var n = func(v = null): return JS.round(v * s)
	var st = LA.get("stone")
	var dk = LA.get("dark")
	laGlow(g, "255,150,150", x, y - n.call(46), n.call(74), 0.2)
	# Behind: the keep and its two thin towers
	for d in JS.iter([-1, 1]):
		laBricks(g, (x + (d * n.call(25))) - n.call(5), y - n.call(62), n.call(10), n.call(62), dk, 5)
		laTooth(g, (x + (d * n.call(25))) - n.call(6), y - n.call(62), n.call(12), dk, max(2, n.call(2)))
		laCone(g, x + (d * n.call(25)), y - n.call(62), n.call(7), n.call(15), LA.get("roof"))
		laWindow(g, x + (d * n.call(25)), y - n.call(48), n.call(3), n.call(6))
	laBricks(g, x - n.call(13), y - n.call(72), n.call(26), n.call(72), dk, 9)
	laTooth(g, x - n.call(14), y - n.call(72), n.call(28), dk, max(2, n.call(3)))
	laCone(g, x, y - n.call(72), n.call(14), n.call(22), LA.get("roof"))
	laWindow(g, x, y - n.call(57), n.call(7), n.call(11))
	# Outer walls
	for d in JS.iter([-1, 1]):
		laBricks(g, (x + (d * n.call(49))) - n.call(9), y - n.call(22), n.call(18), n.call(22), dk, 21)
		laTooth(g, (x + (d * n.call(49))) - n.call(9), y - n.call(22), n.call(18), dk, max(2, n.call(3)))
	# The front wall
	laBricks(g, x - n.call(36), y - n.call(40), n.call(72), n.call(40), st, 2)
	laTooth(g, x - n.call(36), y - n.call(40), n.call(72), st, max(2, n.call(4)))
	laR(g, JS.idx(st, 2), x - n.call(36), y - n.call(35), n.call(72), 1)
	# Corner towers
	for d in JS.iter([-1, 1]):
		var tx = x + (d * n.call(38))
		laBricks(g, tx - n.call(9), y - n.call(54), n.call(18), n.call(54), st, 31)
		laR(g, JS.idx(st, 0), tx - n.call(10), y - n.call(54), n.call(20), 1)
		laR(g, JS.idx(st, 2), tx - n.call(10), y - n.call(53), n.call(20), 2)
		laTooth(g, tx - n.call(10), y - n.call(54), n.call(20), st, max(2, n.call(3)))
		laCone(g, tx, y - n.call(55), n.call(12), n.call(21), LA.get("roof"))
		laWindow(g, tx, y - n.call(36), n.call(5), n.call(9))
		laWindow(g, tx, y - n.call(16), n.call(4), n.call(7))
	for d in JS.iter([-1, 1]):
		laBanner(g, (x + (d * n.call(21))) - n.call(4), y - n.call(33), n.call(8), n.call(18), "#b8304c")
	# The gate's frame. The way in and its bars are drawn every frame.
	laArch(g, JS.idx(st, 2), x, y, n.call(28), n.call(31))
	laArch(g, JS.idx(st, 0), x, y, n.call(26), n.call(30))
	laArch(g, "#120a26", x, y, n.call(20), n.call(26))
	laR(g, JS.idx(LA.get("gold"), 1), x - n.call(2), y - n.call(30), n.call(4), n.call(4))

# ── The town ──────────────────────────────────────────────────────────────────
# Every building stands with the middle of its door at x, y and is about 46 cells wide.
func laLogSign(g = null, x = null, y = null, draw = null):
	laR(g, LA.get("ink"), x - 6, y - 1, 12, 10)
	laR(g, JS.idx(LA.get("wood"), 0), x - 5, y, 10, 8)
	laR(g, JS.idx(LA.get("wood"), 1), x - 5, y + 6, 10, 2)
	draw.call(x, y)

# The Mistgate, or the ruin it is before the player wakes it
func laPortal(g = null, x = null, y = null, awake = null):
	var st = (LA.get("stone") if JS.t(awake) else LA.get("dark"))
	laShade(g, x + 2, y, 20)
	laR(g, JS.idx(st, 2), x - 18, y - 2, 36, 3)
	laR(g, JS.idx(st, 1), x - 17, y - 3, 34, 2)
	laR(g, JS.idx(st, 0), x - 17, y - 3, 34, 1)
	laArch(g, JS.idx(st, 2), x, y - 3, 32, 39)
	laArch(g, JS.idx(st, 1), x - 1, y - 3, 30, 38)
	for i in range(9):
		var a = PI + ((i / 8.0) * PI)
		laR(g, (JS.idx(st, 0) if JS.t(JS.mod(i, 2)) else JS.idx(st, 2)), (x + (cos(a) * 13)) - 1, (y - 27) + (sin(a) * 13), 3, 2)
	for r in range(5):
		for c in JS.iter([-15, 11]):
			laR(g, JS.idx(st, 2), x + c, (y - 8) - (r * 4), 4, 1)
			laR(g, JS.idx(st, 0), x + c, (y - 7) - (r * 4), 2, 1)
	laArch(g, ("#2c1458" if JS.t(awake) else "#1c1432"), x, y - 3, 21, 32)
	if JS.t(awake):
		laR(g, JS.idx(LA.get("gold"), 1), x - 2, y - 43, 4, 5)
		laR(g, "#e8a8ff", x - 1, y - 42, 2, 3)
		return
	# Broken: a piece of the arch is missing, and vines have grown over it
	laR(g, "#1c1432", x + 6, y - 40, 5, 6)
	laR(g, JS.idx(st, 1), x + 19, y - 4, 6, 5)
	laR(g, JS.idx(st, 0), x + 19, y - 4, 4, 1)
	laR(g, JS.idx(st, 1), x - 24, y - 2, 4, 3)
	for i in range(12):
		laR(g, JS.idx(LA.get("leaf"), 1 + (JS.mod(i, 2))), (x - 15) + (sin(i) * 2), (y - 34) + (i * 2.6), 3, 2)

func laFountain(g = null, x = null, y = null):
	laOval(g, LA.get("ink"), x, y + 1, 21, 8)
	laOval(g, JS.idx(LA.get("stone"), 1), x, y, 20, 7)
	laOval(g, JS.idx(LA.get("stone"), 0), x, y - 1, 20, 7)
	laOval(g, JS.idx(LA.get("water"), 2), x, y - 1, 17, 5)
	laOval(g, JS.idx(LA.get("water"), 1), x, y, 16, 4)
	laR(g, JS.idx(LA.get("stone"), 2), x - 2, y - 14, 5, 14)
	laR(g, JS.idx(LA.get("stone"), 0), x - 2, y - 14, 2, 14)
	laOval(g, JS.idx(LA.get("stone"), 2), x, y - 13, 9, 3)
	laOval(g, JS.idx(LA.get("stone"), 0), x, y - 14, 9, 3)
	laOval(g, JS.idx(LA.get("water"), 1), x, y - 14, 7, 2)
	laR(g, JS.idx(LA.get("stone"), 2), x - 1, y - 20, 3, 6)
	laR(g, JS.idx(LA.get("stone"), 0), x - 1, y - 20, 1, 6)

# New game plus: the tree grown from the planted staff, with the unlocked staffs hanging in it
func laStaffTree(g = null, x = null, y = null, planted = null):
	var s = 1 + (0.06 * min(4, planted - 1))
	var bark = ["#a4748c", "#745068", "#483048"]
	laGlow(g, "226,170,255", x, y - 26, 36 * s, 0.3)
	laShade(g, x, y + 1, 20)
	for r in JS.iter([[-13, 3], [12, 3], [-7, 5], [7, 5]]):
		for i in range(6):
			laR(g, JS.idx(bark, 2), x + ((JS.un(JS.idx(r, 0)) * i) / 5.0), (y - 4) + (((JS.un(JS.idx(r, 1)) + 3) * i) / 5.0), 3, 2)
	for r in range(ceili(28 * s)):
		var w = 5 - (r * 0.09)
		laR(g, JS.idx(bark, 1), x - w, (y + 1) - r, w * 2, 1)
		laR(g, JS.idx(bark, 0), x - w, (y + 1) - r, 2, 1)
		laR(g, JS.idx(bark, 2), (x + w) - 2, (y + 1) - r, 2, 1)
	laR(g, "#fff0ff", x, y - 24, 1, 22)
	var c = ["#e0a8f4", "#a868c8", "#6c4090"]
	for b in JS.iter([
		[0, -34, 26, 11, 2],
		[-15, -34, 12, 8, 1],
		[15, -35, 12, 8, 1],
		[0, -43, 17, 10, 1],
		[-10, -42, 9, 5, 0],
		[8, -48, 8, 4, 0],
	]):
		laOval(g, JS.idx(c, JS.idx(b, 4)), x + (JS.un(JS.idx(b, 0)) * s), y + (JS.un(JS.idx(b, 1)) * s), JS.un(JS.idx(b, 2)) * s, JS.un(JS.idx(b, 3)) * s)
	for i in range(24):
		laR(g, (JS.idx(c, 2) if JS.t(JS.mod(i, 3)) else "#ffd8ff"), (x - 22) + (CutsceneKit.csHash(i + 21) * 44), (y - 50) + (CutsceneKit.csHash(i + 81) * 24), 2, 1)
	var _arr3 = JS.iter(JS.arr(Staffs.STAFF_ORDER).filter(func(id = null): return Staffs.isStaffUnlocked(id)))
	for i in range(len(_arr3)):
		var id = _arr3[i]
		var sx = x + JS.un(JS.idx([12, -13, 20, -21, 6], i))
		var sy = y - 27
		laR(g, JS.idx(LA.get("wood"), 0), sx, sy, 1, 13)
		laOval(g, JS.idx(Staffs.STAFF_COLORS, JS.idx(JS.idx(Staffs.STAFF_LAYOUTS, id).get("slots"), 0)).get("hex"), sx + 0.5, sy, 2, 2)
		laR(g, JS.idx(Staffs.STAFF_COLORS, JS.idx(JS.idx(Staffs.STAFF_LAYOUTS, id).get("slots"), 1)).get("hex"), sx, sy + 3, 1, 2)

# ── What moves ────────────────────────────────────────────────────────────────
func laStars(g = null, L = null, t = null):
	var h = JS.un(L.get("hy")) * 0.62
	for i in range(70):
		var a = (0.35 if JS.t(JS.mod(i, 3)) else 0.7) + (0.28 * sin((t * 0.05) + (i * 1.7)))
		if a < 0.2:
			continue
		laR(g, "rgba(236,226,255," + JS.toFixed(a, 2) + ")", CutsceneKit.csHash(i + 5) * L.get("w"), (CutsceneKit.csHash(i + 205) * CutsceneKit.csHash(i + 305)) * h, (1 if JS.t(JS.mod(i, 13)) else 2), 1)
	# A shooting star now and then
	var k = (JS.mod(t, 520)) / 26.0
	var turn = floori(t / 520.0)
	if k < 1:
		for i in range(6):
			laR(g, "rgba(255,255,255," + JS.toFixed((1 - k) * (1 - (i / 6.0)), 2) + ")", ((L.get("w") * (0.1 + (0.6 * CutsceneKit.csHash(turn)))) + (k * 60)) - (i * 3), ((L.get("h") * 0.04) + (k * 16)) - i, 3, 1)

func laLandsAlive(g = null, L = null, t = null):
	var k = L.get("farScale")
	var vx = JS.un(JS.idx(L.get("far"), 0)) * L.get("w")
	var vy = JS.un(L.get("hy")) - (35 * k)
	for i in range(5):
		var p = JS.mod((t * 0.004) + (i / 5.0), 1)
		laOval(g, "rgba(96,64,96," + JS.toFixed(0.5 * (1 - p), 2) + ")", (vx + (sin((p * 4) + i) * 3)) + (p * 9), vy - ((p * 20) * k), 2 + (p * 5), 2 + (p * 3))
	laR(g, "rgba(255,230,140," + JS.toFixed(0.4 + (0.4 * sin(t * 0.08)), 2) + ")", vx - (4 * k), vy + 1, 8 * k, 1)
	var f = JS.mod(t, 260)
	var sx = JS.un(JS.idx(L.get("far"), 2)) * L.get("w")
	if (f < 9 and (JS.mod(f, 4)) < 3):
		laGlow(g, "200,190,255", sx, JS.un(L.get("hy")) - (44 * k), 20 * k, 0.5)
		var x = sx + 3
		var y = JS.un(L.get("hy")) - (58 * k)
		for i in range(6):
			laR(g, "#fff8c8", x, y, 2, 4 * k)
			y += 4 * k
			x += (CutsceneKit.csHash(i + floori(t / 260.0)) - 0.5) * 7

func laWaterAlive(g = null, L = null, t = null):
	for i in range(ceili(L.get("w") / 7.0)):
		var x = JS.mod((CutsceneKit.csHash(i + 60) * L.get("w")) + (t * 0.12), L.get("w"))
		var y = (laMoatTop(L, x) + 2) + (CutsceneKit.csHash(i + 160) * (JS.un(L.get("moatH")) - 5))
		if abs(x - (L.get("w") / 2.0)) < (14 * JS.un(L.get("cs"))):
			continue
		var a = 0.35 + (0.35 * sin((t * 0.05) + (i * 2)))
		laR(g, "rgba(168,228,244," + JS.toFixed(a, 2) + ")", x, y, 3 + (CutsceneKit.csHash(i) * 5), 1)

# The dark inside the gate and its bars. down is how far the bars have dropped, 0 to 1.
func laGate(g = null, L = null, down = null):
	var x = L.get("w") / 2.0
	var y = L.get("gate")
	var n = func(v = null): return JS.round(v * JS.un(L.get("cs")))
	var w = n.call(20)
	var h = n.call(26)
	laArch(g, "#120a26", x, y, w, h)
	if down <= 0:
		laGlow(g, "255,190,110", x, y - n.call(4), n.call(9), 0.5)
	var drop = JS.round(n.call(5) + ((h - n.call(5)) * down))
	var c = 1
	while c < w:
		var u = (c - (w / 2.0)) / float((w / 2.0))
		var roof = JS.round(((1 - sqrt(max(0, 1 - (u * u)))) * w) / 2.0)
		if drop > roof:
			laR(g, "#8c84a8", (x - (w / 2.0)) + c, (y - h) + roof, 1, drop - roof)
			laR(g, "#c8c0dc", (x - (w / 2.0)) + c, ((y - h) + drop) - 1, 1, 1)
		c += max(3, n.call(4))
	var r = n.call(8)
	while r < drop:
		laR(g, "#6c6488", x - (w / 2.0), (y - h) + r, w, 1)
		r += max(4, n.call(6))

func laTorch(g = null, x = null, y = null, t = null, seed_ = null):
	laGlow(g, "255,170,80", x, y - 3, 11 + (sin((t * 0.2) + seed_) * 1.5), 0.45)
	laR(g, LA.get("ink"), x - 1, y, 3, 5)
	var h = 4 + JS.round((1.4 * sin((t * 0.31) + seed_)) + sin((t * 0.53) + seed_))
	laR(g, "#f0702c", x - 1, y - h, 3, h)
	laR(g, "#ffe090", x, (y - h) + 2, 1, max(1, h - 2))
	laR(g, "#ffb040", x, (y - h) - 1, 1, 1)

func laSmoke(g = null, x = null, y = null, t = null):
	for i in range(4):
		var p = JS.mod((t * 0.005) + (i / 4.0), 1)
		laOval(g, "rgba(206,196,220," + JS.toFixed(0.42 * (1 - p), 2) + ")", (x + (sin((p * 5) + i) * 2)) + (p * 5), y - (p * 17), 1.5 + (p * 3), 1.5 + (p * 2))

func laFountainAlive(g = null, x = null, y = null, t = null):
	laR(g, "#e8fbff", x, (y - 27) - JS.round(1.5 * sin(t * 0.12)), 1, 8)
	for i in range(14):
		var p = JS.mod((t * 0.022) + (i / 14.0), 1)
		var d = (1 if JS.t(JS.mod(i, 2)) else -1)
		var low = (JS.mod(i, 4)) > 1
		var dx = (d * p) * (13 if low else 7)
		var dy = (((-14) - (5 * sin(p * PI))) + (p * 14) if low else ((-26) - (4 * sin(p * PI))) + (p * 12))
		laR(g, ("#a8e4f4" if JS.t(JS.mod(i, 3)) else "#f0fcff"), x + dx, y + dy, 1, 2)
	for i in range(3):
		var p = JS.mod((t * 0.012) + (i / 3.0), 1)
		laR(g, "rgba(200,240,250," + JS.toFixed(0.8 * (1 - p), 2) + ")", x - (15 * p), (y + 1) + (JS.mod(i, 2)), 4, 1)
		laR(g, "rgba(200,240,250," + JS.toFixed(0.8 * (1 - p), 2) + ")", x + (13 * p), y + (JS.mod(i, 2)), 4, 1)

func laPortalAlive(g = null, x = null, y = null, t = null):
	laGlow(g, "190,110,255", x, y - 18, 25 + (sin(t * 0.05) * 2), 0.4)
	laArch(g, "#6c2cb4", x, y - 3, 21, 32)
	for i in range(30):
		var p = JS.mod((i / 30.0) + (t * 0.003), 1)
		var a = (i * 2.4) + (t * 0.03)
		var r = 1 - p
		laR(g, JS.idx(["#e8b0ff", "#b060f0", "#ffe8ff"], JS.mod(i, 3)), x + ((cos(a) * r) * 9), (y - 18) + ((sin(a) * r) * 11), (1 if p > 0.5 else 2), 1)

func laFireflies(g = null, L = null, t = null):
	for i in range(16):
		var a = sin((t * 0.03) + (i * 2.1))
		if a < 0.1:
			continue
		var x = (CutsceneKit.csHash(i + 700) * L.get("w")) + (sin((t * 0.011) + i) * 9)
		var y = (L.get("bridge") + ((CutsceneKit.csHash(i + 800) * (L.get("h") - L.get("bridge"))) * 0.94)) + (cos((t * 0.014) + (i * 3)) * 5)
		laR(g, "rgba(230,255,140," + JS.toFixed(a * 0.28, 2) + ")", x - 1, y - 1, 3, 3)
		laR(g, "rgba(250,255,190," + JS.toFixed(a, 2) + ")", x, y, 1, 1)

# ── Inside the castle ─────────────────────────────────────────────────────────
# The hall where a run is set up. The windows and banners take the colour of the chosen element.
func laHall(g = null, w = null, h = null, color = null):
	var floor_ = JS.round(h * 0.8)
	var wall = ["#443a60", "#352c4e", "#251d3a"]
	laBricks(g, 0, 0, w, floor_, wall, 4)
	# Light falls off towards the ceiling
	for i in range(8):
		laR(g, "rgba(12,8,30,0.13)", 0, 0, w, floor_ * (0.62 - (i * 0.075)))
	# Windows. The middle of the hall is left plain, behind the words and cards.
	var pillars = laHallPillars(w)
	var narrow = len(pillars) == 2
	var _fn4 = func(i = null):
		return [
			(JS.un(JS.idx(pillars, i)) + JS.un(JS.idx(pillars, i + 1))) / 2.0,
			floor_ * 0.61,
			26,
			floor_ * 0.46,
		]
	var windows = ([[w / 2.0, floor_ * 0.25, 30, floor_ * 0.2]] if narrow else JS.arr([0, 2]).map(_fn4))
	for v in JS.iter(windows):
		laArch(g, JS.idx(wall, 2), JS.idx(v, 0), JS.un(JS.idx(v, 1)) + 1, JS.un(JS.idx(v, 2)) + 6, JS.un(JS.idx(v, 3)) + 4)
		laArch(g, "#2a1a58", JS.idx(v, 0), JS.idx(v, 1), JS.idx(v, 2), JS.idx(v, 3))
		g.globalAlpha = 0.34
		laArch(g, color, JS.idx(v, 0), JS.idx(v, 1), JS.idx(v, 2), JS.idx(v, 3))
		g.globalAlpha = 1
		laR(g, JS.idx(wall, 2), JS.un(JS.idx(v, 0)) - 1, JS.un(JS.idx(v, 1)) - JS.un(JS.idx(v, 3)), 2, JS.idx(v, 3))
		for k in range(1, 4):
			laR(g, JS.idx(wall, 2), JS.un(JS.idx(v, 0)) - (JS.un(JS.idx(v, 2)) / 2.0), JS.un(JS.idx(v, 1)) - ((JS.un(JS.idx(v, 3)) * k) * 0.24), JS.idx(v, 2), 1)
	var _arr5 = JS.iter(pillars)
	for i in range(len(_arr5)):
		var x = _arr5[i]
		laBricks(g, x - 7, 0, 14, floor_, LA.get("dark"), 13)
		laR(g, JS.idx(LA.get("dark"), 0), x - 9, floor_ - 5, 18, 2)
		laR(g, JS.idx(LA.get("dark"), 1), x - 9, floor_ - 3, 18, 5)
		if (JS.eq(i, 0) or i == (len(pillars) - 1)):
			laBanner(g, x - 5, floor_ * 0.16, 10, floor_ * 0.3, color)
	# The floor, with a carpet
	laR(g, "#2c2444", 0, floor_, w, h - floor_)
	laR(g, "#4c4068", 0, floor_, w, 1)
	var r = 0
	var y = floor_
	while y < h:
		var step_ = 4 + (r * 2)
		laR(g, "#1e1832", 0, (y + step_) - 1, w, 1)
		for c in range(-10, 10 + 1):
			var x = (w / 2.0) + ((c + ((JS.mod(r, 2)) * 0.5)) * (22 + (r * 7)))
			laR(g, "#1e1832", x, y, 1, step_)
		y += step_
		r += 1
	var y_2 = floor_ + 1
	while y_2 < h:
		var half = (w * 0.17) + ((y_2 - floor_) * 0.7)
		laR(g, "#7c2440", (w / 2.0) - half, y_2, half * 2, 1)
		laR(g, JS.idx(LA.get("gold"), 1), ((w / 2.0) - half) + 2, y_2, 2, 1)
		laR(g, JS.idx(LA.get("gold"), 1), ((w / 2.0) + half) - 4, y_2, 2, 1)
		y_2 += 1

func laHallPillars(w = null):
	var n = (4 if w > 300 else 2)
	var out = []
	for i in range(ceili(n)):
		out.append(JS.round(((w - 5 if JS.t(i) else 5) if n == 2 else w * (0.07 + ((0.86 * i) / 3.0)))))
	return out

func LOBBY_BUILDINGS__archive(g = null, x = null, y = null):
	# Past runs: a hall of records under a clock
	laShade(g, x + 3, y, 25)
	laBricks(g, x - 20, y - 20, 40, 20, LA.get("stone"), 7)
	laRoof(g, x, y - 20, 23, 12, 13, LA.get("slate"), 1)
	laBricks(g, x - 7, y - 38, 14, 20, LA.get("stone"), 12)
	laCone(g, x, y - 38, 9, 11, LA.get("slate"))
	laOval(g, LA.get("ink"), x, y - 30, 5, 5)
	laOval(g, "#fff0cc", x, y - 30, 4, 4)
	laR(g, LA.get("ink"), x, y - 33, 1, 4)
	laR(g, LA.get("ink"), x, y - 30, 3, 1)
	laWindow(g, x - 13, y - 6, 5, 8)
	laWindow(g, x + 13, y - 6, 5, 8)
	laDoor(g, x, y, 9, 13)

func LOBBY_BUILDINGS__guild(g = null, x = null, y = null):
	# The library: columns, a wide stair and a dome
	laShade(g, x + 3, y, 27)
	laOval(g, JS.idx(LA.get("plum"), 2), x, y - 31, 14, 12)
	laOval(g, JS.idx(LA.get("plum"), 1), x - 1, y - 32, 12, 11)
	laOval(g, JS.idx(LA.get("plum"), 0), x - 5, y - 36, 4, 4)
	laR(g, JS.idx(LA.get("gold"), 1), x - 1, y - 46, 2, 5)
	laBricks(g, x - 21, y - 25, 42, 23, LA.get("dark"), 3)
	laR(g, JS.idx(LA.get("stone"), 0), x - 24, y - 30, 48, 2)
	laR(g, JS.idx(LA.get("stone"), 1), x - 24, y - 28, 48, 3)
	laR(g, JS.idx(LA.get("stone"), 2), x - 23, y - 25, 46, 1)
	laWindow(g, x - 12, y - 7, 6, 12)
	laWindow(g, x + 12, y - 7, 6, 12)
	for c in JS.iter([-21, -7, 6, 20]):
		laR(g, JS.idx(LA.get("stone"), 2), (x + c) - 1, y - 24, 4, 21)
		laR(g, JS.idx(LA.get("stone"), 0), (x + c) - 2, y - 24, 2, 21)
		laR(g, JS.idx(LA.get("stone"), 1), x + c, y - 24, 1, 21)
	laDoor(g, x, y - 2, 9, 16)
	laR(g, JS.idx(LA.get("stone"), 0), x - 24, y - 3, 48, 1)
	laR(g, JS.idx(LA.get("stone"), 1), x - 24, y - 2, 48, 2)
	laR(g, JS.idx(LA.get("stone"), 2), x - 25, y, 50, 1)
	# An open book over the door
	laR(g, LA.get("ink"), x - 6, y - 24, 12, 6)
	laR(g, "#fff4d8", x - 5, y - 23, 5, 4)
	laR(g, "#e4d0b0", x + 1, y - 23, 4, 4)

func LOBBY_BUILDINGS__library(g = null, x = null, y = null):
	# Spell decks: a tall, narrow card shop
	laShade(g, x + 3, y, 21)
	laPlanks(g, x - 16, y - 27, 32, 27, LA.get("wood"))
	laR(g, "#e4c898", x - 14, y - 27, 28, 11)
	laR(g, JS.idx(LA.get("wood"), 2), x - 16, y - 16, 32, 2)
	for c in JS.iter([-16, -1, 14]):
		laR(g, JS.idx(LA.get("wood"), 2), x + c, y - 27, 2, 27)
	laRoof(g, x, y - 26, 21, 3, 22, LA.get("plum"), 3)
	laR(g, JS.idx(LA.get("dark"), 1), x + 9, y - 46, 5, 11)
	laR(g, JS.idx(LA.get("dark"), 0), x + 8, y - 47, 7, 2)
	laWindow(g, x, y - 32, 6, 8)
	laWindow(g, x - 8, y - 18, 5, 6)
	laWindow(g, x + 7, y - 18, 5, 6)
	laDoor(g, x - 6, y, 9, 13)
	laR(g, LA.get("ink"), x + 3, y - 12, 11, 9)
	laR(g, LA.get("glass"), x + 4, y - 11, 9, 7)
	for c in JS.iter([["#d84850", 4], ["#4880d8", 7], ["#50a858", 10]]):
		laR(g, JS.idx(c, 0), x + JS.un(JS.idx(c, 1)), y - 9, 2, 5)
	laR(g, JS.idx(LA.get("wood"), 2), x + 17, y - 24, 7, 1)
	# Two cards on the sign
	laR(g, LA.get("ink"), x + 17, y - 22, 8, 10)
	laR(g, "#fff4d8", x + 18, y - 21, 4, 7)
	laR(g, "#d84850", x + 21, y - 20, 3, 7)
	laR(g, JS.idx(LA.get("gold"), 0), x + 22, y - 18, 1, 2)

func LOBBY_BUILDINGS__vault(g = null, x = null, y = null):
	# Staff workshop: a wood carver's hut, open at the front
	laShade(g, x + 3, y, 26)
	laR(g, JS.idx(LA.get("dark"), 1), x + 11, y - 44, 7, 16)
	laR(g, JS.idx(LA.get("dark"), 0), x + 10, y - 45, 9, 2)
	laR(g, JS.idx(LA.get("dark"), 2), x + 16, y - 43, 2, 14)
	laPlanks(g, x - 21, y - 21, 42, 21, LA.get("wood"))
	laR(g, "#3a1c18", x - 12, y - 19, 24, 19)
	laR(g, "#a8582c", x - 11, y - 18, 22, 13)
	laR(g, "#e89848", x - 8, y - 17, 16, 9)
	laR(g, JS.idx(LA.get("wood"), 2), x - 10, y - 7, 20, 2)
	laR(g, JS.idx(LA.get("wood"), 0), x - 10, y - 8, 20, 1)
	laR(g, JS.idx(LA.get("wood"), 2), x - 9, y - 5, 2, 5)
	laR(g, JS.idx(LA.get("wood"), 2), x + 7, y - 5, 2, 5)
	laR(g, JS.idx(LA.get("wood"), 1), x - 7, y - 10, 12, 1)
	laR(g, "#6cd0f0", x + 5, y - 12, 3, 3)
	laRoof(g, x, y - 20, 26, 13, 14, LA.get("moss"), 5)
	for c in JS.iter([-22, -13, 12, 20]):
		laR(g, JS.idx(LA.get("wood"), 2), x + c, y - 21, 3, 21)
		laR(g, JS.idx(LA.get("wood"), 0), x + c, y - 21, 1, 21)
	# Staffs by the door, and logs to carve
	var _arr2 = JS.iter([[-28, "#ff6858"], [-25, "#ffe060"], [-22, "#68b0ff"]])
	for i in range(len(_arr2)):
		var c = _arr2[i]
		laR(g, JS.idx(LA.get("wood"), 0), x + JS.un(JS.idx(c, 0)), (y - 17) + i, 1, 17 - i)
		laOval(g, JS.idx(c, 1), (x + JS.un(JS.idx(c, 0))) + 0.5, (y - 19) + i, 2, 2)
	for l in JS.iter([[17, -3], [22, -3], [27, -3], [19, -7], [24, -7], [22, -11]]):
		laOval(g, JS.idx(LA.get("wood"), 2), x + JS.un(JS.idx(l, 0)), (y + JS.un(JS.idx(l, 1))) + 1, 3, 3)
		laOval(g, JS.idx(LA.get("wood"), 0), x + JS.un(JS.idx(l, 0)), (y + JS.un(JS.idx(l, 1))) + 1, 2, 2)

func LOBBY_BUILDINGS__tailor(g = null, x = null, y = null):
	# Your wizard: a tailor's shop under a wizard's hat
	laShade(g, x + 3, y, 25)
	laR(g, "#d8bc94", x - 18, y - 22, 36, 22)
	laR(g, "rgba(20,10,48,0.22)", x + 12, y - 22, 6, 22)
	for c in JS.iter([-18, 16]):
		laR(g, JS.idx(LA.get("wood"), 2), x + c, y - 22, 2, 22)
	laR(g, JS.idx(LA.get("wood"), 2), x - 18, y - 2, 36, 2)
	# The hat: a wide brim, a gold band and a tip that leans over
	for r in range(25):
		var w = JS.round(15 * (1 - (r / 27.0)))
		var lean = (((r - 13) * (r - 13)) * 0.07 if r > 13 else 0)
		var yy = (y - 25) - r
		laR(g, JS.idx(LA.get("slate"), 1), (x - w) + lean, yy, w * 2, 1)
		laR(g, JS.idx(LA.get("slate"), 0), (x - w) + lean, yy, max(1, w * 0.5), 1)
		laR(g, JS.idx(LA.get("slate"), 2), (x + (w * 0.5)) + lean, yy, max(1, w * 0.5), 1)
	laR(g, JS.idx(LA.get("gold"), 1), x - 14, y - 28, 28, 3)
	laR(g, JS.idx(LA.get("gold"), 0), x - 14, y - 28, 12, 1)
	laR(g, JS.idx(LA.get("gold"), 0), x - 3, y - 29, 6, 5)
	laR(g, JS.idx(LA.get("slate"), 2), x - 1, y - 28, 2, 3)
	laOval(g, JS.idx(LA.get("slate"), 2), x, y - 23, 25, 3)
	laOval(g, JS.idx(LA.get("slate"), 1), x - 1, y - 24, 24, 2)
	laR(g, JS.idx(LA.get("slate"), 0), x - 18, y - 25, 14, 1)
	laDoor(g, x - 8, y, 9, 13)
	# A robe in the window
	laR(g, LA.get("ink"), x + 1, y - 16, 14, 13)
	laR(g, LA.get("glass"), x + 2, y - 15, 12, 11)
	laR(g, "#7844a4", x + 6, y - 11, 4, 7)
	laR(g, "#7844a4", x + 5, y - 7, 6, 3)
	laR(g, "#a868d0", x + 6, y - 11, 1, 7)
	laR(g, LA.get("ink"), x + 7, y - 13, 2, 2)
	for i in range(8):
		laR(g, ("#fff0d8" if JS.t(JS.mod(i, 2)) else "#d04858"), x + (i * 2), y - 19, 2, 3)

func LOBBY_BUILDINGS__talents(g = null, x = null, y = null):
	# The talent tree: its lights are drawn every frame
	laShade(g, x + 2, y, 24)
	laGlow(g, "180,255,120", x, y - 28, 30, 0.2)
	laR(g, JS.idx(LA.get("wood"), 2), x - 5, y - 20, 11, 20)
	laR(g, JS.idx(LA.get("wood"), 1), x - 4, y - 20, 6, 20)
	laR(g, JS.idx(LA.get("wood"), 0), x - 4, y - 20, 2, 18)
	laR(g, JS.idx(LA.get("wood"), 2), x - 9, y - 2, 19, 2)
	laR(g, JS.idx(LA.get("wood"), 1), x - 8, y - 3, 4, 2)
	laR(g, LA.get("ink"), x - 2, y - 9, 5, 7)
	laR(g, "#c8ff80", x - 1, y - 8, 3, 6)
	for b in JS.iter([
		[3, -26, 21, 11, 2],
		[-12, -26, 11, 8, 1],
		[11, -29, 12, 9, 1],
		[0, -36, 15, 10, 1],
		[-9, -33, 8, 5, 0],
		[6, -40, 8, 4, 0],
	]):
		laOval(g, JS.idx(LA.get("leaf"), JS.idx(b, 4)), x + JS.un(JS.idx(b, 0)), y + JS.un(JS.idx(b, 1)), JS.idx(b, 2), JS.idx(b, 3))
	for i in range(26):
		laR(g, (JS.idx(LA.get("leaf"), 2) if JS.t(JS.mod(i, 3)) else "#a8e070"), (x - 18) + (CutsceneKit.csHash(i + 11) * 38), (y - 42) + (CutsceneKit.csHash(i + 61) * 22), 2, 1)

func LOBBY_BUILDINGS__veil(g = null, x = null, y = null):
	laPortal(g, x, y, Veil._veilIsUnlocked())
