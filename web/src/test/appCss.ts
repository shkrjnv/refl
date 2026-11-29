import { readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const entry = resolve(here, "../app.css");

/** The ordered stylesheet as the browser sees it: app.css plus its imports. */
export function readAppCss(): string {
  const source = readFileSync(entry, "utf8");
  const imports = [...source.matchAll(/^@import\s+"(.+?)";/gm)].flatMap(
    (match) => (match[1] ? [match[1]] : []),
  );
  if (imports.length === 0) {
    return source;
  }
  return imports
    .map((specifier) => readFileSync(resolve(here, "..", specifier), "utf8"))
    .join("");
}
