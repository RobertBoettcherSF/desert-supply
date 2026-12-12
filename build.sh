#!/bin/sh
# Builds the Ada core to WebAssembly with AdaWebPack (D-006) and -gnatp
# (D-027): obj/wasm/ds.wasm. With --page it also embeds the wasm into the
# test page: docs/index.html plus docs/version.txt with the same stamp
# (D-005); PAGE_DIR picks another folder (run-tests.sh builds obj/page). Never downloads a toolchain (D-016).
set -e
PAGE=${1:-}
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
         ds_weeks_done ds_balanced ds_hash_hi ds_hash_lo ds_date \
         ds_depot_used ds_depot_owner ds_depot_hex ds_depot_kg \
         ds_unit_used ds_unit_owner ds_unit_hex ds_unit_short_kg \
         ds_consumed_kg ds_lost_kg; do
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
if [ "$PAGE" = "--page" ]; then
  # Stamp (D-005): vMAJOR.MINOR bYYYYMMDD-HHMM <short-sha>, Berlin time,
  # trailing + when tracked sources differ from HEAD (built page excluded).
  MAJOR=$(sed -n 's/.*Version_Major : constant := \([0-9]*\);.*/\1/p' src/ds.ads)
  MINOR=$(sed -n 's/.*Version_Minor : constant := \([0-9]*\);.*/\1/p' src/ds.ads)
  SHA=$(git rev-parse --short=7 HEAD 2>/dev/null || echo nogit)
  DIRTY=""
  if [ "$SHA" != nogit ] && [ -n "$(git status --porcelain --untracked-files=no -- . ':!docs/index.html' ':!docs/version.txt')" ]; then
    DIRTY="+"
  fi
  STAMP="v$MAJOR.$MINOR b$(TZ=Europe/Berlin date +%Y%m%d-%H%M) $SHA$DIRTY"
  OUT=${PAGE_DIR:-docs}
  mkdir -p "$OUT"
  python3 tools/embed.py obj/wasm/ds.wasm web/template.html "$OUT/index.html" "$STAMP"
  printf '%s\n' "$STAMP" > "$OUT/version.txt"
  echo "page ok: $OUT/index.html $STAMP"
fi
