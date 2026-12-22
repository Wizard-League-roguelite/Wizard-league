// ===== cutsceneAudio.js =====
// Sound for the cutscenes. Each scene has one clip, audio/cut_<name>.mp3, with its music and
// sound effects already mixed to the scene's timing (made by tools/make_cutscene_audio.py).
//
//   csaOpen(names)      stop the game's music and load the clips of a cutscene
//   csaScene(name)      a scene started: fade its clip in and the previous one out
//   csaSync(sec)        every frame: keep the clip at the same second as the picture
//   csaClose(resume)    fade out; resume = true brings back the track that was playing before
//
// Clips play through Web Audio, because iPhones ignore the volume of <audio> elements and only
// let a tap start one. Where that is missing (the Godot version, a page opened from disk) they
// play through <audio> elements instead. Volume and mute follow the game's volume control.

let _csaCtx    = null;
let _csaBufs   = {};    // name -> decoded clip (null while it loads), or its <audio> element
let _csaVoices = [];    // clips that can be heard: { name, el, src, gain, t0, level, target, speed }
let _csaName   = null;  // clip of the current scene
let _csaSec    = 0;     // second the picture is at
let _csaRun    = 0;     // counts cutscenes, so a late download does not play in the next one
let _csaRaf    = 0;
let _csaLast   = 0;
let _csaBack   = null;  // music track to bring back

function _csaPath(name) { return 'audio/cut_' + name + '.mp3'; }

function _csaContext() {
  if (location.protocol === 'file:') return null; // clips cannot be fetched there
  const AC = window.AudioContext || window.webkitAudioContext;
  if (!AC) return null;
  try {
    const ctx = new AC();
    // Like the game's music, keep playing when an iPhone's ring switch is off
    if (navigator.audioSession) navigator.audioSession.type = 'playback';
    return ctx;
  } catch (e) { return null; }
}

function _csaWake() {
  if (_csaCtx && _csaCtx.state !== 'running' && !document.hidden) _csaCtx.resume().catch(() => {});
}

function _csaVisibility() {
  if (_csaCtx) { if (document.hidden) _csaCtx.suspend().catch(() => {}); else _csaWake(); return; }
  _csaVoices.forEach(v => { if (document.hidden) v.el.pause(); else v.el.play().catch(() => {}); });
}

function _csaLoad(name) {
  const run = _csaRun;
  _csaBufs[name] = null;
  fetch(_csaPath(name))
    .then(r => { if (!r.ok) throw new Error('HTTP ' + r.status); return r.arrayBuffer(); })
    .then(data => new Promise((ok, no) => _csaCtx.decodeAudioData(data, ok, no)))
    .then(buf => {
      if (run !== _csaRun) return;
      _csaBufs[name] = buf;
      if (name === _csaName) _csaVoice(name);
    })
    .catch(err => console.warn('[cutsceneAudio]', _csaPath(name), err));
}

// Play a clip from the second the picture is at
function _csaVoice(name) {
  const v = { name: name, el: null, src: null, gain: null, t0: 0, level: 0, target: 1, speed: 8 };
  if (_csaCtx) {
    v.gain = _csaCtx.createGain();
    v.gain.gain.value = 0;
    v.gain.connect(_csaCtx.destination);
    _csaSeek(v);
  } else {
    v.el = _csaBufs[name];
    v.el.volume = 0;
    v.el.currentTime = _csaSec;
    v.el.play().catch(() => {});
  }
  _csaVoices.push(v);
}

function _csaSeek(v) {
  const buf = _csaBufs[v.name];
  if (v.src) { v.src.stop(); v.src.disconnect(); }
  v.src = null;
  v.t0 = _csaCtx.currentTime - _csaSec;
  if (_csaSec >= buf.duration) return;
  v.src = _csaCtx.createBufferSource();
  v.src.buffer = buf;
  v.src.connect(v.gain);
  v.src.start(0, _csaSec);
}

function _csaKill(v) {
  if (v.el) { v.el.pause(); return; }
  if (v.src) { v.src.stop(); v.src.disconnect(); }
  v.gain.disconnect();
}

// Fades, and the game's volume control
function _csaTick(now) {
  const dt = Math.min(0.1, Math.max(0, (now - _csaLast) / 1000));
  _csaLast = now;
  const master = _musicEnabled ? _volumeLevel : 0;
  _csaVoices.forEach(v => {
    const move = dt * v.speed;
    v.level = v.target > v.level ? Math.min(v.target, v.level + move) : Math.max(v.target, v.level - move);
    if (v.el) v.el.volume = v.level * master; else v.gain.gain.value = v.level * master;
  });
  const over = _csaVoices.filter(v => v.target === 0 && v.level <= 0);
  over.forEach(v => _csaKill(v));
  if (over.length) _csaVoices = _csaVoices.filter(v => v.target !== 0 || v.level > 0);
  if (_csaName === null && !_csaVoices.length) {
    _csaRaf = 0;
    document.removeEventListener('visibilitychange', _csaVisibility);
    return;
  }
  _csaRaf = requestAnimationFrame(_csaTick);
}

function csaOpen(names) {
  _csaRun++;
  _csaBufs = {};
  _csaBack = _smartCurrentKey;
  if (_csaBack) musicStopAll();
  if (!_csaCtx) {
    _csaCtx = _csaContext();
    if (_csaCtx) ['pointerup', 'click', 'keydown'].forEach(ev => document.addEventListener(ev, _csaWake, true));
  }
  if (!_csaCtx) { names.forEach(n => { _csaBufs[n] = new Audio(_csaPath(n)); }); return; }
  _csaWake();
  names.forEach(n => _csaLoad(n));
}

function csaScene(name) {
  _csaVoices.forEach(v => { v.target = 0; v.speed = 2.5; });
  _csaName = name || null;
  _csaSec = 0;
  if (!_csaName) return;
  if (!_csaCtx || _csaBufs[name]) _csaVoice(name); // otherwise it starts when it has loaded
  if (!_csaRaf) {
    _csaLast = performance.now();
    document.addEventListener('visibilitychange', _csaVisibility);
    _csaRaf = requestAnimationFrame(_csaTick);
  }
}

function csaSync(sec) {
  _csaSec = sec;
  if (_csaCtx && _csaCtx.state !== 'running') return;
  _csaVoices.forEach(v => {
    if (v.target !== 1) return;
    if (_csaCtx) { if (Math.abs(_csaCtx.currentTime - v.t0 - sec) > 0.2) _csaSeek(v); return; }
    const over = v.el.duration > 0 && sec >= v.el.duration;
    if (!over && !v.el.paused && Math.abs(v.el.currentTime - sec) > 0.3) v.el.currentTime = sec;
  });
}

function csaClose(resume) {
  _csaRun++;
  _csaBufs = {};
  _csaName = null;
  _csaVoices.forEach(v => { v.target = 0; v.speed = 1.7; });
  if (resume && _csaBack && !_smartCurrentKey) musicPlaySmart(_csaBack);
  _csaBack = null;
}
