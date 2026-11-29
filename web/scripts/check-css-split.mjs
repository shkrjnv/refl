import { readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const web = resolve(here, "..");
const entry = resolve(web, "src/app.css");
const fixture = resolve(here, "fixtures/app.css.orig");

function fail(message) {
  console.error(`css split check failed: ${message}`);
  process.exit(1);
}

let entrySource;
try {
  entrySource = readFileSync(entry, "utf8");
} catch (error) {
  fail(`cannot read ${entry}: ${error.message}`);
}

const imports = [];
for (const line of entrySource.split("\n")) {
  const match = line.match(/^@import\s+"(.+?)";\s*$/);
  if (match) {
    imports.push(match[1]);
  } else if (line.trim() !== "") {
    fail(`app.css may contain only @import lines, found: ${line.slice(0, 80)}`);
  }
}
if (imports.length === 0) {
  fail("app.css has no @import lines");
}

const parts = imports.map((specifier) => {
  if (!specifier.startsWith("./styles/")) {
    fail(`unexpected import outside ./styles: ${specifier}`);
  }
  const file = resolve(dirname(entry), specifier);
  try {
    return readFileSync(file);
  } catch (error) {
    fail(`cannot read ${specifier}: ${error.message}`);
  }
});

const actual = Buffer.concat(parts);
let expected;
try {
  expected = readFileSync(fixture);
} catch (error) {
  fail(`cannot read the reference fixture: ${error.message}`);
}

if (!actual.equals(expected)) {
  const limit = Math.min(actual.length, expected.length);
  let offset = 0;
  while (offset < limit && actual[offset] === expected[offset]) {
    offset += 1;
  }
  const line =
    expected.subarray(0, offset).toString("utf8").split("\n").length;
  fail(
    `concatenated styles differ from fixtures/app.css.orig at byte ${offset} (line ${line}): ` +
      `actual ${actual.length} bytes, expected ${expected.length} bytes`,
  );
}

console.log(
  `css split ok: ${imports.length} files, ${actual.length} bytes, byte-identical to fixtures/app.css.orig`,
);
