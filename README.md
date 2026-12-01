# Hot Together — v0.2.0

A browser-first life RPG about building a future together on a tropical coast. Start at $0, pursue story opportunities, master skills, develop a relationship, collect vehicles and properties, and build a business empire.

## Play

Download or clone this repository and open `index.html` in a modern browser. No installation, dependencies, API keys or server required. For more reliable local saves, optionally serve the folder with `python -m http.server 8000` and open http://localhost:8000.

Start in Story with A clean slate. Choose a first contract, explore the map, then use Empire to invest. The Progress tab tracks completion. Export your save before replacing the game files; v0.1 saves are migrated on load/import when valid.

## Permanent progression rules

- Six skills and five relationship attributes cap at 100 and never decay.
- No hunger, energy, stress, forced maintenance, bills, or real-time waits.
- Nine businesses each have five permanent upgrade levels. Every upgrade doubles daily income.
- Passive income accrues only as simulated game time advances, including optional 1/7/30-day skips.
- Six vehicles and five properties are permanently owned after purchase.
- Eighteen one-time story chapters with two choices each, eight distinct relationship memories, four relationship milestones and ten achievements.
- Seven locations, nine repeatable contracts, permanent income/reputation progression.
- All actions, saves and content run locally; no background tasks, network calls, or telemetry.

## Verification

The v0.2 update was checked with 22 JavaScript assertions in a simulated DOM, covering starting balance, choices, paid work, skill caps, no stat decay, business upgrades, passive payouts, old-save migration, invalid-save rejection, and story unlocks. Real-browser layout, accessibility, balance, and comprehensive playthrough testing remain outstanding.

## Development

This is a dependency-free playable vertical slice, not a 3D open-world game. Future work should separate simulation, content, UI and persistence into modules, expand actual interactive activities, add original character and environment assets, sound, and richer consequence-driven storylines. See [asset policy](docs/ASSETS.md).

This repository is public as of the latest verified repository metadata. This unofficial prototype uses original procedural visuals and dialogue, not Rockstar game files, audio, logos or artwork. Character names are fan references; public distribution should use original characters and branding or obtain relevant permissions.
