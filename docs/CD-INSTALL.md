# Installing the original games from CD/DVD

The client can install Age of Empires (1997) and The Rise of Rome from the user's own discs (or a folder copied from
one), so the lobby can launch them. Nothing is downloaded or shipped: every game file is read from the disc.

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

## What the lobby does instead

Native, not shelling out: running the 1997 setup on Windows 10/11 or Wine works poorly (16-bit-era DirectX
installers, Program Files permissions, no progress or result for the lobby), and the script is simple enough to
replicate. `com.faforever.client.aoe.disc`:

- `DiscLocator` finds the setups on mounted drives (Windows drive letters, `/Volumes/*`, `/media`, `/run/media`,
  `/mnt`), up to two folders deep for compilation discs (e.g. `aoe1ror\uk`), ignoring name case.
- `DiscInstaller` copies the manifest's files (Typical or Full), creates the folders, applies RoR's 1.0b update only
  when AoE is installed in the same run (so UPatch or later patches are not downgraded), and writes the registry values
  above. AoE is installed before RoR; RoR alone needs AoE in the chosen folder.
- Windows (`WindowsIntegration`): default folder `C:\Games\Age of Empires` (writable, unlike Program Files). One UAC
  prompt runs `reg import … /reg:32` for HKLM and `dism /online /enable-feature /featurename:DirectPlay /all` in
  place of DPLAY50A. HKCU values and fonts need no elevation (fonts go to the per-user font folder).
- Wine (`WineIntegration`, macOS/Linux): uses `WINEPREFIX` (default `~/.wine`) and `AOEF_WINE`. Default folder is the
  prefix's `Program Files (x86)\Microsoft Games\Age of Empires`. Registry goes through `wine reg import`, naming
  `Wow6432Node` explicitly in 64-bit prefixes. If no drive letter maps the disc, it maps the next free one and marks it
  `cdrom` so the old executables' CD check sees a CD-ROM. Warns when `winetricks directplay` has not been run.
- Not done: Indeo codec (Windows disables it for security; cinematics may not play), Start menu icons, uninstaller,
  registration, `PID`.

The game install dialog shows **Install from CD/DVD...** for the `aoe` and `ror` game types. When both discs (or a
combined disc) are found, both games are installed and both game types get their executable set.
