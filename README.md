# desert-supply

Operational simulation of the 1940-43 desert war in North Africa where supply is the real enemy. Plain Ada core, compiled natively and to WebAssembly.

Status: step 1, the logistics kernel. Depots and supply points, weekly stores issue, water, fuel and ammunition use per unit and stage (three stages per week), weekly fuel and water losses, and a CSV value loader where every number names its source (`hist` with a source key and page, or `own` with a derivation). There is no map, combat or page yet.

- Design: `docs/SYSTEM.md` (German)
- Sources of every `hist` value: `SOURCES.md`; reasons for `own` values: `docs/BALANCE.md`
- Values: `data/*.csv`, embedded into `src/ds-embedded.ads` by `python3 tools/gen_data.py`

## Test

```
./run-tests.sh                                                   # gnatmake on PATH, else gnatmake-14
GNATMAKE=/workspace/gnat123/bin/gnatmake ./run-tests.sh          # GNAT 12.3
SKIP_WASM=1 ./run-tests.sh                                       # without AdaWebPack (says so)
```

One line per suite, `smoke ok` last; the exit code is the verdict. The wasm build (`./build.sh`) needs AdaWebPack 24 in `~/toolchains/adawebpack-24` and `wasm-ld`. Long runs: `setsid nohup sh tools/gates.sh >/dev/null 2>&1 &` (gates in `tools/gates.list`).
