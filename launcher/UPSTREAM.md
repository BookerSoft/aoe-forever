# Upstream

`launcher/` is a fork of [ta-forever/gpgnet4ta](https://github.com/ta-forever/gpgnet4ta) (MIT, (c) 2021 Alex Lowe),
imported at commit `72d9d419731b73eef94e50c1e1a53eb54753f48e` (2026-07-26). See `LICENSE`.

Left out of the import:
- `online.dll`: a prebuilt Total Annihilation binary, not needed for AoE.
- the `libcommuni` git submodule (optional IRC support, `ENABLE_IRC=OFF` by default). Re-add with
  `git submodule add https://github.com/communi/libcommuni.git launcher/libcommuni` if in-game IRC is wanted.

Changes for Age of Empires are listed in `../docs/PLAN.md` and in commit history.
