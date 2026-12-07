#!/bin/bash
# Packages "AoE Forever.app" for macOS (Apple Silicon) from:
#   - the lobby client, built first with: see the mac-app job in .github/workflows/launcher.yml
#   - the Windows launcher build (gpgnet4ta.exe, talauncher.exe, ... and DLLs), which the client runs under Wine
#
# Usage: packaging/macos/build-app.sh <launcher bin dir> <output dir>
# Needs a JDK (jlink, jpackage) on the PATH or in JAVA_HOME, and macOS (iconutil, sips, codesign, ditto).
set -euo pipefail

launcher_dir=$(cd "$1" && pwd)
out_dir=$2
repo=$(cd "$(dirname "$0")/../.." && pwd)
client=$repo/client
app_name="AoE Forever"
java_bin=${JAVA_HOME:+$JAVA_HOME/bin/}

mkdir -p "$out_dir"
out_dir=$(cd "$out_dir" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

input=$client/build/install/downlords-faf-client
main_jar=$(cd "$input" && ls downlords-faf-client-*-plain.jar | head -1)
[ -n "$main_jar" ] || { echo "client not built: $input has no main jar" >&2; exit 1; }
for exe in gpgnet4ta.exe talauncher.exe replayer.exe; do
  [ -f "$launcher_dir/$exe" ] || { echo "launcher build is missing $exe" >&2; exit 1; }
done

# Bundle version: year.month.day (CFBundleVersion wants up to three integers, the first above 0).
app_version=${APP_VERSION:-$(date -u +%Y.%-m.%-d)}

# Java runtime. Our own jlink (not jpackage's) so bin/java is kept: the client starts the ICE adapter
# with java.home/bin/java.
modules=$("${java_bin}java" --list-modules | sed 's/@.*//' | grep -E '^(java|jdk)\.' | paste -sd, -)
"${java_bin}jlink" --add-modules "$modules" --strip-debug --no-header-files --no-man-pages \
  --compress=2 --output "$work/runtime"

# Icon
iconset=$work/AoEForever.iconset
mkdir -p "$iconset"
src_icon=$client/src/media/appicon/taf-logo-crystal-nodt-512.png
for size in 16 32 128 256 512; do
  sips -z $size $size "$src_icon" --out "$iconset/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  if [ $double -le 512 ]; then
    sips -z $double $double "$src_icon" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
  fi
done
iconutil -c icns "$iconset" -o "$work/AoEForever.icns"

# Same VM options as the Windows install4j launcher; nativeDir points inside the bundle.
"${java_bin}jpackage" --type app-image \
  --name "$app_name" \
  --dest "$work/out" \
  --input "$input" \
  --main-jar "$main_jar" \
  --main-class com.faforever.client.Main \
  --runtime-image "$work/runtime" \
  --icon "$work/AoEForever.icns" \
  --app-version "$app_version" \
  --vendor "AoE Forever" \
  --mac-package-identifier com.bookersoft.aoeforever \
  --mac-package-name "$app_name" \
  --java-options '-Xmx1024m' \
  --java-options '-XX:ConcGCThreads=1' \
  --java-options '-XX:ParallelGCThreads=1' \
  --java-options '-XX:+UseG1GC' \
  --java-options '-XX:+HeapDumpOnOutOfMemoryError' \
  --java-options '-javaagent:$APPDIR/webview-patch.jar' \
  --java-options '-DnativeDir=$APPDIR/natives' \
  --java-options '-Dprism.dirtyopts=false' \
  --java-options '-Dprism.forceGPU=true'

app=$work/out/$app_name.app
natives=$app/Contents/app/natives
mkdir -p "$natives/bin"
cp -R "$launcher_dir/." "$natives/bin/"
if [ -f "$client/build/resources/native/faf-ice-adapter.jar" ]; then
  cp "$client/build/resources/native/faf-ice-adapter.jar" "$natives/"
else
  echo "warning: faf-ice-adapter.jar not downloaded; online games will not connect" >&2
fi

# Check it is a complete, self-contained app bundle.
for f in "Contents/Info.plist" "Contents/MacOS/$app_name" "Contents/runtime/Contents/Home/bin/java" \
         "Contents/app/$main_jar" "Contents/app/natives/bin/gpgnet4ta.exe"; do
  [ -e "$app/$f" ] || { echo "app bundle is missing $f" >&2; exit 1; }
done
echo "App bundle contents:"; (cd "$work/out" && find "$app_name.app" -maxdepth 3 | sort)

# Adding files broke jpackage's signature; sign again ad hoc (Apple Silicon refuses unsigned code).
codesign --force --deep --sign - "$app"
codesign --verify --deep --strict "$app"

rm -f "$out_dir/AoE-Forever-mac-aarch64.zip"
ditto -c -k --keepParent "$app" "$out_dir/AoE-Forever-mac-aarch64.zip"
echo "Built $out_dir/AoE-Forever-mac-aarch64.zip (version $app_version)"
