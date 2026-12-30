// ===== phoneApp.js =====
// Makes the game work the way a phone app does on touch screens and when installed:
// a tab bar in the lobby, a pause menu, panels that slide up and swipe away, the phone's
// back button, vibration, and a screen that stays on during a run. Styles: css/phone-app.css.
// Browser-only. index.html loads it with `defer`, which also keeps the Godot converter
// (godot/tools/js2gd.js matches plain script tags) from picking it up.

(function () {
  const installed = navigator.standalone === true ||
    ['standalone', 'fullscreen'].some(m => matchMedia(`(display-mode: ${m})`).matches);
  if (!installed && !matchMedia('(pointer: coarse)').matches) return;
  document.documentElement.classList.add('app');

  const $ = id => document.getElementById(id);
  const screenId = () => (document.querySelector('.screen.active') || {}).id;
  const shown = el => !!el && getComputedStyle(el).display !== 'none';
  const MENUS = ['title-screen', 'save-select-screen', 'hub-screen'];
  const LOBBY = ['between-runs-screen', 'character-screen', 'element-screen', 'passive-screen'];
  const inRun = () => !MENUS.includes(screenId()) && !LOBBY.includes(screenId());

  // Runs `after` each time the global function `name` has run
  function follow(name, after) {
    const original = window[name];
    if (typeof original !== 'function') return;
    window[name] = function () {
      const result = original.apply(this, arguments);
      after.apply(this, arguments);
      return result;
    };
  }

  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  const ICONS = {
    decks:   icon('M4 7l9-3 5 14-9 3zM14 5l5 1-1 11'),
    staffs:  icon('M5 21L15 9M17 3l4 4-4 4-4-4z'),
    talents: icon('M12 21v-6M12 15l-6-5M12 15l6-5M12 15V8M6 10a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5zM18 10a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5zM12 8a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z'),
    more:    icon('M4 6h16M4 12h16M4 18h16'),
    pause:   icon('M8 5v14M16 5v14'),
    gear:    icon('M4 7h9M17 7h3M4 17h3M11 17h9M15 4.5v5M9 14.5v5'),
  };

  // ── Vibration ──────────────────────────────────────────────────────────────
  // iPhones have no vibration for web apps, so the setting only shows where it works.
  const canBuzz = typeof navigator.vibrate === 'function';
  let buzzOn = true;
  try { buzzOn = localStorage.getItem('wl_vibrate') !== 'off'; } catch (e) {}
  function buzz(pattern) { if (canBuzz && buzzOn && !document.hidden) navigator.vibrate(pattern); }

  const TAPPABLE = 'button, .spell-card, .prog-choice-btn, .choice-btn, .save-slot-card, .element-card, .zn-available, .pbl-card-reward';
  document.addEventListener('click', e => {
    const el = e.target.closest && e.target.closest(TAPPABLE);
    if (el && !el.disabled) buzz(8);
  }, true);
  follow('_fxPop', (side, idx, text, color, size) => {
    if (String(text)[0] !== '-') return;
    if (side === 'player') buzz(size >= 44 ? 70 : size >= 34 ? 40 : 22);
    else if (size >= 34) buzz(14);
  });
  follow('battleBanner', (title, sub, kind) => {
    if (kind === 'win') buzz([25, 50, 25, 50, 70]);
    if (kind === 'lose') buzz(220);
  });

  // ── Keep the screen on during a run ────────────────────────────────────────
  // Let go after three minutes without a touch, so a forgotten phone can still sleep.
  let lock = null, asking = false, lastTouch = Date.now();
  async function updateLock() {
    if (!navigator.wakeLock) return;
    const want = !document.hidden && inRun() && Date.now() - lastTouch < 180000;
    if (!want) { if (lock) { lock.release().catch(() => {}); lock = null; } return; }
    if (lock || asking) return;
    asking = true;
    try {
      lock = await navigator.wakeLock.request('screen');
      lock.addEventListener('release', () => { lock = null; });
    } catch (e) { /* battery saver: the phone decides */ }
    asking = false;
  }
  document.addEventListener('pointerdown', () => { lastTouch = Date.now(); updateLock(); }, { capture: true, passive: true });
  document.addEventListener('visibilitychange', updateLock);
  setInterval(updateLock, 20000);

  // ── Sheets: panels that slide up from the bottom ───────────────────────────
  function openSheet(title, fill) {
    closeSheet();
    const el = document.createElement('div');
    el.id = 'app-sheet';
    el.innerHTML = `<div class="sheet" role="dialog" aria-modal="true"><div class="sheet-head"><h2></h2></div><div class="sheet-body"></div></div>`;
    el.querySelector('h2').textContent = title;
    el.querySelector('.sheet').setAttribute('aria-label', title);
    fill(el.querySelector('.sheet-body'));
    el.addEventListener('click', e => { if (e.target === el) closeSheet(); });
    document.body.appendChild(el);
    swipeAway(el.querySelector('.sheet'), el.querySelector('.sheet-head'), closeSheet);
  }
  function closeSheet() { const el = $('app-sheet'); if (el) el.remove(); }

  function sheetButton(body, label, onTap, kind, note) {
    const b = document.createElement('button');
    b.className = 'sheet-btn ' + (kind || '');
    b.textContent = label;
    if (note) { const s = document.createElement('small'); s.textContent = note; b.appendChild(s); }
    b.onclick = () => { closeSheet(); onTap(); };
    body.appendChild(b);
    return b;
  }

  function swipeAway(panel, handle, close) {
    let from = null, by = 0;
    handle.addEventListener('pointerdown', e => {
      if (e.target.closest('button')) return;
      from = e.clientY; by = 0;
      handle.setPointerCapture(e.pointerId);
      panel.style.transition = 'none';
    });
    handle.addEventListener('pointermove', e => {
      if (from === null) return;
      by = Math.max(0, e.clientY - from);
      panel.style.transform = `translateY(${by}px)`;
    });
    const end = () => {
      if (from === null) return;
      from = null;
      panel.style.transition = 'transform .16s ease-out';
      if (by > 80) {
        panel.style.transform = 'translateY(100%)';
        setTimeout(() => { close(); panel.style.transform = ''; }, 150);
      } else panel.style.transform = '';
    };
    handle.addEventListener('pointerup', end);
    handle.addEventListener('pointercancel', end);
  }

  // The game's own panels become sheets as well (phone-app.css gives them the shape)
  const hide = id => () => { $(id).style.display = 'none'; };
  const PANELS = [
    ['passive-panel-overlay', () => _closePassivePanel()],
    ['battle-info-overlay',   () => closeBattleInfo()],
    ['spell-library-overlay', () => closeLibrary()],
    ['book-editor-overlay',   () => closeBookEditor()],
    ['sandbox-spell-overlay', hide('sandbox-spell-overlay')],
    ['sandbox-enemy-overlay', hide('sandbox-enemy-overlay')],
    ['sandbox-book-overlay',  hide('sandbox-book-overlay')],
  ].filter(([id]) => $(id));
  PANELS.forEach(([id, close]) => {
    const overlay = $(id), panel = overlay.firstElementChild;
    overlay.classList.add('as-sheet');
    panel.firstElementChild.classList.add('sheet-grip');
    swipeAway(panel, panel.firstElementChild, close);
    overlay.addEventListener('click', e => { if (e.target === overlay) close(); });
  });

  // ── Questions, in place of the browser's own pop-up ────────────────────────
  function ask(title, text, yes, onYes) {
    openSheet(title, body => {
      const p = document.createElement('p');
      p.textContent = text;
      body.appendChild(p);
      sheetButton(body, yes, onYes, 'danger');
      sheetButton(body, 'Cancel', () => {});
    });
  }
  window.confirmDeleteSlot = slot => ask(`Delete save file ${slot + 1}?`, 'Everything in it is lost. This cannot be undone.', 'Delete it', () => {
    deleteSlot(slot);
    try { localStorage.removeItem('elemental_meta_v1_slot' + slot); } catch (e) {}
    if (window._metaBySlot) delete window._metaBySlot[slot];
    showSaveSelect();
  });

  // ── Settings and pause ─────────────────────────────────────────────────────
  function toggleRow(body, label, on, set) {
    const row = document.createElement('label');
    row.className = 'sheet-row';
    row.innerHTML = `<span></span><input type="checkbox" role="switch">`;
    row.firstElementChild.textContent = label;
    const box = row.lastElementChild;
    box.checked = on;
    box.onchange = () => set(box.checked);
    body.appendChild(row);
    return box;
  }

  function settingsRows(body) {
    const level = Math.round(_volumeLevel * 100) || 50;
    const slider = document.createElement('input');
    const setMusic = v => { volumeSet(v); $('vol-slider').value = v; };
    toggleRow(body, 'Music', _musicEnabled, on => {
      setMusic(on ? Number(slider.value) || 50 : 0);
      slider.disabled = !on;
      if (on && _mp3El && _mp3El.paused && _mp3El.src) _mp3El.play().catch(() => {});
    });
    slider.type = 'range'; slider.min = 5; slider.max = 100; slider.value = level;
    slider.className = 'sheet-slider';
    slider.setAttribute('aria-label', 'Music volume');
    slider.disabled = !_musicEnabled;
    slider.oninput = () => setMusic(slider.value);
    body.appendChild(slider);
    if (canBuzz) toggleRow(body, 'Vibration', buzzOn, on => {
      buzzOn = on;
      try { localStorage.setItem('wl_vibrate', on ? 'on' : 'off'); } catch (e) {}
      buzz(30);
    });
  }

  const runIsSaved = () => typeof loadRunSave === 'function' && !sandboxMode && !!loadRunSave(activeSaveSlot);

  function openMenu() {
    const running = inRun() && screenId() !== 'run-victory-screen';
    openSheet(running ? 'Paused' : 'Settings', body => {
      settingsRows(body);
      if (running) {
        sheetButton(body, 'Keep playing', () => {}, 'main');
        // Starting the page again is the clean way out: a battle may still be playing out its turn
        if (runIsSaved()) sheetButton(body, 'Save and leave', () => location.reload(), '',
          screenId() === 'map-screen' ? '' : 'You will come back to the map before this stop');
        sheetButton(body, 'Abandon run', () => ask('Abandon this run?', 'The run ends here and you return to the lobby.', 'Abandon run', confirmAbandon), 'danger');
      } else {
        sheetButton(body, 'Done', () => {}, 'main');
      }
    });
  }

  const gear = document.createElement('button');
  gear.id = 'app-gear';
  gear.onclick = openMenu;
  document.body.appendChild(gear);

  // ── Lobby tab bar ──────────────────────────────────────────────────────────
  const TABS = [
    ['library', 'Decks',   ICONS.decks],
    ['vault',   'Staffs',  ICONS.staffs],
    ['play',    'Play',    ''],
    ['talents', 'Talents', ICONS.talents],
    ['more',    'More',    ICONS.more],
  ];
  const MORE = [['guild', 'Library'], ['tailor', 'Change your wizard'], ['veil', 'The Mistgate'], ['archive', 'Past runs']];
  const bar = document.createElement('nav');
  bar.id = 'app-tabs';
  bar.setAttribute('aria-label', 'Lobby');
  TABS.forEach(([id, label, svg]) => {
    const b = document.createElement('button');
    b.dataset.tab = id;
    b.innerHTML = `${svg}<span>${label}</span>`;
    b.onclick = () => openTab(id);
    bar.appendChild(b);
  });
  const lobbyCanvas = $('lobby-map-canvas');
  // The map fills its parent, so give it one that stops above the tabs
  const mapBox = document.createElement('div');
  mapBox.id = 'lobby-map-box';
  lobbyCanvas.replaceWith(mapBox);
  mapBox.appendChild(lobbyCanvas);
  $('between-runs-screen').appendChild(bar);
  $('lobby-panel').classList.add('as-tab');

  let tab = '';
  function markTab(id) {
    tab = id;
    bar.querySelectorAll('button').forEach(b => {
      b.classList.toggle('on', b.dataset.tab === id);
      const news = b.dataset.tab === 'more' ? MORE.some(m => hasNews(m[0])) : hasNews(b.dataset.tab);
      b.classList.toggle('news', news);
    });
    bar.querySelector('[data-tab="play"] span').textContent = runIsSaved() ? 'Resume' : 'Play';
  }
  function hasNews(id) {
    return id !== 'play' && typeof _lobbyBuildingHasNotif === 'function' && !!_lobbyBuildingHasNotif(id);
  }
  function openTab(id) {
    if (_lobbyCinematic) return; // the wizard is already on the way into the castle
    if (id === 'more') {
      openSheet('More', body => {
        MORE.forEach(([place, label]) => sheetButton(body, label, () => {
          closeLobbyPanel();
          _openLobbyLocation(place);
          $('lobby-panel').scrollTop = 0;
          if (shown($('lobby-panel'))) markTab('more');
        },
          hasNews(place) ? 'news' : ''));
        sheetButton(body, 'Save files', showSaveSelect);
        sheetButton(body, 'Settings', openMenu);
      });
      return;
    }
    if (id === tab) { closeLobbyPanel(); return; }
    closeLobbyPanel();
    if (id === 'play') { lobbyStartRun(); return; }
    _openLobbyLocation(id);
    $('lobby-panel').scrollTop = 0;
    markTab(id);
  }
  follow('closeLobbyPanel', () => markTab(''));
  follow('showBetweenRuns', () => { $('lobby-panel').style.display = 'none'; markTab(''); });

  // ── After every change of screen ───────────────────────────────────────────
  function onScreen() {
    const paused = inRun();
    gear.innerHTML = paused ? ICONS.pause : ICONS.gear;
    gear.setAttribute('aria-label', paused ? 'Pause' : 'Settings');
    // The battle and the map have a row of buttons to sit in. Elsewhere it is in the corner.
    const row = document.querySelector('.screen.active .hud-buttons');
    (row || document.body).appendChild(gear);
    gear.classList.toggle('hud-btn', !!row);
    updateLock();
  }
  follow('showScreen', onScreen);
  follow('_showBookSwap', () => window.scrollTo(0, 0));   // a new question on the same screen
  onScreen();

  // ── The phone's back button ────────────────────────────────────────────────
  // Goes back one step inside the game. Returns false when there is nowhere left to go.
  function goBack() {
    if ($('app-sheet')) { closeSheet(); return true; }
    if ($('install-help')) { $('install-help').remove(); return true; }
    if ($('spell-info-overlay')) { closeSpellInfo(); return true; }
    if ($('air-priority-popup')) { $('air-priority-popup').remove(); return true; }
    if ($('inc-preview-overlay')) { $('inc-preview-overlay').remove(); return true; }
    if (shown($('cutscene-screen'))) { csEnd(); return true; }
    if ($('saved-run-modal')) { closeSavedRunPrompt(); showBetweenRuns(); return true; }
    if ($('confirm-modal').classList.contains('open')) { closeModal(); return true; }
    const panel = PANELS.find(([id]) => shown($(id)));
    if (panel) { panel[1](); return true; }
    if ($('staff-start-overlay')) { staffChoiceBack(); return true; }
    // Choices that have to be made first
    if (document.querySelector('.modal-overlay.open, .staff-overlay')) return true;

    const id = screenId();
    if (id === 'title-screen') return false;
    if (id === 'save-select-screen') showScreen('title-screen');
    else if (id === 'hub-screen') showSaveSelect();
    else if (id === 'between-runs-screen') {
      if (_lobbyCinematic) return true;
      if (shown($('lobby-panel'))) closeLobbyPanel(); else showSaveSelect();
    }
    else if (id === 'character-screen' || id === 'element-screen') showBetweenRuns();
    else if (id === 'passive-screen') backToElementSelectFromPassive();
    else if (id === 'map-screen' && _znPicked >= 0) closeMapCard();
    else openMenu();
    return true;
  }

  // Browsers only offer "back" through page history, so each tap tops up a small stack of
  // history entries and each press of back uses one. They have to be added during a tap:
  // Chrome skips entries that a page adds by itself.
  const DEPTH = 12;
  let depth = (history.state && history.state.wl) || 0, leaving = false;
  document.addEventListener('click', () => {
    leaving = false;
    if ($('app-toast')) $('app-toast').remove();
    if (depth < DEPTH) history.pushState({ wl: ++depth }, '');
  }, true);
  window.addEventListener('popstate', e => {
    depth = (e.state && e.state.wl) || 0;
    if (leaving) return;
    if (goBack()) return;
    // On the title screen: use up the stack, so that the next press closes the app
    leaving = true;
    if (depth) history.go(-depth);
    toast('Press back again to close the game');
  });

  function toast(text) {
    const old = $('app-toast');
    if (old) old.remove();
    const el = document.createElement('div');
    el.id = 'app-toast';
    el.setAttribute('role', 'status');
    el.textContent = text;
    document.body.appendChild(el);
    setTimeout(() => el.remove(), 2200);
  }

  // A long press should not open the browser's menu for images and links
  document.addEventListener('contextmenu', e => { if (!e.target.closest('input')) e.preventDefault(); });
})();
