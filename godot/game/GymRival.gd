# GymRival — generated from js/ui/gymRival.js by tools/js2gd.js
extends Node


func _boot():
	pass

# ===== gymRival.js =====
# ─── GYM + RIVAL intro screens and battle entry ───────────────────────────────
func rivalHP():
	return JS.callm(Encounters.RIVAL, "baseHP", [State.currentGymIdx])

func rivalDmg():
	return JS.callm(Encounters.RIVAL, "baseDmg", [State.currentGymIdx])

func showRivalIntro():
	var hp = rivalHP()
	var dmg = rivalDmg()
	var dialogue = JS.idx(Encounters.RIVAL.get("dialogue"), min(State.currentGymIdx, len(Encounters.RIVAL.get("dialogue")) - 1))
	document.getElementById("rival-title").textContent = JS.s(Encounters.RIVAL.get("emoji")) + " Rival " + JS.s(Encounters.RIVAL.get("name"))
	document.getElementById("rival-dialogue").textContent = "\"" + JS.s(dialogue) + "\""
	document.getElementById("rival-hp-display").textContent = hp
	document.getElementById("rival-dmg-display").textContent = dmg
	document.getElementById("rival-element-display").textContent = State.playerElement
	UI.showScreen("rival-screen")

func startRivalBattle():
	var hp = rivalHP()
	var dmg = rivalDmg()
	var rivEnc = {
		"name": Encounters.RIVAL.get("name"),
		"emoji": Encounters.RIVAL.get("emoji"),
		"element": State.playerElement,
		"color": "#9a6aee",
		"difficulty": "rival",
		"diffClass": "diff-hard",
		"enemyMaxHP": hp,
		"enemyDmg": dmg,
		"gold": JS.round(30 + (State.currentGymIdx * 15)),
		"type": "wizard",
		"isRival": true,
	}
	BattleLoad.loadBattle(rivEnc)

func showGymIntro(forced = null):
	var gym = Encounters.currentGymDef()
	if not JS.t(gym):
		return
	var bHP = Helpers.gymBossDisplayHP()
	document.getElementById("gym-title").textContent = "🏛 Badge Trial " + JS.s(State.currentGymIdx + 1) + " — " + JS.s(gym.get("name"))
	document.getElementById("gym-boss-hp-display").textContent = bHP
	var build = Encounters.gymBuildFor(gym)
	document.getElementById("gym-boss-dmg-display").textContent = JS.s(Helpers.gymBossDisplayDmg()) + " → " + JS.s(JS.round((Helpers.gymBossDisplayDmg() * gym.get("phase2Dmg")) / float(gym.get("baseDmg")))) + " (phase 2)"
	document.getElementById("gym-subtitle").textContent = (JS.s(build.get("name")) + ": " + JS.s(build.get("signature")) if JS.t(build) else gym.get("signature"))
	if JS.t(forced):
		document.getElementById("gym-warn-txt").textContent = ("Skipped " + JS.s(State.gymSkips) + "× — +" + JS.s(State.gymSkips * Constants.GYM_SKIP_BONUS) + " HP on boss." if State.gymSkips > 0 else "Zone battle " + JS.s(State.zoneBattleCount) + " — no more delays.")
		document.getElementById("gym-skip-btn").style.display = "none"
		document.getElementById("gym-challenge-btn").className = "btn-gym-forced"
		document.getElementById("gym-challenge-btn").textContent = "No Choice — Fight Now"
	else:
		var battlesLeft = Constants.GYM_ZONE_FORCE - State.zoneBattleCount
		document.getElementById("gym-warn-txt").textContent = ("Skipped " + JS.s(State.gymSkips) + "× — boss has +" + JS.s(State.gymSkips * Constants.GYM_SKIP_BONUS) + " HP." if State.gymSkips > 0 else "")
		document.getElementById("gym-skip-btn").style.display = "block"
		document.getElementById("gym-challenge-btn").className = "btn-gym"
		document.getElementById("gym-challenge-btn").textContent = "Challenge " + JS.s(gym.get("name"))
		document.getElementById("gym-subtitle").textContent += "  (" + JS.s(battlesLeft) + " battle" + ("" if battlesLeft == 1 else "s") + " until forced)"
	UI.showScreen("gym-screen")

# The encounter for a leader: shared by real runs and the sandbox
func gymLeaderEnc(gym = null):
	var build = Encounters.gymBuildFor(gym)
	var passives = Encounters.gymPassivesFor(gym, State.currentGymIdx, len(JS.or_(State.player.get("passives"), [])))
	return {
		"name": gym.get("name"),
		"emoji": gym.get("emoji"),
		"element": gym.get("element"),
		"color": gym.get("color"),
		"difficulty": "gym",
		"diffClass": "diff-hard",
		"enemyMaxHP": JS.round(Helpers.gymBossHP(gym) * (build.get("hpMult") if JS.t(build) else 1)),
		"enemyDmg": JS.round(gym.get("baseDmg") * (build.get("dmgMult") if JS.t(build) else 1)),
		"gold": gym.get("gold"),
		"type": "wizard",
		"isGym": true,
		"signature": (build.get("signature") if JS.t(build) else gym.get("signature")),
		"gymPassive": JS.idx(passives.get("start"), 0),
		"gymExtraPassives": JS.slice(passives.get("start"), 1),
		"gymPhase2Passive": passives.get("phase2"),
		"gymSpells": (build.get("spells") if JS.t(build) else []),
		"gymEntryEffect": (build.get("entryEffect") if JS.t(build) else gym.get("entryEffect")),
		"gymHitCounter": 0,
		"gymPhase2": false,
		"gymEnrageMult": gym.get("phase2Dmg") / float(gym.get("baseDmg")),
		"gymChargeInterval": (build.get("chargeInterval") if JS.t(build) else gym.get("chargeInterval")),
	}

func startGymBattle():
	var gym = Encounters.currentGymDef()
	if not JS.t(gym):
		return
	BattleLoad.loadBattle(gymLeaderEnc(gym))

func skipGym():
	State.gymSkips += 1
	State._pendingNodeId = -1
	MapCanvas.showMap()
