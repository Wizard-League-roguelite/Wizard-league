# RunSave — generated from js/logic/runSave.js by tools/js2gd.js
extends Node

# ===== runSave.js =====
# ─── RUN SAVE — keeps the run in progress so closing the game doesn't lose it ─
# The run is saved each time the player reaches the map. Continuing puts them back
# on the map as it was then: a battle that was cut short starts again from the map.
# Functions can't be stored, so spells and items are saved as plain data and get
# their functions back from the catalogues by id. Sandbox runs are not saved.
var RUN_SAVE_KEY_BASE = "elemental_run_v1_slot"
var RUN_SAVE_VERSION = 1

func _boot():
	pass

func _runSaveKey(slot = null):
	return RUN_SAVE_KEY_BASE + JS.s(slot)

func saveRun():
	if (JS.t(Constants.sandboxMode) or not JS.t(State.playerElement)):
		return
	var p = JS.merge([State.player])
	JS.del(p, "spellbook")
	# same array as the active book's spells
	var data = {
		"version": RUN_SAVE_VERSION,
		"player": p,
		"maxHP": Helpers.maxHPFor("player"),
		"playerElement": State.playerElement,
		"playerEmoji": State.playerEmoji,
		"playerColor": State.playerColor,
		"playerCharId": Characters.playerCharId,
		"artifactId": JS.or_(Artifacts.getMeta().get("activeArtifactId"), null),
		"battleNumber": State.battleNumber,
		"currentGymIdx": State.currentGymIdx,
		"zoneBattleCount": State.zoneBattleCount,
		"gymSkips": State.gymSkips,
		"gymDefeated": State.gymDefeated,
		"gyms": Encounters.GYM_ROSTER,
		"gauntletBossIdx": Encounters._gauntletBossIdx,
		"freeplay": MapLogic._victoryFreeplay,
		"zoneRewards": BattleReward._zoneRewardSequence,
		"rivalSlot": BattleReward._zoneRivalSlot,
		"rivalDefeated": State._zoneRivalDefeated,
		"zoneGraph": State._zoneGraph,
		"nodeId": State._playerNodeId,
		"pendingNodeId": State._pendingNodeId,
		"completedNodes": JS.arr(State._completedNodeIds),
		"zoneIntroPlayed": State._zoneIntroPlayed,
		"dmgDealt": State._runDmgDealt,
		"dmgTaken": State._runDmgTaken,
		"rooms": State._runRoomsCompleted,
		"zoneReached": State._runZoneReached,
		"kills": State._runKillsThisRun,
	}
	localStorage.setItem(_runSaveKey(Constants.activeSaveSlot), JS.jsonStringify(data))

# Returns the saved run for a slot, or null if there isn't a usable one
func loadRunSave(slot = null):
	var raw = localStorage.getItem(_runSaveKey(slot))
	var data = (JS.jsonParse(raw) if JS.t(raw) else null)
	if (((JS.t(data) and data.get("version") == RUN_SAVE_VERSION) and JS.t(data.get("player"))) and JS.t(data.get("gyms"))):
		return data
	return null

func clearRunSave(slot = null):
	localStorage.removeItem(_runSaveKey(slot))

func _restoreSpell(saved = null):
	if JS.t(saved.get("isBuiltin")):
		return saved
	var def = JS.idx(Spells.SPELL_CATALOGUE, saved.id)
	return (JS.merge([def, saved]) if JS.t(def) else null)

func _restoreBook(saved = null):
	var book = JS.merge([saved, {"effect": null}])
	book.spells = JS.arr(JS.arr(saved.get("spells")).map(func(s = null): return _restoreSpell(s))).filter(func(s = null): return not (not JS.t(s)))
	var cat = (JS.idx(Spellbooks.SPELLBOOK_CATALOGUE, saved.get("catalogueId")) if JS.t(saved.get("catalogueId")) else null)
	if JS.t(cat):
		var lvl = JS.or_(saved.get("upgradeLevel"), 0)
		var _fn1 = func():
			if JS.t(cat.get("onSwitchTo")):
				JS.callm(cat, "onSwitchTo", [lvl])
		book.effect = _fn1
	return book

func _restoreRun(data = null):
	Constants.sandboxMode = false
	for k in JS.iter(JS.keys(State.player)):
		JS.del(State.player, k)
	JS.assign(State.player, [data.get("player")])
	State.player.spellbooks = JS.arr(data.get("player").get("spellbooks")).map(func(b = null): return _restoreBook(b))
	# The book's aura is already part of the saved stats, so don't apply it again here
	State.player.spellbook = (State.activeBook().get("spells") if JS.t(State.activeBook()) else [])
	State.player.inventory = JS.arr(JS.arr(data.get("player").get("inventory")).filter(func(it = null): return not (not JS.t(JS.idx(Items.ITEM_CATALOGUE, it.id))))).map(func(it = null): return JS.merge([JS.idx(Items.ITEM_CATALOGUE, it.id)]))
	State.playerElement = data.get("playerElement")
	State.playerEmoji = data.get("playerEmoji")
	State.playerColor = data.get("playerColor")
	Characters.playerCharId = data.get("playerCharId")
	State.battleNumber = data.get("battleNumber")
	State.currentGymIdx = data.get("currentGymIdx")
	State.zoneBattleCount = data.get("zoneBattleCount")
	State.gymSkips = data.get("gymSkips")
	State.gymDefeated = data.get("gymDefeated")
	State.pendingLevelUps = []
	Encounters.GYM_ROSTER = data.get("gyms")
	Encounters._gauntletBossIdx = data.get("gauntletBossIdx")
	MapLogic._victoryFreeplay = data.get("freeplay")
	BattleReward._zoneRewardSequence = data.get("zoneRewards")
	BattleReward._zoneRivalSlot = data.get("rivalSlot")
	State._zoneRivalDefeated = data.get("rivalDefeated")
	State._zoneGraph = data.get("zoneGraph")
	State._playerNodeId = data.get("nodeId")
	State._pendingNodeId = data.get("pendingNodeId")
	State._completedNodeIds = JSSet.new(data.get("completedNodes"))
	State._zoneIntroPlayed = data.get("zoneIntroPlayed")
	State._runDmgDealt = data.get("dmgDealt")
	State._runDmgTaken = data.get("dmgTaken")
	State._runRoomsCompleted = data.get("rooms")
	State._runZoneReached = data.get("zoneReached")
	State._runKillsThisRun = data.get("kills")

func continueSavedRun():
	var data = loadRunSave(Constants.activeSaveSlot)
	if not JS.t(data):
		return
	LobbyMap.stopLobbyMap()
	_restoreRun(data)
	# The artifact is locked in for the run, whatever was equipped in the lobby since
	var meta = Artifacts.getMeta()
	if not JS.eq(JS.or_(meta.get("activeArtifactId"), null), data.get("artifactId")):
		meta.activeArtifactId = data.get("artifactId")
		Artifacts.saveMeta()
	Helpers.resetStatusForBattle()
	MapCanvas.showMap()

# Ends the saved run the same way as quitting it: it goes in the history and pays its Phos
func endSavedRun():
	var data = loadRunSave(Constants.activeSaveSlot)
	if not JS.t(data):
		return
	_restoreRun(data)
	BetweenRuns._lastRunPhos = Artifacts.saveRunStats()
	# also clears the save
	Analytics.sendRunAnalytics("abandoned")

func savedRunSummary(data = null):
	var place = ("Final battle" if JS.t(data.get("gymDefeated")) else "Zone " + JS.s(data.get("currentGymIdx") + 1))
	return JS.s(data.get("playerEmoji")) + " " + JS.s(data.get("playerElement")) + " · " + place + " · Battle " + JS.s(data.get("battleNumber"))

func closeSavedRunPrompt():
	var el = document.getElementById("saved-run-modal")
	if JS.t(el):
		el.remove()

# Offers to continue the saved run. onEnded runs after the player ends it instead.
func showSavedRunPrompt(onEnded = null):
	var armed = [null]
	var data = loadRunSave(Constants.activeSaveSlot)
	if not JS.t(data):
		return
	closeSavedRunPrompt()
	var overlay = document.createElement("div")
	overlay.id = "saved-run-modal"
	overlay.className = "modal-overlay open"
	var box = document.createElement("div")
	box.className = "modal-box saved-run-box"
	box.innerHTML = "<h4>Run in Progress</h4>\n    <p class=\"saved-run-info\">" + savedRunSummary(data) + "<br>HP " + JS.s(data.get("player").get("hp")) + "/" + JS.s(data.get("maxHP")) + " · " + JS.s(data.get("player").get("gold")) + " gold</p>"
	var contBtn = document.createElement("button")
	contBtn.className = "saved-run-btn saved-run-continue"
	contBtn.textContent = "Continue Run"
	var _fn2 = func():
		closeSavedRunPrompt()
		continueSavedRun()
	contBtn.onclick = _fn2
	box.appendChild(contBtn)
	# Ending a run can't be undone, so it takes two taps
	armed[0] = false
	var endBtn = document.createElement("button")
	endBtn.className = "saved-run-btn saved-run-end"
	endBtn.textContent = "End This Run"
	var _fn3 = func():
		if not (armed[0]):
			armed[0] = true
			endBtn.textContent = "Tap Again to End It"
			return
		closeSavedRunPrompt()
		endSavedRun()
		if JS.t(onEnded):
			onEnded.call()
	endBtn.onclick = _fn3
	box.appendChild(endBtn)
	var laterBtn = document.createElement("button")
	laterBtn.className = "saved-run-btn"
	laterBtn.textContent = "Back to Lobby"
	var _fn4 = func():
		closeSavedRunPrompt()
		BetweenRuns.showBetweenRuns()
	laterBtn.onclick = _fn4
	box.appendChild(laterBtn)
	overlay.appendChild(box)
	document.body.appendChild(overlay)
