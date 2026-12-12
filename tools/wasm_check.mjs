// Prints the same lines as `ds_check hash`, through the wasm build.
// run-tests.sh compares them byte for byte with the native output (D-027).
// The argument is a .wasm file or the built page (docs/index.html), whose
// embedded wasm is then the one checked.
import { readFileSync } from "node:fs";

let bytes = readFileSync(process.argv[2]);
if (process.argv[2].endsWith(".html")) {
  const m = /const WASM_B64 = "([A-Za-z0-9+/=]+)";/.exec(bytes.toString("utf8"));
  if (!m) throw new Error("no embedded wasm in " + process.argv[2]);
  bytes = Buffer.from(m[1], "base64");
}
const { instance } = await WebAssembly.instantiate(bytes, {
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
  const g4 = (f, a) => [0, 1, 2, 3].map((g) => f(a, g)).join(" ");
  for (let d = 1; d <= 4; d++) out.push(`D ${seed} ${d} ${x.ds_depot_used(d)} ${x.ds_depot_owner(d)} ${x.ds_depot_hex(d)} ${g4(x.ds_depot_kg, d)}`);
  for (let u = 1; u <= 3; u++) out.push(`U ${seed} ${u} ${x.ds_unit_used(u)} ${x.ds_unit_owner(u)} ${x.ds_unit_hex(u)} ${g4(x.ds_unit_short_kg, u)}`);
  for (let sd = 0; sd <= 2; sd++) out.push(`L ${seed} ${sd} ${g4(x.ds_consumed_kg, sd)} ${g4(x.ds_lost_kg, sd)}`);
  out.push(`X ${seed} ${x.ds_depot_kg(1, 4)} ${x.ds_unit_short_kg(1, -1)}`);
}
console.log(out.join("\n"));
