# desert-supply

Operational simulation of the 1940-43 desert war in North Africa where supply is the real enemy. Plain Ada core, compiled natively and to WebAssembly.

Status: step 1, the logistics kernel. Depots and supply points, weekly stores issue, water, fuel and ammunition use per unit and stage (three stages per week), weekly fuel and water losses, and a CSV value loader where every number names its source (`hist` with a source key and page, or `own` with a derivation). There is no map or combat yet. A small test page (`docs/index.html`, four languages, sound toggle, Debug button, F9 report) runs the kernel in the browser and shows its state and hash.

- Test page (pinned to commit 74ce20d, one file with the wasm inside): https://rawcdn.githack.com/RobertBoettcherSF/desert-supply/74ce20dc395d4908ae4df80466cc5c9028f8fb52/docs/index.html
- Design: `docs/SYSTEM.md` (German)
- Sources of every `hist` value: `SOURCES.md`; reasons for `own` values: `docs/BALANCE.md`
- Release channels and feedback log: `docs/RELEASE-CHANNELS.md`, `docs/FEEDBACK.md`; glossary: `docs/GLOSSARY.md`
- Values: `data/*.csv`, embedded into `src/ds-embedded.ads` by `python3 tools/gen_data.py`

## Test

```
./run-tests.sh                                                   # gnatmake on PATH, else gnatmake-14
GNATMAKE=/workspace/gnat123/bin/gnatmake ./run-tests.sh          # GNAT 12.3
SKIP_WASM=1 ./run-tests.sh                                       # without AdaWebPack (says so)
```

One line per suite, `smoke ok` last; the exit code is the verdict. The wasm build (`./build.sh`, and `./build.sh --page` for `docs/index.html`) needs AdaWebPack 24 in `~/toolchains/adawebpack-24` and `wasm-ld`. Long runs: `setsid nohup sh tools/gates.sh >/dev/null 2>&1 &` (gates in `tools/gates.list`).
