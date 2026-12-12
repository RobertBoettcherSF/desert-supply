#!/bin/sh
# Builds the Ada core to WebAssembly with AdaWebPack (D-006) and -gnatp
# (D-027): obj/wasm/ds.wasm. There is no page yet (step 1 is the kernel);
# the page with stamp and version.txt (D-005, D-025) comes with the UI.
# Never downloads a toolchain (D-016).
set -e
cd "$(dirname "$0")"
ADAWEBPACK=${ADAWEBPACK:-$HOME/toolchains/adawebpack-24}
CC=$ADAWEBPACK/usr/bin/llvm-gcc
RTS=$ADAWEBPACK/usr/lib/rts-native
[ -x "$CC" ] || { echo "AdaWebPack not found at $ADAWEBPACK (set ADAWEBPACK; installing it needs Robert's agreement, D-016)" >&2; exit 1; }
LD=$(command -v wasm-ld || ls /workspace/bin/wasm-ld /usr/bin/wasm-ld-* 2>/dev/null | tail -1 || true)
[ -n "$LD" ] || { echo "wasm-ld not found (install the lld package)" >&2; exit 1; }
export LD_LIBRARY_PATH="$ADAWEBPACK/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
python3 tools/gen_data.py --check
rm -rf obj/wasm
mkdir -p obj/wasm
cd obj/wasm
FLAGS="-c --target=wasm32 -O2 -gnat2022 -gnatwa -gnatwe -gnatw.X -gnatp --RTS=$RTS -I../../src -I../../src/wasm"
for F in ../../src/*.ads ../../src/wasm/*.ads; do
  B=${F%.ads}
  if [ -f "$B.adb" ]; then F="$B.adb"; fi
  "$CC" $FLAGS "$F"
done
ar x "$RTS/adalib/libgnat.a" s-memcop.o s-memmov.o s-memset.o s-memcom.o
set --
for E in ds_setup ds_error_file ds_error_line ds_error_column ds_week \
         ds_weeks_done ds_balanced ds_hash_hi ds_hash_lo ds_date; do
  set -- "$@" "--export=$E"
done
"$LD" --no-entry --allow-undefined --strip-all "$@" \
  -z stack-size=1048576 --initial-memory=16777216 -o ds.wasm ./*.o
cd ../..
# Every Ada symbol must be linked in: the only import allowed is the
# runtime's last-chance handler.
node -e 'const m = new WebAssembly.Module(require("fs").readFileSync(process.argv[1]));
  const bad = WebAssembly.Module.imports(m).filter((i) => i.name !== "__gnat_put_exception");
  if (bad.length) { console.error("unexpected wasm imports:", bad.map((i) => i.name).join(" ")); process.exit(1); }' obj/wasm/ds.wasm
echo "wasm ok: obj/wasm/ds.wasm ($(wc -c < obj/wasm/ds.wasm) bytes)"
