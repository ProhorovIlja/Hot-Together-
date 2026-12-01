# Hot Together

A browser-first life simulation RPG about building a future together on a tropical coast. Start with no money, find work, develop skills, grow a relationship, buy vehicles and property, and invest in businesses.

## Play v0.1.0

Download or clone this repository and open `index.html` in a modern browser. No installation, server, dependencies or API keys are required. For more reliable local saves, optionally serve the folder with `python -m http.server 8000` and open http://localhost:8000.

Start at the coastal home, open Map, travel to the marina, and take a job. Visit the beach or city to spend time together. The Assets menu offers vehicles, properties and income-generating businesses. Time advances only on player actions. Use Export save to retain a portable backup.

## Implemented
- Responsive cinematic CSS interface and day/night scenery
- Jason and Lucia, original dialogue and three relationship attributes
- Five locations, five jobs, mechanical skill and character needs
- Six businesses, four vehicles and three properties
- Daily business income and household expenses
- Local save, validated JSON import/export, new game
- No external network requests, background jobs or telemetry

## Development
This is a deliberately small, dependency-free vertical slice, not the finished game. The intended production architecture separates the simulation, data, narrative, UI and persistence into TypeScript modules and introduces React/Vite and optional Phaser after the gameplay loop is proven. Original art, audio and richer NPC behavior are planned. See [asset policy](docs/ASSETS.md).

This repository is public as of initial development. This unofficial prototype uses original procedural visuals and dialogue, not Rockstar game files, audio, logos or artwork. Character names are fan references; for public distribution, consider original characters and branding or obtain relevant permissions. No license to Rockstar intellectual property is implied.
