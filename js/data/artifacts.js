// ===== artifacts.js =====
// ─── SAVE DATA BETWEEN RUNS ──────────────────────────────────────────────────
// Reads and writes the save slot's data that lasts between runs (getMeta, saveMeta), and keeps
// records and run history. Artifacts used to live here too; staffs replaced them (see staffs.js).

// ── Meta Persistence (slot-aware) ─────────────────────────────────────────────
// activeSaveSlot is declared in main.js (loads after this file).
// All calls to getMeta/saveMeta happen at runtime (not module init), so by the
// time any function runs, activeSaveSlot is already defined.
const META_KEY_BASE = 'elemental_meta_v1_slot';

function _metaKey() {
  return META_KEY_BASE + (activeSaveSlot || 0);
}

function _metaCache() {
  if (!window._metaBySlot) window._metaBySlot = {};
  return { slot: activeSaveSlot || 0, cache: window._metaBySlot };
}

function getMeta() {
  const { slot, cache } = _metaCache();
  if (!cache[slot]) {
    try {
      const raw = localStorage.getItem(_metaKey());
      cache[slot] = raw ? JSON.parse(raw)
        : { totalRuns:0, bestLevel:0, gymsBeaten:0, runHistory:[] };
    } catch(e) {
      cache[slot] = { totalRuns:0, bestLevel:0, gymsBeaten:0, runHistory:[], ownedBookIds:[], bookUpgradeLevels:{}, unseenBookIds:[] };
    }
  }
  return cache[slot];
}

function saveMeta() {
  try { localStorage.setItem(_metaKey(), JSON.stringify(getMeta())); } catch(e) {}
}

// Called when a gym is beaten. Returns messages for the loot screen.
function onGymDefeated(gymIdx) {
  const meta = getMeta();
  const prevGymsBeaten = meta.gymsBeaten || 0;
  meta.gymsBeaten = Math.max(prevGymsBeaten, gymIdx+1);

  // First time beating this gym — bonus 10 phos
  if (gymIdx + 1 > prevGymsBeaten) {
    meta.phos      = (meta.phos      || 0) + 10;
    meta.phosTotal = (meta.phosTotal || 0) + 10;
    if (typeof log === 'function') log(`✦ First Badge Trial won! +10 Phos`, 'win');
  }
  saveMeta();
  return onLeaderBeaten(currentGymDef(), prevGymsBeaten);
}

// Called when the player opens the library — clears unseen book notification
function markBooksSeen() {
  const meta = getMeta();
  meta.unseenBookIds = [];
  saveMeta();
}

// Called after each battle win — awards 10 phos per room cleared past the previous record.
// Updates meta.bestLevel immediately so each new room in a run earns separately.
function checkBattleRecord() {
  if (typeof sandboxMode !== 'undefined' && sandboxMode) return;
  const meta = getMeta();
  const prev = meta.bestLevel || 0;
  if (battleNumber > prev) {
    meta.bestLevel = battleNumber;
    meta.phos      = (meta.phos || 0) + 3;
    meta.phosTotal = (meta.phosTotal || 0) + 3;
    saveMeta();
    if (typeof log === 'function') log(`✦ Room ${battleNumber} record! +3 Phos`, 'win');
  }
}

// Called on run end — save stats
function saveRunStats() {
  const meta = getMeta();
  // A win is paid at once. Freeplay after it adds to the same run and pays only what is new.
  const again = !!player._runRecorded;
  const phosEarned = Math.max(0, calcPhosEarned() - (player._phosPaid||0));
  player._phosPaid = (player._phosPaid||0) + phosEarned;
  player._runRecorded = true;
  meta.phos      = (meta.phos||0) + phosEarned;
  meta.phosTotal = (meta.phosTotal||0) + phosEarned;
  if(!again) meta.totalRuns = (meta.totalRuns||0) + 1;
  meta.bestLevel  = Math.max(meta.bestLevel||0, battleNumber);
  if(!meta.runHistory) meta.runHistory = [];
  const before = again ? meta.runHistory.shift() : null;   // replaced by the longer run
  meta.runHistory.unshift({
    element:  playerElement || '?',
    emoji:    playerEmoji   || '⚔',
    battles:  battleNumber,
    gold:     player.gold,
    spells:   player.spellbook.length,
    phos:     phosEarned + (before ? before.phos||0 : 0),
    date:     new Date().toLocaleDateString(),
    dmgDealt: _runDmgDealt,
    dmgTaken: _runDmgTaken,
    rooms:    _runRoomsCompleted,
    zone:     _runZoneReached || playerElement || '?',
  });
  if(meta.runHistory.length > 15) meta.runHistory.pop();
  if(!again) noteRunEnded();
  saveMeta();
  if(!sandboxMode) clearRunSave(activeSaveSlot);
  return phosEarned;
}
