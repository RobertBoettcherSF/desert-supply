// Prints the same lines as `ds_check hash`, through the wasm build.
// run-tests.sh compares them byte for byte with the native output (D-027).
import { readFileSync } from "node:fs";

const { instance } = await WebAssembly.instantiate(readFileSync(process.argv[2]), {
  env: { __gnat_put_exception: () => { throw new Error("Ada exception in wasm"); } },
});
const x = instance.exports;
const hex = (v) => (v >>> 0).toString(16).padStart(8, "0");
const out = [];
for (const seed of [1, 7919, 2147483647, 4294967295, 0]) {
  const rc = x.ds_setup(seed);
  if (rc !== 0) {
    out.push(`E  ${seed} ${rc}`);
    continue;
  }
  for (let w = 0; w <= 12; w++) {
    if (w > 0 && x.ds_week() !== 0) throw new Error("ds_week refused");
    out.push(`W ${seed} ${x.ds_weeks_done()} ${x.ds_date()} ${hex(x.ds_hash_hi())}${hex(x.ds_hash_lo())} ${x.ds_balanced()}`);
  }
}
console.log(out.join("\n"));
