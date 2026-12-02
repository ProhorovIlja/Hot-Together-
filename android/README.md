# Android build (v0.4.0)
This is a local WebView-based APK shell for the existing playable game. It is not a native 3D renderer. No Play Services, internet permission, advertisements, background service, alarm or scheduled job. Compatible WebView with BigInt support required.

Prerequisites: Android Studio or Gradle 8.9, JDK 17, Android SDK Platform 35. Open this android directory in Android Studio and build a debug APK, or run `gradle :app:assembleDebug` here. Output: app/build/outputs/apk/debug/app-debug.apk. The project does not vendor a Gradle wrapper or SDK. Install the APK manually on the Pixel 8a. Browser save transfers via JSON import/export. Android WebView and actual LineageOS testing remain outstanding. Use a user-controlled signing key for a release APK.

The build copies only the game HTML into bundled app assets. All passive income is calculated on open/resume or player interaction; nothing runs while the game is closed.
