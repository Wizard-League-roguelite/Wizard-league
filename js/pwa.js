// ===== pwa.js =====
// Everything that makes the page behave as an installed app on iPhone/iPad and Android:
// offline support, the install button, rotation, and background/unlock handling for music.
// Browser-only. index.html loads it with `defer`, which also keeps the Godot converter
// (godot/tools/js2gd.js matches plain script tags) from picking it up.

(function () {
  const ua = navigator.userAgent;
  // iPadOS reports itself as a Mac
  const isIOS = /iPhone|iPad|iPod/.test(ua) || (/Macintosh/.test(ua) && navigator.maxTouchPoints > 1);
  const isInstalled = () => navigator.standalone === true ||
    ['standalone', 'fullscreen'].some(m => matchMedia(`(display-mode: ${m})`).matches);
  const onTitle = () => document.getElementById('title-screen').classList.contains('active');
  if (isIOS) document.documentElement.classList.add('ios');

  // ── Offline support and updates ────────────────────────────────────────────
  // Skipped on localhost so edits show up on reload; add ?sw to test it there.
  const isLocal = ['localhost', '127.0.0.1'].includes(location.hostname);
  if ('serviceWorker' in navigator && location.protocol !== 'file:' &&
      (!isLocal || new URLSearchParams(location.search).has('sw'))) {
    const hadWorker = !!navigator.serviceWorker.controller;
    navigator.serviceWorker.addEventListener('controllerchange', () => {
      // A new version finished downloading. Switch now only if no game is in progress;
      // otherwise it is used the next time the app opens.
      if (hadWorker && onTitle()) location.reload();
    });
    navigator.serviceWorker.register('sw.js', { updateViaCache: 'none' }).then(reg => {
      document.addEventListener('visibilitychange', () => {
        if (!document.hidden) reg.update().catch(() => {});
      });
    }).catch(err => console.warn('[pwa] offline support unavailable:', err.message));
  }
  // Ask the browser not to clear saves when the device runs low on space
  if (isInstalled() && navigator.storage && navigator.storage.persist) navigator.storage.persist().catch(() => {});

  // ── Install button (title screen) ──────────────────────────────────────────
  let installPrompt = null;

  function showInstallHelp() {
    const el = document.createElement('div');
    el.id = 'install-help';
    el.innerHTML = `<div role="dialog" aria-modal="true" aria-label="Install Wizard's League">
      <h2>Add to your Home Screen</h2>
      <ol>
        <li>Tap <b>Share</b>. If you don't see it, tap <b>•••</b> first.</li>
        <li>Tap <b>Add to Home Screen</b>.</li>
        <li>Tap <b>Add</b>, then open the game from its icon.</li>
      </ol>
      <p>The installed game keeps its own saves, so a run started here in the browser won't appear there.</p>
      <button class="btn-main">Got it</button></div>`;
    el.addEventListener('click', e => { if (e.target === el || e.target.closest('button')) el.remove(); });
    document.body.appendChild(el);
  }

  function updateInstallButton() {
    let btn = document.getElementById('install-btn');
    if (isInstalled() || !(installPrompt || isIOS)) { if (btn) btn.remove(); return; }
    if (btn) return;
    btn = document.createElement('button');
    btn.id = 'install-btn';
    btn.textContent = 'Install app';
    btn.addEventListener('click', async () => {
      if (!installPrompt) { showInstallHelp(); return; }
      const p = installPrompt;
      installPrompt = null; // a prompt can only be used once
      p.prompt();
      await p.userChoice;
      updateInstallButton();
    });
    document.getElementById('title-screen').appendChild(btn);
  }
  window.addEventListener('beforeinstallprompt', e => { e.preventDefault(); installPrompt = e; updateInstallButton(); });
  window.addEventListener('appinstalled', () => { installPrompt = null; updateInstallButton(); });
  updateInstallButton();

  // ── Music ──────────────────────────────────────────────────────────────────
  // iOS ignores audio.volume, so muting has to use audio.muted as well.
  const syncMute = () => { if (_mp3El) _mp3El.muted = !_musicEnabled; };
  ['volumeSet', 'volumeToggleMute', '_mp3Play'].forEach(name => {
    const original = window[name];
    window[name] = function () { const r = original.apply(this, arguments); syncMute(); return r; };
  });

  function resumeMusic() {
    if (document.hidden || !_mp3El || !_mp3El.paused || !_mp3El.src || !_MP3_KEYS.has(_smartCurrentKey)) return;
    _mp3El.play().catch(() => {}); // still blocked: the next tap tries again
  }
  // iOS only allows audio from the end of a tap, after the game's own touchstart attempt fails
  ['touchend', 'click'].forEach(ev => document.addEventListener(ev, resumeMusic, { capture: true, passive: true }));
  // Installed apps keep playing in the background unless told to stop
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) { if (_mp3El) _mp3El.pause(); }
    else resumeMusic();
  });

  // ── Every screen opens at its top ──────────────────────────────────────────
  // All screens share the page's scroller, so a new one would start as far down as the last one was left.
  const showScreenPlain = window.showScreen;
  window.showScreen = function (id) {
    const isNew = !document.getElementById(id).classList.contains('active');
    const r = showScreenPlain.apply(this, arguments);
    if (isNew) window.scrollTo(0, 0);
    return r;
  };

  // ── Rotation and resizing ──────────────────────────────────────────────────
  // The battle canvas watches its own size; the lobby, zone map and cutscenes are sized once when opened.
  function refit() {
    const lobby = document.getElementById('lobby-map-canvas');
    if (lobby && lobby.offsetParent) {
      const wrap = lobby.parentElement, dpr = window.devicePixelRatio || 1;
      // Let the wrapper take its natural size before measuring it
      lobby.style.width = '100%'; lobby.style.height = '0';
      const w = wrap.clientWidth, h = wrap.clientHeight;
      lobby.style.width = w + 'px'; lobby.style.height = h + 'px';
      const cw = Math.round(w * dpr), ch = Math.round(h * dpr);
      if (lobby.width !== cw || lobby.height !== ch) { lobby.width = cw; lobby.height = ch; }
    }
    const overlay = document.getElementById('zone-map-overlay');
    const stage = document.getElementById('zone-map-stage');
    // pointerEvents is 'none' while the wizard is travelling or the intro plays
    if (overlay && overlay.offsetParent && _zoneGraph) {
      if (overlay.style.pointerEvents === 'none') { clearTimeout(timer); timer = setTimeout(refit, 500); return; }
      if (stage.offsetWidth !== overlay.clientWidth) { drawZoneMap(); _scrollToPlayer(); }
    }
    const cut = document.getElementById('cutscene-canvas');
    if (cut && cut.offsetParent !== null || document.getElementById('cutscene-screen').style.display === 'flex') {
      cut.width = window.innerWidth; cut.height = window.innerHeight;
    }
  }
  let timer = 0;
  window.addEventListener('resize', () => { clearTimeout(timer); timer = setTimeout(refit, 150); });
})();
