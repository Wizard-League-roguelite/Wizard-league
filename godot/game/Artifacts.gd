# Artifacts — generated from js/data/artifacts.js by tools/js2gd.js
extends Node

# ===== artifacts.js =====
# ─── SAVE DATA BETWEEN RUNS ──────────────────────────────────────────────────
# Reads and writes the save slot's data that lasts between runs (getMeta, saveMeta), and keeps
# records and run history. Artifacts used to live here too; staffs replaced them (see staffs.js).
# ── Meta Persistence (slot-aware) ─────────────────────────────────────────────
# activeSaveSlot is declared in main.js (loads after this file).
# All calls to getMeta/saveMeta happen at runtime (not module init), so by the
# time any function runs, activeSaveSlot is already defined.
var META_KEY_BASE = "elemental_meta_v1_slot"

func _boot():
	pass

func _metaKey():
	return META_KEY_BASE + JS.s(JS.or_(Constants.activeSaveSlot, 0))

func _metaCache():
	if not JS.t(window.get("_metaBySlot")):
		window._metaBySlot = {}
	return {"slot": JS.or_(Constants.activeSaveSlot, 0), "cache": window.get("_metaBySlot")}

func getMeta():
	var _d1 = _metaCache()
	var slot = JS.idx(_d1, "slot")
	var cache = JS.idx(_d1, "cache")
	if not JS.t(JS.idx(cache, slot)):
		var raw = localStorage.getItem(_metaKey())
		cache[slot] = (JS.jsonParse(raw) if JS.t(raw) else {"totalRuns": 0, "bestLevel": 0, "gymsBeaten": 0, "runHistory": []})
	return JS.idx(cache, slot)

func saveMeta():
	localStorage.setItem(_metaKey(), JS.jsonStringify(getMeta()))

# Called when a gym is beaten. Returns messages for the loot screen.
func onGymDefeated(gymIdx = null):
	var meta = getMeta()
	var prevGymsBeaten = JS.or_(meta.get("gymsBeaten"), 0)
	meta.gymsBeaten = max(prevGymsBeaten, gymIdx + 1)
	# First time beating this gym — bonus 10 phos
	if (gymIdx + 1) > prevGymsBeaten:
		meta.phos = (JS.or_(meta.get("phos"), 0)) + 10
		meta.phosTotal = (JS.or_(meta.get("phosTotal"), 0)) + 10
		UI.log_("✦ First Badge Trial won! +10 Phos", "win")
	saveMeta()
	return Staffs.onLeaderBeaten(Encounters.currentGymDef(), prevGymsBeaten)

# Called when the player opens the library — clears unseen book notification
func markBooksSeen():
	var meta = getMeta()
	meta.unseenBookIds = []
	saveMeta()

# Called after each battle win — awards 10 phos per room cleared past the previous record.
# Updates meta.bestLevel immediately so each new room in a run earns separately.
func checkBattleRecord():
	if JS.t(Constants.sandboxMode):
		return
	var meta = getMeta()
	var prev = JS.or_(meta.get("bestLevel"), 0)
	if State.battleNumber > prev:
		meta.bestLevel = State.battleNumber
		meta.phos = (JS.or_(meta.get("phos"), 0)) + 3
		meta.phosTotal = (JS.or_(meta.get("phosTotal"), 0)) + 3
		saveMeta()
		UI.log_("✦ Room " + JS.s(State.battleNumber) + " record! +3 Phos", "win")

# Called on run end — save stats
func saveRunStats():
	var meta = getMeta()
	# A win is paid at once. Freeplay after it adds to the same run and pays only what is new.
	var again = (not (not JS.t(State.player.get("_runRecorded"))))
	var phosEarned = max(0, Talents.calcPhosEarned() - (JS.or_(State.player.get("_phosPaid"), 0)))
	State.player._phosPaid = (JS.or_(State.player.get("_phosPaid"), 0)) + phosEarned
	State.player._runRecorded = true
	meta.phos = (JS.or_(meta.get("phos"), 0)) + phosEarned
	meta.phosTotal = (JS.or_(meta.get("phosTotal"), 0)) + phosEarned
	if not again:
		meta.totalRuns = (JS.or_(meta.get("totalRuns"), 0)) + 1
	meta.bestLevel = max(JS.or_(meta.get("bestLevel"), 0), State.battleNumber)
	if not JS.t(meta.get("runHistory")):
		meta.runHistory = []
	var before = (meta.get("runHistory").pop_front() if again else null)
	# replaced by the longer run
	meta.get("runHistory").push_front({
		"element": JS.or_(State.playerElement, "?"),
		"emoji": JS.or_(State.playerEmoji, "⚔"),
		"battles": State.battleNumber,
		"gold": State.player.get("gold"),
		"spells": len(State.player.get("spellbook")),
		"phos": phosEarned + (JS.or_(before.get("phos"), 0) if JS.t(before) else 0),
		"date": JS.toLocaleDateString(JS.newDate()),
		"dmgDealt": State._runDmgDealt,
		"dmgTaken": State._runDmgTaken,
		"rooms": State._runRoomsCompleted,
		"zone": JS.or_(JS.or_(State._runZoneReached, State.playerElement), "?"),
	})
	if len(meta.get("runHistory")) > 15:
		meta.get("runHistory").pop_back()
	if not again:
		Staffs.noteRunEnded()
	saveMeta()
	if not JS.t(Constants.sandboxMode):
		RunSave.clearRunSave(Constants.activeSaveSlot)
	return phosEarned
