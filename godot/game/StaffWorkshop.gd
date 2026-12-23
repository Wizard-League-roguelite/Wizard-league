# StaffWorkshop — generated from js/ui/staffWorkshop.js by tools/js2gd.js
extends Node

var _ws = null
var _wsBox = null
# the element the editor is drawn in
var _wsTitle = ""
var _wsOnDone = null
# ── Before a new game plus run: build a staff, or take one from the tree ──────
var _staffChoiceDone = null

func _boot():
	# ===== staffWorkshop.js =====
	# ─── STAFF WORKSHOP — building the staff ─────────────────────────────────────
	# One editor, used in four places: the workshop in the lobby, after each gym, at a campfire
	# (one swap, old staff only) and before a new game plus run.
	# Also the choice of a part after a gym, and the choice after the Game Master falls.
	# The staff being edited.
	# mode: 'lobby' saves each change at once. 'refit' and 'swap' change the run when confirmed.
	_ws = {"mode": "lobby", "staffId": "old", "slots": [], "start": [], "pick": 0}

# ── Opening the editor ────────────────────────────────────────────────────────
func openStaffWorkshop(content = null, title = null):
	var meta = Staffs.staffMeta()
	_wsBox = content
	_wsTitle = title
	_ws = {
		"mode": "lobby",
		"staffId": meta.get("staffId"),
		"slots": Staffs.savedStaffSlots(meta.get("staffId")),
		"start": [],
		"pick": 0,
	}
	_wsRender()
	Staffs.markPartsSeen()

# Between zones: change anything
func showStaffRefit(onDone = null):
	_openRunEditor("refit", onDone)

# At a campfire: change one component
func showStaffSwap(onDone = null):
	_openRunEditor("swap", onDone)

func _openRunEditor(mode = null, onDone = null):
	var s = State.player.get("_staff")
	if not JS.t(s):
		onDone.call()
		return
	_wsOnDone = onDone
	# The parts scroll, and the button under them stays in view
	var panel = _staffOverlay("staff-refit-overlay")
	panel.innerHTML = "<div class=\"staff-scroll\" id=\"staff-refit-body\"></div><div class=\"staff-foot\"><button class=\"staff-btn\" id=\"staff-refit-done\" onclick=\"wsDone()\">Continue</button></div>"
	_wsBox = document.getElementById("staff-refit-body")
	_ws = {
		"mode": mode,
		"staffId": s.id,
		"slots": JS.slice(s.get("slots")),
		"start": JS.slice(s.get("slots")),
		"pick": 0,
	}
	_wsRender()
	Staffs.markPartsSeen()

# A panel over the whole screen. Returns the element to fill.
func _staffOverlay(id = null):
	_closeStaffOverlay(id)
	var overlay = document.createElement("div")
	overlay.id = id
	overlay.className = "staff-overlay"
	var panel = document.createElement("div")
	panel.className = "staff-panel"
	overlay.appendChild(panel)
	document.body.appendChild(overlay)
	return panel

func _closeStaffOverlay(id = null):
	var old = document.getElementById(id)
	if JS.t(old):
		old.remove()

# ── Editing ───────────────────────────────────────────────────────────────────
func _wsLevel(id = null):
	return (Staffs.ownedPartLevel(id) if JS.eq(_ws.get("mode"), "lobby") else Staffs.runPartLevel(id))

func _wsChanged():
	return len(JS.filter(_ws.get("slots"), func(id = null, i = null): return not JS.eq(id, JS.idx(_ws.get("start"), i))))

func wsPickComponent(i = null):
	if not Staffs.isComponentOpen(i):
		return
	_ws.pick = i
	_wsRender()

# Fits a part in the chosen component, or takes it off if it is already there
func wsTogglePart(id = null):
	var at = JS.indexOf(_ws.get("slots"), id)
	var i = _ws.get("pick")
	var next = JS.slice(_ws.get("slots"))
	if at == i:
		next[i] = null
	else:
		if at >= 0:
			next[at] = null
		next[i] = id
	if (JS.eq(_ws.get("mode"), "swap") and len(JS.filter(next, func(p = null, k = null): return not JS.eq(p, JS.idx(_ws.get("start"), k)))) > 1):
		return
	_ws.slots = next
	if JS.eq(_ws.get("mode"), "lobby"):
		Staffs.staffMeta().get("staffSlots")[_ws.get("staffId")] = next
		Artifacts.saveMeta()
	_wsRender()

func wsPickStaff(id = null):
	if not Staffs.isStaffUnlocked(id):
		return
	Staffs.staffMeta().staffId = id
	_ws.staffId = id
	_ws.slots = Staffs.savedStaffSlots(id)
	_ws.pick = 0
	Artifacts.saveMeta()
	_wsRender()

func wsDone():
	var onDone = _wsOnDone
	if JS.t(_wsChanged()):
		Staffs.refitStaff(_ws.get("slots"))
		UI.updateStatsUI()
	_closeStaffOverlay("staff-refit-overlay")
	_wsBox = null
	_wsOnDone = null
	if JS.t(onDone):
		onDone.call()

# ── Drawing the editor ────────────────────────────────────────────────────────
func _wsRender():
	if not JS.t(_wsBox):
		return
	var layout = JS.idx(Staffs.STAFF_LAYOUTS, _ws.get("staffId"))
	var top = _wsBox.scrollTop
	var head = ""
	if JS.eq(_ws.get("mode"), "refit"):
		head = "<div class=\"staff-title\">Zone Complete</div><div class=\"staff-sub\">Change your staff before the next zone. It is locked until the next leader falls.</div>"
	elif JS.eq(_ws.get("mode"), "swap"):
		head = "<div class=\"staff-title\">Swap One Part</div><div class=\"staff-sub\">Your old staff lets you change one part at each campfire.</div>"
	else:
		var found = len(JS.arr(Staffs.STAFF_PART_IDS).filter(func(id = null): return Staffs.ownedPartLevel(id) > 0))
		head = "<div class=\"lobby-panel-title\">" + JS.s(_wsTitle) + "</div><div class=\"staff-sub\">Win parts from wizards who carry staffs, and from gym leaders. " + JS.s(found) + " of " + JS.s(len(Staffs.STAFF_PART_IDS)) + " found.</div>"
		if Staffs.isNewGamePlus():
			head += _staffPickerHTML()
	var color = JS.idx(layout.get("slots"), _ws.get("pick"))
	var hex = JS.idx(Staffs.STAFF_COLORS, color).get("hex")
	_wsBox.innerHTML = head + "\n    <div class=\"staff-build\">\n      <div class=\"staff-picture\">" + staffPictureSVG(layout.id, _ws.get("slots")) + "</div>\n      <div class=\"staff-components\">" + JS.join(JS.map(layout.get("slots"), func(c = null, i = null): return _componentHTML(c, i)), "") + "</div>\n    </div>\n    " + _bonusHTML(layout) + "\n    <div class=\"staff-parts-title\" style=\"color:" + JS.s(hex) + ";border-color:" + JS.s(hex) + "55;\">" + JS.s(JS.idx(Staffs.STAFF_COLORS, color).get("name")) + " parts for the " + JS.s(JS.idx(Staffs.STAFF_COMPONENTS, _ws.get("pick"))) + "</div>\n    <div class=\"staff-parts\">" + JS.join(JS.arr(JS.arr(Staffs.STAFF_PART_IDS).filter(func(id = null): return JS.eq(JS.idx(Staffs.STAFF_PARTS, id).get("color"), color))).map(func(id = null): return _partCardHTML(id)), "") + "</div>"
	_wsBox.scrollTop = top
	var btn = document.getElementById("staff-refit-done")
	if JS.t(btn):
		btn.textContent = ("Keep it as it is" if (JS.eq(_ws.get("mode"), "swap") and not JS.t(_wsChanged())) else "Continue")

func _bonusHTML(layout = null):
	if (layout.get("id") == "old" and not Staffs.isNewGamePlus()):
		return ""
	return "<div class=\"staff-bonus\">✦ " + JS.s(layout.get("name")) + ": " + JS.s(layout.get("bonus")) + "</div>"

func _componentHTML(color = null, i = null):
	var hex = JS.idx(Staffs.STAFF_COLORS, color).get("hex")
	var id = JS.idx(_ws.get("slots"), i)
	var open = Staffs.isComponentOpen(i)
	var picked = (open and JS.eq(i, _ws.get("pick")))
	var body = ("<div class=\"staff-comp-text\">🔒 " + Staffs.componentOpensText(i) + "</div>" if not open else ("<div class=\"staff-comp-part\">" + PassiveIcons.partIconSVG(id, 18) + " " + JS.s(JS.idx(Staffs.STAFF_PARTS, id).get("name")) + " " + _levelPips(_wsLevel(id), hex) + "</div><div class=\"staff-comp-text\">" + JS.s(Staffs.partText(id, _wsLevel(id))) + "</div>" if JS.t(id) else "<div class=\"staff-comp-text\">Empty. Holds a " + JS.s(color) + " part</div>"))
	return "<div class=\"staff-comp" + (" picked" if picked else "") + ("" if open else " locked") + "\" style=\"border-color:" + JS.s(hex) + ("" if picked else "55") + ";\" onclick=\"wsPickComponent(" + JS.s(i) + ")\">\n    <div class=\"staff-comp-name\" style=\"color:" + JS.s(hex) + ";\">" + JS.s(JS.idx(Staffs.STAFF_COMPONENTS, i)) + "</div>" + body + "</div>"

func _levelPips(level = null, hex = null):
	var s = ""
	for i in range(ceili(Staffs.STAFF_PART_MAX)):
		s += "<span class=\"staff-pip\" style=\"border-color:" + JS.s(hex) + ";background:" + JS.s((hex if i < level else "transparent")) + ";\"></span>"
	return "<span class=\"staff-pips\">" + s + "</span>"

func _partCardHTML(id = null):
	var p = JS.idx(Staffs.STAFF_PARTS, id)
	var hex = JS.idx(Staffs.STAFF_COLORS, p.get("color")).get("hex")
	var level = _wsLevel(id)
	var at = JS.indexOf(_ws.get("slots"), id)
	if not JS.t(level):
		return "<div class=\"staff-part missing\"><div class=\"staff-part-name\">" + PassiveIcons.partIconSVG(id, 22) + " " + JS.s(p.get("name")) + "</div>\n      <div class=\"staff-part-text\">" + JS.s(Staffs.partText(id, 1)) + "</div><div class=\"staff-part-note\">Not found yet</div></div>"
	# At a campfire only one component can change, so parts that would change a second are blocked
	var next = JS.slice(_ws.get("slots"))
	if at >= 0:
		next[at] = null
	if at != _ws.get("pick"):
		next[_ws.get("pick")] = id
	var blocked = (JS.eq(_ws.get("mode"), "swap") and len(JS.filter(next, func(x = null, k = null): return not JS.eq(x, JS.idx(_ws.get("start"), k)))) > 1)
	var where = ("Fitted. Tap to take off" if at == _ws.get("pick") else ("On the " + JS.s(JS.idx(Staffs.STAFF_COMPONENTS, at)) if at >= 0 else ("One swap only" if blocked else "Tap to fit")))
	var fresh = ("<span class=\"staff-new\">NEW</span>" if JS.indexOf(Staffs.staffMeta().get("unseenParts"), id) >= 0 else "")
	return "<div class=\"staff-part" + (" fitted" if at == _ws.get("pick") else "") + (" missing" if blocked else "") + "\" style=\"border-color:" + JS.s(hex) + ("" if at == _ws.get("pick") else "66") + ";\" onclick=\"wsTogglePart('" + JS.s(id) + "')\">\n    <div class=\"staff-part-name\">" + PassiveIcons.partIconSVG(id, 22) + " " + JS.s(p.get("name")) + " " + fresh + "</div>\n    <div class=\"staff-part-text\">" + JS.s(Staffs.partText(id, level)) + "</div>\n    <div class=\"staff-part-note\">" + _levelPips(level, hex) + " " + where + "</div></div>"

func _colorDots(layoutId = null):
	return JS.join(JS.arr(JS.idx(Staffs.STAFF_LAYOUTS, layoutId).get("slots")).map(func(c = null): return "<span class=\"staff-dot\" style=\"background:" + JS.s(JS.idx(Staffs.STAFF_COLORS, c).get("hex")) + ";\"></span>"), "")

# New game plus: the row of staffs to build on
func _staffPickerHTML():
	var _fn1 = func(id = null):
		var l = JS.idx(Staffs.STAFF_LAYOUTS, id)
		var open = Staffs.isStaffUnlocked(id)
		return "<div class=\"staff-pick" + (" picked" if JS.eq(id, _ws.get("staffId")) else "") + ("" if open else " locked") + "\" onclick=\"wsPickStaff('" + JS.s(id) + "')\">\n      <div class=\"staff-pick-name\">" + JS.s(l.get("name")) + "</div><div>" + _colorDots(id) + "</div>\n      <div class=\"staff-pick-text\">" + JS.s((l.get("bonus") if open else "Beat " + JS.s(l.get("leader")) + " to unlock")) + "</div></div>"
	return "<div class=\"staff-picker\">" + JS.join(JS.arr(Staffs.STAFF_ORDER).map(_fn1), "") + "</div>"

# ── Picture of a staff ────────────────────────────────────────────────────────
# Five sections, top to bottom. Each fitted part shows as its color and icon.
func staffPictureSVG(layoutId = null, slots = null):
	var wood = "#8a6238"
	var dark = "#5c3f22"
	var out = []
	var col = JS.idx(Staffs.STAFF_LAYOUTS, layoutId).get("slots")
	var tint = func(i = null): return (JS.idx(Staffs.STAFF_PARTS, JS.idx(slots, i)).get("tint") if (JS.t(JS.idx(slots, i)) and Staffs.isComponentOpen(i)) else "#2c2622")
	var edge = func(i = null): return JS.idx(Staffs.STAFF_COLORS, JS.idx(col, i)).get("hex")
	# pole
	out.append("<rect x=\"37\" y=\"34\" width=\"6\" height=\"250\" fill=\"" + wood + "\"/><rect x=\"41\" y=\"34\" width=\"2\" height=\"250\" fill=\"" + dark + "\"/>")
	# crown
	out.append("<polygon points=\"16,38 18,10 29,24 40,4 51,24 62,10 64,38\" fill=\"" + JS.s(tint.call(0)) + "\" stroke=\"" + JS.s(edge.call(0)) + "\" stroke-width=\"2\"/>")
	# orb
	out.append("<circle cx=\"40\" cy=\"82\" r=\"21\" fill=\"" + JS.s(edge.call(1)) + "\" opacity=\"0.18\"/><circle cx=\"40\" cy=\"82\" r=\"15\" fill=\"" + JS.s(tint.call(1)) + "\" stroke=\"" + JS.s(edge.call(1)) + "\" stroke-width=\"2\"/>")
	if JS.t(JS.idx(slots, 1)):
		out.append("<rect x=\"33\" y=\"74\" width=\"5\" height=\"5\" fill=\"#ffffff\" opacity=\"0.6\"/>")
	# grip
	out.append("<rect x=\"33\" y=\"122\" width=\"14\" height=\"36\" fill=\"" + JS.s(tint.call(2)) + "\" stroke=\"" + JS.s(edge.call(2)) + "\" stroke-width=\"2\"/>")
	out.append("<rect x=\"33\" y=\"130\" width=\"14\" height=\"3\" fill=\"" + dark + "\"/><rect x=\"33\" y=\"139\" width=\"14\" height=\"3\" fill=\"" + dark + "\"/><rect x=\"33\" y=\"148\" width=\"14\" height=\"3\" fill=\"" + dark + "\"/>")
	# shaft
	out.append("<polygon points=\"40,176 50,198 40,220 30,198\" fill=\"" + JS.s(tint.call(3)) + "\" stroke=\"" + JS.s(edge.call(3)) + "\" stroke-width=\"2\"/>")
	# foot
	out.append("<polygon points=\"31,240 49,240 46,266 40,290 34,266\" fill=\"" + JS.s(tint.call(4)) + "\" stroke=\"" + JS.s(edge.call(4)) + "\" stroke-width=\"2\"/>")
	return "<svg viewBox=\"0 0 80 294\" width=\"80\" height=\"294\" xmlns=\"http://www.w3.org/2000/svg\">" + JS.join(out, "") + "</svg>"

# ── After a gym: one of three parts ───────────────────────────────────────────
func showPartChoice(ids = null, onPick = null):
	var box = _staffOverlay("staff-choice-overlay")
	var wild = (not (not (JS.t(State.player.get("_staff")) and JS.t(State.player.get("_staff").get("wild")))))
	box.innerHTML = "<div class=\"staff-title\">" + ("Keep a Part of This Staff" if wild else "Choose a Staff Part") + "</div>\n    <div class=\"staff-sub\">" + ("The rest goes back to the tree when the run ends." if wild else "You keep it when the run ends. A part you own goes up a level.") + "</div>"
	var list = document.createElement("div")
	list.className = "staff-parts staff-choice"
	for id in JS.iter(ids):
		var p = JS.idx(Staffs.STAFF_PARTS, id)
		var own = Staffs.ownedPartLevel(id)
		var hex = JS.idx(Staffs.STAFF_COLORS, p.get("color")).get("hex")
		var card = document.createElement("div")
		card.className = "staff-part"
		card.style.borderColor = hex
		card.innerHTML = "<div class=\"staff-part-name\">" + PassiveIcons.partIconSVG(id, 22) + " " + JS.s(p.get("name")) + "</div>\n      <div class=\"staff-part-text\">" + JS.s(Staffs.partText(id, own + 1)) + "</div>\n      <div class=\"staff-part-note\">" + _levelPips(own + 1, hex) + " " + ("Level " + JS.s(own) + " to " + JS.s(own + 1) if JS.t(own) else "New " + JS.s(p.get("color")) + " part") + "</div>"
		var _fn2 = func():
			_closeStaffOverlay("staff-choice-overlay")
			onPick.call(id)
		card.onclick = _fn2
		list.appendChild(card)
	box.appendChild(list)

func showStaffChoice(onDone = null):
	_staffChoiceDone = onDone
	var box = _staffOverlay("staff-start-overlay")
	var id = Staffs.staffMeta().get("staffId")
	var up = func(m = null): return JS.round((m - 1) * 100)
	box.innerHTML = "<div class=\"staff-title\">The Staff Tree</div>\n    <div class=\"staff-sub\">Enemies this run have " + JS.s(up.call(Staffs.ngHPMult())) + "% more HP and hit " + JS.s(up.call(Staffs.ngDmgMult())) + "% harder.</div>\n    <div class=\"staff-start\">\n      <div class=\"staff-start-card\" onclick=\"staffChoiceBuild()\">\n        <div class=\"staff-part-name\">Build It</div>\n        <div>" + _colorDots(id) + "</div>\n        <div class=\"staff-part-text\">Take " + JS.s(("your old staff" if JS.idx(Staffs.STAFF_LAYOUTS, id).get("name") == "Your old staff" else JS.idx(Staffs.STAFF_LAYOUTS, id).get("name"))) + " with the parts you fitted in the workshop.</div>\n        <div class=\"staff-part-note\">" + JS.join(JS.arr(JS.arr(Staffs.savedStaffSlots(id)).filter(func(p = null): return not (not JS.t(p)))).map(func(p = null): return PassiveIcons.partIconSVG(p, 18)), "") + "</div>\n      </div>\n      <div class=\"staff-start-card\" onclick=\"staffChoiceTree()\">\n        <div class=\"staff-part-name\">Take What the Tree Gives</div>\n        <div class=\"staff-part-text\">A random staff with five random parts, each a level above yours. Beat a gym with it and keep one of them.</div>\n      </div>\n    </div>\n    <div class=\"staff-foot\"><button class=\"staff-btn quiet\" onclick=\"staffChoiceBack()\">Back to the lobby</button></div>"

func _startWithStaff(fromTree = null):
	Staffs._useTreeGift = fromTree
	_closeStaffOverlay("staff-start-overlay")
	var done = _staffChoiceDone
	_staffChoiceDone = null
	if JS.t(done):
		done.call()

func staffChoiceBuild():
	_startWithStaff(false)

func staffChoiceTake():
	_startWithStaff(true)

func staffChoiceBack():
	_closeStaffOverlay("staff-start-overlay")
	BetweenRuns.showBetweenRuns()

# Shows the staff the tree is offering
func staffChoiceTree():
	var gift = Staffs.treeGift()
	var l = JS.idx(Staffs.STAFF_LAYOUTS, gift.id)
	var box = _staffOverlay("staff-start-overlay")
	var _fn3 = func(id = null, i = null):
		var hex = JS.idx(Staffs.STAFF_COLORS, JS.idx(l.get("slots"), i)).get("hex")
		var level = Staffs.treeGiftLevel(id)
		return "<div class=\"staff-comp\" style=\"border-color:" + JS.s(hex) + "55;\"><div class=\"staff-comp-name\" style=\"color:" + JS.s(hex) + ";\">" + JS.s(JS.idx(Staffs.STAFF_COMPONENTS, i)) + "</div>\n      <div class=\"staff-comp-part\">" + PassiveIcons.partIconSVG(id, 18) + " " + JS.s(JS.idx(Staffs.STAFF_PARTS, id).get("name")) + " " + _levelPips(level, hex) + "</div><div class=\"staff-comp-text\">" + JS.s(Staffs.partText(id, level)) + "</div></div>"
	var rows = JS.join(JS.map(gift.get("slots"), _fn3), "")
	box.innerHTML = "<div class=\"staff-title\">The Tree Gives You " + JS.s(("Your Old Staff" if l.get("name") == "Your old staff" else l.get("name"))) + "</div>\n    <div class=\"staff-sub\">It will wait on the branch until you take it.</div>\n    <div class=\"staff-build\"><div class=\"staff-picture\">" + staffPictureSVG(gift.id, gift.get("slots")) + "</div><div class=\"staff-components\">" + rows + "</div></div>\n    <div class=\"staff-bonus\">✦ " + JS.s(l.get("name")) + ": " + JS.s(l.get("bonus")) + "</div>\n    <div class=\"staff-foot\"><button class=\"staff-btn\" onclick=\"staffChoiceTake()\">Take it</button>\n      <button class=\"staff-btn quiet\" onclick=\"showStaffChoice(_staffChoiceDone)\">Back</button></div>"

# ── After the Game Master falls: take the throne, or plant the staff ────────────
func showEndingChoice(onThrone = null, onPlant = null):
	var box = _staffOverlay("ending-choice-overlay")
	var again = Staffs.isNewGamePlus()
	var opened = JS.now()
	box.innerHTML = "<div class=\"staff-title\">The Throne Is Empty</div>\n    <div class=\"staff-sub\">The Game Master has stepped aside. Your staff hums in your hand.</div>"
	var row = document.createElement("div")
	row.className = "staff-start"
	for _e4 in JS.iter([
		[
			"Take the Throne",
			"The game needs a master. The loop goes on, and everything stays as it was. The choice will be here the next time you win.",
			onThrone,
		],
		[
			"Plant Your Staff",
			("The loop breaks again, and the tree grows taller." if again else "The loop breaks. Your staff grows into a tree in the town square that gives you new staffs. You keep your parts, but enemies are stronger from now on. This starts new game plus and cannot be undone."),
			onPlant,
		],
	]):
		var name_ = JS.idx(_e4, 0)
		var text = JS.idx(_e4, 1)
		var go = JS.idx(_e4, 2)
		var card = document.createElement("div")
		card.className = "staff-start-card"
		card.innerHTML = "<div class=\"staff-part-name\">" + JS.s(name_) + "</div><div class=\"staff-part-text\">" + JS.s(text) + "</div>"
		var _fn5 = func():
			if (JS.now() - opened) < 500:
				return
			# a second tap meant for the cutscene must not choose
			_closeStaffOverlay("ending-choice-overlay")
			go.call()
		card.onclick = _fn5
		row.appendChild(card)
	box.appendChild(row)
