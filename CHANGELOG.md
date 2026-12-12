# Changelog

## v0.1 (2026-12-12, not released)
- Every data value is `hist` (source key and page) or `own` (derivation in `docs/BALANCE.md`); the loader refuses any other source.
- Step 1 logistics kernel: `Ds.Types`, `Ds.Dice`, `Ds.Calendar`, `Ds.Data`, `Ds.State` (with FNV-1a hash), `Ds.Supply`, `Ds.Testbed`, `Ds.Api` (wasm exports).
- Data: `data/consumption.csv` (hist and own values, each with a source reference) and `data/scenario_test.csv` (own test values).
- Test page `docs/index.html`: four languages, sound toggle, reduced motion, stamp and `version.txt`, F9 report (poncelet-report v1), Debug button; state read-out exports in `Ds.Api`.
- Docs gate (`tools/check_docs.sh`), glossary, release-channel and feedback files.
- Tests: unit, data, invariants, determinism, pinned hashes, native vs wasm hash match, banned-name check.
