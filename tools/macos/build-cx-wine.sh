#!/bin/bash
# Builds "AoE Wine CX": CodeWeavers' FOSS CrossOver wine (the LGPL sources CrossOver itself is built from) as an
# x86_64 wow64 wine for macOS, so AoE Forever.app can run the launcher and Age of Empires, The Rise of Rome, Age of
# Empires II and The Conquerors without CrossOver, Tequila or Wine Stable installed. Same build as taf-arm64's
# tools/macos/build-cx-wine.sh (TA Forever), plus winetricks and cabextract so the client can install DirectPlay.
#
#   - wine: crossover-sources-$CX_VERSION, --enable-archs=i386,x86_64 (32-bit games run in wow64 mode, no 32-bit
#     unix side needed). x86_64, so on Apple Silicon it runs under Rosetta 2.
#   - DXMT (Direct3D 10/11 on Metal) added as builtin DLLs. The AoE games are DirectDraw, which wine draws through
#     OpenGL; DXMT is there for cnc-ddraw's Direct3D 11 renderer, as in TA Forever.
#   - FreeType from the same sources (the only non-system library wine needs here).
#   - winetricks (pinned) and cabextract (from the build machine, if it only links system libraries).
#
# Usage: tools/macos/build-cx-wine.sh [WORKDIR]       (default: ./wine-build)
# Env:   CX_SOURCES=/path/crossover-sources-26.3.0.tar.gz   use a downloaded tarball instead of downloading it
#        JOBS=8                                             parallel make jobs (default: CPU count)
#        NO_DXMT=1                                          leave DXMT out
# Needs: Xcode command line tools, cmake, Homebrew bison flex pkgconf mingw-w64 cabextract. Works on an Intel Mac
#        (CI: macos-15-intel) or on Apple Silicon with Rosetta 2 (configure and make run under arch -x86_64).
# Result: WORKDIR/aoe-wine-cx-$CX_VERSION.tar.xz with a top-level "wine" folder (bin, lib, share, README.txt).
set -euo pipefail

CX_VERSION=26.3.0
CX_URL="https://media.codeweavers.com/pub/crossover/source/crossover-sources-$CX_VERSION.tar.gz"
CX_SHA256=ac99c8ca4b3848f3e81784135f023df266b61c2345726ea55a50b3e030dd6872
DXMT_VERSION=v0.80
DXMT_URL="https://github.com/3Shain/dxmt/releases/download/$DXMT_VERSION/dxmt-$DXMT_VERSION-builtin.tar.gz"
DXMT_SHA256=8f260e36b5739e68f3bad613381441385c4dc7b85b78ba8de653d5a6a264529d
WINETRICKS_TAG=20260125
WINETRICKS_SHA256=2890bd9fbbade4638e58b4999a237273192df03b58516ae7b8771e09c22d2f56

SCRIPT="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
W="${1:-$PWD/wine-build}"
mkdir -p "$W"
W="$(cd "$W" && pwd)"
JOBS="${JOBS:-$(sysctl -n hw.ncpu)}"
BREW="$(brew --prefix)"

export PATH="$BREW/opt/bison/bin:$BREW/opt/flex/bin:$BREW/bin:$PATH"
export CC="clang -arch x86_64" CXX="clang++ -arch x86_64" OBJC="clang -arch x86_64"
export MACOSX_DEPLOYMENT_TARGET=11.0
step() { echo; echo "=== $(date '+%H:%M:%S') $*"; }
check_sha256() { echo "$2  $1" | shasum -a 256 -c -; }
x86() { if [ "$(uname -m)" = x86_64 ]; then "$@"; else arch -x86_64 "$@"; fi; }

cd "$W"
step "CrossOver $CX_VERSION sources"
SRC_TGZ="${CX_SOURCES:-$W/crossover-sources-$CX_VERSION.tar.gz}"
[ -f "$SRC_TGZ" ] || curl -fL --retry 3 -o "$SRC_TGZ" "$CX_URL"
check_sha256 "$SRC_TGZ" "$CX_SHA256"
[ -d sources/wine ] || tar -xzf "$SRC_TGZ" sources/wine sources/freetype

step "FreeType (x86_64)"
DEPS="$W/deps"
if [ ! -f "$DEPS/lib/libfreetype.6.dylib" ]; then
  # CMake: FreeType's configure/autogen wants a git checkout for its dlg submodule
  rm -rf "$W/freetype-build"
  cmake -S "$W/sources/freetype" -B "$W/freetype-build" -DCMAKE_INSTALL_PREFIX="$DEPS" \
    -DCMAKE_OSX_ARCHITECTURES=x86_64 -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON \
    -DFT_DISABLE_ZLIB=ON -DFT_DISABLE_BZIP2=ON -DFT_DISABLE_PNG=ON -DFT_DISABLE_HARFBUZZ=ON -DFT_DISABLE_BROTLI=ON
  cmake --build "$W/freetype-build" -j "$JOBS"
  cmake --install "$W/freetype-build"
fi
# FreeType's CMake build names itself @rpath/libfreetype.6.dylib; give it an absolute name so wine's build tools
# (sfnt2fon) find it. Installed, wine finds it by leaf name through DYLD_FALLBACK_LIBRARY_PATH=wine/lib (as taf-arm64).
install_name_tool -id "$DEPS/lib/libfreetype.6.dylib" "$DEPS/lib/libfreetype.6.dylib"
export DYLD_FALLBACK_LIBRARY_PATH="$DEPS/lib"

step "wine configure (wow64: i386 + x86_64 PE, x86_64 unix)"
mkdir -p "$W/build"
cd "$W/build"
if [ ! -f Makefile ]; then
  x86 ../sources/wine/configure --prefix="$W/install" --enable-archs=i386,x86_64 --disable-tests \
    --without-x --without-gstreamer --without-gnutls --without-sdl --without-cups --without-sane --without-krb5 \
    --without-pcap --without-usb --without-v4l2 --without-capi --without-gphoto --without-netapi --without-pulse \
    --without-oss --without-alsa --without-udev --without-dbus --without-wayland --without-vulkan \
    FREETYPE_CFLAGS="-I$DEPS/include/freetype2" FREETYPE_LIBS="-L$DEPS/lib -lfreetype"
fi
# CrossOver's win32u/vulkan.c uses SONAME_LIBVULKAN even when built --without-vulkan
grep -q '^#define SONAME_LIBVULKAN' include/config.h || \
  sed -i '' 's|^/\* #undef SONAME_LIBVULKAN \*/|#define SONAME_LIBVULKAN "libvulkan.1.dylib"|' include/config.h

step "wine build (-j$JOBS)"
x86 make -j"$JOBS"
step "wine install"
rm -rf "$W/install"
x86 make install
cp "$DEPS"/lib/libfreetype*.dylib "$W/install/lib/"
LIBWINE="$W/install/lib/wine"

if [ "${NO_DXMT:-0}" = 0 ]; then
  step "DXMT $DXMT_VERSION (builtin)"
  mkdir -p "$W/dxmt"
  cd "$W/dxmt"
  [ -f dxmt.tar.gz ] || curl -fL --retry 3 -o dxmt.tar.gz "$DXMT_URL"
  check_sha256 dxmt.tar.gz "$DXMT_SHA256"
  tar -xzf dxmt.tar.gz
  for arch in i386-windows x86_64-windows x86_64-unix; do
    found=$(find "$W/dxmt" -type d -name "$arch" | head -1)
    [ -n "$found" ] && cp "$found"/* "$LIBWINE/$arch/"
  done
fi

step "winetricks $WINETRICKS_TAG and cabextract"
cd "$W"
WT="winetricks-$WINETRICKS_TAG.tar.gz"
[ -f "$WT" ] || curl -fL --retry 3 -o "$WT" "https://github.com/Winetricks/winetricks/archive/refs/tags/$WINETRICKS_TAG.tar.gz"
check_sha256 "$WT" "$WINETRICKS_SHA256"
tar -xzf "$WT" -O "winetricks-$WINETRICKS_TAG/src/winetricks" > "$W/install/bin/winetricks"
tar -xzf "$WT" -O "winetricks-$WINETRICKS_TAG/COPYING" > "$W/install/share/wine/COPYING.winetricks"
chmod +x "$W/install/bin/winetricks"
CABEXTRACT="$(command -v cabextract || true)"
CAB_NOTE="cabextract: not bundled (brew install cabextract on the build machine)"
if [ -n "$CABEXTRACT" ]; then
  CABEXTRACT="$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$CABEXTRACT")"
  if otool -L "$CABEXTRACT" | tail -n +2 | grep -v -q -E '^[[:space:]]*/usr/lib/|^[[:space:]]*/System/'; then
    echo "($CABEXTRACT links non-system libraries; not bundling it)"
  else
    cp "$CABEXTRACT" "$W/install/bin/cabextract"
    chmod +x "$W/install/bin/cabextract"
    CAB_NOTE="$("$CABEXTRACT" --version 2>/dev/null | head -1) ($(lipo -archs "$CABEXTRACT")), GPL-3.0+, https://www.cabextract.org.uk/"
  fi
fi
echo "$CAB_NOTE"

step "strip and package"
STAGE="$W/stage"
rm -rf "$STAGE"
mkdir -p "$STAGE"
ditto "$W/install" "$STAGE/wine"
rm -rf "$STAGE/wine/include" "$STAGE/wine/share/man" "$STAGE/wine/share/applications"
find "$STAGE/wine/lib/wine" -name '*.a' -delete
# The build has -g debug info: strip it from the PE DLLs and the unix libraries (several hundred MB)
find "$STAGE/wine/lib/wine/i386-windows" -type f -exec i686-w64-mingw32-strip --strip-debug {} + 2>/dev/null || true
find "$STAGE/wine/lib/wine/x86_64-windows" -type f -exec x86_64-w64-mingw32-strip --strip-debug {} + 2>/dev/null || true
find "$STAGE/wine/lib" "$STAGE/wine/bin" -type f \( -name '*.so' -o -name '*.dylib' -o -perm -u+x \) \
  ! -name winetricks -exec strip -S {} + 2>/dev/null || true
cp "$SCRIPT" "$STAGE/wine/build-cx-wine.sh"
WINE_VERSION="$(DYLD_FALLBACK_LIBRARY_PATH="$STAGE/wine/lib" x86 "$STAGE/wine/bin/wine" --version 2>/dev/null || echo unknown)"
cat > "$STAGE/wine/README.txt" <<README
AoE Wine CX: CodeWeavers' FOSS CrossOver wine ($WINE_VERSION), source crossover-sources-$CX_VERSION.tar.gz
(https://media.codeweavers.com/pub/crossover/source/), LGPL-2.1-or-later (share/wine, https://www.winehq.org/license),
built x86_64 wow64 for macOS (runs under Rosetta 2 on Apple Silicon) by build-cx-wine.sh in this folder.
FreeType (FTL / GPL-2) from the same sources.
$( [ "${NO_DXMT:-0}" = 0 ] && echo "DXMT $DXMT_VERSION (zlib licence, https://github.com/3Shain/dxmt) as builtin d3d11/dxgi/d3d10core/winemetal." )
winetricks $WINETRICKS_TAG (LGPL-2.1+, https://github.com/Winetricks/winetricks, share/wine/COPYING.winetricks).
$CAB_NOTE
Run it with DYLD_FALLBACK_LIBRARY_PATH=<this folder>/lib so wine finds FreeType.
README
echo "$WINE_VERSION + DXMT $( [ "${NO_DXMT:-0}" = 0 ] && echo "$DXMT_VERSION" || echo none)" > "$STAGE/wine/VERSION"

OUT="$W/aoe-wine-cx-$CX_VERSION.tar.xz"
tar -C "$STAGE" -cJf "$OUT" wine
shasum -a 256 "$OUT" | tee "$OUT.sha256"

step "checks"
cat "$STAGE/wine/VERSION"
nm -gU "$STAGE/wine/lib/wine/x86_64-unix/winemac.so" | grep -c macdrv_functions || echo "warning: no macdrv_functions in winemac.so (DXMT cannot present)"
ls "$STAGE/wine/lib/wine/i386-windows" | grep -E '^(ddraw|dplayx|d3d11|dxgi|winemetal)\.dll$' || true
du -sh "$STAGE/wine" "$OUT"
