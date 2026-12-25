# AoE Forever for macOS

`build-app.sh` makes **AoE Forever.app** for the Mac it runs on (Apple Silicon or Intel): the lobby client with its own Java runtime, plus the
Windows launcher (`gpgnet4ta.exe`, `talauncher.exe`, `replayer.exe`) in `Contents/app/natives/bin`. The client runs
the launcher, and through it the games, under Wine. The workflow `.github/workflows/launcher.yml` builds it on
every change, once on Apple Silicon and once on Intel; pushes to `main` put both on the **nightly** pre-release as
`AoE-Forever-mac-aarch64.zip` (Apple Silicon) and `AoE-Forever-mac-x64.zip` (Intel). The bundled wine is x86_64, so
it runs natively on Intel and under Rosetta 2 on Apple Silicon.

## Installing

1. Unzip `AoE-Forever-mac-aarch64.zip` (Apple Silicon) or `AoE-Forever-mac-x64.zip` (Intel) and move **AoE Forever.app** to Applications.
2. Builds without a Developer ID are signed ad hoc: the first time, right-click the app and choose **Open**
   (or run `xattr -dr com.apple.quarantine "/Applications/AoE Forever.app"`). Notarized builds open normally.

## Signing and notarization

Every build is signed. Without the secrets below it is signed ad hoc, which Apple Silicon needs to run it at
all. To ship a build that opens without a Gatekeeper warning, add these repository secrets
(Settings > Secrets and variables > Actions). This needs a paid Apple Developer Program membership.

| Secret | What it is |
| --- | --- |
| `MACOS_CERT_P12` | A **Developer ID Application** certificate with its private key, exported from Keychain Access as .p12, then base64: `base64 -i cert.p12 \| pbcopy` |
| `MACOS_CERT_PASSWORD` | The password you gave the .p12 when exporting it |
| `APPLE_ID` | The Apple ID email of the developer account |
| `APPLE_APP_PASSWORD` | An app-specific password for that Apple ID (appleid.apple.com > Sign-In and Security > App-Specific Passwords) |
| `APPLE_TEAM_ID` | The 10-character Team ID (developer.apple.com > Membership details) |

With only the first two, the app is signed with the Developer ID and the hardened runtime but not notarized.
With all five it is also notarized and stapled. The entitlements the Java runtime needs are in
`entitlements.plist`.

## Wine

**AoE Wine CX.** The app brings its own Wine, built the same way as TA Forever's (taf-arm64): CodeWeavers'
open-source CrossOver wine (`crossover-sources-26.3.0`, LGPL), x86_64 wow64 so it runs under Rosetta 2, with DXMT
(Direct3D 11 on Metal), winetricks and cabextract. `tools/macos/build-cx-wine.sh` builds it; the
**AoE Wine CX** workflow (`.github/workflows/cx-wine.yml`, Intel macOS runner, about an hour) runs it when the
script changes and keeps the result as the pre-release `aoe-wine-cx-26.3.0`. The Mac app job downloads it from there
and puts it in `Contents/app/natives/wine`. `build-app.sh` run on a Mac downloads the same release unless
`AOEF_WINE_TARBALL` names a tarball (`none`: no Wine). Each app build puts winetricks' current `master` in
`Contents/MacOS/winetricks`, where the client looks first (the commit is noted in `wine/README.txt`;
`AOEF_WINETRICKS_REF=<branch or tag>` picks another, `bundled` keeps the release in the Wine build). cabextract stays
in `wine/bin`. Without that release the app is still built, with no Wine of its own.

To build it on a Mac instead: `brew install bison flex pkgconf mingw-w64 cabextract cmake`, then
`tools/macos/build-cx-wine.sh ~/wine-build` (on Apple Silicon it runs configure and make under Rosetta), and package
with `AOEF_WINE_TARBALL=~/wine-build/aoe-wine-cx-26.3.0.tar.xz packaging/macos/build-app.sh ...`. Without
`AOEF_WINE_TARBALL`, `build-app.sh` downloads the published release.

**Which Wine and bottle.** The client picks:

- **Wine binary**: `AOEF_WINE`, else `wine=` in `~/.aoe-forever/wine.properties`, else the bundled AoE Wine CX,
  else Tequila's wine, Wine Stable, Homebrew's `wine`, else `wine` on the PATH.
- **Bottle**: `WINEPREFIX`, else `prefix=` in `~/.aoe-forever/wine.properties`, else the client's own bottle,
  which it creates: `~/.wine-aoef-cx` with the bundled Wine, `~/.wine-aoef` with any other Wine (Mac and Linux).

When it uses its own bottle, the client creates it and installs Microsoft's DirectPlay (`winetricks directplay`,
which downloads DirectX's redistributable the first time) in the background when it starts. A bottle in the old
place, `~/.aoe-forever/wine-prefix`, is moved to `~/.wine-aoef-cx`. Install the games into
that bottle, or point `prefix=` at the bottle that already has them. Example:

```properties
prefix=/Volumes/Games/94565E90-BDA5-47BD-B155-2BB7A1BC1738
```

**Settings > Wine settings** shows the Wine and bottle in use, sets the bottle up (DirectPlay) and opens winecfg,
and has a tab per game: Age of Empires, The Rise of Rome, Age of Empires II and The Conquerors. Per game:

| Setting | How it applies |
| --- | --- |
| Large address aware (default on) | `WINE_LARGE_ADDRESS_AWARE=1` when that game is played (AoE needs it at 4K) |
| Synchronization (off, esync, msync) | `WINEESYNC` / `WINEMSYNC` when that game is played |
| Metal performance HUD | `MTL_HUD_ENABLED=1` when that game is played |
| Windows version | Wine's per-application setting for the game's exe (`HKCU\Software\Wine\AppDefaults\<exe>`), on Save |
| Virtual desktop and its size | the same, `...\<exe>\Explorer` `Desktop` |
| DirectDraw renderer (OpenGL, GDI, Vulkan) | the same, `...\<exe>\Direct3D` `renderer` |
| Full screen takes over the display | the same, `...\<exe>\Mac Driver` `CaptureDisplaysForFullscreen` |

The per-game choices are kept in `~/.aoe-forever/wine-games.properties`.

## Windows

`packaging/windows/build-app.ps1` makes `AoE-Forever-win-x64.zip`: unzip it anywhere and run **AoE Forever.exe**
(Java is included). The launcher alone is `AoE-Forever-launcher-win-x86.zip`.
