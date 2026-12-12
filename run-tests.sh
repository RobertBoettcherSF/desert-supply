#!/bin/sh
# The one entry point (FLEET-RULES): native build with -gnata -gnatwa
# -gnatwe and a static runtime, every suite, native vs wasm hash match
# (D-027), banned-name check; one line per suite, "smoke ok" last, and the
# exit code is the verdict. GNATMAKE picks the compiler, e.g.
#   GNATMAKE=/workspace/gnat123/bin/gnatmake ./run-tests.sh
# SKIP_WASM=1 skips the wasm build and says so (for a machine without
# AdaWebPack); the default is to build it.
set -e
cd "$(dirname "$0")"
if [ -n "${GNATMAKE:-}" ]; then GM=$GNATMAKE
elif command -v gnatmake >/dev/null 2>&1; then GM=gnatmake
elif command -v gnatmake-14 >/dev/null 2>&1; then GM=gnatmake-14
else echo "gnatmake (GNAT 12.3 or 14) not found; set GNATMAKE" >&2; exit 1; fi
echo "compiler: $($GM --version | head -1)"
python3 tools/gen_data.py --check
rm -rf obj/native
mkdir -p obj/native
$GM -q -gnat2022 -gnata -gnatwa -gnatwe -O1 -D obj/native -Isrc -Isrc/wasm \
  tests/ds_check.adb -o obj/native/ds_check -bargs -static
if ldd obj/native/ds_check 2>/dev/null | grep -q libgnat; then
  echo "libgnat is dynamically linked" >&2; exit 1
fi
for M in unit data invariants determinism; do
  ./obj/native/ds_check $M
done
./obj/native/ds_check hash > obj/native-hash.txt
if ! cmp -s obj/native-hash.txt tests/fixtures/hash.expect; then
  echo "hash lines differ from tests/fixtures/hash.expect:" >&2
  diff tests/fixtures/hash.expect obj/native-hash.txt | head -6 >&2
  exit 1
fi
echo "hash ok: $(grep -c '^W ' obj/native-hash.txt) pinned state hashes (5 seeds x weeks 0-12, all balanced)"
if [ "${SKIP_WASM:-0}" = 1 ]; then
  echo "wasm skipped (SKIP_WASM=1): no native vs wasm comparison in this run"
else
  ./build.sh
  node tools/wasm_check.mjs obj/wasm/ds.wasm > obj/wasm-hash.txt
  if ! cmp -s obj/native-hash.txt obj/wasm-hash.txt; then
    echo "native and wasm hashes differ:" >&2
    diff obj/native-hash.txt obj/wasm-hash.txt | head -6 >&2
    exit 1
  fi
  echo "wasm hash ok: $(grep -c '^W ' obj/wasm-hash.txt) lines identical to native"
fi
node tools/check_clean.mjs
echo "smoke ok"
