# The Last Doctrine — contributor handoff

## Start here

1. Read [ROADMAP.md](ROADMAP.md) for current product direction, prior user feedback, priorities, and acceptance gates. Check [CHANGELOG.md](CHANGELOG.md) and the latest GitHub stable release; the main branch may contain a pending release.
2. Read [godot/README.md](godot/README.md) and inspect the native Godot source. Ali wants frequent **playable native Windows builds** and short feedback iterations, not another HTML prototype.
3. Continue the next prioritized milestone or Ali's newest explicit feedback. Make small tested changes; do not wipe the repository, replace the engine, change the map extent blindly, or redesign the accepted broad-spreading/HQ mechanics without a reason.

## Architecture

- `godot/main.gd`: native scene UI, commands, construction, campaign panels, save/load.
- `godot/simulation.gd`: authoritative deterministic game state; fictional factions, soldier pool and fronts, dollars, facilities, story decisions (replace research), alliances and negotiation terms, AI, save schema/migrations.
- `godot/world_fiction.gd` (default map since v0.10.0): an original procedurally generated world (FastNoiseLite seed 19, 832×520 points, 5 continents, islands, named seas). Water cells have no land neighbors, so borders never cross sea; `piece_of` names each landmass, `coast_cells`/`can_dock` drive Ports and boat landings (`Sim.landing_issue`, `boat_target`). The height map is kept as floats (RF/RH) so the shader coastline stays smooth when zoomed. Keep names and shapes fictional. Changing the seed or size changes every world save: bump the save version and migrate.
- `godot/world.gd` (the "Classic" map): 432×450 invisible ownership points over Frederick–Fredericksburg–Baltimore–Annapolis; 100 generated neutral local groups (tribes); hand-placed generalized backdrop data (urban areas, parks, lakes, streams, roads, labels), widened D.C. metro geographic extent and generalized labels/river data.
- `godot/strategy_map.gd`: map camera, incremental ownership texture updates, pointer and drag/drop, progress markers. `godot/terrain.gdshader` draws procedural land cover/towns/parks, tints owned land, interpolates ownership changes and draws borders on the GPU.
- `godot/sound.gd`: procedural original sound cues and persistent effects toggle.
- `godot/building_card.gd`: draggable facility control.
- `godot/updater.gd`, `godot/updater/install.ps1`: GitHub release update checks, verified compressed packages, Windows handoff and backup.
- `godot/tests/smoke.gd`: simulation/UI/legacy save/update-manifest tests; `godot/tests/visual_check.gd` is an optional real-renderer screenshot/layout check. `scripts/test_windows_installer.ps1`: real Windows process replacement tests.
- `.github/workflows/windows-release.yml`, `scripts/package_update.py`, `scripts/install_godot_ci.py`: build, tests, release assets and URL integrity checks.
- Historical HTML prototype is not a maintained game.

## Work rules

- Keep frontend game native Godot 4.8 GDScript, Windows x64. The user plays on his PC. Use existing scripts and scenes.
- Keep the game simple (Ali, v0.6 feedback: "too much going on"). Only two player-facing resources: dollars and soldiers. Upgrades arrive as yes/no story decisions with a dollar price, not a research tab. Don't reintroduce influence/research counters, extra tabs or extra building types without Ali asking. (v0.9: Ali asked for the reference game's full building and weapon set, so there are now 9 buildings and an 8-item shop. Keep weapons fictional and abstract, and keep mass-destruction weapons out.)
- Keep data-driven building descriptions aligned with real in-game effects; user-visible currency is dollars and manpower is soldiers, while internal legacy keys can remain unchanged.
- Design original mechanics and presentation based on general genre principles. Fictional lore and factions; generalized real geography only. Do not reproduce a proprietary game's assets, text, map levels, or distinctive visual interface. Do not add real-world sensitive targets, realistic strike-planning features or attack detail.
- Keep broad continuous local wave expansion and freely chosen HQ. No claim-per-tile confirmations. Keep the map's Washington metro extent unless Ali approves a larger map.
- Balance performance and readability rather than adding complexity for its own sake. Avoid scanning the whole ownership map or recreating the GUI on each rendered frame; maintain frontier, facility, settling and terrain-dirty caches through simulation mutations. Update automated tests with mechanics changes and include a migration test when changing saves.
- Preserve GitHub release history, user saves and updater verification. Ali does not want older local game executables retained after a successful update. A temporary backup is allowed during installation; after verified replacement and successful launch, remove the specific updater-created old executable/backup and redundant staged executable. Keep rollback available on failed or incomplete installs; never delete other applications, user saves, or unrelated files. Test cleanup and failure recovery in Windows installer tests. Do not commit tokens, user recordings, local caches, logs, generated binaries or personal data.
- Keep ROADMAP.md, README and CHANGELOG.md current with new playtest feedback, implemented changes and future milestones; explicitly distinguish planned, in-source and published features.
- When a new stable release is requested, bump the project, export and updater versions consistently. Use the existing release workflow on main after tests. Confirm the action and release actually complete before announcing a playable version; report untested Windows GUI behavior honestly.

## Robot playtests

`godot/tests/bot_playtest.gd` plays one full game headless: `godot --headless --path godot --script res://tests/bot_playtest.gd -- <world|capital> <0-3 difficulty> <turtle|builder|warlord|diplomat> <seed> <out.json>`. It mirrors the real game's time steps (80 pulses per day, rival turns spread over frames). Run many in parallel (about 30 s each, about 1.5 GB of memory each) and compare batches before and after a balance change. It measures what happens, not whether it is fun.
