# Hot Together — Endless Together
## v0.4.0 implementation
- Existing browser game and save compatibility retained.
- Real-world elapsed time is settled lazily, using integer arithmetic and a fractional remainder. No scheduled tasks, service, polling or network.
- Complete story chapters, episodes, contracts and races to unlock recurring income. Business income remains additive. Simulated day skips remain optional.
- All six character skill values are fixed at 100 on creation and migration; relationship milestones and memories remain meaningful.
- Currency ledger uses BigInt decimal strings; numeric fields remain bounded projections for legacy comparisons. No ordinary gameplay money cap; import accepts up to 4096 digits.
- Family finale: one last job, a clean break, Tomas, five repeatable family memories, perpetual family trust income.
- Android shell is an offline WebView package, not the finished native 3D game.
## Visual development targets (not integrated)
A separate Godot 4 mobile-renderer vertical slice with small cinematic environments, original character rigs, baked lighting, LODs, animation state machines, scalable shadows and a 30 FPS sustained target on Pixel 8a. Import content as glTF; retain asset provenance per item. Candidate sources: https://polyhaven.com/ and https://ambientcg.com/ (CC0 collections), https://github.com/makehumancommunity/mpfb2 and https://quaternius.com/ (verify individual licenses). Use original characters and branding for public distribution unless relevant permissions are obtained. No proprietary game data or extracted Rockstar assets. Benchmark on-device before selecting quality settings. No claim of AAA fidelity.
## Validation
Simulated DOM checks covered max skills, mission and contract income, exact large balances, duplicate prevention, clock rollback, fractional accrual, save roundtrip and rendering all 13 tabs. Android build, visual testing, end-to-end progression and device performance are unverified.
