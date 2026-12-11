# Installing the original games from CD/DVD

The client can install Age of Empires (1997), The Rise of Rome, Age of Empires II: The Age of Kings and The Conquerors
from the user's own discs (or a folder copied from one), so the lobby can launch them. No game file is downloaded or
shipped: every game file is read from the disc. Afterwards it can download and run the community patch for Rise of Rome
(UPatch HD) and for Age of Empires II (2.1.2); see [Patches](#patches).

## What the original setups do (static analysis)

**AOESETUP.EXE** (Age of Empires, PE32, built 1997-12-09, SHA-256 `d0de6701…f77`) is not InstallShield or MS ACME. It is
Microsoft/Ensemble's own scripted setup engine: the program carries its script as resources (`SETUPCOMMAND` = opcode
per step, `COMMANDDATA` = that step's arguments, 287 steps) and takes its texts, including the long file names, from
`SETUPENU.DLL` on the disc (`%STRINGn` in the script = string `500+n`). It imports `LZ32` (LZCopy) and contains a
cabinet (`MSCF`) reader, but the disc's game files are stored plain in `GAME\`.

Its script, decoded:

| Step | What it does |
| --- | --- |
| Folders | `savegame`, `avi`, `data`, `campaign`, `scenario`, `sound`, `learn`, `help` under the install folder |
| Copy (235 files) | `GAME\…` to the install folder, renaming 8.3 names to long ones (`GAME\DATA\AGGRES_1.PER` → `Data\aggressive 3 attackers.per`). Group 1 = Typical, group 2 = Full only (cinematics in `AVI`, spoken help). Full list: `client/src/main/resources/aoe/disc/aoe.manifest` |
| Setup files | `SETUPENU.DLL`, and itself as `UNINSTAL.EXE` |
| System files | Indeo 4.1 codec (`system\indeo\ir41_*.dll`) into the system folder + `Drivers32` `VIDC.IV41`; fonts Arial, Comic Sans, Copperplate Gothic from `system\fonts` if missing |
| Registry | `HKLM\SOFTWARE\Microsoft\Games\Age of Empires\1.00`: `CDPath` (the disc folder), `PID`, `InstallType` (installed groups), `InstallationDirectory`, `Version`=`1.0a`, `Zone`, plus `VersionType`=`RetailVersion`; `HKCU\SOFTWARE\Microsoft\Games\Age of Empires` |
| DirectPlay | `HKLM\SOFTWARE\Microsoft\DirectPlay\Applications\Age of Empires`: `Guid`={3422E982-1A89-11d1-B093-00A024C74776}, `File`=Empires.Exe, `CommandLine`=lobby, `Path`, `CurrentDirectory` |
| DirectX | Checks DirectX/DirectPlay versions; runs `DIRECTX\DPLAY50A /Q:A /R:N` (DirectPlay 5.0a) or DirectX 5 setup |
| Other | Start menu icon, Registration Wizard, uninstall clean-up rules |
| CD check | No volume-label or key check in setup; it records `CDPath`. The 1.0/1.0a executables look for the CD at play time |

**Rise of Rome**: its setup (also named `AOESETUP.EXE` on its disc) uses a newer version of the same engine with the
script in one `SETUPBINARY/SETUPDATA` resource. We read it from `Uninstx.Exe`, which is a copy of the setup engine left
in an installed game folder, with names from `SETUPEXP.DLL`. It requires Age of Empires in the same folder and:

- copies `GAME\EMPIRESX.EXE`, `GAME\LANGUA_1.DLL` → `languagex.dll`, `GAME\DATA2\…` (long AI names), four campaigns,
  the `X*.MID` music and two AVIs (`ror.manifest`);
- applies the Age of Empires **1.0b** update from `PATCH\` (`empires.exe`, `language.dll`) and sets AoE's `Version` to `1.0b`;
- writes `HKLM\SOFTWARE\Microsoft\Microsoft Games\Age of Empires Expansion\1.0` (`EXE Path`, `InstalledGroup`,
  `LangID`, `PID`, `Version`=1.0, `VersionType`, `Zone`);
- registers `DirectPlay\Applications\Age of Empires Expansion`: `Guid`={8701C5C1-337B-11d2-839B-00609707F508},
  `File`=EmpiresX.Exe, `CommandLine`=lobby, `Path`, `CurrentDirectory`.

These match a real install (AoE 1.0b + RoR under Wine; the 32-bit keys appear under `Wow6432Node`).

**Age of Empires II** (`AOESETUP.EXE` on the AoK disc, `AOCSetup.Exe` on the Conquerors disc) uses the same engine
as Rise of Rome; the scripts were read from `UNINSTAL.EXE` / `UNINSTALX.EXE` in an installed folder. Script entries are
`source|target|group|-1`:

- Sources under `game\` are plain files on the disc. All others are members of the disc's cabinet (`game\Empires2.Cab`
  on AoK, `MSGAME.CAB` on AoC) or files in the disc root (the Indeo 5 codec `System\Indeo\ir50_32.dll`, fonts in
  `system\fonts`). Lists: `aok.manifest` (806 entries) and `aoc.manifest` (590).
- Groups are bit masks: AoK 1 = Typical, 4 = Full only (videos, music); AoC 1, 2 = Full only, 3 = both. A Typical
  install takes entries with bit 1, a Full install all of them.
- The Conquerors install into the Age of Kings folder (`age2_x1\age2_x1.exe`) and replace some of its data files.
- Registry: `HKLM\SOFTWARE\Microsoft\Microsoft Games\Age of Empires\2.0` (`CDPath`, `EXE Path`,
  `InstallationDirectory`, `InstallType`, `InstalledGroup`, `LangID`, `Version`=2.0a, `VersionType`, `Zone`) and
  `…\Age of Empires II: The Conquerors Expansion\1.0` (`CDPath`, `EXE Path`, `InstalledGroup`, `LangID`,
  `Version`=1.0A, …; HKCU `…\1.0\dummykey`).
- DirectPlay: `Age of Empires II` (`Guid`={FB69A260-5031-11d3-A2D4-006097BA6550}, `File`=Empires2.ICD,
  `Launcher`=Empires2.Exe) and `Age of Empires II - The Conquerors Expansion` (`Guid`={5DE93F3F-FC90-4ee1-AE5A-63DAFA055950},
  `File`=`\age2_x1.icd`, `Launcher`=`\age2_x1.Exe`, `Path`=install folder`\Age2_X1`), `CommandLine`=lobby.
- Indeo 5: `ir50_32.dll` into the 32-bit system folder and `Drivers32` `VIDC.IV50`=ir50_32.dll; without it the videos
  fail with an MCI error.

**SafeDisc**: the AoK and AoC executables on the discs are SafeDisc protected (`.ICD`, `clcd32.dll`, `secdrv.sys`).
Windows 10/11 and Wine do not run SafeDisc, so the disc's executables will not start as they are. Patch 2.1.2 does not
replace them. For The Conquerors, UserPatch 1.5 (applied after 2.1.2) writes a new `age2_x1.exe`; The Age of Kings'
`EMPIRES2.EXE` stays as it is on the disc. The lobby itself does not bypass the protection.

## What the lobby does instead

Native, not shelling out: running the 1997 setup on Windows 10/11 or Wine works poorly (16-bit-era DirectX
installers, Program Files permissions, no progress or result for the lobby), and the script is simple enough to
replicate. `com.faforever.client.aoe.disc`:

- `DiscLocator` finds the setups on mounted drives (Windows drive letters, `/Volumes/*`, `/media`, `/run/media`,
  `/mnt`), up to two folders deep for compilation discs (e.g. `aoe1ror\uk`), ignoring name case.
- `CabArchive` (with `LzxDecoder`, ported from libmspack's LZX decoder) reads the AoE II cabinets: stored, MSZIP and
  LZX folders, each folder decoded once.
- `DiscInstaller` copies the manifest's files (Typical or Full) from the disc or its cabinet, creates the folders, applies RoR's 1.0b update only
  when AoE is installed in the same run (so UPatch or later patches are not downgraded), and writes the registry values
  above. AoE is installed before RoR; RoR alone needs AoE in the chosen folder.
- Windows (`WindowsIntegration`): default folder `C:\Games\Age of Empires` (writable, unlike Program Files). One UAC
  prompt runs `reg import … /reg:32` for HKLM and `dism /online /enable-feature /featurename:DirectPlay /all` in
  place of DPLAY50A. HKCU values and fonts need no elevation (fonts go to the per-user font folder).
- Wine (`WineIntegration`, macOS/Linux): uses the lobby's Wine prefix (`WinePrefixSetup.prefix()`) and wine. Default
  folder is the prefix's `Program Files (x86)\Microsoft Games\Age of Empires` (or `Age of Empires II`). Installs the
  Indeo 5 codec and its `Drivers32` value, plus a `native,builtin` DLL override. Registry goes through `wine reg import`, naming
  `Wow6432Node` explicitly in 64-bit prefixes. If no drive letter maps the disc, it maps the next free one and marks it
  `cdrom` so the old executables' CD check sees a CD-ROM. Warns when `winetricks directplay` has not been run.
- Not done: Indeo codecs on Windows (Windows disables them for security; videos are skipped), Start menu icons,
  uninstaller, registration, `PID`.

The game install dialog shows **Install from CD/DVD...** for the `aoe`, `ror`, `aok` and `aoc` game types. When both
discs of a game (or a combined disc) are found, both are installed into one folder and both game types get their
executable set.

## Patches

With **Then download and install the community patch** ticked (the default), the install continues with:

| Game | Patch | Installer |
| --- | --- | --- |
| Rise of Rome only | UPatch HD 1.2-R4 | `UPatch-HD-1.2-R4-Setup.exe` |
| Age of Kings / Conquerors only (run once for the shared folder) | Age of Empires II patch 2.1.2 | `Aoe2Patch212.exe` |
| The Conquerors, after 2.1.2 | UserPatch 1.5 | `UserPatch-1.5.zip` (holds `UserPatch/SetupAoC.exe`) |

Age of Empires alone gets no patch. UPatch HD and 2.1.2 are Inno Setup installers; UserPatch is a zip holding its SetupAoC.exe.
All are hosted on this repository's
[`game-patches` release](https://github.com/BookerSoft/aoe-forever/releases/tag/game-patches), with the original ModDB
mirror links (which expire) as fallbacks; see `client/src/main/resources/aoe/disc/patches.properties`. A download is
used only if its SHA-256 matches, also when it is a .zip holding the installer, and is cached in
`~/.aoe-forever/patches`. The Inno installers run with `/SILENT /SUPPRESSMSGBOXES /NORESTART /SP- /DIR=<game folder>`, UserPatch's
SetupAoC.exe (checked against its own SHA-256) is unpacked, copied into the game folder and run there with `-i`
("install all fixes and features of the v1.5 update", per its Readme), then removed. It needs a v1.0c `age2_x1.exe`
and refuses others. Not yet tried on a real install. All installers run in their own folder,
on Windows through one UAC prompt, elsewhere with the lobby's wine in its prefix. If no source works, the lobby asks
for a copy the user downloaded. UPatch HD's setup also offers the .NET 4 client profile, which may not install under
Wine.
