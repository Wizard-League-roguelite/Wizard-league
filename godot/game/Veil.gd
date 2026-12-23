# Veil — generated from js/ui/veil.js by tools/js2gd.js
extends Node


func _boot():
	pass

# ===== veil.js =====
# ── The Veil UI ───────────────────────────────────────────────────────────────
func _veilIsUnlocked():
	return (not (not JS.t(Artifacts.getMeta().get("darkOneDefeated"))))

func openVeilPanel():
	var panel = document.getElementById("lobby-panel")
	var content = document.getElementById("lobby-panel-content")
	if (not JS.t(panel) or not JS.t(content)):
		return
	_renderVeilContent(content)
	panel.style.display = "block"

func _renderVeilContent(content = null):
	var html = [null]
	# ── Locked state — Ruined Portal ──
	if not _veilIsUnlocked():
		var isSandbox = Constants.sandboxMode
		var html_2 = "\n      <div class=\"lobby-panel-title\">Ruined Portal</div>\n      <canvas id=\"ruined-portal-preview\" style=\"display:block;margin:0 auto 14px;image-rendering:pixelated;border-radius:4px;\"></canvas>\n      <div style=\"color:#8e7aa2;font-size:.72rem;margin-bottom:10px;font-style:italic;line-height:1.6;text-align:center;\">\n        An ancient archway, crumbled and still.<br>Whatever power once lived here has long since faded.\n      </div>\n      <div style=\"text-align:center;color:#946eaa;font-size:.67rem;letter-spacing:.1em;text-transform:uppercase;\">\n        — nothing stirs within —\n      </div>\n    "
		if JS.t(isSandbox):
			html_2 += "\n        <div style=\"margin-top:20px;text-align:center;\">\n          <button onclick=\"sandboxUnlockVeil()\"\n            style=\"padding:.4rem 1.2rem;border-radius:4px;font-size:.67rem;cursor:pointer;\n            font-family:'Cinzel',serif;background:#0a0614;border:1px solid #5020a0;\n            color:#a179d4;letter-spacing:.06em;transition:all .15s;\">\n            🔬 Sandbox: Unlock Mistgate\n          </button>\n        </div>\n      "
		content.innerHTML = html_2
		_drawRuinedPortalPreview(document.getElementById("ruined-portal-preview"), content)
		return
	# ── Unlocked state — full Veil UI ──
	var cfg = Mist.getMistConfig()
	var totalMist = Mist.getTotalMist()
	html[0] = "\n    <div class=\"lobby-panel-title\">The Mistgate</div>\n    <div style=\"color:#9d81d2;font-size:.72rem;margin-bottom:12px;font-style:italic;\">\n      Each burden you accept is another layer of Mist.\n    </div>\n    <div style=\"display:flex;align-items:center;gap:8px;margin-bottom:14px;padding:8px;\n                background:#120020;border:1px solid #4020aa;border-radius:6px;\">\n      <label style=\"display:flex;align-items:center;gap:8px;cursor:pointer;font-size:.8rem;\n                    color:" + ("#c080ff" if JS.t(cfg.get("active")) else "#9082ac") + ";\">\n        <input type=\"checkbox\" id=\"veil-active-toggle\" " + ("checked" if JS.t(cfg.get("active")) else "") + " style=\"accent-color:#8040cc;width:14px;height:14px;\">\n        <span>" + ("<b style=\"color:#c080ff;\">Mist Active</b> — <span style=\"color:#e0a0ff;\">🌫 " + JS.s(totalMist) + " Mist</span>" if JS.t(cfg.get("active")) else "Enter the Mist") + "</span>\n      </label>\n    </div>\n  "
	var dimmed = ("" if JS.t(cfg.get("active")) else "opacity:.35;pointer-events:none;")
	for mod in JS.iter(Mist.MIST_MODIFIERS):
		var currentTier = JS.or_(JS.idx(cfg.get("modifiers"), mod.id), 0)
		html[0] += "\n      <div style=\"" + dimmed + "margin-bottom:8px;padding:8px 10px;background:#0e0018;\n                  border:1px solid " + ("#5030aa" if currentTier > 0 else "#241840") + ";border-radius:6px;\">\n        <div style=\"display:flex;justify-content:space-between;align-items:center;margin-bottom:5px;\">\n          <span style=\"font-size:.76rem;color:#c0a0ee;\">" + JS.s(mod.get("emoji")) + " " + JS.s(mod.get("label")) + "</span>\n          <span style=\"font-size:.67rem;color:" + ("#a070ff" if currentTier > 0 else "#8b78b2") + ";\">\n            " + ("Tier " + JS.s(currentTier) + "/" + JS.s(mod.get("tiers")) if currentTier > 0 else "Off") + "\n          </span>\n        </div>\n        <div style=\"font-size:.67rem;color:" + ("#aa88dd" if currentTier > 0 else "#8b78b2") + ";margin-bottom:6px;\">\n          " + JS.s((JS.callm(mod, "desc", [currentTier]) if currentTier > 0 else "Inactive")) + "\n        </div>\n        <div style=\"display:flex;gap:4px;flex-wrap:wrap;\">\n          <button onclick=\"setMistModifier('" + JS.s(mod.id) + "',0)\"\n            style=\"" + _veilBtnStyle(currentTier == 0, "off") + "\">Off</button>"
		for t in range(1, floori(mod.get("tiers")) + 1):
			var cost = JS.reduce(JS.slice(mod.get("mistCost"), 0, t), func(a = null, b = null): return a + b, 0)
			html[0] += "<button onclick=\"setMistModifier('" + JS.s(mod.id) + "'," + JS.s(t) + ")\"\n        style=\"" + _veilBtnStyle(currentTier == t, "tier") + "\">Tier " + JS.s(t) + " <span style=\"color:#a179d4\">(+" + JS.s(cost) + ")</span></button>"
		html[0] += "</div></div>"
	html[0] += "\n    <div style=\"margin-top:10px;padding:10px;background:#1a0030;border:1px solid #5020cc;\n                border-radius:6px;text-align:center;\">\n      <span style=\"font-size:.9rem;color:#c080ff;letter-spacing:.04em;\">\n        🌫 Total Mist: <b>" + JS.s(totalMist) + "</b>\n      </span>\n      " + ("<div style=\"font-size:.67rem;color:#8b78b2;margin-top:3px;\">Enter the Mist to begin</div>" if JS.eq(totalMist, 0) else "") + "\n      " + ("<div style=\"margin-top:8px;\">\n        <button onclick=\"resetVeil()\" style=\"padding:4px 14px;border-radius:4px;font-size:.67rem;\n          cursor:pointer;font-family:'Cinzel',serif;background:#1a0010;border:1px solid #6020aa;\n          color:#9c80aa;transition:all .15s;\">Reset All</button>\n      </div>" if JS.t(cfg.get("active")) else "") + "\n    </div>"
	content.innerHTML = html[0]
	var toggle = document.getElementById("veil-active-toggle")
	if JS.t(toggle):
		var _fn1 = func():
			var meta = Artifacts.getMeta()
			if not JS.t(meta.get("mistConfig")):
				meta.mistConfig = {"active": false, "modifiers": {}}
			meta.get("mistConfig").active = toggle.checked
			Artifacts.saveMeta()
			_renderVeilContent(content)
		toggle.onchange = _fn1

func _veilBtnStyle(active = null, type_ = null):
	var base = "padding:3px 9px;border-radius:4px;font-size:.67rem;cursor:pointer;\n                font-family:'Cinzel',serif;transition:all .15s;"
	if (JS.t(active) and JS.eq(type_, "off")):
		return base + "background:#2a0040;border:1px solid #8040cc;color:#c080ff;"
	if JS.t(active):
		return base + "background:#4020aa;border:1px solid #c080ff;color:#fff;"
	return base + "background:#111;border:1px solid #2a1840;color:#8b78b2;"

func setMistModifier(modId = null, tier = null):
	var meta = Artifacts.getMeta()
	if not JS.t(meta.get("mistConfig")):
		meta.mistConfig = {"active": true, "modifiers": {}}
	meta.get("mistConfig").get("modifiers")[modId] = tier
	Artifacts.saveMeta()
	var content = document.getElementById("lobby-panel-content")
	if JS.t(content):
		_renderVeilContent(content)

func resetVeil():
	var meta = Artifacts.getMeta()
	meta.mistConfig = {"active": false, "modifiers": {}}
	Artifacts.saveMeta()
	var content = document.getElementById("lobby-panel-content")
	if JS.t(content):
		_renderVeilContent(content)

# ── Ruined portal close-up preview in the locked panel ────────────────────────
func _drawRuinedPortalPreview(canvas = null, content = null):
	if not JS.t(canvas):
		return
	var panelW = (content.clientWidth if (JS.t(content) and JS.t(content.get("clientWidth"))) else 280)
	var size = min(220, panelW - 32)
	canvas.width = JS.round(size)
	canvas.height = JS.round(size * 1.05)
	canvas.style.width = JS.s(canvas.width) + "px"
	canvas.style.height = JS.s(canvas.height) + "px"
	var ctx = canvas.getContext("2d")
	var W = canvas.width
	var H = canvas.height
	# Dark stone background
	ctx.fillStyle = "#070510"
	ctx.fillRect(0, 0, W, H)
	# Ground line
	var groundY = H * 0.82
	ctx.fillStyle = "#0e0c14"
	ctx.fillRect(0, groundY, W, H - groundY)
	ctx.strokeStyle = "#1a1525"
	ctx.lineWidth = 1
	ctx.beginPath()
	ctx.moveTo(0, groundY)
	ctx.lineTo(W, groundY)
	ctx.stroke()
	var cell = max(2, floori(H / 60.0))
	ctx.setTransform(cell, 0, 0, cell, 0, 0)
	LobbyArt.laPortal(ctx, JS.round((W / 2.0) / float(cell)), JS.round(groundY / float(cell)) + 2, false)

# ── Mistgate cinematic — plays when returning to lobby after beating the Game Master ──
func _veilUnlockScene(t = null, s = null):
	var gy = CutsceneKit.csH * (0.62 if JS.t(CutsceneKit.csTall) else 0.74)
	var x = CutsceneKit.csW / 2.0
	var h = (520 if JS.t(CutsceneKit.csTall) else 460)
	var power = CutsceneKit.csInOut(CutsceneKit.csRange(s, 1, 3.4))
	var after = s - 3.4
	CutsceneKit.csCam(0, 0, CutsceneKit.csLerp(1, 1.1, CutsceneKit.csInOut(t)), 0, ((5 * power) * (1 - CutsceneKit.csRange(after, 0, 0.6))) + (14 * exp((-after) * 4) if after > 0 else 0))
	CutsceneKit.csFill([[0, "#07041a"], [0.55, "#241050"], [1, "#0a0520"]])
	CutsceneKit.csDepth(0.1)
	CutsceneKit.csStars(110, CutsceneKit.csH * 0.7, 0.9)
	CutsceneKit.csDepth(1)
	CutsceneKit.csCtx.fillStyle = "#140c2c"
	CutsceneKit.csCtx.fillRect(-CutsceneKit.csW, gy, CutsceneKit.csW * 3, CutsceneKit.csH)
	CutsceneKit.csHaze(gy - 70, 150, [120, 70, 200], 0.2 + (0.25 * power))
	CutsceneKit.csCtx.save()
	CutsceneKit.csCtx.translate(x, gy + 20)
	CutsceneKit.csCtx.scale(1, 0.22)
	CutsceneKit.csGlow(0, 0, 520, [170, 90, 255], 0.8 * power)
	CutsceneKit.csCtx.restore()
	CutsceneKit.csPortal(x, gy + 16, h, power, true)
	# Energy drawn in from every element
	for i in range(64):
		var k = CutsceneKit.csFrac(CutsceneKit.csHash(i) + (CutsceneKit.csSec * 0.34))
		var a = (CutsceneKit.csHash(i + 70) * PI) * 2
		var r = ((1 - k) * 560) + 10
		CutsceneKit.csCtx.fillStyle = CutsceneKit.csRgb(JS.idx(CutsceneKit.CS_ELEMENTS, JS.mod(i, 8)).get("c"), (sin(k * PI) * CutsceneKit.csRange(s, 0.6, 1.4)) * (1 - CutsceneKit.csRange(after, 0, 0.5)))
		CutsceneKit.csCtx.fillRect(x + (cos(a + (k * 2)) * r), (gy - (h * 0.45)) + ((sin(a + (k * 2)) * r) * 0.7), 6, 6)
	if after > 0:
		CutsceneKit.csRing(x, gy - (h * 0.45), 40 + (CutsceneKit.csOut(after / 1.4) * 820), 0.9, [236, 196, 255], 0.9 * (1 - CutsceneKit.csRange(after, 0, 1.4)), 10)
		CutsceneKit.csBurst(x, gy - (h * 0.45), after, 60, 900, 900, 80, 1.8, [236, 196, 255], 7)
	CutsceneKit.csFlat()
	var a = CutsceneKit.csOut(CutsceneKit.csRange(s, 3.5, 4.1))
	var y = CutsceneKit.csH * (0.74 if JS.t(CutsceneKit.csTall) else 0.86)
	CutsceneKit.csTitle("THE MISTGATE WAKES", y, 60, 0.84, "#ecc8ff", "#8a40ff", a, 26)
	CutsceneKit.csTitle("Harder runs wait on the other side", y + (50 if JS.t(CutsceneKit.csTall) else 46), 26, 0.86, "#c8a4f0", "#50209a", CutsceneKit.csRange(s, 4.3, 5), 8)

func playVeilUnlockAnimation(onDone = null):
	CutsceneKit.csPlay([{"d": 8.5, "draw": _veilUnlockScene, "snd": "veil"}], onDone)
