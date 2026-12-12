// Banned-name check (FLEET-RULES "Content"): no name of the blueprint game
// or its publisher, and none of its own terms, in any tracked file or in any
// commit message. The list is kept as SHA-256 hashes, so this file does not
// itself contain the names. Words are checked as written (acronyms are case
// sensitive); phrases of 2 to 4 words are checked lowercased.
import { execSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";

const hash = (s) => createHash("sha256").update(s).digest("hex");
const WORDS = new Set(["60c5158ae1887e3e0f165da5dc9bec107e9b97aa1f8c3b7b3d4058e06d8dba6d","797e95388d3d118cd118bfbc6a18bfd526e57f37a886d88ccd1ca8a32bbb634a","4f1c0a4ef5ad214ead77bcb33ddc81c0d618fd62cba145e6635d6fe7fc0264fd","e2a25d63ee52eeec708793941178dc797351839a2cd612180541decf1ca282bd","56c91e9ff63866b8c9254536450738bb38e5a5f9ee3ff6cf2d35ae92210447a4","9090413d2eb2d4ed43e1efe5b07a5c00f3e0c3f4839246946731e050b4809eec"]);
const PHRASES = new Set(["52b9e3d5e3c6a1d58725ac8909759542a194ff52a33e420840f09ce0b19683eb","27f4f4d7492e19ff6d2e0564bdd216042c5a9435f6787b5656956666efff0763","c684e2a73f044a4ff75c3d1adda0443f2c8018815e795837614bb3d714e6873b","b68b951923ff1b37661b48d1e69df50208d45b5a31dfd9ba51ebed3ddb59a086","df25f1fb64a5417099afe312de041ae93a03468dad2b2bc2d8aa4c1694398aa8","7b423b0600e61210507a1d3dda50792b151ce5339a355279545db07163bf877a","c7107208bb8c75174ee92c873e77d1229528ff6b65352f57afeaaeb71180076d","3cc19559ded6955ed00e65240b7c0d5de4361b4efefef368c2de44eb23319afd"]);

function scan(label, text) {
  let bad = 0;
  text.split("\n").forEach((line, i) => {
    const w = line.match(/[A-Za-z0-9']+/g) || [];
    const lw = w.map((x) => x.toLowerCase());
    for (let a = 0; a < w.length; a++) {
      if (WORDS.has(hash(w[a]))) { console.error(`${label}:${i + 1}: banned word at word ${a + 1}`); bad++; }
      for (let n = 2; n <= 4 && a + n <= lw.length; n++) {
        if (PHRASES.has(hash(lw.slice(a, a + n).join(" ")))) { console.error(`${label}:${i + 1}: banned phrase at word ${a + 1}`); bad++; }
      }
    }
  });
  return bad;
}

const files = execSync("git ls-files", { encoding: "utf8" }).split("\n").filter(Boolean);
let bad = 0;
for (const f of files) bad += scan(f, readFileSync(f, "utf8"));
const log = execSync("git log --format=%B%n----", { encoding: "utf8" });
bad += scan("commit messages", log);
if (bad) process.exit(1);
console.log(`clean ok: ${files.length} tracked files and the commit messages, ${WORDS.size} words and ${PHRASES.size} phrases banned (hashed)`);
