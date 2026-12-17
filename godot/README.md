# The Last Doctrine — native v0.3.0
A standalone Windows Godot 4.8 (GDScript) strategy playtest.

## Play
Extract the Windows build ZIP and run The_Last_Doctrine.exe. The exported build is standalone and unsigned; no Godot installation is required.

- Click neutral land to found your faction. Default mode is Expand.
- Click a neutral destination once. The border grows automatically through connected neutral land until it reaches the destination, runs out of resources, or the route becomes blocked. Click a different destination to retarget, or Esc to stop.
- Drag buildings from the construction palette onto open land you own. Green indicates valid placement; red indicates invalid placement. Release commits the build and starts construction. A building can also be selected and placed with a click.
- Right/middle drag to pan; scroll to zoom. Space pauses/resumes. 1, 2, 3 select speed; I Inspect, C Expand, X Contest.
- The game checks public GitHub Releases at startup. Click Updates, then Download and Save and install update when available. The Windows updater verifies the expected release asset's SHA-256 digest and size, saves the campaign, and launches the replacement after the old process exits. A timestamped copy of the old executable is retained. No token is required.
- Prior v0.2 saves remain separate; the new v0.3 territory format is not compatible with the original coarse grid.

## What's in this prototype
Five AI nations, connected territorial spread, 2,560 invisible fine-grid ownership points with smoothly rendered national borders, visible map facilities, queued construction, research, diplomacy, abstract strategic reserves, local saves, branching campaign and sandbox. The Windows release updater is wired to `allen1versonfr/tld-game` and requires a published release with the exact `The_Last_Doctrine.exe` asset name and GitHub SHA-256 digest.

## Map
D.C., Northern Virginia and Maryland geography with the official DC GIS boundary and generalized river lines. Gameplay territory points are fictional; no real facility, parcel or target data is included.
Sources: https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/DC_Basemap/MapServer/0 and https://planning.dc.gov/sites/default/files/dc/sites/op/publication/attachments/06_EP_small.pdf

## Development
Open project.godot in Godot 4.8 and run the main scene. Use the Windows Desktop preset and official Godot export templates.
Tests: `godot --headless --path godot --script res://tests/smoke.gd`.
Release automation builds and tests on main, then publishes a stable release if the project version is new. Never overwrite an existing version; bump the version in project.godot, export_presets.cfg and updater.gd.

## Limitations
Native Linux headless scene+simulation tests and Windows export were tested; Windows GUI and an actual in-place update were not exercised on a Windows machine. This is an early playable prototype, not a full campaign or military simulation.
