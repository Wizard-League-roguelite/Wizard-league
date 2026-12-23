# Staffs — generated from js/data/staffs.js by tools/js2gd.js
extends Node

var STAFF_COLORS = null
var STAFF_COMPONENTS = null
var STAFF_PART_MAX = 3
var STAFF_PARTS = null
var STAFF_PART_IDS = null
var STAFF_LAYOUTS = null
var STAFF_ORDER = null
# ── New game plus difficulty ──────────────────────────────────────────────────
# Enemies grow a little after every new game plus run, up to a limit, so a losing streak
# can't make the game impossible. A leader's grudge ends when you beat them.
var NG_HP_BASE = 0.25
var NG_HP_STEP = 0.03
var NG_DMG_BASE = 0.1
var NG_DMG_STEP = 0.02
var NG_AGE_CAP = 10
var GRUDGE_HP = 0.08
var GRUDGE_DMG = 0.05
var GRUDGE_CAP = 3
var STAFF_PART_ZONES = null
var PART_ZONE_CHANCE = 0.75
# ── The staff in a run ────────────────────────────────────────────────────────
var _useTreeGift = false
var STAFF_TINT_CHARS = null
var STAFF_SHADE_CHARS = null
# the same in shadow
var STAFF_CHARS = "fgFGABCDEVWXYZ"
var STAFF_STAMPS = null
var STAFF_STAMPS_ROGUE = null
var _staffSpriteCache = null

func _boot():
	# ===== staffs.js =====
	# ─── STAFFS ──────────────────────────────────────────────────────────────────
	# A staff has five components. Each component has a color and holds one part of that color.
	# Parts are won from wizards, kept between runs, and level up when won again.
	# Planting the staff after the final boss starts new game plus: more staffs, tougher enemies.
	# 
	# Kept between runs, in the save slot (getMeta):
	# staffParts    {partId: level 1-3}        staffSlots  {staffId: [partId or null, x5]}
	# staffId       the staff used in builds   staffs      unlocked staff ids besides 'old'
	# unseenParts   for the lobby dot          planted     staffs planted (above 0: new game plus)
	# treeAge       new game plus runs ended   grudges     {leader name: times they beat you}
	# treeGift      {id, slots} the random staff the tree is offering
	# staffClaims   {run, got} so continuing a saved run can't win the same part twice
	# Kept for the run, as plain data so saved runs work:
	# player._staff {id, slots, wild: {partId: level} or null}, _staffStats, _staffGiven, _staffRun
	STAFF_COLORS = {
		"red": {"name": "Red", "hex": "#e0605a", "use": "power in battle"},
		"blue": {"name": "Blue", "hex": "#5a9ae8", "use": "protection and healing"},
		"yellow": {"name": "Yellow", "hex": "#e8c050", "use": "gold, items and rewards"},
	}
	STAFF_COMPONENTS = ["Crown", "Orb", "Grip", "Shaft", "Foot"]
	# vals: the number for levels 1, 2 and 3.   stat: added to that player field while fitted.
	# once: given the first time the part is fitted in a run (gold, rerolls, lives).
	# tint: the part's color on the staff. Its shape in the workshop is in js/ui/staffArt.js.
	STAFF_PARTS = {
		"iron_will": {
			"id": "iron_will",
			"name": "Iron Will",
			"color": "red",
			"stat": "attackPower",
			"vals": [3, 5, 8],
			"tint": "#d8d4e0",
			"text": "+{v} Attack Power",
		},
		"focus_lens": {
			"id": "focus_lens",
			"name": "Focus Lens",
			"color": "red",
			"stat": "effectPower",
			"vals": [3, 5, 8],
			"tint": "#d060ff",
			"text": "+{v} Effect Power",
		},
		"storm_core": {
			"id": "storm_core",
			"name": "Storm Core",
			"color": "red",
			"stat": "basicDmgFlat",
			"vals": [2, 4, 6],
			"tint": "#ffe040",
			"text": "+{v} damage on your basic attack",
		},
		"battle_rhythm": {
			"id": "battle_rhythm",
			"name": "Battle Rhythm",
			"color": "red",
			"vals": [5, 4, 3],
			"tint": "#ff8a30",
			"text": "+1 action every {v} turns",
		},
		"quick_hands": {
			"id": "quick_hands",
			"name": "Quick Hands",
			"color": "red",
			"vals": [5, 15, 0],
			"tint": "#ff5a5a",
			"text": "+1 action on turn one of your first {v} battles",
			"textMax": "+1 action on turn one of every battle",
		},
		"hardy_soul": {
			"id": "hardy_soul",
			"name": "Hardy Soul",
			"color": "blue",
			"stat": "baseMaxHPBonus",
			"vals": [12, 20, 35],
			"tint": "#ff7090",
			"text": "+{v} max HP",
		},
		"iron_skin": {
			"id": "iron_skin",
			"name": "Iron Skin",
			"color": "blue",
			"stat": "defense",
			"vals": [2, 4, 6],
			"tint": "#8494a8",
			"text": "+{v} Defense",
		},
		"ember_heart": {
			"id": "ember_heart",
			"name": "Ember Heart",
			"color": "blue",
			"stat": "_healBonus",
			"vals": [0.05, 0.1, 0.2],
			"percent": true,
			"tint": "#ff7a40",
			"text": "+{v}% healing",
		},
		"survivors_grit": {
			"id": "survivors_grit",
			"name": "Survivor's Grit",
			"color": "blue",
			"once": "revives",
			"vals": [1, 1, 1],
			"heals": [0, 25, 50],
			"tint": "#60d890",
			"text": "+1 life",
			"textHeal": "+1 life, and heal {h} HP more on revive",
		},
		"bulwark": {
			"id": "bulwark",
			"name": "Bulwark",
			"color": "blue",
			"stat": "_blockStart",
			"vals": [5, 10, 15],
			"tint": "#4a80e8",
			"text": "Start each battle with {v} Block",
		},
		"gold_hoard": {
			"id": "gold_hoard",
			"name": "Gold Hoard",
			"color": "yellow",
			"once": "gold",
			"vals": [30, 50, 80],
			"tint": "#ffc830",
			"text": "Start the run with {v} gold",
		},
		"warlords_banner": {
			"id": "warlords_banner",
			"name": "Warlord's Banner",
			"color": "yellow",
			"vals": [3, 5, 8],
			"tint": "#e04848",
			"text": "+{v} gold for each battle you win",
		},
		"loaded_dice": {
			"id": "loaded_dice",
			"name": "Loaded Dice",
			"color": "yellow",
			"once": "_rerolls",
			"vals": [1, 2, 3],
			"tint": "#f0ece0",
			"text": "Start the run with {v} rerolls",
			"textOne": "Start the run with 1 reroll",
		},
		"scavenger": {
			"id": "scavenger",
			"name": "Scavenger",
			"color": "yellow",
			"vals": [0.05, 0.1, 0.15],
			"percent": true,
			"tint": "#a87840",
			"text": "+{v}% chance of an item drop",
		},
		"keen_eye": {
			"id": "keen_eye",
			"name": "Keen Eye",
			"color": "yellow",
			"vals": [0.04, 0.08, 0.12],
			"percent": true,
			"tint": "#50e0c8",
			"text": "+{v}% chance that a new spell is Kindled",
		},
	}
	STAFF_PART_IDS = JS.keys(STAFF_PARTS)
	# slots: the color of the Crown, Orb, Grip, Shaft and Foot
	STAFF_LAYOUTS = {
		"old": {
			"id": "old",
			"name": "Your old staff",
			"slots": ["red", "blue", "yellow", "red", "blue"],
			"bonus": "Swap one part at each campfire",
			"leader": null,
			"element": null,
		},
		"ignis": {
			"id": "ignis",
			"name": "Ignis's staff",
			"slots": ["red", "red", "yellow", "red", "red"],
			"bonus": "The first hit of each battle deals double damage",
			"leader": "Ignis",
			"element": "Fire",
		},
		"volta": {
			"id": "volta",
			"name": "Volta's staff",
			"slots": ["red", "red", "yellow", "red", "yellow"],
			"bonus": "+1 action on turn one of each battle",
			"leader": "Volta",
			"element": "Lightning",
		},
		"florae": {
			"id": "florae",
			"name": "Florae's staff",
			"slots": ["blue", "red", "yellow", "blue", "blue"],
			"bonus": "Heal 5% of max HP after each win",
			"leader": "Florae",
			"element": "Nature",
		},
		"zephyr": {
			"id": "zephyr",
			"name": "Zephyr's staff",
			"slots": ["yellow", "blue", "yellow", "red", "yellow"],
			"bonus": "+1 reroll at the start of each zone",
			"leader": "Zephyr",
			"element": "Air",
		},
	}
	STAFF_ORDER = ["old", "ignis", "volta", "florae", "zephyr"]
	# ── Discovering parts ─────────────────────────────────────────────────────────
	# A part is unknown until you meet a wizard who carries it, are offered it, or hold it.
	# Each zone has parts that its wizards carry more often, which the workshop gives as a clue.
	STAFF_PART_ZONES = {
		"Fire": ["iron_will", "battle_rhythm", "ember_heart", "warlords_banner"],
		"Lightning": ["focus_lens", "storm_core", "bulwark", "loaded_dice"],
		"Nature": ["hardy_soul", "iron_skin", "survivors_grit", "scavenger"],
		"Air": ["quick_hands", "gold_hoard", "keen_eye"],
	}
	# ── How the staff looks on the wizard ─────────────────────────────────────────
	# The staff in the player sprites is a line of 'f'. Each fitted part is stamped over it, using two
	# letters per component so that every component has its own color and a shaded side, G for
	# highlights and F for the grain of the wood.
	STAFF_TINT_CHARS = ["A", "B", "C", "D", "E"]
	# a component's color
	STAFF_SHADE_CHARS = ["V", "W", "X", "Y", "Z"]
	# every letter that can be part of the staff
	# Where each component goes: [row, column, letters]
	STAFF_STAMPS = [
		[[0, 0, "A...V"], [1, 0, "A...V"], [2, 0, "AA.VV"], [3, 1, "AAV"]],
		[[0, 2, "B"], [1, 1, "BGW"], [2, 2, "W"]],
		[[8, 2, "C"], [9, 2, "X"], [10, 2, "C"], [11, 2, "X"], [12, 2, "C"]],
		[[15, 1, "DGY"], [16, 2, "Y"]],
		[[27, 2, "E"], [28, 2, "E"], [29, 2, "Z"]],
	]
	# The Hexblade's staff is slung across the back: its top is left of the hat and its foot far right
	STAFF_STAMPS_ROGUE = [
		[[0, 6, "A...V"], [1, 6, "A...V"], [2, 6, "AA.VV"], [3, 7, "AAV"]],
		[[0, 8, "B"], [1, 7, "BGW"], [2, 8, "W"]],
		[[15, 20, "C"], [16, 20, "X"], [17, 20, "C"], [18, 20, "X"]],
		[[21, 21, "GY"], [22, 21, "D"]],
		[[27, 22, "E"], [28, 21, "EZ"], [29, 21, "Z"]],
	]
	_staffSpriteCache = {}

# ── Save data ─────────────────────────────────────────────────────────────────
func staffMeta():
	var meta = Artifacts.getMeta()
	if not JS.t(meta.get("staffParts")):
		_setUpStaffMeta(meta)
	return meta

# First use of a save slot: hand out the starting parts, and turn old artifacts into parts
func _setUpStaffMeta(meta = null):
	var parts = {"iron_will": 1, "hardy_soul": 1, "gold_hoard": 1}
	for a in JS.iter(JS.or_(meta.get("artifacts"), [])):
		if not JS.t(JS.idx(STAFF_PARTS, a.id)):
			continue
		var star = JS.or_(a.get("star"), 0)
		parts[a.id] = max(JS.or_(JS.idx(parts, a.id), 0), (3 if star >= 3 else (2 if star >= 1 else 1)))
	meta.staffParts = parts
	meta.staffId = "old"
	meta.staffs = []
	meta.unseenParts = []
	meta.planted = 0
	meta.treeAge = 0
	meta.grudges = {}
	meta.staffSlots = {}
	# The artifact that was equipped keeps its place
	var slots = ["iron_will", "hardy_soul", "gold_hoard", null, null]
	var active = JS.idx(STAFF_PARTS, meta.get("activeArtifactId"))
	if ((JS.t(active) and JS.t(JS.idx(parts, active.id))) and JS.indexOf(slots, active.id) < 0):
		slots[JS.indexOf(STAFF_LAYOUTS.get("old").get("slots"), active.get("color"))] = active.id
	meta.get("staffSlots").old = slots
	Artifacts.saveMeta()

func isNewGamePlus():
	return (JS.or_(staffMeta().get("planted"), 0)) > 0

func ownedPartLevel(id = null):
	return JS.or_(JS.idx(staffMeta().get("staffParts"), id), 0)

func isStaffUnlocked(id = null):
	return (JS.eq(id, "old") or JS.indexOf(staffMeta().get("staffs"), id) >= 0)

# The Shaft opens with the first leader beaten, the Foot with two in one run
func isComponentOpen(i = null):
	if (i < 3 or isNewGamePlus()):
		return true
	return (JS.or_(staffMeta().get("gymsBeaten"), 0)) >= (1 if JS.eq(i, 3) else 2)

func componentOpensText(i = null):
	return ("Opens the first time you win a Badge Trial" if JS.eq(i, 3) else "Opens the first time you beat two leaders in one run")

# The saved parts on a staff. A staff that has never been built is filled with your best parts.
func savedStaffSlots(staffId = null):
	var meta = staffMeta()
	if not JS.t(JS.idx(meta.get("staffSlots"), staffId)):
		var used = []
		var _fn1 = func(color = null):
			var best = JS.or_(JS.idx(JS.sort(JS.arr(STAFF_PART_IDS).filter(func(id = null): return ((JS.eq(JS.idx(STAFF_PARTS, id).get("color"), color) and ownedPartLevel(id) > 0) and JS.indexOf(used, id) < 0)), func(a = null, b = null): return ownedPartLevel(b) - ownedPartLevel(a)), 0), null)
			if JS.t(best):
				used.append(best)
			return best
		meta.get("staffSlots")[staffId] = JS.arr(JS.idx(STAFF_LAYOUTS, staffId).get("slots")).map(_fn1)
		Artifacts.saveMeta()
	return JS.idx(meta.get("staffSlots"), staffId)

func partText(id = null, level = null):
	var p = JS.idx(STAFF_PARTS, id)
	var lv = max(1, min(STAFF_PART_MAX, JS.or_(level, 1)))
	var v = JS.idx(p.get("vals"), lv - 1)
	if (JS.t(p.get("heals")) and JS.t(JS.idx(p.get("heals"), lv - 1))):
		return JS.replace(p.get("textHeal"), "{h}", JS.s(JS.idx(p.get("heals"), lv - 1)))
	if (JS.t(p.get("textMax")) and lv == STAFF_PART_MAX):
		return p.get("textMax")
	if (JS.t(p.get("textOne")) and JS.eq(v, 1)):
		return p.get("textOne")
	return JS.replace(p.get("text"), "{v}", JS.s((JS.round(v * 100) if JS.t(p.get("percent")) else v)))

# how often a carrier has one of its zone's parts
func isPartKnown(id = null):
	return (ownedPartLevel(id) > 0 or JS.indexOf(JS.or_(staffMeta().get("knownParts"), []), id) >= 0)

func notePartsMet(ids = null):
	var meta = staffMeta()
	if not JS.t(meta.get("knownParts")):
		meta.knownParts = []
	var fresh = JS.arr(ids).filter(func(id = null): return not isPartKnown(id))
	if not JS.t(len(fresh)):
		return
	meta.knownParts = JS.concat(meta.get("knownParts"), [fresh])
	Artifacts.saveMeta()

func partZone(id = null):
	return JS.find(JS.keys(STAFF_PART_ZONES), func(z = null): return JS.indexOf(JS.idx(STAFF_PART_ZONES, z), id) >= 0)

# ── Winning parts ─────────────────────────────────────────────────────────────
# Adds a part, or raises one you own by a level. Returns the new level.
func winPart(id = null):
	var meta = staffMeta()
	meta.get("staffParts")[id] = min(STAFF_PART_MAX, (JS.or_(JS.idx(meta.get("staffParts"), id), 0)) + 1)
	if JS.indexOf(meta.get("unseenParts"), id) < 0:
		meta.get("unseenParts").append(id)
	Artifacts.saveMeta()
	syncStaff()
	return JS.idx(meta.get("staffParts"), id)

func hasUnseenPart():
	return len(staffMeta().get("unseenParts")) > 0

func markPartsSeen():
	var meta = staffMeta()
	if not JS.t(len(meta.get("unseenParts"))):
		return
	meta.unseenParts = []
	Artifacts.saveMeta()

# A random part that can still be won, leaning towards ones you don't own. null if there are none.
# color: only parts of that color. zone: an element whose own parts are likelier. Both can be null.
func rollPart(color = null, zone = null):
	var pool = JS.arr(STAFF_PART_IDS).filter(func(id = null): return (ownedPartLevel(id) < STAFF_PART_MAX and (not JS.t(color) or JS.eq(JS.idx(STAFF_PARTS, id).get("color"), color))))
	var local = JS.arr(pool).filter(func(id = null): return JS.indexOf(JS.or_(JS.idx(STAFF_PART_ZONES, zone), []), id) >= 0)
	if (JS.t(len(local)) and JS.random() < PART_ZONE_CHANCE):
		pool = local
	var fresh = JS.arr(pool).filter(func(id = null): return not JS.t(ownedPartLevel(id)))
	var from = (fresh if (JS.t(len(fresh)) and JS.random() < 0.6) else pool)
	return (JS.idx(from, floori(JS.random() * len(from))) if JS.t(len(from)) else null)

# What a beaten leader offers: one part of each color, or a part of the tree's staff to keep
func gymPartOffer():
	var s = State.player.get("_staff")
	if (JS.t(s) and JS.t(s.get("wild"))):
		var own = JS.arr(JS.keys(s.get("wild"))).filter(func(id = null): return ownedPartLevel(id) < STAFF_PART_MAX)
		if JS.t(len(own)):
			return own
	return JS.arr(JS.arr(JS.keys(STAFF_COLORS)).map(func(c = null): return rollPart(c, null))).filter(func(id = null): return not (not JS.t(id)))

# Staff rewards already taken in the current run
func _staffClaims():
	var meta = staffMeta()
	var run = JS.or_(State.player.get("_staffRun"), "")
	if (not JS.t(meta.get("staffClaims")) or not JS.eq(meta.get("staffClaims").get("run"), run)):
		meta.staffClaims = {"run": run, "got": []}
	return meta.get("staffClaims").get("got")

func staffRewardTaken(what = null):
	return JS.indexOf(_staffClaims(), what) >= 0

# Wins the part a reward gives. Returns {id, level}, or null if the reward was already taken.
func takeStaffReward(what = null, partId = null):
	if staffRewardTaken(what):
		return null
	_staffClaims().append(what)
	return {"id": partId, "level": winPart(partId)}

# The components a part you just won could go on: open ones of its color. Empty if it is already fitted.
func partFits(id = null):
	var s = State.player.get("_staff")
	if (not JS.t(s) or JS.indexOf(s.get("slots"), id) >= 0):
		return []
	var colors = JS.idx(STAFF_LAYOUTS, s.id).get("slots")
	return JS.arr([0, 1, 2, 3, 4]).filter(func(i = null): return (JS.eq(JS.idx(colors, i), JS.idx(STAFF_PARTS, id).get("color")) and isComponentOpen(i)))

func fitPart(id = null, i = null):
	var next = JS.slice(State.player.get("_staff").get("slots"))
	next[i] = id
	refitStaff(next)

# Called when a leader falls. prevBest: the most leaders beaten in one run before this.
# Returns messages for the loot screen.
func onLeaderBeaten(gym = null, prevBest = null):
	var meta = staffMeta()
	var news = []
	if not isNewGamePlus():
		if (prevBest < 1 and meta.get("gymsBeaten") >= 1):
			news.append({"title": "Shaft opened", "text": "Your staff can hold one more red part."})
		if (prevBest < 2 and meta.get("gymsBeaten") >= 2):
			news.append({"title": "Foot opened", "text": "Your staff can hold one more blue part."})
	if not JS.t(gym):
		return news
	if JS.t(JS.idx(meta.get("grudges"), gym.get("name"))):
		JS.del(meta.get("grudges"), gym.get("name"))
		Artifacts.saveMeta()
	var won = JS.find(STAFF_ORDER, func(id = null): return JS.eq(JS.idx(STAFF_LAYOUTS, id).get("element"), gym.get("element")))
	if ((JS.t(State.player.get("_ngPlus")) and JS.t(won)) and not isStaffUnlocked(won)):
		meta.get("staffs").append(won)
		Artifacts.saveMeta()
		news.append({
			"title": JS.s(JS.idx(STAFF_LAYOUTS, won).get("name")) + " unlocked",
			"text": JS.s(JS.idx(STAFF_LAYOUTS, won).get("bonus")) + ".",
		})
	return news

# ── New game plus ─────────────────────────────────────────────────────────────
func plantStaff():
	var meta = staffMeta()
	meta.planted = (JS.or_(meta.get("planted"), 0)) + 1
	Artifacts.saveMeta()

func ngHPMult():
	return (1 + NG_HP_BASE) + (NG_HP_STEP * min(NG_AGE_CAP, JS.or_(staffMeta().get("treeAge"), 0)))

func ngDmgMult():
	return (1 + NG_DMG_BASE) + (NG_DMG_STEP * min(NG_AGE_CAP, JS.or_(staffMeta().get("treeAge"), 0)))

func enemyHPMult(enc = null):
	if not JS.t(State.player.get("_ngPlus")):
		return 1
	return State.player.get("_ngPlus").get("hp") * (1 + (GRUDGE_HP * _grudge(enc)))

func enemyDmgMult(enc = null):
	if not JS.t(State.player.get("_ngPlus")):
		return 1
	return State.player.get("_ngPlus").get("dmg") * (1 + (GRUDGE_DMG * _grudge(enc)))

func _grudge(enc = null):
	return (min(GRUDGE_CAP, JS.or_(JS.idx(staffMeta().get("grudges"), enc.get("name")), 0)) if (JS.t(enc.get("isGym")) and not JS.t(enc.get("isGauntletBoss"))) else 0)

# Called when a run is lost: a leader who beat you comes back stronger
func noteDefeat():
	var e = JS.idx(JS.or_(State.combat.get("enemies"), []), 0)
	if (((not JS.t(State.player.get("_ngPlus")) or not JS.t(e)) or not JS.t(e.get("isGym"))) or JS.t(e.get("isGauntletBoss"))):
		return
	var meta = staffMeta()
	meta.get("grudges")[e.get("name")] = min(GRUDGE_CAP, (JS.or_(JS.idx(meta.get("grudges"), e.get("name")), 0)) + 1)
	Artifacts.saveMeta()

# Called when any run ends
func noteRunEnded():
	if not JS.t(State.player.get("_ngPlus")):
		return
	var meta = staffMeta()
	meta.treeAge = (JS.or_(meta.get("treeAge"), 0)) + 1

# The random staff the tree offers. It stays the same until a run is started with it.
func treeGift():
	var meta = staffMeta()
	if not JS.t(meta.get("treeGift")):
		var id = JS.idx(STAFF_ORDER, floori(JS.random() * len(STAFF_ORDER)))
		var used = []
		var _fn2 = func(color = null):
			var pool = JS.arr(STAFF_PART_IDS).filter(func(p = null): return (JS.eq(JS.idx(STAFF_PARTS, p).get("color"), color) and JS.indexOf(used, p) < 0))
			var pick = JS.idx(pool, floori(JS.random() * len(pool)))
			used.append(pick)
			return pick
		var slots = JS.arr(JS.idx(STAFF_LAYOUTS, id).get("slots")).map(_fn2)
		meta.treeGift = {"id": id, "slots": slots}
		Artifacts.saveMeta()
	return meta.get("treeGift")

func treeGiftLevel(partId = null):
	return min(STAFF_PART_MAX, ownedPartLevel(partId) + 1)

# set by the choice before a new game plus run
# Called from beginRun, after talents, which set some of the same fields
func startRunStaff():
	var meta = staffMeta()
	State.player._staffStats = {}
	State.player._staffGiven = {}
	State.player._staffRun = JS.s(JS.or_(meta.get("totalRuns"), 0)) + "-" + JS.s(JS.dateNow())
	State.player._ngPlus = ({"hp": ngHPMult(), "dmg": ngDmgMult()} if (isNewGamePlus() and not JS.t(Constants.sandboxMode)) else null)
	if (JS.t(_useTreeGift) and isNewGamePlus()):
		var gift = treeGift()
		var wild = {}
		for id in JS.iter(gift.get("slots")):
			wild[id] = treeGiftLevel(id)
		State.player._staff = {"id": gift.id, "slots": JS.slice(gift.get("slots")), "wild": wild}
		meta.treeGift = null
		Artifacts.saveMeta()
	else:
		var id = (meta.get("staffId") if isStaffUnlocked(meta.get("staffId")) else "old")
		State.player._staff = {"id": id, "slots": JS.slice(savedStaffSlots(id)), "wild": null}
	_useTreeGift = false
	syncStaff()
	staffZoneStart()

# The staff to show and use: the run's, or the one being built in the lobby
func currentStaff():
	if JS.t(State.player.get("_staff")):
		return State.player.get("_staff")
	var meta = staffMeta()
	var id = JS.or_(meta.get("staffId"), "old")
	return {"id": id, "slots": savedStaffSlots(id), "wild": null}

# The level a part has in this run. The tree's parts are a level above your own.
func runPartLevel(id = null):
	var s = State.player.get("_staff")
	return max(ownedPartLevel(id), (JS.idx(s.get("wild"), id) if ((JS.t(s) and JS.t(s.get("wild"))) and JS.t(JS.idx(s.get("wild"), id))) else 0))

func fittedLevel(id = null):
	var s = State.player.get("_staff")
	return (runPartLevel(id) if (JS.t(s) and JS.indexOf(s.get("slots"), id) >= 0) else 0)

# The number a fitted part gives, or 0 if it isn't on the staff
func fittedValue(id = null):
	var lv = fittedLevel(id)
	return (JS.idx(JS.idx(STAFF_PARTS, id).get("vals"), lv - 1) if JS.t(lv) else 0)

# Brings the player's stats in line with the parts on the staff. Safe to call at any time:
# it only adds the difference from what the staff gave before.
func syncStaff():
	if not JS.t(State.player.get("_staff")):
		return
	var maxBefore = Helpers.maxHPFor("player")
	for id in JS.iter(STAFF_PART_IDS):
		var p = JS.idx(STAFF_PARTS, id)
		var now = fittedValue(id)
		if JS.t(p.get("stat")):
			var had = JS.or_(JS.idx(State.player.get("_staffStats"), id), 0)
			if now != had:
				State.player[p.get("stat")] = ((JS.or_(JS.idx(State.player, p.get("stat")), 0)) + now) - had
			State.player.get("_staffStats")[id] = now
		elif JS.t(p.get("once")):
			var given = JS.or_(JS.idx(State.player.get("_staffGiven"), id), 0)
			if now > given:
				State.player[p.get("once")] = ((JS.or_(JS.idx(State.player, p.get("once")), 0)) + now) - given
				State.player.get("_staffGiven")[id] = now
			elif (((not JS.t(now) and JS.t(given)) and JS.eq(p.get("once"), "revives")) and State.player.get("revives") > 0):
				# An unused extra life goes when the part does
				State.player.revives -= 1
				State.player.get("_staffGiven")[id] = 0
	var max_ = Helpers.maxHPFor("player")
	State.player.hp = min(max_, State.player.get("hp") + max(0, max_ - maxBefore))

# Puts a new set of parts on the staff in the middle of a run
func refitStaff(slots = null):
	var s = State.player.get("_staff")
	s.slots = JS.slice(slots)
	if not JS.t(s.get("wild")):
		staffMeta().get("staffSlots")[s.id] = JS.slice(slots)
		Artifacts.saveMeta()
	syncStaff()

# Whether a staff's own bonus is active. The old staff only has one after it has been planted.
func staffIs(id = null):
	return ((not (not JS.t(State.player.get("_staff"))) and JS.eq(State.player.get("_staff").id, id)) and (not JS.eq(id, "old") or isNewGamePlus()))

# ── Battle hooks ──────────────────────────────────────────────────────────────
func staffExtraActions():
	var extra = 0
	var turn = JS.or_(State.combat.get("turnInBattle"), 0)
	var every = fittedValue("battle_rhythm")
	if ((JS.t(every) and turn > 0) and (JS.mod(turn, every)) == 0):
		extra += 1
	if turn == 1:
		var quick = fittedLevel("quick_hands")
		if (quick == STAFF_PART_MAX or (JS.t(quick) and State.battleNumber <= fittedValue("quick_hands"))):
			extra += 1
		if staffIs("volta"):
			extra += 1
	return extra

func staffReviveHeal():
	var lv = fittedLevel("survivors_grit")
	return (JS.idx(STAFF_PARTS.get("survivors_grit").get("heals"), lv - 1) if JS.t(lv) else 0)

# Called when a battle starts
func staffBattleStart():
	State.combat._staffFirstHit = staffIs("ignis")

# Called for each of the player's hits, before Block. Returns the damage to deal.
func staffFirstHit(dmg = null, pkg = null):
	if ((not JS.t(State.combat.get("_staffFirstHit")) or dmg <= 0) or JS.t(pkg.get("isSummon"))):
		return dmg
	State.combat._staffFirstHit = false
	UI.log_("🔥 Ignis's staff: the first hit deals double damage!", "status")
	return dmg * 2

# Called when a battle is won
func staffWinRewards():
	var gold = fittedValue("warlords_banner")
	if JS.t(gold):
		State.player.gold += gold
		UI.log_("🚩 Warlord's Banner: +" + JS.s(gold) + " gold", "item")
	if staffIs("florae"):
		Helpers.applyHeal("player", floori(Helpers.maxHPFor("player") * 0.05), "🌿 Florae's staff")

# Called when a zone starts
func staffZoneStart():
	if staffIs("zephyr"):
		State.player._rerolls = (JS.or_(State.player.get("_rerolls"), 0)) + 1

# ── Staff carriers ────────────────────────────────────────────────────────────
# One wizard in each zone carries a part. Marks a battle in the middle of the zone's map.
func placeStaffCarrier(nodes = null, zone = null):
	if JS.t(Constants.sandboxMode):
		return
	var part = rollPart(null, zone)
	var spots = JS.arr(nodes).filter(func(n = null): return ((((n.get("type") == "battle" and JS.un(n.get("tier")) >= 4) and JS.un(n.get("tier")) <= 12) and JS.t(n.get("enc"))) and not JS.t(n.get("enc").get("isPack"))))
	if (not JS.t(part) or not JS.t(len(spots))):
		return
	JS.idx(spots, floori(JS.random() * len(spots))).get("enc")._staffPart = part

func staffSprite(rows = null, rogue = null):
	var slots = currentStaff().get("slots")
	var on = JS.map(slots, func(id = null, i = null): return (not (not JS.t(id)) and isComponentOpen(i)))
	var key = ("r" if JS.t(rogue) else "") + JS.s(JS.idx(rows, 12)) + JS.s(JS.idx(rows, 20)) + JS.join(on, ",")
	if JS.t(JS.idx(_staffSpriteCache, key)):
		return JS.idx(_staffSpriteCache, key)
	var out = JS.arr(rows).map(func(r = null): return JS.split(r, ""))
	var col = (8 if JS.t(rogue) else 2)
	if not JS.t(rogue):
		# The staff stands on the ground in front of the robe, with a hand around it
		for y in range(len(out)):
			out[y][col] = "f"
		JS.idx(out, 19)[col] = "s"
		JS.idx(out, 19)[col + 1] = "s"
		JS.idx(out, 20)[col] = "s"
	# The top of the pole ends in a fork
	for y in range(3):
		if not JS.eq(JS.idx(out[y], col), "g"):
			out[y][col] = "."
	JS.idx(out, 2)[col - 1] = "f"
	JS.idx(out, 2)[col + 1] = "F"
	JS.idx(out, 3)[col] = "f"
	var _arr3 = JS.iter(out)
	for y in range(len(_arr3)):
		var r = _arr3[y]
		var _arr4 = JS.iter(r)
		for x in range(len(_arr4)):
			var ch = _arr4[x]
			if ((JS.eq(ch, "f") and (JS.mod(y, 5)) == 2) and y > 3):
				r[x] = "F"
	# grain
	var _arr5 = JS.iter((STAFF_STAMPS_ROGUE if JS.t(rogue) else STAFF_STAMPS))
	for i in range(len(_arr5)):
		var stamp = _arr5[i]
		if not JS.t(JS.idx(on, i)):
			continue
		for line in JS.iter(stamp):
			for c in range(len(JS.idx(line, 2))):
				if not JS.eq(JS.idx(JS.idx(line, 2), c), "."):
					JS.idx(out, JS.idx(line, 0))[JS.un(JS.idx(line, 1)) + c] = JS.idx(line, 2)[c]
	var done = JS.arr(out).map(func(r = null): return JS.join(r, ""))
	_staffSpriteCache[key] = done
	return done

# The color of one of the letters above. wood: the color of the pole
func staffTint(ch = null, wood = null):
	if JS.eq(ch, "G"):
		return "#fff4d0"
	if JS.eq(ch, "F"):
		return StaffArt.saShade(wood, -0.35)
	var dark = JS.indexOf(STAFF_SHADE_CHARS, ch)
	var id = JS.idx(currentStaff().get("slots"), (dark if dark >= 0 else JS.indexOf(STAFF_TINT_CHARS, ch)))
	return (StaffArt.saShade(JS.idx(STAFF_PARTS, id).get("tint"), (-0.45 if dark >= 0 else -0.08)) if JS.t(id) else null)

# Adds those letters to a wizard's color map
func withStaffTints(map = null):
	for ch in JS.iter(JS.concat(STAFF_TINT_CHARS, [STAFF_SHADE_CHARS, ["F", "G"]])):
		map[ch] = staffTint(ch, map.get("f"))
	return map
