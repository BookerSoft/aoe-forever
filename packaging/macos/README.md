# AoE Forever for macOS

`build-app.sh` makes **AoE Forever.app** (Apple Silicon): the lobby client with its own Java runtime, plus the
Windows launcher (`gpgnet4ta.exe`, `talauncher.exe`, `replayer.exe`) in `Contents/app/natives/bin`. The client runs
the launcher, and through it the games, under Wine. The workflow `.github/workflows/launcher.yml` builds it on
every change; pushes to `main` put it on the **nightly** pre-release as `AoE-Forever-mac-aarch64.zip`.

## Installing

1. Unzip `AoE-Forever-mac-aarch64.zip` and move **AoE Forever.app** to Applications.
2. The app is not notarized: the first time, right-click it and choose **Open**
   (or run `xattr -dr com.apple.quarantine "/Applications/AoE Forever.app"`).

## Wine

The client needs a Wine with native DirectPlay installed in the bottle that holds the games. It picks:

- **Wine binary**: `AOEF_WINE`, else `wine=` in `~/.aoe-forever/wine.properties`, else Tequila's wine, Wine Stable,
  Homebrew's `wine`, else `wine` on the PATH.
- **Bottle**: `WINEPREFIX`, else `prefix=` in `~/.aoe-forever/wine.properties`, else the only Tequila bottle.

The client writes a commented `~/.aoe-forever/wine.properties` the first time it needs Wine. Example:

```properties
wine=/path/to/wine/bin/wine
prefix=/Volumes/Games/94565E90-BDA5-47BD-B155-2BB7A1BC1738
```

`WINE_LARGE_ADDRESS_AWARE=1` is always set (the games need it at 4K).

## Windows

`packaging/windows/build-app.ps1` makes `AoE-Forever-win-x64.zip`: unzip it anywhere and run **AoE Forever.exe**
(Java is included). The launcher alone is `AoE-Forever-launcher-win-x86.zip`.
