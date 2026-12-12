# Glossary

Term, meaning, identifier in code, data and UI. A new domain term goes here first; no synonyms for a listed term (D-034).

| Term | Meaning | Identifier |
| --- | --- | --- |
| Good | one of the four supplies the game tracks | `Ds.Types.Good`: `Water`, `Fuel`, `Ammo`, `Stores` |
| Stores | everything a unit needs that is not water, fuel or ammunition, mostly food; issued once a week | `Stores`, `stores_man_day` |
| Amount | a quantity of a good in whole grams | `Ds.Types.Amount` |
| Depot | a place that holds a stock of every good for one side in one hex | `Ds.State.Depot_Rec`, `Depot_Id` |
| Supply point | a depot seen from a unit: the unit of the same side in the same hex draws from it | `Ds.Supply.Draw` |
| Unit | a formation with men, soft vehicles, tanks and guns | `Ds.State.Unit_Rec`, `Unit_Id` |
| Soft vehicle | a vehicle without armour: truck, car, tractor | `Soft` |
| Draw | a unit takes a good from the supply points in its hex; what they cannot give is recorded as a shortfall | `Ds.Supply.Draw`, `Unit_Rec.Short` |
| Shortfall | the part of a need no supply point could give; never hidden or capped | `Short` |
| Stage | one of three parts of a week, of 2, 2 and 3 days | `Ds.Types.Stage_No`, `stage_days` |
| Week | one turn: three stages | `Ds.State.Game.Week` |
| Ledger | per side and good: start + inflow = held + consumed + lost | `Ds.State.Ledger`, `Ds.State.Balanced` |
| Loss | fuel and water held in depots lost to evaporation and spillage each week | `Ds.Supply.Weekly_Losses`, `loss_week` |
| Flimsy period | the span in which the Commonwealth carried fuel in thin 4-gallon tins and lost more | `loss_week_early`, `early_from`, `early_to` |
| Source | where a data value comes from: `hist` (a published history, with page) or `own` (our design value, with a derivation) | `Ds.Types.Source_Kind`, column `source` |
| Source ref | the key and page for `hist`, the note number for `own` | column `source_ref`, `SOURCES.md`, `docs/BALANCE.md` |
| Hash | FNV-1a over the whole state, equal on native and wasm | `Ds.State.Hash`, `ds_hash_hi`, `ds_hash_lo` |
| Test scenario | three hexes, three depots, two formations; stand-in movement and firing | `Ds.Testbed` |
| Hex | one cell of the map, 8 km across | `Hex_Id`, `hex_km` |
| Test page | the single-file page `docs/index.html` that runs the wasm kernel and shows its state | `web/template.html`, `build.sh --page` |
| Report | the JSON file of the page's current state that F9 or the Report button writes (poncelet-report v1) | `buildReport`, `btnReport` |
| Debug | the visible toggle that shows the raw state and the last events on the page | `btnDebug`, `#dbg` |
| Stamp | `vMAJOR.MINOR bYYYYMMDD-HHMM <short-sha>`, shown on the page and in `docs/version.txt` | `#stamp`, `version.txt` |
