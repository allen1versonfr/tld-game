# The Last Doctrine — living development roadmap

**Maintainer:** Ali  
**Updated:** 2026-12-17  
**Current stable release and source milestone:** [v0.5.0 — Regional expansion & government](https://github.com/allen1versonfr/tld-game/releases/tag/v0.5.0). Native smoke suite, 1080p and 1440×900 graphical checks, Windows installer cleanup/rollback test, Windows export, release publication, and public update ZIP integrity checks passed. Physical Windows hardware playtest pending.
**Platform:** Native Godot 4.8, Windows x64, single-player against AI. No HTML game.

This is the authoritative backlog for the game. Update its status and the changelog with each meaningful revision. Keep releases small and playable so Ali can steer the next iteration by actually playing. Do not promise a feature or mark it shipped unless tested and present in the release.

## Product direction

A fast, original single-player geopolitical strategy game in a fictional alternate future, using the Washington D.C. metropolitan region as the first playable map. Choose a headquarters and faction, spread connected territory organically, grow an economy, place facilities with drag and drop, manage soldiers and diplomatic relationships, and navigate fictional strategic crises and lore. The genre inspiration is the user's gameplay of Roblox Armageddon; retain broad interaction principles, but create independent mechanics, interface, lore, names, artwork, and code rather than duplicating the existing game.

**Core loop:** select HQ → commit soldiers to broad expansion → earn dollars and recruit → build facilities → contend with rivals or form accords → develop research → respond to story and crises → reach a campaign outcome. A sandbox has no score deadline. All military effects and facility placement are fictional and abstract; the real geography is a generalized backdrop, not a real-world targeting or facility dataset.

## User feedback history / decisions

- The first HTML prototype was rejected: the game must be a real Godot Windows executable.
- The first native claim system felt too tiled and confirmation-heavy. Do not reintroduce per-point claim dialogs or visible ownership tiles.
- Expansion should be a single click followed by natural spreading. v0.4.2 switched from shortest-path strips to broad connected local waves. Ali said this version was closer to the experience he wants. Preserve that feel; tune only after playtesting.
- Keep the HQ mechanic. Keep the D.C. region, now widened with Ali’s approval to cover a broader Northern Virginia and Maryland area with finer playable resolution; do not jump to worldwide scope.
- Buildings must be drag-and-drop, with clear costs, construction times, requirements and effects.
- The user-facing manpower resource is **soldiers**, and money is **dollars** (USD-style $ notation); preserve internal save compatibility.
- After v0.4.3 Ali reported choppy movement, asked for larger playable scale within the same area, readable gameplay text, and live soldiers/current maximum capacity. Re-reviewed the gameplay recording: ongoing border spread, continuously recruiting troops, visible commitments/recall, strong territorial labels, and a zoomed-in map are the transferable interaction principles. Keep the game original; do not reproduce the reference UI or assets.
- Ali wants a working in-game GitHub updater, not repeated manual patches. The source and releases may be public. Future update installations should not keep a previous local game EXE once the new version is successfully installed, verified and launched. Temporary rollback copies are acceptable during installation; preserve saves and GitHub release history.
- The user provided a ~3-minute gameplay recording: early territorial growth, commitment-driven operations, passive recruitment, construction, diplomacy and active AI were the main lessons. Do not publish or store that user recording in the repo.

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
| 0.5.x early-game tuning | Next — highest product priority | Ali plays first five minutes in Standard difficulty. Assess starting money, recruit rate, amount/duration of growth, building payback, AI pressure, clarity and sound. Keep default growth broad. |
| 0.6 economy & development | Planned | Improve meaningful choices: facility upgrades/limits if warranted, differentiated economic and research development, construction overview/queue, net income and recruitment breakdown. Avoid extra resource types unless playtesting demonstrates need. |
| 0.7 AI & diplomacy | Planned | More differentiated fictional factions, understandable proposals and responses, strategic priorities, alliances and ceasefires, difficulty tuning, anti-stalemate and negotiated outcomes. AI obeys the same game rules; no hidden instantaneous claims. |
| 0.8 map & campaigns | Planned | More polished generalized geographical terrain and readability at all zooms; multiple original missions, faction personalities, meaningful optional story decisions, varied starting situations and victory outcomes. Keep D.C. region until Ali approves expansion. |
| 0.9 strategic crisis depth | Planned | Original fictional faction-level deterrence, economic pressure, protection and de-escalation, escalating consequences and alternate endings. Keep mechanics abstract, without real weapon specification, target coordinates, sensitive sites or attack-planning detail. |
| 1.0 vertical slice | Gate, not a date | Stable reproducible Windows executable; onboarding, satisfying first five minutes and complete solo match, coherent original lore, resilient saves/updater, performance on Ali's Windows PC, no major regressions. |
| Beyond 1.0 | Conditional | Only after the regional vertical slice is fun and stable: support larger regions, profile high-resolution ownership and rendering, design scalable data formats, explore continental/world maps in stages. Multiplayer not currently required. |

## Next-session checklist (in priority order)

1. Read the current version and CHANGELOG, inspect recent commits and Issues if available, then ask Ali for the latest playtest complaints if none are provided. Never restart the prototype wholesale.
2. Have Ali play v0.5.0 on a new campaign. Check if border/camera motion is smooth on his Windows PC, the closer camera view feels large enough, faction labels and soldiers/capacity are readable, and settlement/recruitment/balance match his desired pacing. Confirm the updater works on his actual Windows PC.
3. Verify v0.5.0 updater cleanup in Windows CI and the next physical Windows update. v0.4.4 uses the legacy installer, which may leave one old EXE during this one-time transition.
4. Tune 0.5 against an observable early-game session: can a new player found HQ, expand twice, construct meaningful buildings, and understand available/committed soldiers and money without a tutorial wall? Compare timing and AI pressure; keep the expanded metro map.
5. Refine the Economy & HQ panel and add a compact construction list when user feedback supports it. Keep the bottom palette and map as the primary interaction.
6. Address AI and pacing before adding new strategic systems; maintain deterministic saves and headless tests.
7. Update this roadmap and the changelog for every release and note any changed priorities from Ali.

## Performance baseline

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
