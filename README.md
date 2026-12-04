# aoe-forever

An internet lobby for classic **Age of Empires** (1997) and **The Rise of Rome** (1998), modelled on
[TA Forever](https://www.taforever.com/) and Forged Alliance Forever.

Players run a desktop client, join rooms on our lobby server, and the client launches the game through the
DirectPlay lobby API. A launcher process proxies the game's DirectPlay traffic on localhost and carries it over
the ICE adapter (direct UDP, hole punching, relay fallback), so nobody has to forward ports.

## Components

| Component | Based on | Status |
| --- | --- | --- |
| `launcher/` (gpgnet4aoe) | [ta-forever/gpgnet4ta](https://github.com/ta-forever/gpgnet4ta) (C++, Qt, MIT) | Planned: milestone 1 |
| Lobby server | [ta-forever/server](https://github.com/ta-forever/server) (Python, GPL-3.0) | Planned: milestone 2 |
| Desktop client | [ta-forever/downlords-taf-client](https://github.com/ta-forever/downlords-taf-client) (Java, MIT) | Planned: milestone 2 |
| ICE adapter | FAF / TAF java-ice-adapter | Reuse as-is |

See [docs/PLAN.md](docs/PLAN.md) for milestones and [the research report](https://claude.ai/artifact/3gFHh1e3c33x1GnDo393g7)
for background.
