// Checks a built page (default docs/index.html) against the page rules (D-005,
// D-025) with deterministic tests: four languages with the same keys, the
// controls exist, the stamp equals version.txt, nothing is fetched from the
// network, and the wasm embedded in the page gives the pinned hashes (that
// part runs through tools/wasm_check.mjs in run-tests.sh).
import { readFileSync } from "node:fs";

const dir = process.argv[2] || "docs";

const html = readFileSync(dir + "/index.html", "utf8");
let bad = 0;
const fail = (m) => { console.error("page: " + m); bad++; };

const stamp = readFileSync(dir + "/version.txt", "utf8").trim();
if (!/^v\d+\.\d+(\.\d+)? b\d{8}-\d{4} [0-9a-f]{7}\+?$/.test(stamp)) fail("version.txt is not a stamp: " + stamp);
const m = /<div class="stamp" id="stamp">([^<]*)<\/div>/.exec(html);
if (!m || m[1] !== stamp) fail("visible stamp differs from version.txt");

const tm = /const T = (\{[\s\S]*?\n\});\nconst \$ =/.exec(html);
if (!tm) fail("translation table not found");
else {
  const T = new Function("return " + tm[1])();
  const langs = Object.keys(T);
  if (langs.join() !== "en-GB,de,es,fr") fail("languages are " + langs.join());
  const ref = Object.keys(T["en-GB"]).sort().join();
  for (const l of langs) if (Object.keys(T[l]).sort().join() !== ref) fail("keys of " + l + " differ from en-GB");
  for (const l of langs) for (const [k, v] of Object.entries(T[l])) if (!String(v).trim()) fail(l + "." + k + " is empty");
}
for (const id of ["btnSound", "btnDebug", "btnReport", "btnWeek", "btnRun", "btnReset", "stamp", "dlg"]) {
  if (!html.includes('id="' + id + '"')) fail("missing #" + id);
}
for (const lang of ["en-GB", "de", "es", "fr"]) if (!html.includes('data-lang="' + lang + '"')) fail("missing flag " + lang);
if (!html.includes('"F9"')) fail("no F9 handler");
if (!html.includes("prefers-reduced-motion")) fail("no reduced-motion rule");
if (!html.includes('name: "poncelet-report"')) fail("report is not poncelet-report v1");
if (/\b(fetch|XMLHttpRequest|import\()\s*[(]?/.test(html.replace(/const WASM_B64 = "[^"]*"/, ""))) fail("the page reaches for the network");
if (/https?:\/\//.test(html.replace(/const WASM_B64 = "[^"]*"/, ""))) fail("the page contains a URL");
if (bad) process.exit(1);
console.log("page ok (" + dir + "): stamp " + stamp + ", 4 languages with equal keys, sound, Debug, F9 report, reduced motion, no network use");
