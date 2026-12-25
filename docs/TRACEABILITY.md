| Master section | Implementation | Regression |
|---|---|---|
| §04 Architecture | `game/domain/session.gd`, `game/app/app_root.gd` | stale revision |
| §05 Catalog | `game/domain/catalog.gd` | Arclet fit |
| §07 Diagnostics | `game/domain/machine_sim.gd` | D01/D02 |
| §08 Career | `game/domain/session.gd`, `game/bench/workshop.gd` | C01/C03 |
| §11 Persistence | `game/storage/save_store.gd` | S01/S03 |
| §12 M1 | `game/bench/workshop.gd` | first playable |
| §13 Regressions | `game/tests/run_all.gd` | A01-A06/D01-D04/C01-C03/S01-S03/U01 |
| §10–§11 Assets & saves | `licenses/ASSETS.csv`, `game/storage/save_store.gd` | S01–S03 |
| §06–§09 Replay and presentation | `game/domain/assembly_rules.gd`, `game/domain/wiring_rules.gd`, `game/app/main.gd`, `game/bench/workshop.gd` | Authored-job command replay, settings roundtrip |
| §11 Restart safety | `game/bench/workshop.gd`, `game/storage/save_store.gd` | Powered-off restart recovery |
