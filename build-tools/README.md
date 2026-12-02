# GitHub-hosted Android build plan (not activated)

No local Android Studio, Godot or SDK is needed when running this build on a GitHub-hosted Ubuntu runner. The shell script installs a pinned Godot 4.4.1 editor and export templates into a temporary directory, uses the runner's Android SDK and Java 17, runs the existing browser tests, Godot import and native ledger tests, a short headless scene smoke test, exports an ARM64-only debug APK and verifies its signature and architecture.

The workflow example is deliberately stored in build-tools, not .github/workflows. It is not registered, has not run, and has no automatic or scheduled triggers. Activating a manually dispatched workflow requires separate owner permission. GitHub-hosted standard runners for public repositories are free subject to GitHub policies. The connector currently has no workflow-dispatch action, so a first run must be explicitly initiated in the GitHub Actions UI (or another authorized interface).

The debug APK is an INTERNAL DEVELOPMENT ARTIFACT, not a release. Ephemeral debug signing means successive APKs cannot necessarily update each other without uninstalling; use a stable, privately held release signing key for the final APK. Never commit signing keys. No public release publishing. Logs and failed checks must be reviewed before calling the native game runnable. A headless smoke test cannot establish Pixel 8a graphics performance, controls, thermal behavior or device compatibility. Real-device verification remains a release gate.

References:
- https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html
- https://docs.godotengine.org/en/4.4/tutorials/editor/command_line_tutorial.html
- https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow
