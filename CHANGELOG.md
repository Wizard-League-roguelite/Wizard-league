# Changelog

## Unreleased

### Bug fixes
- An Extra Life no longer starts a second round on top of the one being played, which hit you with Burn twice and cleared the cards you had picked
- A spellbook's bonuses, and talents you have unequipped, no longer carry over into the next run
- New elements after a Badge Trial are ones you don't have yet, and only released ones
- Swapping a passive or spell because you are full no longer skips the next reward
- An item you take back out of the turn order returns to your bag
- Thorned Strikes no longer makes enemies hit you harder while you are Rooted
- Overload recovers at the start of every turn, as it says
- Freeplay: the Badge Trial at the end of the map works. The leaders come round again, each time stronger
- Freeplay adds to the run you won instead of paying its Phos a second time
- Abandoning a run stops the battle at once
- Winning a spellbook while carrying three lets you choose which one it replaces
- Tap the ℹ on a passive to read its exact numbers
- The phone's back button closes a spell's details and the priority choice
- Tailwind's Attack Power comes and goes with it when you swap passives
- Tailwind Carry's priority is kept if you take back the action that used it
- The shop shows Damage Crystal's real bonus, +16
- Taking back Storm Rush also takes back the cards that only fit because of its extra actions

### Menus that fit on every phone
- Fixed: Build Your Wizard, and every other screen taller than the phone, could not be scrolled
- Your wizard and the Save button stay in view while you scroll through the choices
- Pop-ups taller than the screen, such as Spellbook Full on a phone held sideways, scroll instead of being cut off
- Every screen opens at its top
- With three decks, all of them can be tapped in battle on a phone held sideways
- Names on the map are no longer cut off at the sides of narrow phones

### Real decisions in battle
- Hex: every wizard can cast it. Take no attack damage that turn and the target loses its next turn
- Barrier: every wizard can raise one. It stops the next hit completely, so it also keeps a Hex safe
- Three moves to win during a run, at New Move stops on the map and in shops. Two can be equipped at a time, and swapped in the deck editor
- Counter: pick who you think will attack you. You take half of it and they take the rest
- Blood Cast: pay 10% of your max HP to cast your next spell twice. Spells that use something up, such as Tsunami or Cataclysm, count all of it both times
- Steal: take an enemy's Barrier, or else its Stone or Armor
- From the second zone on, enemies use all of these too
- Tsunami is one big wave per enemy instead of a small hit per Foam, for the same damage. Burn set off by Extinguish counts as Burn, not as an attack
- A line under the turn order says what is at stake, and tapping an enemy's card explains what it does

### New maps and battle arenas
- Every zone's map is now its own place: lava rivers and a volcano, a storm field of lightning masts, a forest with an ancient tree, islands in the sky joined by rope bridges, and more
- Roads run past cliffs and cross rivers on bridges. Campfires have tents, shops have stalls, and the leader waits in a hall at the end of the road
- Battles stand on a stone duelling ring in the zone you are walking through, with its landmark behind you. The scenery changes from battle to battle
- Badge Trials take place in a stadium, with a crowd and the leader's banners. Your rival has a ring of standing stones
- Embers, snow, fireflies, rain and wind drift over the map and the arena
- Names on the map have a dark backing, so they can be read on snow and sand
- Fixed: the volume slider covered the staff notice on narrow windows

### A new town to start runs from
- The lobby is repainted: a bright pixel-art town with bigger buildings, a castle over a moat, and the lands of Fire, Nature, Lightning and Air on the horizon
- A card shows your Phos and the deck, staff and Mist your next run starts with. On phones held upright it shows your name and Phos
- Computers get a Begin run button. With a run in progress it becomes Continue run, and the phone's Play button says Resume
- Tap a place twice to go straight in, and tap during the walk into the castle to skip it. That walk is also shorter
- Choosing your element and first passive now happens in the castle hall, with bigger cards and a way back to town
- Fixed: the red dot on the Talent tree looked at the old talents, so it could show with nothing to buy

### Feels like a phone app
- On phones, the lobby has tabs along the bottom: Decks, Staffs, Play, Talents and More
- The installed game fills the whole screen, with no status or address bar
- Android's back button goes back one step in the game instead of closing it
- A pause button with music, vibration, Save and leave, and Abandon run. It replaces the floating volume slider
- The library, deck editor and battle stats slide up from the bottom, and swipe down to close
- The phone vibrates lightly on taps and hits (Android), and the screen stays on during a run
- Bigger text and buttons when choosing rewards, passives and shop items

### New look for the main menu, map and battle
- Main menu: a moving night scene with the castle, and one Continue button that opens your last save. Save files and the start screen match it
- Map: every zone has its own landscape, with mountains, pools and trees around the paths. A bar shows how far the leader is
- Map: tap a stop to see who waits there and what you win, then tap again or press the button to go. Roads you can no longer take are dimmed
- Battle: bigger wizards, numbers for damage, healing, armor and effects, and health bars that show what a hit took off
- Battle: the turn order is a row of numbered cards that light up as they happen
- Battle: your wizard's health, stats, deck and passives are together in the bottom left. Cards are larger and tinted by element
- Everything fits phones held upright and sideways
- Fixed: the battlefield froze after an extra life brought you back
- Fixed: in the Godot version, the map's land, paths and wizard vanished as soon as the map scrolled

### Staffs (replace Artifacts)
- Your staff has five components (Crown, Orb, Grip, Shaft, Foot). Each holds a red, blue or yellow part
- 15 parts with three levels each: the 11 artifacts, plus Bulwark, Loaded Dice, Scavenger and Keen Eye
- Build your staff in the Staff Workshop, and change it after each gym
- Beating a gym leader lets you pick one of three parts. One wizard in each zone also carries a part, marked on the map
- Parts you have never met are a mystery: only their outline shows until you meet the wizard who carries one. The workshop tells you which zone to look in
- A part won from a wizard can go on your staff right away
- Winning a part you own raises its level. Parts change how your wizard's staff looks
- Artifacts in existing saves become parts: no stars is level 1, one or two stars level 2, three stars level 3
- Fixed: Survivor's Grit gave no extra life, and most swaps between zones did nothing until the next run
- Fixed: the chance of rarer spells from talents and cards kept adding up from run to run until the game was reloaded

### New Game Plus
- Every staff part is drawn as a real piece of wood, metal, crystal, bone, cloth or leaf, and looks different on each component. The lobby's Staff Workshop is now a wood carver's hut
- Beating the Game Master is now a choice: take the throne and play on as before, or plant your staff
- Planting it grows a tree in the town square. Each run, build one of five staffs or take a random one from the tree
- Beat Ignis, Volta, Florae and Zephyr in new game plus to unlock their staffs
- Enemies are tougher and grow between runs, up to a limit. A leader who beats you comes back stronger

## v0.01.13

### Air Element Released
- Added Air to the playable element roster
- Air map zone background (cloud wisps, wind streaks)

### Priority Combat System
- All spells now have a `priority` value that determines turn order within a round
- Higher priority resolves before lower — interleaved with enemy actions
- Queue UI: drag-to-reorder, enemy queued cards shown, priority badges (↑/↓) and EAB (enemy actions before) indicators

### New Air Spells
**Primary:** Dynamic Drift (damage scales with |drift|, shifts own priority each cast), Gust Forward (instant: sets +2/−2 priority shift for all spells queued this turn)
**Secondary:** Queue Slash (bonus per total queue |priority|), Slipcut (EAB=0 + Momentum for bonus dmg), Wind Surge (AoE + priority shift for subsequent spells)
**Legendary:** Wind's End (AoE, mirrors Dynamic Drift value), Absolute Zero (AoE, scales with total |priority| this turn)

### New Air Passives
Headwind, Backdraft, Turbulence, Tailwind Carry (pickup choice), Vortex Strike, Pressure Launch, Prevailing Wind (pickup choice)

### 3 New Duo Combos
- **Air + Nature:** Windfall Seed, Gale Bind, Gale Root, Rushing Growth
- **Air + Lightning:** Storm Window, Arc Load, Velocity Arc, Galestrike
- **Air + Fire:** Ember Flurry, Afterburn, Thermal Draft, Bellows (pickup choice)

### Knowledge Tree (replaces Talents)
- Full meta-progression system with General and Elemental card pools
- Phoros budget system — expand your budget by unlocking cards
- Cards: Extra Life, Vitality, Attack Training, Effect Training, Defense Training, Recovery, and elemental-specific cards for all 4 released elements

### Artifact Vault Overhaul
- Revamped card-grid UI with star pips and room progress
- Between-zone artifact swap overlay (Hades-style) after defeating a Gym Leader

### Global Passives System
- Passives are now a global roster (`player.passives`) independent of spellbooks
- Passive Overflow screen: when at cap, choose to replace an existing passive or decline
- `player.passiveSlots` expandable via battle rewards
- Fixed duo passive eligibility bug (was reading per-book instead of global)

### Battle Info Overlay
- New 📋 Stats button during battle opens overlay with Log / Stats / Library tabs

### Other
- `BATTLE_HEAL` → 0; recovery now comes from the `kt_recovery` Knowledge Tree card
- Battle rewards can offer Extra Spell Slot / Extra Passive Slot when near capacity
- Momentum Seed bloom implemented (`windfall_seed`)
- `pickupChoice` passives wired up end-to-end (Prevailing Wind, Tailwind Carry, Bellows)
- Air-element enemies defined

---

## v0.01.12

- Remove deckMode flag + deck icons in lobby

## v0.01.11

- Ruined portal gate + Artifacts/Tailor swap

## v0.01.10

- Lobby castle drawbridge visual overhaul
