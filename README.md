# Hot Together — v0.6.0-dev · Coastal pursuits

**Development build, not a finished release.** See [release acceptance criteria](docs/RELEASE-GATE.md). Ten linked duo operations now lead toward the family finale. Run `node tests/regression.cjs` for the manual regression suite.

A browser-first life RPG about building a future together on a tropical coast. Start at $0, pursue story opportunities, master skills, develop a relationship, collect vehicles and properties, and build a business empire.

## Play

Download or clone this repository and open `index.html` in a modern browser. No installation, dependencies, API keys or server required. For more reliable local saves, optionally serve the folder with `python -m http.server 8000` and open http://localhost:8000.

Start in Story with A clean slate. Choose a first contract, explore the map, then use Empire to invest. The Progress tab tracks completion. Export your save before replacing the game files; v0.1 saves are migrated on load/import when valid.

## Permanent progression rules

- All six character skills start and remain at 100. Five relationship attributes progress permanently.
- No hunger, energy, stress, forced maintenance, bills, or real-time waits.
- Nine businesses each have five permanent upgrade levels. Every upgrade doubles daily income.
- Completed story chapters, contracts, episodes and racing medals permanently generate income in addition to business revenue. Real elapsed time is settled on return or interaction, with optional simulated day skips. No background processing.
- Six vehicles and five properties are permanently owned after purchase.
- Eighteen one-time story chapters with two choices each, eight distinct relationship memories, four relationship milestones and ten achievements.
- Seven locations, nine repeatable contracts, permanent income/reputation progression.
- All actions, saves and content run locally; no background tasks, network calls, or telemetry.
- Arbitrary-precision wallet; three family finale chapters with Tomas, five family memories and continued passive income after retirement.
- Android source package: see [Android build](android/README.md). No APK has been compiled or device-tested.

## Coastal pursuits
Six original closed-course real-time arcade routes with manual lane controls or assisted driving. Best medals generate permanent passive income; replay rewards remain available. Garage supports selecting owned cars, permanent three-stage engine and handling upgrades and six paint colors. Interactive schematic map. Canvas perspective rendering is procedural, not production 3D. Foreground-only animation; switching tabs cancels an active run without losing earned rewards.

## Vice Stories
- Seven multi-scene episodes featuring recurring characters and distinct voices: Brian, Cal, Boobie, Lucia, and original rivals Darius Vale and Silas Mercer. Eva Cruz is an unlockable racing contact.
- Choices persist in save files and influence later dialogue in selected episodes. Final episode choices grant different permanent contract bonuses.
- Four sector-based racing courses. Choose acceleration, braking, or precision at each sector; vehicle quality and driving mastery affect results. Best bronze/silver/gold medals are permanently retained.
- Existing v1 and v2 saves continue to load; incomplete episodes and races can be resumed.

## Verification

v0.6: 151 simulated regression assertions passed, covering existing campaign/family path, all six driving routes, upgrades, manual/assisted results, income, replay, pause and save migration. Real browser and device tests remain pending.

v0.4 simulated DOM assertions checked permanent income, exact large balances, fractional accrual, rollback, duplicate prevention, save roundtrip and all 13 views. See [implementation and visual targets](docs/ANDROID-ULTIMATE.md).

The v0.2 update was checked with 22 JavaScript assertions in a simulated DOM, covering starting balance, choices, paid work, skill caps, no stat decay, business upgrades, passive payouts, old-save migration, invalid-save rejection, and story unlocks. A further 19 assertions during v0.3 development covered episode progression, duplicate reward protection, save compatibility, racing medals, permanent perks, remembered dialogue and new view rendering. Real-browser layout, accessibility, balance, and comprehensive playthrough testing remain outstanding.

## Development

This is a dependency-free playable vertical slice, not a 3D open-world game. Future work should separate simulation, content, UI and persistence into modules, expand actual interactive activities, add original character and environment assets, sound, and richer consequence-driven storylines. See [asset policy](docs/ASSETS.md).

This repository is public as of the latest verified repository metadata. This unofficial prototype uses original procedural visuals and dialogue, not Rockstar game files, audio, logos or artwork. Character names are fan references; public distribution should use original characters and branding or obtain relevant permissions.
