# Upstream

Imported from [ta-forever/downlords-taf-client](https://github.com/ta-forever/downlords-taf-client) at
`ee7e2a7186e7df0e3e18afd2fcf1c4f4d7317c5a` (2026-11-30). MIT, like upstream. Upstream's `.github/` was dropped
(see `.github/workflows/client.yml` at the repo root).

AoE Forever changes so far:
- `src/main/resources/application-dev.yml`: points at the local dev stack (`CLIENT_PROFILE=dev`).
- `fxstage/build.gradle`: Lombok 1.18.32 so it compiles on JDK 21 too.
- `build.gradle`: accept `mac` / `mac-aarch64` JavaFX platforms (launcher runs under Wine there).
- `fa/WineSupport.java`: launcher exes run under Wine on Linux/macOS (`AOEF_WINE`, `WINEPREFIX`); gpgnet4ta is always the Windows build.
