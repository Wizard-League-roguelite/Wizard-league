// ===== staffs.js =====
// ─── STAFFS ──────────────────────────────────────────────────────────────────
// A staff has five components. Each component has a color and holds one part of that color.
// Parts are won from wizards, kept between runs, and level up when won again.
// Planting the staff after the final boss starts new game plus: more staffs, tougher enemies.
//
// Kept between runs, in the save slot (getMeta):
//   staffParts    {partId: level 1-3}        staffSlots  {staffId: [partId or null, x5]}
//   staffId       the staff used in builds   staffs      unlocked staff ids besides 'old'
//   unseenParts   for the lobby dot          planted     staffs planted (above 0: new game plus)
//   treeAge       new game plus runs ended   grudges     {leader name: times they beat you}
//   treeGift      {id, slots} the random staff the tree is offering
//   staffClaims   {run, got} so continuing a saved run can't win the same part twice
// Kept for the run, as plain data so saved runs work:
//   player._staff {id, slots, wild: {partId: level} or null}, _staffStats, _staffGiven, _staffRun

const STAFF_COLORS = {
  red:    { name:'Red',    hex:'#e0605a', use:'power in battle' },
  blue:   { name:'Blue',   hex:'#5a9ae8', use:'protection and healing' },
  yellow: { name:'Yellow', hex:'#e8c050', use:'gold, items and rewards' },
};

const STAFF_COMPONENTS = ['Crown', 'Orb', 'Grip', 'Shaft', 'Foot'];
const STAFF_PART_MAX = 3;

// vals: the number for levels 1, 2 and 3.   stat: added to that player field while fitted.
// once: given the first time the part is fitted in a run (gold, rerolls, lives).
// tint: the part's color on the staff. Its shape in the workshop is in js/ui/staffArt.js.
const STAFF_PARTS = {
  iron_will: { id:'iron_will', name:'Iron Will', color:'red', stat:'attackPower', vals:[3,5,8],
    tint:'#d8d4e0', text:'+{v} Attack Power' },
  focus_lens: { id:'focus_lens', name:'Focus Lens', color:'red', stat:'effectPower', vals:[3,5,8],
    tint:'#d060ff', text:'+{v} Effect Power' },
  storm_core: { id:'storm_core', name:'Storm Core', color:'red', stat:'basicDmgFlat', vals:[2,4,6],
    tint:'#ffe040', text:'+{v} damage on your basic attack' },
  battle_rhythm: { id:'battle_rhythm', name:'Battle Rhythm', color:'red', vals:[5,4,3],
    tint:'#ff8a30', text:'+1 action every {v} turns' },
  quick_hands: { id:'quick_hands', name:'Quick Hands', color:'red', vals:[5,15,0],
    tint:'#ff5a5a', text:'+1 action on turn one of your first {v} battles',
    textMax:'+1 action on turn one of every battle' },

  hardy_soul: { id:'hardy_soul', name:'Hardy Soul', color:'blue', stat:'baseMaxHPBonus', vals:[12,20,35],
    tint:'#ff7090', text:'+{v} max HP' },
  iron_skin: { id:'iron_skin', name:'Iron Skin', color:'blue', stat:'defense', vals:[2,4,6],
    tint:'#8494a8', text:'+{v} Defense' },
  ember_heart: { id:'ember_heart', name:'Ember Heart', color:'blue', stat:'_healBonus', vals:[0.05,0.10,0.20], percent:true,
    tint:'#ff7a40', text:'+{v}% healing' },
  survivors_grit: { id:'survivors_grit', name:"Survivor's Grit", color:'blue', once:'revives', vals:[1,1,1], heals:[0,25,50],
    tint:'#60d890', text:'+1 life', textHeal:'+1 life, and heal {h} HP more on revive' },
  bulwark: { id:'bulwark', name:'Bulwark', color:'blue', stat:'_blockStart', vals:[5,10,15],
    tint:'#4a80e8', text:'Start each battle with {v} Block' },

  gold_hoard: { id:'gold_hoard', name:'Gold Hoard', color:'yellow', once:'gold', vals:[30,50,80],
    tint:'#ffc830', text:'Start the run with {v} gold' },
  warlords_banner: { id:'warlords_banner', name:"Warlord's Banner", color:'yellow', vals:[3,5,8],
    tint:'#e04848', text:'+{v} gold for each battle you win' },
  loaded_dice: { id:'loaded_dice', name:'Loaded Dice', color:'yellow', once:'_rerolls', vals:[1,2,3],
    tint:'#f0ece0', text:'Start the run with {v} rerolls', textOne:'Start the run with 1 reroll' },
  scavenger: { id:'scavenger', name:'Scavenger', color:'yellow', vals:[0.05,0.10,0.15], percent:true,
    tint:'#a87840', text:'+{v}% chance of an item drop' },
  keen_eye: { id:'keen_eye', name:'Keen Eye', color:'yellow', vals:[0.04,0.08,0.12], percent:true,
    tint:'#50e0c8', text:'+{v}% chance that a new spell is Kindled' },
};
const STAFF_PART_IDS = Object.keys(STAFF_PARTS);

// slots: the color of the Crown, Orb, Grip, Shaft and Foot
const STAFF_LAYOUTS = {
  old:    { id:'old',    name:'Your old staff',  slots:['red','blue','yellow','red','blue'],
    bonus:'Swap one part at each campfire', leader:null, element:null },
  ignis:  { id:'ignis',  name:"Ignis's staff",   slots:['red','red','yellow','red','red'],
    bonus:'The first hit of each battle deals double damage', leader:'Ignis', element:'Fire' },
  volta:  { id:'volta',  name:"Volta's staff",   slots:['red','red','yellow','red','yellow'],
    bonus:'+1 action on turn one of each battle', leader:'Volta', element:'Lightning' },
  florae: { id:'florae', name:"Florae's staff",  slots:['blue','red','yellow','blue','blue'],
    bonus:'Heal 5% of max HP after each win', leader:'Florae', element:'Nature' },
  zephyr: { id:'zephyr', name:"Zephyr's staff",  slots:['yellow','blue','yellow','red','yellow'],
    bonus:'+1 reroll at the start of each zone', leader:'Zephyr', element:'Air' },
};
const STAFF_ORDER = ['old', 'ignis', 'volta', 'florae', 'zephyr'];

// ── New game plus difficulty ──────────────────────────────────────────────────
// Enemies grow a little after every new game plus run, up to a limit, so a losing streak
// can't make the game impossible. A leader's grudge ends when you beat them.
const NG_HP_BASE = 0.25, NG_HP_STEP = 0.03, NG_DMG_BASE = 0.10, NG_DMG_STEP = 0.02, NG_AGE_CAP = 10;
const GRUDGE_HP = 0.08, GRUDGE_DMG = 0.05, GRUDGE_CAP = 3;

// ── Save data ─────────────────────────────────────────────────────────────────
function staffMeta() {
  const meta = getMeta();
  if (!meta.staffParts) _setUpStaffMeta(meta);
  return meta;
}

// First use of a save slot: hand out the starting parts, and turn old artifacts into parts
function _setUpStaffMeta(meta) {
  const parts = { iron_will:1, hardy_soul:1, gold_hoard:1 };
  (meta.artifacts || []).forEach(a => {
    if (!STAFF_PARTS[a.id]) return;
    const star = a.star || 0;
    parts[a.id] = Math.max(parts[a.id] || 0, star >= 3 ? 3 : star >= 1 ? 2 : 1);
  });
  meta.staffParts  = parts;
  meta.staffId     = 'old';
  meta.staffs      = [];
  meta.unseenParts = [];
  meta.planted     = 0;
  meta.treeAge     = 0;
  meta.grudges     = {};
  meta.staffSlots  = {};
  // The artifact that was equipped keeps its place
  const slots = ['iron_will', 'hardy_soul', 'gold_hoard', null, null];
  const active = STAFF_PARTS[meta.activeArtifactId];
  if (active && parts[active.id] && slots.indexOf(active.id) < 0) slots[STAFF_LAYOUTS.old.slots.indexOf(active.color)] = active.id;
  meta.staffSlots.old = slots;
  saveMeta();
}

function isNewGamePlus()      { return (staffMeta().planted || 0) > 0; }
function ownedPartLevel(id)   { return staffMeta().staffParts[id] || 0; }
function isStaffUnlocked(id)  { return id === 'old' || staffMeta().staffs.indexOf(id) >= 0; }

// The Shaft opens with the first leader beaten, the Foot with two in one run
function isComponentOpen(i) {
  if (i < 3 || isNewGamePlus()) return true;
  return (staffMeta().gymsBeaten || 0) >= (i === 3 ? 1 : 2);
}
function componentOpensText(i) {
  return i === 3 ? 'Opens the first time you beat a gym leader' : 'Opens the first time you beat two leaders in one run';
}

// The saved parts on a staff. A staff that has never been built is filled with your best parts.
function savedStaffSlots(staffId) {
  const meta = staffMeta();
  if (!meta.staffSlots[staffId]) {
    const used = [];
    meta.staffSlots[staffId] = STAFF_LAYOUTS[staffId].slots.map(color => {
      const best = STAFF_PART_IDS.filter(id => STAFF_PARTS[id].color === color && ownedPartLevel(id) > 0 && used.indexOf(id) < 0)
        .sort((a, b) => ownedPartLevel(b) - ownedPartLevel(a))[0] || null;
      if (best) used.push(best);
      return best;
    });
    saveMeta();
  }
  return meta.staffSlots[staffId];
}

function partText(id, level) {
  const p = STAFF_PARTS[id], lv = Math.max(1, Math.min(STAFF_PART_MAX, level || 1));
  const v = p.vals[lv - 1];
  if (p.heals && p.heals[lv - 1]) return p.textHeal.replace('{h}', String(p.heals[lv - 1]));
  if (p.textMax && lv === STAFF_PART_MAX) return p.textMax;
  if (p.textOne && v === 1) return p.textOne;
  return p.text.replace('{v}', String(p.percent ? Math.round(v * 100) : v));
}

// ── Discovering parts ─────────────────────────────────────────────────────────
// A part is unknown until you meet a wizard who carries it, are offered it, or hold it.
// Each zone has parts that its wizards carry more often, which the workshop gives as a clue.
const STAFF_PART_ZONES = {
  Fire:      ['iron_will', 'battle_rhythm', 'ember_heart', 'warlords_banner'],
  Lightning: ['focus_lens', 'storm_core', 'bulwark', 'loaded_dice'],
  Nature:    ['hardy_soul', 'iron_skin', 'survivors_grit', 'scavenger'],
  Air:       ['quick_hands', 'gold_hoard', 'keen_eye'],
};
const PART_ZONE_CHANCE = 0.75; // how often a carrier has one of its zone's parts

function isPartKnown(id) { return ownedPartLevel(id) > 0 || (staffMeta().knownParts || []).indexOf(id) >= 0; }
function notePartsMet(ids) {
  const meta = staffMeta();
  if (!meta.knownParts) meta.knownParts = [];
  const fresh = ids.filter(id => !isPartKnown(id));
  if (!fresh.length) return;
  meta.knownParts = meta.knownParts.concat(fresh);
  saveMeta();
}
function partZone(id) { return Object.keys(STAFF_PART_ZONES).find(z => STAFF_PART_ZONES[z].indexOf(id) >= 0); }

// ── Winning parts ─────────────────────────────────────────────────────────────
// Adds a part, or raises one you own by a level. Returns the new level.
function winPart(id) {
  const meta = staffMeta();
  meta.staffParts[id] = Math.min(STAFF_PART_MAX, (meta.staffParts[id] || 0) + 1);
  if (meta.unseenParts.indexOf(id) < 0) meta.unseenParts.push(id);
  saveMeta();
  syncStaff();
  return meta.staffParts[id];
}

function hasUnseenPart() { return staffMeta().unseenParts.length > 0; }
function markPartsSeen() {
  const meta = staffMeta();
  if (!meta.unseenParts.length) return;
  meta.unseenParts = [];
  saveMeta();
}

// A random part that can still be won, leaning towards ones you don't own. null if there are none.
// color: only parts of that color. zone: an element whose own parts are likelier. Both can be null.
function rollPart(color, zone) {
  let pool = STAFF_PART_IDS.filter(id => ownedPartLevel(id) < STAFF_PART_MAX && (!color || STAFF_PARTS[id].color === color));
  const local = pool.filter(id => (STAFF_PART_ZONES[zone] || []).indexOf(id) >= 0);
  if (local.length && Math.random() < PART_ZONE_CHANCE) pool = local;
  const fresh = pool.filter(id => !ownedPartLevel(id));
  const from = fresh.length && Math.random() < 0.6 ? fresh : pool;
  return from.length ? from[Math.floor(Math.random() * from.length)] : null;
}

// What a beaten leader offers: one part of each color, or a part of the tree's staff to keep
function gymPartOffer() {
  const s = player._staff;
  if (s && s.wild) {
    const own = Object.keys(s.wild).filter(id => ownedPartLevel(id) < STAFF_PART_MAX);
    if (own.length) return own;
  }
  return Object.keys(STAFF_COLORS).map(c => rollPart(c, null)).filter(id => !!id);
}

// Staff rewards already taken in the current run
function _staffClaims() {
  const meta = staffMeta(), run = player._staffRun || '';
  if (!meta.staffClaims || meta.staffClaims.run !== run) meta.staffClaims = { run: run, got: [] };
  return meta.staffClaims.got;
}
function staffRewardTaken(what) { return _staffClaims().indexOf(what) >= 0; }

// Wins the part a reward gives. Returns {id, level}, or null if the reward was already taken.
function takeStaffReward(what, partId) {
  if (staffRewardTaken(what)) return null;
  _staffClaims().push(what);
  return { id: partId, level: winPart(partId) };
}

// The components a part you just won could go on: open ones of its color. Empty if it is already fitted.
function partFits(id) {
  const s = player._staff;
  if (!s || s.slots.indexOf(id) >= 0) return [];
  const colors = STAFF_LAYOUTS[s.id].slots;
  return [0, 1, 2, 3, 4].filter(i => colors[i] === STAFF_PARTS[id].color && isComponentOpen(i));
}
function fitPart(id, i) {
  const next = player._staff.slots.slice();
  next[i] = id;
  refitStaff(next);
}

// Called when a leader falls. prevBest: the most leaders beaten in one run before this.
// Returns messages for the loot screen.
function onLeaderBeaten(gym, prevBest) {
  const meta = staffMeta(), news = [];
  if (!isNewGamePlus()) {
    if (prevBest < 1 && meta.gymsBeaten >= 1) news.push({ title:'Shaft opened', text:'Your staff can hold one more red part.' });
    if (prevBest < 2 && meta.gymsBeaten >= 2) news.push({ title:'Foot opened', text:'Your staff can hold one more blue part.' });
  }
  if (!gym) return news;
  if (meta.grudges[gym.name]) { delete meta.grudges[gym.name]; saveMeta(); }
  const won = STAFF_ORDER.find(id => STAFF_LAYOUTS[id].element === gym.element);
  if (player._ngPlus && won && !isStaffUnlocked(won)) {
    meta.staffs.push(won);
    saveMeta();
    news.push({ title: STAFF_LAYOUTS[won].name + ' unlocked', text: STAFF_LAYOUTS[won].bonus + '.' });
  }
  return news;
}

// ── New game plus ─────────────────────────────────────────────────────────────
function plantStaff() {
  const meta = staffMeta();
  meta.planted = (meta.planted || 0) + 1;
  saveMeta();
}

function ngHPMult()  { return 1 + NG_HP_BASE  + NG_HP_STEP  * Math.min(NG_AGE_CAP, staffMeta().treeAge || 0); }
function ngDmgMult() { return 1 + NG_DMG_BASE + NG_DMG_STEP * Math.min(NG_AGE_CAP, staffMeta().treeAge || 0); }

function enemyHPMult(enc) {
  if (!player._ngPlus) return 1;
  return player._ngPlus.hp * (1 + GRUDGE_HP * _grudge(enc));
}
function enemyDmgMult(enc) {
  if (!player._ngPlus) return 1;
  return player._ngPlus.dmg * (1 + GRUDGE_DMG * _grudge(enc));
}
function _grudge(enc) {
  return enc.isGym && !enc.isGauntletBoss ? Math.min(GRUDGE_CAP, staffMeta().grudges[enc.name] || 0) : 0;
}

// Called when a run is lost: a leader who beat you comes back stronger
function noteDefeat() {
  const e = (combat.enemies || [])[0];
  if (!player._ngPlus || !e || !e.isGym || e.isGauntletBoss) return;
  const meta = staffMeta();
  meta.grudges[e.name] = Math.min(GRUDGE_CAP, (meta.grudges[e.name] || 0) + 1);
  saveMeta();
}

// Called when any run ends
function noteRunEnded() {
  if (!player._ngPlus) return;
  const meta = staffMeta();
  meta.treeAge = (meta.treeAge || 0) + 1;
}

// The random staff the tree offers. It stays the same until a run is started with it.
function treeGift() {
  const meta = staffMeta();
  if (!meta.treeGift) {
    const id = STAFF_ORDER[Math.floor(Math.random() * STAFF_ORDER.length)], used = [];
    const slots = STAFF_LAYOUTS[id].slots.map(color => {
      const pool = STAFF_PART_IDS.filter(p => STAFF_PARTS[p].color === color && used.indexOf(p) < 0);
      const pick = pool[Math.floor(Math.random() * pool.length)];
      used.push(pick);
      return pick;
    });
    meta.treeGift = { id: id, slots: slots };
    saveMeta();
  }
  return meta.treeGift;
}
function treeGiftLevel(partId) { return Math.min(STAFF_PART_MAX, ownedPartLevel(partId) + 1); }

// ── The staff in a run ────────────────────────────────────────────────────────
let _useTreeGift = false; // set by the choice before a new game plus run

// Called from beginRun, after talents, which set some of the same fields
function startRunStaff() {
  const meta = staffMeta();
  player._staffStats = {};
  player._staffGiven = {};
  player._staffRun = String(meta.totalRuns || 0) + '-' + String(Date.now());
  player._ngPlus = isNewGamePlus() && !sandboxMode ? { hp: ngHPMult(), dmg: ngDmgMult() } : null;
  if (_useTreeGift && isNewGamePlus()) {
    const gift = treeGift(), wild = {};
    gift.slots.forEach(id => { wild[id] = treeGiftLevel(id); });
    player._staff = { id: gift.id, slots: gift.slots.slice(), wild: wild };
    meta.treeGift = null;
    saveMeta();
  } else {
    const id = isStaffUnlocked(meta.staffId) ? meta.staffId : 'old';
    player._staff = { id: id, slots: savedStaffSlots(id).slice(), wild: null };
  }
  _useTreeGift = false;
  syncStaff();
  staffZoneStart();
}

// The staff to show and use: the run's, or the one being built in the lobby
function currentStaff() {
  if (player._staff) return player._staff;
  const meta = staffMeta(), id = meta.staffId || 'old';
  return { id: id, slots: savedStaffSlots(id), wild: null };
}

// The level a part has in this run. The tree's parts are a level above your own.
function runPartLevel(id) {
  const s = player._staff;
  return Math.max(ownedPartLevel(id), s && s.wild && s.wild[id] ? s.wild[id] : 0);
}

function fittedLevel(id) {
  const s = player._staff;
  return s && s.slots.indexOf(id) >= 0 ? runPartLevel(id) : 0;
}

// The number a fitted part gives, or 0 if it isn't on the staff
function fittedValue(id) {
  const lv = fittedLevel(id);
  return lv ? STAFF_PARTS[id].vals[lv - 1] : 0;
}

// Brings the player's stats in line with the parts on the staff. Safe to call at any time:
// it only adds the difference from what the staff gave before.
function syncStaff() {
  if (!player._staff) return;
  const maxBefore = maxHPFor('player');
  STAFF_PART_IDS.forEach(id => {
    const p = STAFF_PARTS[id], now = fittedValue(id);
    if (p.stat) {
      const had = player._staffStats[id] || 0;
      if (now !== had) player[p.stat] = (player[p.stat] || 0) + now - had;
      player._staffStats[id] = now;
    } else if (p.once) {
      const given = player._staffGiven[id] || 0;
      if (now > given) {
        player[p.once] = (player[p.once] || 0) + now - given;
        player._staffGiven[id] = now;
      } else if (!now && given && p.once === 'revives' && player.revives > 0) {
        // An unused extra life goes when the part does
        player.revives--;
        player._staffGiven[id] = 0;
      }
    }
  });
  const max = maxHPFor('player');
  player.hp = Math.min(max, player.hp + Math.max(0, max - maxBefore));
}

// Puts a new set of parts on the staff in the middle of a run
function refitStaff(slots) {
  const s = player._staff;
  s.slots = slots.slice();
  if (!s.wild) { staffMeta().staffSlots[s.id] = slots.slice(); saveMeta(); }
  syncStaff();
}

// Whether a staff's own bonus is active. The old staff only has one after it has been planted.
function staffIs(id) { return !!player._staff && player._staff.id === id && (id !== 'old' || isNewGamePlus()); }

// ── Battle hooks ──────────────────────────────────────────────────────────────
function staffExtraActions() {
  let extra = 0;
  const turn = combat.turnInBattle || 0;
  const every = fittedValue('battle_rhythm');
  if (every && turn > 0 && turn % every === 0) extra++;
  if (turn === 1) {
    const quick = fittedLevel('quick_hands');
    if (quick === STAFF_PART_MAX || (quick && battleNumber <= fittedValue('quick_hands'))) extra++;
    if (staffIs('volta')) extra++;
  }
  return extra;
}

function staffReviveHeal() {
  const lv = fittedLevel('survivors_grit');
  return lv ? STAFF_PARTS.survivors_grit.heals[lv - 1] : 0;
}

// Called when a battle starts
function staffBattleStart() { combat._staffFirstHit = staffIs('ignis'); }

// Called for each of the player's hits, before Block. Returns the damage to deal.
function staffFirstHit(dmg, pkg) {
  if (!combat._staffFirstHit || dmg <= 0 || pkg.isSummon) return dmg;
  combat._staffFirstHit = false;
  log("🔥 Ignis's staff: the first hit deals double damage!", 'status');
  return dmg * 2;
}

// Called when a battle is won
function staffWinRewards() {
  const gold = fittedValue('warlords_banner');
  if (gold) {
    player.gold += gold;
    log(`🚩 Warlord's Banner: +${gold} gold`, 'item');
  }
  if (staffIs('florae')) applyHeal('player', Math.floor(maxHPFor('player') * 0.05), "🌿 Florae's staff");
}

// Called when a zone starts
function staffZoneStart() {
  if (staffIs('zephyr')) player._rerolls = (player._rerolls || 0) + 1;
}

// ── Staff carriers ────────────────────────────────────────────────────────────
// One wizard in each zone carries a part. Marks a battle in the middle of the zone's map.
function placeStaffCarrier(nodes, zone) {
  if (sandboxMode) return;
  const part = rollPart(null, zone);
  const spots = nodes.filter(n => n.type === 'battle' && n.tier >= 4 && n.tier <= 12 && n.enc && !n.enc.isPack);
  if (!part || !spots.length) return;
  spots[Math.floor(Math.random() * spots.length)].enc._staffPart = part;
}

// ── How the staff looks on the wizard ─────────────────────────────────────────
// The staff in the player sprites is a line of 'f'. Each fitted part is stamped over it, using two
// letters per component so that every component has its own color and a shaded side, G for
// highlights and F for the grain of the wood.
const STAFF_TINT_CHARS = ['A', 'B', 'C', 'D', 'E'];   // a component's color
const STAFF_SHADE_CHARS = ['V', 'W', 'X', 'Y', 'Z'];  // the same in shadow
const STAFF_CHARS = 'fgFGABCDEVWXYZ';                 // every letter that can be part of the staff
// Where each component goes: [row, column, letters]
const STAFF_STAMPS = [
  [[0, 0, 'A...V'], [1, 0, 'A...V'], [2, 0, 'AA.VV'], [3, 1, 'AAV']],
  [[0, 2, 'B'], [1, 1, 'BGW'], [2, 2, 'W']],
  [[8, 2, 'C'], [9, 2, 'X'], [10, 2, 'C'], [11, 2, 'X'], [12, 2, 'C']],
  [[15, 1, 'DGY'], [16, 2, 'Y']],
  [[27, 2, 'E'], [28, 2, 'E'], [29, 2, 'Z']],
];
// The Hexblade's staff is slung across the back: its top is left of the hat and its foot far right
const STAFF_STAMPS_ROGUE = [
  [[0, 6, 'A...V'], [1, 6, 'A...V'], [2, 6, 'AA.VV'], [3, 7, 'AAV']],
  [[0, 8, 'B'], [1, 7, 'BGW'], [2, 8, 'W']],
  [[15, 20, 'C'], [16, 20, 'X'], [17, 20, 'C'], [18, 20, 'X']],
  [[21, 21, 'GY'], [22, 21, 'D']],
  [[27, 22, 'E'], [28, 21, 'EZ'], [29, 21, 'Z']],
];
let _staffSpriteCache = {};

function staffSprite(rows, rogue) {
  const slots = currentStaff().slots, on = slots.map((id, i) => !!id && isComponentOpen(i));
  const key = (rogue ? 'r' : '') + rows[12] + rows[20] + on.join(',');
  if (_staffSpriteCache[key]) return _staffSpriteCache[key];
  const out = rows.map(r => r.split(''));
  const col = rogue ? 8 : 2;
  if (!rogue) {
    // The staff stands on the ground in front of the robe, with a hand around it
    for (let y = 0; y < out.length; y++) out[y][col] = 'f';
    out[19][col] = 's'; out[19][col + 1] = 's'; out[20][col] = 's';
  }
  // The top of the pole ends in a fork
  for (let y = 0; y < 3; y++) if (out[y][col] !== 'g') out[y][col] = '.';
  out[2][col - 1] = 'f'; out[2][col + 1] = 'F'; out[3][col] = 'f';
  out.forEach((r, y) => r.forEach((ch, x) => { if (ch === 'f' && y % 5 === 2 && y > 3) r[x] = 'F'; })); // grain
  (rogue ? STAFF_STAMPS_ROGUE : STAFF_STAMPS).forEach((stamp, i) => {
    if (!on[i]) return;
    stamp.forEach(line => {
      for (let c = 0; c < line[2].length; c++) if (line[2][c] !== '.') out[line[0]][line[1] + c] = line[2][c];
    });
  });
  const done = out.map(r => r.join(''));
  _staffSpriteCache[key] = done;
  return done;
}

// The color of one of the letters above. wood: the color of the pole
function staffTint(ch, wood) {
  if (ch === 'G') return '#fff4d0';
  if (ch === 'F') return saShade(wood, -0.35);
  const dark = STAFF_SHADE_CHARS.indexOf(ch);
  const id = currentStaff().slots[dark >= 0 ? dark : STAFF_TINT_CHARS.indexOf(ch)];
  return id ? saShade(STAFF_PARTS[id].tint, dark >= 0 ? -0.45 : -0.08) : null;
}

// Adds those letters to a wizard's color map
function withStaffTints(map) {
  STAFF_TINT_CHARS.concat(STAFF_SHADE_CHARS, ['F', 'G']).forEach(ch => { map[ch] = staffTint(ch, map.f); });
  return map;
}
