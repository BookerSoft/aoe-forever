#!/bin/bash
# Packages "AoE Forever.app" for macOS (Apple Silicon) from:
#   - the lobby client, built first with: see the mac-app job in .github/workflows/launcher.yml
#   - the Windows launcher build (gpgnet4ta.exe, talauncher.exe, ... and DLLs), which the client runs under Wine
#   - optionally AoE Wine CX (tools/macos/build-cx-wine.sh): AOEF_WINE_TARBALL=/path/aoe-wine-cx-<version>.tar.xz
#     puts that wine in Contents/app/natives/wine, and the client uses it unless another wine is configured.
#     Its winetricks is replaced with winetricks' current master (AOEF_WINETRICKS_REF=<branch|tag|bundled>).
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

if [ -n "${AOEF_WINE_TARBALL:-}" ]; then
  tar -xJf "$AOEF_WINE_TARBALL" -C "$natives"
  [ -x "$natives/wine/bin/wine" ] || { echo "$AOEF_WINE_TARBALL has no wine/bin/wine" >&2; exit 1; }
  echo "Bundled wine: $(cat "$natives/wine/VERSION" 2>/dev/null)"

  # The newest winetricks, from its master branch at the time of this build (AOEF_WINETRICKS_REF picks another
  # branch or tag; AOEF_WINETRICKS_REF=bundled keeps the release built into AoE Wine CX). Microsoft's download links
  # and checksums change, and winetricks fixes its verbs on master long before its next release. The commit used
  # is written to wine/README.txt. If GitHub can't be reached, the bundled release stays.
  wt_ref=${AOEF_WINETRICKS_REF:-master}
  if [ "$wt_ref" != bundled ]; then
    wt_repo=https://github.com/Winetricks/winetricks
    wt_sha=$(git ls-remote "$wt_repo" "refs/heads/$wt_ref" "refs/tags/$wt_ref^{}" "refs/tags/$wt_ref" 2>/dev/null | head -1 | cut -f1)
    if [ -n "$wt_sha" ] && curl -fsSL --retry 3 -o "$work/winetricks" "https://raw.githubusercontent.com/Winetricks/winetricks/$wt_sha/src/winetricks" \
        && head -1 "$work/winetricks" | grep -q '^#!/bin/sh' && grep -q '^WINETRICKS_VERSION=' "$work/winetricks"; then
      wt_version=$(sed -n 's/^WINETRICKS_VERSION=//p' "$work/winetricks" | head -1)
      install -m 755 "$work/winetricks" "$natives/wine/bin/winetricks"
      curl -fsSL --retry 3 -o "$natives/wine/share/wine/COPYING.winetricks" \
        "https://raw.githubusercontent.com/Winetricks/winetricks/$wt_sha/COPYING" || true
      echo "winetricks replaced at app build: $wt_version, $wt_repo/tree/$wt_sha ($wt_ref)" >> "$natives/wine/README.txt"
      echo "Bundled winetricks: $wt_version ($wt_ref @ $wt_sha)"
    else
      echo "warning: could not fetch winetricks $wt_ref; keeping the one in AoE Wine CX" >&2
    fi
  fi
else
  echo "warning: AOEF_WINE_TARBALL not set; the app has no wine of its own (it uses Tequila / Wine Stable / Homebrew's)" >&2
fi

# Check it is a complete, self-contained app bundle.
for f in "Contents/Info.plist" "Contents/MacOS/$app_name" "Contents/runtime/Contents/Home/bin/java" \
         "Contents/app/$main_jar" "Contents/app/natives/bin/gpgnet4ta.exe"; do
  [ -e "$app/$f" ] || { echo "app bundle is missing $f" >&2; exit 1; }
done
echo "App bundle contents:"; (cd "$work/out" && find "$app_name.app" -maxdepth 3 | sort)

zip_path=$out_dir/AoE-Forever-mac-aarch64.zip

if [ -z "${MACOS_SIGN_IDENTITY:-}" ]; then
  # No Developer ID: sign ad hoc. Adding files broke jpackage's signature, and Apple Silicon
  # refuses unsigned code. Gatekeeper still asks the first time (right-click > Open).
  codesign --force --deep --sign - "$app"
  codesign --verify --deep --strict "$app"
  signed_with="ad hoc"
else
  # Developer ID: sign every Mach-O file with the hardened runtime, inside out, then the bundle.
  entitlements=$repo/packaging/macos/entitlements.plist
  sign() { codesign --force --timestamp --options runtime --entitlements "$entitlements" --sign "$MACOS_SIGN_IDENTITY" "$@"; }

  # Notarization also checks native libraries inside jars (JavaFX, JNA, ...): sign those and put them back.
  find "$app/Contents/app" -name '*.jar' -print0 | while IFS= read -r -d '' jar; do
    natives=$(zipinfo -1 "$jar" 2>/dev/null | grep -E '\.(dylib|jnilib)$' || true)
    [ -n "$natives" ] || continue
    jar_work=$(mktemp -d)
    (cd "$jar_work" && echo "$natives" | while IFS= read -r entry; do unzip -q -o "$jar" "$entry"; done)
    echo "$natives" | while IFS= read -r entry; do sign "$jar_work/$entry"; done
    (cd "$jar_work" && echo "$natives" | zip -q "$jar" -@)
    rm -rf "$jar_work"
  done

  find "$app/Contents" -type f ! -path "$app/Contents/MacOS/*" -print0 | while IFS= read -r -d '' f; do
    if file -b "$f" | grep -q 'Mach-O'; then sign "$f"; fi
  done
  sign "$app/Contents/runtime"
  sign "$app/Contents/MacOS/$app_name"
  sign "$app"
  codesign --verify --deep --strict --verbose=2 "$app"
  signed_with="$MACOS_SIGN_IDENTITY"

  if [ -n "${APPLE_ID:-}" ] && [ -n "${APPLE_APP_PASSWORD:-}" ] && [ -n "${APPLE_TEAM_ID:-}" ]; then
    ditto -c -k --keepParent "$app" "$work/notarize.zip"
    xcrun notarytool submit "$work/notarize.zip" --apple-id "$APPLE_ID" --password "$APPLE_APP_PASSWORD" \
      --team-id "$APPLE_TEAM_ID" --wait --timeout 30m --output-format json | tee "$work/notary.json"
    if ! grep -q '"status" *: *"Accepted"' "$work/notary.json"; then
      id=$(sed -n 's/.*"id" *: *"\([^"]*\)".*/\1/p' "$work/notary.json" | head -1)
      [ -n "$id" ] && xcrun notarytool log "$id" --apple-id "$APPLE_ID" --password "$APPLE_APP_PASSWORD" --team-id "$APPLE_TEAM_ID" || true
      echo "notarization failed" >&2
      exit 1
    fi
    xcrun stapler staple "$app"
    xcrun stapler validate "$app"
    spctl --assess --type execute --verbose=2 "$app"
    signed_with="$signed_with, notarized"
  else
    echo "warning: APPLE_ID / APPLE_APP_PASSWORD / APPLE_TEAM_ID not set; signed but not notarized" >&2
  fi
fi

rm -f "$zip_path"
ditto -c -k --keepParent "$app" "$zip_path"
echo "Built $zip_path (version $app_version, signed: $signed_with)"
