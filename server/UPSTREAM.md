# Upstream

Imported from [ta-forever/server](https://github.com/ta-forever/server) at
`9a22dc6493a44d9e766dcf0be8bf90917c119871` (2026-04-04). GPL-3.0, like upstream
(the rest of this repo keeps its own licences).

AoE Forever changes:
- Default featured mod is `ror` (`server/games/typedefs.py`).
- Galactic War (TA campaign) disabled: `GALACTIC_WAR_GALAXIES = []`.
- TA demo upload to tademos.xyz disabled by default.
- IRC bridge is skipped when `IRC_HOSTSTRING` is empty.
