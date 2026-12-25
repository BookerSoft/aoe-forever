# Build plan

## Facts the plan rests on
- AoE and RoR are DirectPlay 4-era games: peer-to-peer lockstep, TCP 47624 for enumeration, TCP/UDP 2300-2400 after.
- They are lobby-launchable: `HKLM\SOFTWARE\Microsoft\DirectPlay\Applications\<name>` (`Guid`, `File`,
  `CommandLine`, `Path`, `CurrentDirectory`) plus `IDirectPlayLobby::RunApplication`.
- AoE (`EMPIRES.EXE`) and RoR (`EMPIRESX.EXE`) are separate DirectPlay apps that never play each other.
- gpgnet4ta already solves launch + tunnelling for Total Annihilation, another DirectPlay game.

## What in gpgnet4ta is TA-specific
| Area | Files | Plan for AoE |
| --- | --- | --- |
| DirectPlay launch | `libs/jdplay`, `libs/dplayreg`, `libs/talaunch` | Reuse; pass AoE/RoR GUIDs |
| Tunnel | `libs/tafnet` (uses `DPlayPacket` from `libs/tapacket`) | Reuse; split generic DirectPlay parsing out of `tapacket` |
| GUID | `gpgnet4ta.cpp` derives a GUID per TA mod (UUIDv5) | Use the games' real GUIDs per game/version |
| Game state, results | `TaLobby`, `GameMonitor2`, `libs/tapacket` TA packets | Rewrite for AoE (milestone 3) |
| Replays | `libs/tareplay`, `apps/replayer` | Drop for now |
| Config | `taforever.ini.template` | Drop; AoE has none |

## Progress
- [x] Imported gpgnet4ta into `launcher/` (see `launcher/UPSTREAM.md`).
- [x] Added AoE and RoR game profiles (`launcher/libs/aoeprofile/GameProfile.h`): `--gamemod AOE|ROR` picks the exe,
  default folder, `lobby` command line and a DirectPlay registration GUID. Launcher no longer writes TA's ini or online.dll.
- [ ] Not built yet: needs Windows with Qt 5 and the DirectX SDK (April 2007), as upstream.
- [x] 2026-12-05: lobby-launched RoR host works under Wine (aoelobbytest). Needs native DirectPlay, port 47624 free (TA Forever's
  dplaysvr holds it if running), and `WINE_LARGE_ADDRESS_AWARE=1` at 4K.
- [x] Milestone 2 started: TAF server in `server/`, schema + AoE seed data in `db/`, dev stack in `stack/`.
  Login and hosting a `ror` game work against the dev stack (`stack/smoke_test.py`).
- [x] 2026-12-07: client installs AoE and RoR from the user's own CD/DVD (files, registry, DirectPlay registration);
  see `docs/CD-INSTALL.md`.
- [x] 2026-12-11: AoE II: The Age of Kings and The Conquerors from disc (cabinet reader with LZX), plus the community
  patches (UPatch HD for RoR, 2.1.2 for AoE II) from the `game-patches` release.
- [ ] Game-state monitoring (`GameMonitor2`, `tapacket`) still parses TA packets; replace in milestone 3.

## Milestones
1. **Launch and tunnel (gpgnet4aoe).** Fork gpgnet4ta into `launcher/`, strip TA-specific parts, add AoE and RoR
   game profiles. Done when two PCs host and join an RoR game through the launcher with no port forwarding.
   - 1a. ~~Collect real `DirectPlay\Applications` entries~~ Done 2026-12-05: AoE `{3422E982-1A89-11d1-B093-00A024C74776}`,
     RoR `{8701C5C1-337B-11d2-839B-00609707F508}`, command line `lobby` (from an AoE 1.0b + RoR/UPatch HD install under Wine).
   - 1b. Test plain lobby launch (talauncher) on Windows 10/11 with DirectPlay enabled.
   - 1c. Test the tunnel between two machines, then behind NAT.
2. **Lobby.** Stand up TAF's server/api/db stack (taf-stack) with AoE and RoR as game types; fork the client and
   point it at gpgnet4aoe.
3. **Results and ratings.** Detect game end and winners from AoE's packets or memory; feed TrueSkill.
4. **Polish.** Installer that enables DirectPlay, registers GUIDs, detects game version and mods; Wine/macOS testing.

## Open questions
- Which build first: RoR 1.0A or UPatch HD? (Default: RoR 1.0A, then UPatch HD.)
- Test machines: milestone 1 needs at least one Windows PC (or Wine) with AoE/RoR installed.
