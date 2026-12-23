# CutsceneAudio — generated from js/audio/cutsceneAudio.js by tools/js2gd.js
extends Node

# ===== cutsceneAudio.js =====
# Sound for the cutscenes. Each scene has one clip, audio/cut_<name>.mp3, with its music and
# sound effects already mixed to the scene's timing (made by tools/make_cutscene_audio.py).
# 
# csaOpen(names)      stop the game's music and load the clips of a cutscene
# csaScene(name)      a scene started: fade its clip in and the previous one out
# csaSync(sec)        every frame: keep the clip at the same second as the picture
# csaClose(resume)    fade out; resume = true brings back the track that was playing before
# 
# Clips play through Web Audio, because iPhones ignore the volume of <audio> elements and only
# let a tap start one. Where that is missing (the Godot version, a page opened from disk) they
# play through <audio> elements instead. Volume and mute follow the game's volume control.
var _csaCtx = null
var _csaBufs = null
var _csaVoices = null
# clips that can be heard: { name, el, src, gain, t0, level, target, speed }
var _csaName = null
# clip of the current scene
var _csaSec = 0
# second the picture is at
var _csaRun = 0
# counts cutscenes, so a late download does not play in the next one
var _csaRaf = 0
var _csaLast = 0
var _csaBack = null

func _boot():
	_csaBufs = {}
	# name -> decoded clip (null while it loads), or its <audio> element
	_csaVoices = []

# music track to bring back
func _csaPath(name_ = null):
	return "audio/cut_" + JS.s(name_) + ".mp3"

func _csaWake():
	if ((JS.t(_csaCtx) and not JS.eq(_csaCtx.get("state"), "running")) and not JS.t(document.get("hidden"))):
		var _fn1 = func():
			pass
		JS.callm(_csaCtx, "resume", []).catch(_fn1)

func _csaVisibility():
	if JS.t(_csaCtx):
		if JS.t(document.get("hidden")):
			var _fn2 = func():
				pass
			JS.callm(_csaCtx, "suspend", []).catch(_fn2)
		else:
			_csaWake()
		return
	for v in JS.iter(_csaVoices):
		if JS.t(document.get("hidden")):
			v.get("el").pause()
		else:
			var _fn3 = func():
				pass
			v.get("el").play().catch(_fn3)

func _csaLoad(name_ = null):
	pass

# Play a clip from the second the picture is at
func _csaVoice(name_ = null):
	var v = {"name": name_, "el": null, "src": null, "gain": null, "t0": 0, "level": 0, "target": 1, "speed": 8}
	if JS.t(_csaCtx):
		v.gain = JS.callm(_csaCtx, "createGain", [])
		v.get("gain").get("gain").value = 0
		JS.callm(v.get("gain"), "connect", [_csaCtx.get("destination")])
		_csaSeek(v)
	else:
		v.el = JS.idx(_csaBufs, name_)
		v.get("el").volume = 0
		v.get("el").currentTime = _csaSec
		var _fn4 = func():
			pass
		v.get("el").play().catch(_fn4)
	_csaVoices.append(v)

func _csaSeek(v = null):
	var buf = JS.idx(_csaBufs, v.get("name"))
	if JS.t(v.get("src")):
		JS.callm(v.src, "stop", [])
		v.src.disconnect()
	v.src = null
	v.t0 = _csaCtx.currentTime - _csaSec
	if _csaSec >= buf.duration:
		return
	v.src = JS.callm(_csaCtx, "createBufferSource", [])
	v.src.buffer = buf
	JS.callm(v.src, "connect", [v.get("gain")])
	JS.callm(v.src, "start", [0, _csaSec])

func _csaKill(v = null):
	if JS.t(v.get("el")):
		v.get("el").pause()
		return
	if JS.t(v.get("src")):
		JS.callm(v.src, "stop", [])
		v.src.disconnect()
	v.get("gain").disconnect()

# Fades, and the game's volume control
func _csaTick(now = null):
	var dt = min(0.1, max(0, (now - _csaLast) / 1000.0))
	_csaLast = now
	var master = (Music._volumeLevel if JS.t(Music._musicEnabled) else 0)
	for v in JS.iter(_csaVoices):
		var move = dt * v.get("speed")
		v.level = (min(v.target, JS.un(v.get("level")) + move) if v.target > JS.un(v.get("level")) else max(v.target, JS.un(v.get("level")) - move))
		if JS.t(v.get("el")):
			v.get("el").volume = JS.un(v.get("level")) * master
		else:
			v.get("gain").get("gain").value = JS.un(v.get("level")) * master
	var over = JS.arr(_csaVoices).filter(func(v = null): return (JS.eq(v.get("target"), 0) and JS.un(v.get("level")) <= 0))
	for v in JS.iter(over):
		_csaKill(v)
	if JS.t(len(over)):
		_csaVoices = JS.arr(_csaVoices).filter(func(v = null): return (not JS.eq(v.get("target"), 0) or JS.un(v.get("level")) > 0))
	if (_csaName == null and not JS.t(len(_csaVoices))):
		_csaRaf = 0
		document.removeEventListener("visibilitychange", _csaVisibility)
		return
	_csaRaf = JS.requestAnimationFrame(_csaTick)

func csaOpen(names = null):
	_csaRun += 1
	_csaBufs = {}
	_csaBack = Mp3Audio._smartCurrentKey
	if JS.t(_csaBack):
		Mp3Audio.musicStopAll()
	if not JS.t(_csaCtx):
		_csaCtx = null
		if JS.t(_csaCtx):
			for ev in JS.iter(["pointerup", "click", "keydown"]):
				document.addEventListener(ev, _csaWake, true)
	if not JS.t(_csaCtx):
		for n in JS.iter(names):
			_csaBufs[n] = JSAudio.new(_csaPath(n))
		return
	_csaWake()
	for n in JS.iter(names):
		_csaLoad(n)

func csaScene(name_ = null):
	for v in JS.iter(_csaVoices):
		v.target = 0
		v.speed = 2.5
	_csaName = JS.or_(name_, null)
	_csaSec = 0
	if not JS.t(_csaName):
		return
	if (not JS.t(_csaCtx) or JS.t(JS.idx(_csaBufs, name_))):
		_csaVoice(name_)
	# otherwise it starts when it has loaded
	if not JS.t(_csaRaf):
		_csaLast = JS.now()
		document.addEventListener("visibilitychange", _csaVisibility)
		_csaRaf = JS.requestAnimationFrame(_csaTick)

func csaSync(sec = null):
	_csaSec = sec
	if (JS.t(_csaCtx) and not JS.eq(_csaCtx.get("state"), "running")):
		return
	for v in JS.iter(_csaVoices):
		if not JS.eq(v.get("target"), 1):
			continue
		if JS.t(_csaCtx):
			if abs((_csaCtx.currentTime - v.get("t0")) - sec) > 0.2:
				_csaSeek(v)
			continue
		var over = (v.get("el").duration > 0 and sec >= v.get("el").duration)
		if ((not over and not JS.t(v.get("el").get("paused"))) and abs(v.get("el").currentTime - sec) > 0.3):
			v.get("el").currentTime = sec

func csaClose(resume = null):
	_csaRun += 1
	_csaBufs = {}
	_csaName = null
	for v in JS.iter(_csaVoices):
		v.target = 0
		v.speed = 1.7
	if ((JS.t(resume) and JS.t(_csaBack)) and not JS.t(Mp3Audio._smartCurrentKey)):
		Mp3Audio.musicPlaySmart(_csaBack)
	_csaBack = null
