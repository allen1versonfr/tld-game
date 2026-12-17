# The Last Doctrine — native v0.6.0

A standalone Windows Godot 4.8 (GDScript) single-player strategy playtest set in a fictional alternate future on the Washington metropolitan map.

## Play
- Download The_Last_Doctrine.exe from the GitHub release, then run it. No Godot installation is required.
- Found your government by clicking unoccupied land. Command mode is the default.
- Select a commitment percentage (20–100%) and click any connected neutral destination. An operation spends committed fictional soldiers across a broad, connected local front. The click biases the wave in that direction; the wave keeps spreading until its soldiers or accessible frontier run out. The front and remaining committed soldiers are visible on the map. Click a second destination to create another operation, up to four simultaneously. Clicking the same target reinforces that operation.
- Click rival territory after the opening truce to start a continuous territorial contest, if you have a connected route and are not allied. Committed soldiers are spent as territory changes hands; newly conquered ground stabilizes over four game days before new construction is available. Recall an individual operation from the operations panel or all with Esc. Remaining soldiers return to your available soldier pool.
- Drag buildings from the bottom palette onto open owned ground, or select a facility and click the map. Cards show the dollar cost, construction time and benefit. Hover or open Building guide for details; previews explain exactly why placement is unavailable. Costs increase as more of that facility are built. There are three buildings: Industry (dollars per day), Barracks (soldier capacity and recruiting) and Fort (land that is harder to attack).
- Open Economy & HQ to upgrade the headquarters (two game days, $150 × current level). Each level adds $12/day, 1,000 capacity and 220 recruits/day; if lost, rebuild for $90 on open settled land. Dollars accumulate throughout the day. Toggle original sounds with SFX On/Off.
- The large SOLDIERS total / capacity display includes deployed soldiers, with available and deployed counts separately below. Settled land and facilities increase capacity; recruitment fills it over time and pauses at cap.
- Right/middle drag pans smoothly, scroll zooms up to 12×, Fit shows the full region; founding HQ smoothly focuses the camera nearby. Space pauses/resumes and 1/2/3 select speeds. C returns to command mode and I inspects territory. Panels hides or reveals the sidebar.
- Decisions pop up in the top-right corner of the map as the story unfolds (supply depots, factories, the first charter, recruitment drives and more). Each says what Yes costs in dollars and what it gives. Pick Yes or No; if you can't afford it yet, choose Ask me later and it returns in 3 days. The game keeps running while the card is open. Rival governments face the same choices and prices.
- Alliances: in the Alliances tab, found a named alliance ($100) and invite nations, or propose an alliance directly. Before you send an offer, the panel shows whether they would accept and why (trust, size, shared enemies, loyalty to another alliance, personality). Add $100 or $250 to sweeten an offer. Allies can't attack each other and each ally adds $5/day. Send aid ($60) to raise trust. At war, propose a ceasefire the same way. AI nations form their own alliances, invite you, ask you for ceasefires, and join wars their allies are fighting.
- The game checks a compact release manifest from public GitHub Releases, falling back to the GitHub API. Click Updates, Download, then Save and install update. The updater shows progress and transfer speed, downloads a compressed ZIP where available, verifies the ZIP and executable SHA-256 digests/sizes, and waits for a Windows installer acknowledgment before closing. The installer retries temporary locks, retains a temporary rollback backup and records a log, deleting only its own old executable after successful verified launch. Use Update folder or Open Releases if the game is in a non-writable folder. No token needed. If upgrading from a broken legacy updater, download v0.4.1 directly once.
- Existing v0.3 saves can be loaded with fresh reserve defaults. v0.6.0 geographically migrates 64×40, 96×60, 144×90 and v0.5.0 264×168 saves to 352×224 and writes a separate local save file; older accords become alliances. An older campaign retains its six powers; begin a new campaign to experience all eight.

## Scope
Seven AI nations, continuous national borders over 78,848 invisible simulation points, shared troop-reserve operations, construction, alliances, story decisions, local saves, a campaign with original lore and sandbox mode. Win by holding half the map, or by leading an alliance of 4+ nations that together holds half the map. v0.6.0 is an early playtest with adjustable pacing rather than a finished balance model.

## Geography
D.C., Northern Virginia and Maryland geography with the official DC GIS boundary and generalized river lines, more approximate broad-area place labels at closer zoom and stylized relief (not measured elevation), and a reference distance scale. The widened extent is approximately 80.5 × 51 km; this is not a street-level GIS basemap. Gameplay territory points are fictional; no real facility, parcel or target data is included.
Sources: https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/DC_Basemap/MapServer/0 and https://planning.dc.gov/sites/default/files/dc/sites/op/publication/attachments/06_EP_small.pdf

## Development
Open project.godot in Godot 4.8 and run the main scene. Use the Windows Desktop preset and official Godot export templates.
Tests: `godot --headless --path godot --script res://tests/smoke.gd`. Optional rendered test: `godot --path godot --script res://tests/visual_check.gd`; screenshots go to the game data folder under visual-check.
Release automation builds and tests on main, then publishes a stable release if the project version is new. Never overwrite an existing version; bump the version in project.godot, export_presets.cfg and updater.gd.

## Limitations
Headless scene and simulation tests cover game mechanics and updater metadata. The release workflow also exercises the installer with real Windows processes and temporary binaries. Native software OpenGL graphical checks at 1920×1080 and 1440×900 were rendered and inspected, and CI verified the Windows release and public update ZIP hash. Interactive gameplay, hardware frame pacing, and the complete downloader-to-installer flow still need testing on a physical Windows system. Game balance and map readability are subject to playtest feedback.

See [the living development roadmap](../ROADMAP.md) and [contributor handoff](../AGENTS.md) before continuing work.
