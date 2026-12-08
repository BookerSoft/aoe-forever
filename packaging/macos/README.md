# AoE Forever for macOS

`build-app.sh` makes **AoE Forever.app** (Apple Silicon): the lobby client with its own Java runtime, plus the
Windows launcher (`gpgnet4ta.exe`, `talauncher.exe`, `replayer.exe`) in `Contents/app/natives/bin`. The client runs
the launcher, and through it the games, under Wine. The workflow `.github/workflows/launcher.yml` builds it on
every change; pushes to `main` put it on the **nightly** pre-release as `AoE-Forever-mac-aarch64.zip`.

## Installing

1. Unzip `AoE-Forever-mac-aarch64.zip` and move **AoE Forever.app** to Applications.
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
