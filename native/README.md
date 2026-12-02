# Native 3D development foundation
Godot 4.4+ GDScript project using Mobile renderer. Open project.godot. Use WASD/arrows or on-screen controls; Switch changes the playable partner, Together completes objectives when both are close. Three prototype operations in a small coastal environment, two procedural articulated characters, collision, follow camera, companion movement, local progression and elapsed income.

No production assets or external dependencies. All geometry is original primitive geometry, not realistic art. Native save is separate from the existing HTML build, capped at 9 quadrillion dollars (64-bit implementation) and not yet a replacement for the arbitrary-precision browser ledger. No background processing, schedules, network or telemetry. No Android APK or performance claims.

Manual validation when Godot is available:
- godot --headless --path native --editor --import --quit
- godot --headless --path native --script res://tests/ledger_test.gd
- Run the scene on desktop, then configure Android export: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html

Current blockers: Godot runtime and Android SDK unavailable in the authoring environment; GDScript and rendering not executed, export preset/signing and device QA not done. Companion steering has no obstacle navigation. Next integrate the full campaign and shared saves, replace procedural geometry with licensed art, add navigation and animation rigs, tune on device. No finished release until all release gates are satisfied.
