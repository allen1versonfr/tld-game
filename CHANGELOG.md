## Unreleased — robot playtester and fixes from its results

- **Robot playtester** (`godot/tests/bot_playtest.gd`): plays a whole game headless the same way the real game advances time, in four styles (Turtle, Builder, Warlord, Diplomat), and writes a JSON report: outcome, land over time, HQ loss, attacks, boats, freezes, refused orders. Used for an overnight run of 160+ games per batch.
- **Alliance win needs you to lead it:** "The new accord" now also requires you to be the alliance's biggest member. Before, you could win while owning almost nothing.
- **No more freeze each game day:** rival nations take their daily turns in separate frames instead of all at once, and each turn is about 4× faster for a big nation (it samples building spots instead of scanning all its land).
- **Signal Jammer cooldown:** a nation can't be jammed again for 6 days after a jam ends (rivals were jamming each other and you non-stop).
- Smoke tests free each test world after use (peak memory about 13 GB → 6 GB).
- **Home guard** (Ali approved the robot report's ideas): when a rival attacks you, a quarter of your soldiers at home fight that attack right away and again each day. Defenders get a 1.2× edge, so a big army at home now protects your land. Only you get this; rivals don't.
- **Losing your HQ hurts less:** it moves for free to open settled ground near the middle of the land you have left, one level lower. Applies to everyone.
- **Safe start on Relaxed:** rivals can't attack, strike or land boats on you before day 31. A warning comes 3 days before it ends; the top-left banner shows "SAFE START · N days left". You can still attack them from day 8.
- **Counter-attack button:** when you're attacked, a red "⚔ Counter-attack" button shows under the alert for 12 seconds. One click sends your current attack size into the attacker's land, near where they're coming from.

## v0.10.0 — A new made-up world, water you must cross by boat, HD map

- **A brand-new original world** (Ali: "we have outgrown this map, make your own"). Five continents (Aurelia, Veyland, Morrowmark, Solenne, Thalor), islands and named seas, all made up. 832×520 points, about 140,000 of them land. Clean flat atlas look with hill shading, deep and shallow sea, and a crisp dark coastline, like the reference videos' look but with our own art. Rivals have new world names (Veyl Dominion, Sunward Compact, Iron Tide Union, Halcyon Republic, Ashen Crown, Morrow League, Free Isles Accord) and start spread across the continents. About 90 neutral local groups.
- **Water is a real obstacle.** Borders can't spread across sea. Build a **Port** on your coast (renamed from River Port; +$12/day) and click a coast on another landmass to send soldiers by boat. Boats reach about 150 points from a Port; you can't land right on a headquarters. Landing costs extra soldiers to take the beach. Hovering water or an unreachable coast tells you why and what to build. Rivals build Ports and land by boat too, mostly once their own continent fills up.
- **Click to build, click twice to fire** (Ali). Buildings no longer drag: click a building in the bottom bar (or press 1–9), then click your land; a ghost icon follows the cursor and says if the spot works. Weapons take two clicks: the first click locks the target and shows the strike circle, the price, the target, what it does and the chance it is shot down; click inside the circle again to fire. Esc clears the target, a second Esc stops aiming.
- **Sharper map everywhere** (Ali: "I meant the whole game feels 480p, not just the map"). Borders are drawn with 4× sub-pixel smoothing, so nation and group borders are smooth lines instead of fuzzy stair-steps. The ground gets faint atlas-style height lines that stay one pixel sharp at any zoom, instead of a blurry smear. Buildings on the map show the same drawn icons as the bottom bar in small rounded badges (they were letters in boxes).
- **HD look** (Ali: "that weird low quality 480p feeling is still there"). The coastline comes from a smooth high-precision height map, so it stays sharp at every zoom instead of turning into steps; 2D anti-aliasing (MSAA 2×) smooths lines and borders.
- **Click your HQ to upgrade it.** A small box shows the price and what you get, with **Yes / No** (Ali: no more digging through a menu).
- **Classic map still there:** the new-game screen lets you pick "New world" (default) or "Classic · Washington, D.C. region".
- Weapon ranges and circles scale to the bigger world.
- Saves: v0.9 and older saves load on the classic map as before. New save file `tld_save_v0100.json` remembers which map you were on; older files are kept.

## v0.9.0 — New bottom bar, 9 buildings and a shop

- **New screen layout** (Ali: "I need a UI like this", with screenshots). One bottom bar across the screen: your color, name and % of the map; **SOLDIERS** as a big green "4.4K / 12K" with a bar (a gold tick shows how many the next attack sends) and "+181/s"; **ATTACK** 10/25/35/50/75% buttons with "Sends 1.5K · Defense 2.8K"; **DOLLARS** as a big gold number with income per second; **9 building slots** with a hotkey number, how many you own (×2), a drawn icon and the price; and a green **SHOP** button. Top left: truce countdown, a **MAP CONTROL** bar with a gold GOAL 50% line, "You x%" and the leader with a crown, speed buttons and a ☰ Menu (save, load, new game, alliances, economy, building guide, log, feedback, updates). Top right: a **rank pill** "#3 • 4.2%" that opens the full nations list; your attacks and offers show under it only when there are any. Uppercase short numbers (16.7K, 147K, 1.2M).
- **6 new buildings** (9 in total): River Port (+$12/day, must be by a big river or the bay), Bunker (cuts soldiers lost to strikes by 15% each, up to 60%), Rocket Battery (unlocks Artillery and Rocket Salvo), Air Defense (40% chance each to shoot down air, sea and space strikes within 9 km), Airfield (unlocks Air Strike, 45 km reach) and Naval Yard (on water; unlocks Naval Group).
- **Shop with 8 items** (our own names and icons): Signal Jammer $350 (a rival can't attack for 4 days and its buildings nearby stop working), Rocket Salvo $600, Reinforcements $800 (+25% of your soldier cap at once), Artillery $1,000, Air Strike $2,000, Naval Group $3,500 (only near water), Satellite Beam $9,000 and Kinetic Strike $15,000 (fictional, destroy buildings). Strikes cost the target soldiers and take a bite of its border land next to yours; they start a war and can't be used during the opening truce or on allies. Prices rise 10% each time you buy the same item (25% for Reinforcements). Pick an item, then click a rival's land; the cursor shows the strike circle, the price and the chance it gets shot down. The reference game's nuclear-style weapons are deliberately left out.
- **Rivals use the shop and the new buildings too**, and strikes on you show a red alert. Strike hits and shoot-downs flash on the map.
- **Right-click a nation's land to talk to it** (opens negotiations). Hover cards say so.
- **Keys:** 1–9 pick buildings, B opens the shop, Esc cancels aiming (or recalls all attacks), Space pauses, comma = 1× and period = 2×/4×.
- Saves: v0.8 and older saves load (no shop history, no new buildings yet). New save file `tld_save_v090.json`; older files are kept.

## v0.8.0 — Wider region, local groups, sharper look

- **Much bigger map, more real land.** The map now runs from Frederick to Fredericksburg and from Warrenton to Baltimore and Annapolis (about 125 × 130 km, ~4× the area of v0.7). 432×450 = 194,400 ownership points. New towns, rivers (Monocacy, Patapsco, Severn, South, lower Patuxent, Rappahannock, Mattawoman, Quantico Creek, Cedar Run), lakes, parks and roads (I-70, I-97, I-695, BW Parkway, US-15, US-301, MD-4 and more). All generalized and approximate.
- **Zoom out further** (to 0.6×, beyond the whole map) and zoom in further (24×). The game starts closer on your HQ.
- **Neutral land is now 100 small local groups** (fictional names like "Ashford Militia" or "Cedargate League") with their own defenders. Taking their land costs extra soldiers per point and weakens them; they slowly rebuild. Their names, defender counts and soft gray borders show on the map, and hovering shows a card. When you take a group's last land it joins your nation.
- **Sharper map:** territory borders are drawn as smooth, rounded curves instead of pixel steps; calmer ground texture; clearer borders.
- **Nicer UI:** crisp system font (Segoe UI on Windows), rounded panels with soft shadows, cleaner buttons, tooltips and scrollbars. The window opens maximized.
- **Hover text no longer overlaps:** the hover card is placed first and map labels move out of its way; attack markers keep their space too.
- Borders spread a bit faster per pulse to suit the bigger map; the campaign limit is day 160 (was 120).
- Saves: v0.5-v0.7 saves are placed onto the wider map without moving buildings or HQs. New save file `tld_save_v080.json`; older files are kept.

## v0.7.0 — Full-screen map, negotiations, decisions with real trade-offs

- **The map fills the whole window.** Everything else floats on top in small boxes: a clock/menu box (top left) with a **goal bar** showing how close you are to holding 50% of the map and who leads; a nations ranking with your active attacks and Recall buttons (top right); a 5-line news feed (bottom left); a thin bottom bar with soldiers, attack %, dollars and building icons. Territory/Alliances/Economy/Log open as a drawer on the right only when you ask for them.
- **Short numbers** everywhere (950 · 9.5k · 147k · 1.2M) and per-second rates for soldiers and dollars.
- **Hover a nation** to see a card: name, at war/neutral/ally, soldiers, land %, and "Click: attack <name> with 1.4k". Empty land says "Expand with 1.4k".
- **"X is attacking you!"** alert when a rival opens an attack on you.
- **Negotiation screen.** Pick what you want (alliance, ceasefire, or "join my war" against a nation you choose), pick what you offer ($0–$1,000), and see live whether they would accept and why. If they refuse, they name their price ("Accept their price · $340"), or say no price will change their mind.
- **AI demands.** A much stronger rival can demand tribute (Standard and harder) or offer peace for a payment while at war. Pay, refuse or negotiate. Refusing tribute means war. At most one demand per nation every 20 days.
- **Story decisions now have real downsides** and come less often (Ali: "there's never any reason to reject them, they come up too often"). 7 decisions instead of 11, roughly every 12 days from day 8. Examples: supply depots spread faster but cost $6/day; factories give +$8/day but −8 trust; forts make your land harder to take but slow your spreading; the officer academy costs 10% of your soldiers; saying NO to the archive or academy hands it to your strongest rival. "Ask me later" now waits 5 days.
- **Bolder map look:** stronger territory colors, thicker borders, calmer street pattern, and nation names that get bigger as the nation grows.
- Saves: v0.6.x saves load; their decision progress is mapped onto the new, shorter list. New save file `tld_save_v070.json`; older files are kept.

## v0.6.1 — Bigger, slower, harder, more detailed map

- **Bigger map, same real area:** 448×284 = 127,232 ownership points (1.61× v0.6.0) over the same D.C./Northern Virginia/Maryland extent.
- **Slower pace:** a game day lasts 6 seconds at 1× (was 4), and borders spread fewer points per second on a finer map. In headless test games the empty land now lasts to about day 20 (~2 minutes at 1×) instead of ~40 seconds.
- **Harder:** rivals earn more (Standard ×1.05, Challenging ×1.25), start with more soldiers, commit more soldiers per attack, reach further, and hunt neighbors much weaker than themselves from day 20 on Standard (14 Challenging, 10 Brutal, never on Relaxed). New **Brutal** difficulty (×1.5 income, earliest hunting). Diplomacy is stricter on harder difficulties, shown as a reason in the Alliances tab.
- **Much more map detail:** procedural forests, meadows and fields; 42 built-up town areas that show street blocks when zoomed in; 18 parks and forests; 5 lakes and reservoirs; 9 more rivers and creeks; the Potomac widens into its estuary south of Alexandria; 15 highways (Beltway, I-95, I-395, I-66, I-270, Dulles Toll Road, US-50 and others, labeled when zoomed in); 20 more town names and D.C./Alexandria/Arlington neighborhoods at close zoom. All generalized and approximate.
- **See-through territory:** faction colors now tint the land instead of covering it, with bright borders.
- Saves: v0.6.0 (352×224) saves migrate to the finer grid without moving buildings, HQs or alliances. New save file `tld_save_v061.json`; older files are kept.

## v0.6.0 — Simpler game, story decisions and alliances

- **Less going on.** Only two resources on screen: dollars and soldiers. Influence, research points, the escalation meter, the strategic doctrine system and the Research/Doctrine/Campaign/Archive tabs are gone. Sidebar tabs are now Territory, Alliances, Economy (plus Log). Declaring war is free.
- **Three buildings:** Industry, Barracks (was Civic hub) and Fort (was Garrison). Laboratory, Shield network and Deterrence bureau are retired; existing ones in old saves stay on the map but can't be built.
- **Research is now story decisions.** Eleven yes/no prompts pop up in the map's top-right corner between day 3 and day 70, each with a dollar price and a clear effect (faster spreading, +$8/day, +25% recruiting, +20% soldier capacity, stronger borders, cheaper attacks, trust with every government). The old charter/archive/accord story beats are now decisions too. "Ask me later" brings an unaffordable choice back in 3 days. The game doesn't pause. AI governments get the same choices and prices.
- **Make your own alliances.** Found a named alliance for $100 and invite nations, or propose one directly. The Alliances tab shows before you click whether a nation would accept and why. Allies can't attack each other and each one adds $5/day. Leaving an alliance keeps the remaining members together.
- **First negotiations.** Add $100 or $250 to an alliance or ceasefire offer to sweeten it; send aid ($60) to build trust; propose ceasefires with the same accept/refuse preview. AI governments invite you, ask you for ceasefires, form their own alliances and join wars their allies are fighting.
- **Bigger map, same real area.** 352×224 = 78,848 ownership points (1.78× v0.5.0) over the same D.C./Northern Virginia/Maryland extent. Per-point costs, capacity, income and AI behavior were rescaled so pacing per square kilometer is similar. Closer camera on your HQ and up to 16× zoom.
- **Win conditions:** hold half the map, or lead an alliance of 4+ nations that together holds half the map (from day 35); otherwise the best score on day 120. The "mutual collapse" ending is parked until a future crisis milestone.
- Saves: v0.5.0 (264×168) saves migrate to the finer grid without moving buildings or HQs; older grids still migrate; old pairwise accords become alliances. New save file `tld_save_v060.json`; older files are kept.

## v0.5.0 — Regional expansion & government

- Map covers a wider Washington metro extent (~80.5 × 51 km), 264×168 (44,352) invisible ownership points, new town labels, expanded river context, closer HQ focus and up to 12× zoom.
- Eight fictional regional powers (seven AI opponents), independently distinguishable faction colors and more plausible government names; a new campaign is recommended for the full roster.
- HQ provides +$12/day, +1,000 soldier capacity and +220 soldiers/day per level. Upgrade to level 3; losing the HQ suspends benefits, and a new one can be established on settled open land.
- Faster early-game spread, lower neutral expansion cost, continuous income and recruiting, higher starting funds/soldiers, stronger building benefits, shorter opening truce, and more proactive AI.
- Economy & HQ panel with live daily income, recruitment and upgrade details. Scrollable faction list; original synthesized action/alert/completion cues with persistent SFX toggle.
- Geographic migration of legacy 64×40, 96×60 and 144×90 saves; original six-power rosters remain intact in older campaigns.
- Updated Windows installer removes its own temporary old EXE after successful verification and launch, retains rollback on failure, and preserves unrelated files. The older installer may leave a one-time backup when upgrading from v0.4.4.

## v0.4.4 — Smooth movement, larger map scale and soldier capacity

- 144×90 invisible territorial resolution (12,960 points, 2.25× v0.4.3), same Washington metro geographic boundaries, more closer-zoom place labels.
- 75 ms territorial pulses, incremental frontier/terrain/facility caches, GPU ownership transitions and crisp antialiased borders. Smooth camera pan/zoom, 8× maximum zoom and automatic HQ focus.
- Prominent total SOLDIERS current / max counter and capacity bar, separate available and deployed amounts, incremental recruitment and live capacity growth from settled territory and facilities.
- Larger outlined labels, prioritization and collision-aware placement, compact dispatch with full event log, brighter text and more map height.
- Rebalanced per-point costs and HQ seed size for finer resolution; migrate 64×40 and 96×60 saves to the new grid while retaining prior save files.
- Added coverage for soldier capacity, recruitment, cache invariants, camera interpolation, terrain transitions, old grid saves, and optional graphical checks.

## v0.4.3 — Construction clarity and terminology

- Dollars ($) and soldiers replace funds and reserve terminology in the interface, with existing save keys preserved.
- Every construction card shows price, time and benefit; add a detailed building guide, live placement validity and exact rejection reasons.
- Show construction progress and completion feedback; the command tool returns after placement.
- Building data and effects agree. Garrison supports adjacent owned points; Civic Administration level 2 reduces neutral soldier cost.
- Maintained project roadmap, development handoff, and Claude Code instructions in the repository.

## v0.4.2 — Broad territorial waves and higher-resolution map

- Expansion and conflict consume reserves in compact local frontier bands instead of shortest-path strips; a click biases direction, and a wave continues until its reserves or local frontier run out.
- 96×60 ownership resolution (5,760 invisible points), corrected geographic aspect ratio, closer-zoom place names and reference scale bar. The existing D.C. metro extent and HQ mechanic are retained.
- Migrates original 64×40 saves, preserving faction ownership, facilities, HQs and eligible operations. Saves use a separate local filename to preserve the older original.
- Release pipeline checks the public manifest and compressed package download endpoints.

## v0.4.1 — Reliable update delivery

- New compact ZIP update package with a versioned SHA-256 manifest and legacy full-executable fallback.
- Live downloaded bytes, progress, transfer rate, estimated time, retry, cancel, and stalled-transfer recovery.
- Windows installer stages the verified file before closing the game, waits for process exit, retries locked files, and replaces with a backup.
- Update log, recovery links, and a Windows CI test for real process locking and backup replacement.

## v0.4.0 — Fronts and reserves

- Real-time territory expansion and conflict use independently committed troop pools, with recall and reinforcement.
- AI uses the same front system; proposed player accords require an answer.
- Captured ground stabilizes before construction. Passive recruitment, capacity and escalating facility costs make development meaningful.
- Map-first command interface, bottom drag-and-drop construction palette, commitment controls and live operations sidebar.
- Opening truce, longer campaign pacing, nonblocking archive dispatches, and save migration from v0.3.
- Automated tests for new mechanics, legacy saves and native scene controls.

# Changes

## v0.1.0 — First playable
Initial original offline strategy playtest. The player leads one fictional nation against five algorithmic opponents. Includes an abstract deterrence program and strategic alert levels. All campaign systems are testable in one sitting; visual assets, AI and lore are early-stage and deliberately provisional.

## v0.2.0 — Native Capital Region playtest
Rebuilt natively in Godot/GDScript. Real generalized Washington metro region, actual DC boundary, 160 invented sectors, free HQ founding, direct map tools, queued visible construction facilities, independent AI opponents, a strategic crisis/defense system, campaign, sandbox and local saves. Native Windows export and automated Godot smoke tests.

## v0.3.0 — Continuous expansion and placement
- Invisible 2,560-point ownership simulation with smoothed faction fills and frontier-only contours.
- Destination-based automatic connected expansion, retargeting and cancel control.
- Drag-and-drop construction with validity preview, precise placement and queued builds.
- GitHub Releases update checker, digest-verified Windows download, backup and installer.
- Reworked land-area economy and AI growth; separate save format.
