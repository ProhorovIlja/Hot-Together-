#!/usr/bin/env bash
# Explicitly invoked build; no schedule, daemon, or background task.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version=4.4.1
tag="$version-stable"
tools_dir="$(mktemp -d)"
trap 'rm -rf "$tools_dir"' EXIT
out="$root/build-output"
mkdir -p "$out"
: "${JAVA_HOME:?JDK 17 required on the remote runner}"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
: "${sdk:?Android SDK required on the remote runner}"
command -v sdkmanager >/dev/null
command -v node >/dev/null
base="https://github.com/godotengine/godot-builds/releases/download/$tag"
curl -fL --retry 3 "$base/Godot_v${tag}_linux.x86_64.zip" -o "$tools_dir/editor.zip"
curl -fL --retry 3 "$base/Godot_v${tag}_export_templates.tpz" -o "$tools_dir/templates.zip"
unzip -q "$tools_dir/editor.zip" -d "$tools_dir/editor"
unzip -q "$tools_dir/templates.zip" -d "$tools_dir/templates"
godot="$tools_dir/editor/Godot_v${tag}_linux.x86_64"
chmod +x "$godot"
export XDG_DATA_HOME="$tools_dir/data"
export XDG_CONFIG_HOME="$tools_dir/config"
mkdir -p "$XDG_DATA_HOME/godot/export_templates/$version.stable" "$XDG_CONFIG_HOME/godot"
cp -a "$tools_dir/templates/templates/." "$XDG_DATA_HOME/godot/export_templates/$version.stable/"
# SDK license acceptance must have been completed by runner provisioning.
sdkmanager --sdk_root="$sdk" "platform-tools" "build-tools;34.0.0" "platforms;android-34"
# An ephemeral DEBUG signing key only. Never use as a distribution identity.
keytool -genkeypair -keystore "$tools_dir/debug.keystore" -storepass android -keypass android -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 365 -dname "CN=Hot Together Development"
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$tools_dir/debug.keystore"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android
cat > "$XDG_CONFIG_HOME/godot/editor_settings-4.4.tres" <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$sdk"
export/android/java_sdk_path = "$JAVA_HOME"
export/android/debug_keystore = "$tools_dir/debug.keystore"
EOF
# Generate the export preset in a temporary project copy.
cp -a "$root/native" "$tools_dir/project"
rm -rf "$tools_dir/project/.godot"
cp "$root/build-tools/android-export.cfg" "$tools_dir/project/export_presets.cfg"
cd "$root"
node tests/regression.cjs | tee "$out/browser-tests.log"
"$godot" --version | tee "$out/godot-version.log"
"$godot" --headless --path "$tools_dir/project" --editor --import --quit 2>&1 | tee "$out/native-import.log"
"$godot" --headless --path "$tools_dir/project" --script res://tests/ledger_test.gd 2>&1 | tee "$out/native-tests.log"
"$godot" --headless --path "$tools_dir/project" --script res://tests/navigation_test.gd 2>&1 | tee "$out/navigation-tests.log"
"$godot" --headless --path "$tools_dir/project" --quit-after 120 2>&1 | tee "$out/native-smoke.log"
if grep -E 'SCRIPT ERROR:|Parse Error:|Failed to load script|^ERROR:' "$out/native-import.log" "$out/native-tests.log" "$out/navigation-tests.log" "$out/native-smoke.log"; then
  echo "Native validation failed" >&2; exit 1
fi
"$godot" --headless --path "$tools_dir/project" --export-debug "Android ARM64" "$out/Hot-Together-development-arm64.apk" 2>&1 | tee "$out/android-export.log"
if grep -E 'SCRIPT ERROR:|Parse Error:|^ERROR:' "$out/android-export.log"; then exit 1; fi
apk="$out/Hot-Together-development-arm64.apk"
test -s "$apk"
"$sdk/build-tools/34.0.0/apksigner" verify --verbose --print-certs "$apk" | tee "$out/apk-signature.log"
unzip -Z1 "$apk" > "$out/apk-contents.txt"
grep -q '^lib/arm64-v8a/.*\.so$' "$out/apk-contents.txt"
if grep -Eq '^lib/(armeabi-v7a|x86|x86_64)/' "$out/apk-contents.txt"; then exit 1; fi
(cd "$out" && sha256sum Hot-Together-development-arm64.apk > SHA256SUMS)
