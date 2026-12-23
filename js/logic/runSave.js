// ===== runSave.js =====
// ─── RUN SAVE — keeps the run in progress so closing the game doesn't lose it ─
// The run is saved each time the player reaches the map. Continuing puts them back
// on the map as it was then: a battle that was cut short starts again from the map.
// Functions can't be stored, so spells and items are saved as plain data and get
// their functions back from the catalogues by id. Sandbox runs are not saved.

const RUN_SAVE_KEY_BASE = 'elemental_run_v1_slot';
const RUN_SAVE_VERSION  = 1;

function _runSaveKey(slot) { return RUN_SAVE_KEY_BASE + slot; }

function saveRun() {
  if (sandboxMode || !playerElement) return;
  const p = { ...player };
  delete p.spellbook; // same array as the active book's spells
  const data = {
    version: RUN_SAVE_VERSION,
    player: p,
    maxHP: maxHPFor('player'),
    playerElement, playerEmoji, playerColor, playerCharId,
    artifactId: getMeta().activeArtifactId || null,
    battleNumber, currentGymIdx, zoneBattleCount, gymSkips, gymDefeated,
    gyms: GYM_ROSTER, gauntletBossIdx: _gauntletBossIdx, freeplay: _victoryFreeplay,
    zoneRewards: _zoneRewardSequence, rivalSlot: _zoneRivalSlot, rivalDefeated: _zoneRivalDefeated,
    zoneGraph: _zoneGraph, nodeId: _playerNodeId, pendingNodeId: _pendingNodeId,
    completedNodes: [..._completedNodeIds], zoneIntroPlayed: _zoneIntroPlayed,
    dmgDealt: _runDmgDealt, dmgTaken: _runDmgTaken, rooms: _runRoomsCompleted,
    zoneReached: _runZoneReached, kills: _runKillsThisRun,
  };
  try { localStorage.setItem(_runSaveKey(activeSaveSlot), JSON.stringify(data)); } catch(e) {}
}

// Returns the saved run for a slot, or null if there isn't a usable one
function loadRunSave(slot) {
  try {
    const raw = localStorage.getItem(_runSaveKey(slot));
    const data = raw ? JSON.parse(raw) : null;
    if (data && data.version === RUN_SAVE_VERSION && data.player && data.gyms) return data;
  } catch(e) {}
  return null;
}

function clearRunSave(slot) {
  try { localStorage.removeItem(_runSaveKey(slot)); } catch(e) {}
}

function _restoreSpell(saved) {
  if (saved.isBuiltin) return saved;
  const def = SPELL_CATALOGUE[saved.id];
  return def ? { ...def, ...saved } : null;
}

function _restoreBook(saved) {
  const book = { ...saved, effect: null };
  book.spells = saved.spells.map(s => _restoreSpell(s)).filter(s => !!s);
  const cat = saved.catalogueId ? SPELLBOOK_CATALOGUE[saved.catalogueId] : null;
  if (cat) {
    const lvl = saved.upgradeLevel || 0;
    book.effect = () => { if (cat.onSwitchTo) cat.onSwitchTo(lvl); };
  }
  return book;
}

function _restoreRun(data) {
  sandboxMode = false;
  Object.keys(player).forEach(k => { delete player[k]; });
  Object.assign(player, data.player);
  player.spellbooks = data.player.spellbooks.map(b => _restoreBook(b));
  // The book's aura is already part of the saved stats, so don't apply it again here
  player.spellbook  = activeBook() ? activeBook().spells : [];
  player.inventory  = data.player.inventory
    .filter(it => !!ITEM_CATALOGUE[it.id])
    .map(it => ({ ...ITEM_CATALOGUE[it.id] }));

  playerElement = data.playerElement;
  playerEmoji   = data.playerEmoji;
  playerColor   = data.playerColor;
  playerCharId  = data.playerCharId;

  battleNumber       = data.battleNumber;
  currentGymIdx      = data.currentGymIdx;
  zoneBattleCount    = data.zoneBattleCount;
  gymSkips           = data.gymSkips;
  gymDefeated        = data.gymDefeated;
  pendingLevelUps    = [];
  GYM_ROSTER         = data.gyms;
  _gauntletBossIdx   = data.gauntletBossIdx;
  _victoryFreeplay   = data.freeplay;
  _zoneRewardSequence = data.zoneRewards;
  _zoneRivalSlot     = data.rivalSlot;
  _zoneRivalDefeated = data.rivalDefeated;
  _zoneGraph         = data.zoneGraph;
  _playerNodeId      = data.nodeId;
  _pendingNodeId     = data.pendingNodeId;
  _completedNodeIds  = new Set(data.completedNodes);
  _zoneIntroPlayed   = data.zoneIntroPlayed;
  _runDmgDealt       = data.dmgDealt;
  _runDmgTaken       = data.dmgTaken;
  _runRoomsCompleted = data.rooms;
  _runZoneReached    = data.zoneReached;
  _runKillsThisRun   = data.kills;
}

function continueSavedRun() {
  const data = loadRunSave(activeSaveSlot);
  if (!data) return;
  stopLobbyMap();
  _restoreRun(data);
  // The artifact is locked in for the run, whatever was equipped in the lobby since
  const meta = getMeta();
  if ((meta.activeArtifactId || null) !== data.artifactId) {
    meta.activeArtifactId = data.artifactId;
    saveMeta();
  }
  resetStatusForBattle();
  showMap();
}

// Ends the saved run the same way as quitting it: it goes in the history and pays its Phos
function endSavedRun() {
  const data = loadRunSave(activeSaveSlot);
  if (!data) return;
  _restoreRun(data);
  _lastRunPhos = saveRunStats(); // also clears the save
  sendRunAnalytics('abandoned');
}

function savedRunSummary(data) {
  const place = data.gymDefeated ? 'Final battle' : `Zone ${data.currentGymIdx + 1}`;
  return `${data.playerEmoji} ${data.playerElement} · ${place} · Battle ${data.battleNumber}`;
}

function closeSavedRunPrompt() {
  const el = document.getElementById('saved-run-modal');
  if (el) el.remove();
}

// Offers to continue the saved run. onEnded runs after the player ends it instead.
function showSavedRunPrompt(onEnded) {
  const data = loadRunSave(activeSaveSlot);
  if (!data) return;
  closeSavedRunPrompt();

  const overlay = document.createElement('div');
  overlay.id = 'saved-run-modal';
  overlay.className = 'modal-overlay open';
  const box = document.createElement('div');
  box.className = 'modal-box saved-run-box';
  box.innerHTML = `<h4>Run in Progress</h4>
    <p class="saved-run-info">${savedRunSummary(data)}<br>HP ${data.player.hp}/${data.maxHP} · ${data.player.gold} gold</p>`;

  const contBtn = document.createElement('button');
  contBtn.className = 'saved-run-btn saved-run-continue';
  contBtn.textContent = 'Continue Run';
  contBtn.onclick = () => { closeSavedRunPrompt(); continueSavedRun(); };
  box.appendChild(contBtn);

  // Ending a run can't be undone, so it takes two taps
  let armed = false;
  const endBtn = document.createElement('button');
  endBtn.className = 'saved-run-btn saved-run-end';
  endBtn.textContent = 'End This Run';
  endBtn.onclick = () => {
    if (!armed) { armed = true; endBtn.textContent = 'Tap Again to End It'; return; }
    closeSavedRunPrompt();
    endSavedRun();
    if (onEnded) onEnded();
  };
  box.appendChild(endBtn);

  const laterBtn = document.createElement('button');
  laterBtn.className = 'saved-run-btn';
  laterBtn.textContent = 'Back to Lobby';
  laterBtn.onclick = () => {
    closeSavedRunPrompt();
    showBetweenRuns();
  };
  box.appendChild(laterBtn);

  overlay.appendChild(box);
  document.body.appendChild(overlay);
}
