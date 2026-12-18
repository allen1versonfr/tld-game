# The Last Doctrine — living development roadmap

**Maintainer:** Ali  
**Updated:** 2026-12-18  
**Source milestone:** v0.10.0 — Made-up world, water crossed by boat, HD map, HQ click (pull request; not yet released).
**Current stable release:** [v0.9.0](https://github.com/allen1versonfr/tld-game/releases/tag/v0.9.0), published 2026-12-18 by the release workflow (installer test and Windows build passed). Physical Windows playtest pending.
**Previous release:** [v0.5.0 — Regional expansion & government](https://github.com/allen1versonfr/tld-game/releases/tag/v0.5.0). Native smoke suite, 1080p and 1440×900 graphical checks, Windows installer cleanup/rollback test, Windows export, release publication, and public update ZIP integrity checks passed. Physical Windows hardware playtest pending.
**Platform:** Native Godot 4.8, Windows x64, single-player against AI. No HTML game.

This is the authoritative backlog for the game. Update its status and the changelog with each meaningful revision. Keep releases small and playable so Ali can steer the next iteration by actually playing. Do not promise a feature or mark it shipped unless tested and present in the release.

## Product direction

A fast, original single-player geopolitical strategy game in a fictional alternate future, using the Washington D.C. metropolitan region as the first playable map. Choose a headquarters and faction, spread connected territory organically, grow an economy, place facilities with drag and drop, manage soldiers and diplomatic relationships, and navigate fictional strategic crises and lore. The genre inspiration is the user's gameplay of Roblox Armageddon; retain broad interaction principles, but create independent mechanics, interface, lore, names, artwork, and code rather than duplicating the existing game.

**Core loop:** select HQ → commit soldiers to broad expansion → earn dollars and recruit → build facilities → contend with rivals or form accords → develop research → respond to story and crises → reach a campaign outcome. A sandbox has no score deadline. All military effects and facility placement are fictional and abstract; the real geography is a generalized backdrop, not a real-world targeting or facility dataset.

## User feedback history / decisions

- The first HTML prototype was rejected: the game must be a real Godot Windows executable.
- The first native claim system felt too tiled and confirmation-heavy. Do not reintroduce per-point claim dialogs or visible ownership tiles.
- Expansion should be a single click followed by natural spreading. v0.4.2 switched from shortest-path strips to broad connected local waves. Ali said this version was closer to the experience he wants. Preserve that feel; tune only after playtesting.
- Keep the HQ mechanic. Since v0.10.0 the default map is an original made-up world (Ali chose it over a bigger real area); the D.C. region stays as the "Classic" map choice.
- Buildings must be drag-and-drop, with clear costs, construction times, requirements and effects.
- The user-facing manpower resource is **soldiers**, and money is **dollars** (USD-style $ notation); preserve internal save compatibility.
- After v0.4.3 Ali reported choppy movement, asked for larger playable scale within the same area, readable gameplay text, and live soldiers/current maximum capacity. Re-reviewed the gameplay recording: ongoing border spread, continuously recruiting troops, visible commitments/recall, strong territorial labels, and a zoomed-in map are the transferable interaction principles. Keep the game original; do not reproduce the reference UI or assets.
- Ali wants a working in-game GitHub updater, not repeated manual patches. The source and releases may be public. Future update installations should not keep a previous local game EXE once the new version is successfully installed, verified and launched. Temporary rollback copies are acceptable during installation; preserve saves and GitHub release history.
- The user provided a ~3-minute gameplay recording: early territorial growth, commitment-driven operations, passive recruitment, construction, diplomacy and active AI were the main lessons. Do not publish or store that user recording in the repo.

- **2026-12-17, after v0.5.0:** Ali said there is too much going on compared with the simple, easy-to-understand game that inspired it. Requests: (1) bigger map scale again but the same real-world area; (2) research must not be an ignored tab: make it yes/no prompts that pop up on screen, tied into the story, each costing what it costs; (3) same idea for alliances, and Ali wants to forge his own alliances; (4) real negotiations in the future; (5) closer to the reference game's simplicity. v0.6.0 is the response. Note: the reference recording is not stored in the repo (by design), so a session can't review it; ask Ali to describe the specific moments he wants matched. Match the *simplicity and feel*, not the other game's exact UI, names or art.
- **2026-12-17, notes on v0.6.0:** "I want a bigger map" (asked: same real area, feels bigger — not more land), "game is too fast paced", "needs more difficulty", and "more detail in the map, it's pretty bad right now". v0.6.1 responds. Ali also shared the reference recording in-session (not stored in the repo): its map fills nearly the whole screen with small floating overlays (thin bottom bar for troops/attack %/money/build icons, small top-right ranking and active attacks with recall, bottom-left news ticker for alliances/truces, a cursor tag saying what a click will do, short numbers like 147k and per-second rates). Ali asked to work on the next phase too: v0.7.0 = full-screen map HUD + negotiation screen.
- **2026-12-18, during v0.7 work:** "decisions have no negative, there's never any reason to reject them, they also come up too often, it's overstimulating." v0.7.0 gives every decision a real cost (daily upkeep, trust loss, slower spreading, lost soldiers, or a rival getting it if you say no) and cuts them to 7, about every 12 days. Ali shared a second, ~15-minute reference recording (not stored in the repo). Lessons: the map starts full of many small named neutral tribes with troop counts (you never spread into truly empty land); clean flat pastel colors with bold outlines; nation names scale with size; buildings are many small icons spread over your land; a top "world control" goal bar; a hover card with "Click: attack with X"; red "X is attacking you!" toasts; small Accept/Decline alliance cards. A full match takes about 15 minutes. The late game in that recording relies on mass-destruction weapons; we will not copy that (see the 0.9 constraints).
- **2026-12-18, after v0.8.0:** Ali sent screenshots of the reference game's HUD and shop: "I need a UI like this", "I want these and all the buildings and weapons in the last 2 screenshots." v0.9.0 copies the *layout and roles* (bottom bar, slots with hotkey/count/price, shop cards, world-control bar, rank pill, hover "right-click for more actions") with our own names, icons and colors. The reference's nuke/mushroom-cloud slots are replaced by conventional and fictional sci-fi items (Satellite Beam, Kinetic Strike); keep mass-destruction weapons out. All strike mechanics stay abstract (a circle, % soldiers lost, border bite), with no real weapon specs or real targets.
- **2026-12-18, notes on v0.7.0:** "when you hover on things sometimes text overlaps", "game looks like it's in 480p", "make the map bigger" (asked: **more real land**, not finer), "I want to be able to zoom out more", "make the UI look more pleasing", and move on to the next phase. v0.8.0 responds: Frederick–Fredericksburg–Baltimore–Annapolis region, deeper zoom both ways, smooth contour borders, new theme and font, hover card reserves space, and neutral local groups (the next-phase item).
- **2026-12-18, after v0.9.0:** "make water a real obstacle", "we have outgrown this map, make your own", "make the map look like the videos", "that 480p feeling is still there, I'd like it HD", and "for the HQ, just click it, see the price and a yes or no prompt". Ali chose a **made-up world** (over a bigger real area or the real Earth) and **boats needed** (over water only slowing you). v0.10.0 responds. Keep the world original (no real country shapes or names).
- After v0.4.4 Ali requested more distinct colors, believable faction names (a mix of regional governments and invented countries), a wider AND finer map, sound effects, meaningful HQ and improvements throughout the opening loop. v0.5.0 is the response; expect further iteration from actual gameplay.

## Milestones and acceptance checks

| Milestone | Status | Scope / release gate |
|---|---|---|
| 0.1 proof of concept | Superseded | HTML experiment retained only as history; not the product. |
| 0.2 native foundation | Released | Native Godot executable, abstract faction simulation, original story and D.C. backdrop. |
| 0.3 map interactions | Released | Invisible ownership points, continuous borders, single-click automatic growth, drag/drop facilities, update menu. |
| 0.4.0 fronts & economy | Released | Soldier commitments, multiple independently recallable operations, regeneration/capacity, AI fronts and offers, stabilization, map-first controls. |
| 0.4.1 updater reliability | Released | Compressed update package, progress/speed/ETA, stall retry, verified download and Windows handoff/backup. Windows installer test passed. |
| 0.4.2 broad spreading & map | Released | 96×60 ownership resolution, broad local waves that spend commitment rather than stopping at exact target, same map extent, scale bar and place labels; legacy-grid save migration. User says closer to intended gameplay. |
| 0.4.3 buildings & clarity | Released | All six building cards state price/time/effect; building guide, valid/invalid placement reason, visible completion, soldiers/dollars naming, garrison adjacency benefit, explicit research and operation rejection feedback. Godot smoke suite and Windows release workflow passed. |
| 0.4.4 motion & scale | Released | 144×90 (12,960 points), unchanged geographic extent; 75 ms spreading updates, GPU interpolated ownership textures, incremental frontier/settlement caches, smooth zoom/pan, 8× max zoom and closer HQ focus; larger outlined map labels, prominent total soldiers / capacity bar, available vs deployed breakdown, fractional-day recruitment, and save migration from 96×60 and 64×40. Windows CI and local graphical checks passed; actual Windows playtest remains pending. |
| 0.5.0 regional expansion & government | Released | Wider metro extent and 44,352 points, eight fictional powers with stronger color contrast, upgradeable HQ economy/recruitment, faster opening, continuously credited money, original SFX and updater backup cleanup. |
| 0.6 simplify, decisions & alliances | In source (PR) — awaiting Ali's playtest | Two resources only (dollars, soldiers); three buildings; research replaced by 11 pop-up yes/no story decisions with dollar prices; player-founded named alliances with accept/refuse reasons; payments to sweeten offers; negotiated ceasefires; AI alliances that join allies' wars; 78,848-point map over the same area; alliance victory. |
| 0.6.1 bigger/slower/harder/detail | In source (PR) | 127,232 points same area, 6 s days, slower spreading, harder AI and Brutal difficulty, detailed procedural map with towns, parks, lakes, creeks, highways and more labels, see-through territory. |
| 0.6.x tuning | Ongoing — Ali's playtest | Ali plays the first ten minutes on Standard. Check: is it simple enough now? Are decisions well timed and priced? Do AI alliances gang up too early (headless runs show 2+ AI alliances and several wars by day 10, and a passive player can be wiped out)? Is the finer map fast and readable on his PC? Opening truce length and AI aggression are the first tuning knobs. |
| 0.7.0 full-screen map & negotiations | In source (PR) | Full-screen map with floating HUD, goal bar, nation hover card, under-attack alert, short numbers; negotiation screen (alliance / ceasefire / join my war, payments, live accept/refuse, AI counter-price); AI tribute and peace-price demands; 7 story decisions with real trade-offs; bolder map look. |
| 0.8.0 wider region & local groups | Released | Frederick–Fredericksburg–Baltimore–Annapolis (~125×130 km, 194,400 points), 0.6×–24× zoom, 100 neutral local groups with defenders, smooth contour borders, new UI theme/font, maximized window, non-overlapping hover card. |
| 0.9.0 bottom bar, buildings & shop | In source (PR) | Screenshot-style bottom bar (player, soldiers, attack %, dollars, 9 building slots with hotkeys/counts/prices, shop button), map-control race and rank pill, 6 new buildings, 8-item shop (jammer, salvo, reinforcements, artillery, air strike, naval group, satellite beam, kinetic strike) with interception, bunkers and AI use; right-click to negotiate. |
| 0.10.0 made-up world & boats | In source (PR) | Original 5-continent world (832×520 points, ~140k land), sea blocks spreading, Ports + boat landings for player and AI, smooth float height map coastline and MSAA, HQ click Yes/No upgrade, Classic D.C. map kept as a choice, world saves. |
| 0.8.x feel & tuning | Next | From the second reference recording (neutral groups done in 0.8.0): scatter building icons across owned land; cleaner flatter map palette; small Accept/Decline offer cards; a ~15-20 minute match target. Later negotiation terms: territory swaps, ceasefire length, leaving an alliance. |
| 0.7.x economy | Planned | Construction overview/queue, net income and recruitment breakdown, more decisions with branching story outcomes. Avoid extra resource types unless playtesting shows a need. |
| 0.8 map & campaigns | Planned | More polished generalized geographical terrain and readability at all zooms; multiple original missions, faction personalities, meaningful optional story decisions, varied starting situations and victory outcomes. Keep D.C. region until Ali approves expansion. |
| 0.9 strategic crisis depth | Planned | Original fictional faction-level deterrence, economic pressure, protection and de-escalation, escalating consequences and alternate endings. Keep mechanics abstract, without real weapon specification, target coordinates, sensitive sites or attack-planning detail. |
| 1.0 vertical slice | Gate, not a date | Stable reproducible Windows executable; onboarding, satisfying first five minutes and complete solo match, coherent original lore, resilient saves/updater, performance on Ali's Windows PC, no major regressions. |
| Beyond 1.0 | Conditional | Only after the regional vertical slice is fun and stable: support larger regions, profile high-resolution ownership and rendering, design scalable data formats, explore continental/world maps in stages. Multiplayer not currently required. |

## Next-session checklist (in priority order)

1. Read the current version and CHANGELOG, inspect recent commits and Issues if available, then ask Ali for the latest playtest complaints if none are provided. Never restart the prototype wholesale.
2. If the v0.6.0 pull request is still open, ask Ali whether to merge it (merging to main publishes the release). Then have Ali play v0.6.0: is it simple enough, are the decision pop-ups understandable and fairly priced, can he found an alliance and see why nations accept or refuse, does the AI pressure feel fair?
3. Have Ali play v0.5.0 on a new campaign if v0.6.0 is not yet released. Check if border/camera motion is smooth on his Windows PC, the closer camera view feels large enough, faction labels and soldiers/capacity are readable, and settlement/recruitment/balance match his desired pacing. Confirm the updater works on his actual Windows PC.
3. Verify v0.5.0 updater cleanup in Windows CI and the next physical Windows update. v0.4.4 uses the legacy installer, which may leave one old EXE during this one-time transition.
4. Tune 0.5 against an observable early-game session: can a new player found HQ, expand twice, construct meaningful buildings, and understand available/committed soldiers and money without a tutorial wall? Compare timing and AI pressure; keep the expanded metro map.
5. Refine the Economy & HQ panel and add a compact construction list when user feedback supports it. Keep the bottom palette and map as the primary interaction.
6. Address AI and pacing before adding new strategic systems; maintain deterministic saves and headless tests.
7. Update this roadmap and the changelog for every release and note any changed priorities from Ali.

## Performance baseline

v0.6.0 (78,848 points), same synthetic 6-front benchmark as `docs/bench_wave.gd` in this environment: median 8.39 ms / p95 9.85 ms per pulse with 12,969 points changed, vs v0.5.0 (44,352 points) 5.74 ms / 7.56 ms with 7,627 changed. About the same cost per unit of land; most of it is `wave_candidates`. Watch 4× speed on Ali's PC.

The separate v0.5.0 test with eight active powers, continuous income/recruitment, and 44,352 points measured median 2.35 ms and p95 2.59 ms for 50 CPU-side pulses (3,873 claimed points); not a controlled comparison or GPU FPS. The synthetic 50-pulse CPU benchmark measured median update time of 40.62 ms in v0.4.3 and 1.44 ms in v0.4.4, with comparable changed point counts and a higher grid resolution. It does not measure FPS on Ali’s PC. [Benchmark and reproducibility instructions](docs/PERFORMANCE.md).

## Verification / release gates

- Run `godot --headless --editor --path godot --import` and `godot --headless --path godot --script res://tests/smoke.gd`; require zero script errors/failures.
- Verify the native scene path; test older map densities, HQ preservation, broad spread, simultaneous operations, recall, AI turns, building effects, capacity/recruitment and incremental frontier correctness. Run the optional graphical test on a real display: `godot --path godot --script res://tests/visual_check.gd`; inspect the generated screenshots.
- Use the established GitHub Actions Windows installer test and Ubuntu Godot export workflow. Each stable release must include `The_Last_Doctrine.exe`, `The_Last_Doctrine_Windows.zip`, and `tld-update.json` with exact sizes and SHA-256 values. The workflow checks public release URLs.
- Bump all three version locations together (`godot/project.godot`, `godot/export_presets.cfg`, `godot/updater.gd`) before releasing; update UI version label, roadmap, changelog. Never overwrite an already published stable version.
- Keep older save filenames and schema compatibility; explicitly migrate new formats. Do not change public GitHub updater URLs or signing/verification expectations casually.
- Native headless tests and Windows CI do not replace visual/user testing. Disclose remaining limitations in release notes.
- No speculative microtransactions, online dependencies, or world-map scope creep until the solo prototype is satisfying. All art, text and faction designs must be original or properly licensed.

## Open questions to validate with Ali

- Which parts of the reference game should v0.6.x match more closely (specific moments/screens from the recording, described in words)?
- Is the new broad spreading fast/continuous enough without feeling like visible tiling?
- Are dollars and soldier recruitment rates easy to understand in the first minute?
- Which buildings feel essential, irrelevant or too expensive?
- Should the opening truce be longer/shorter, and do AI factions contest enough?
- At what point should the regional map get a more detailed terrain backdrop or larger bounds?
- Does the updater show progress, install, restart and preserve saves on the physical Windows machine?

## Documents

- [README](README.md): entry point and latest release.
- [Godot guide](godot/README.md): controls, build instructions, save compatibility, geography.
- [Changelog](CHANGELOG.md): shipped changes by version.
- [AGENTS.md](AGENTS.md) and [CLAUDE.md](CLAUDE.md): implementation handoff and workflow.
