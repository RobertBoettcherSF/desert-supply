# Changelog

## v0.1 (2026-12-12, not released)
- Step 1 logistics kernel: `Ds.Types`, `Ds.Dice`, `Ds.Calendar`, `Ds.Data`, `Ds.State` (with FNV-1a hash), `Ds.Supply`, `Ds.Testbed`, `Ds.Api` (wasm exports).
- Data: `data/consumption.csv` (hist and own values, each with a source reference) and `data/scenario_test.csv` (own test values).
- Tests: unit, data, invariants, determinism, pinned hashes, native vs wasm hash match, banned-name check.
