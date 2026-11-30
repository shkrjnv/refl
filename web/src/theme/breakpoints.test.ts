import { readFileSync } from "node:fs";

import { describe, expect, it } from "vitest";

// Files converted to the M1 mobile-first scheme. M2 extends this list as each
// screen moves over; a migrated file may only add width at 640 or 1024 px and
// must not hide rules behind max-width queries.
const MIGRATED = [
  "src/styles/00-primitives.css",
  "src/styles/01-shell.css",
  "src/styles/06-auth-access.css",
  "src/styles/27-w19-w22-signin.css",
  "src/theme/tokens.css",
];

const ALLOWED = new Set([640, 1024]);

function mediaQueries(css: string): string[] {
  const withoutComments = css.replace(/\/\*[\s\S]*?\*\//g, "");
  return [...withoutComments.matchAll(/@media\s*([^{]+)\{/g)].map((match) =>
    (match[1] ?? "").trim(),
  );
}

describe("mobile-first breakpoints", () => {
  for (const file of MIGRATED) {
    it(`${file} uses only the compact, medium and wide widths`, () => {
      const css = readFileSync(new URL(`../../${file}`, import.meta.url), "utf8");
      for (const query of mediaQueries(css)) {
        if (query.includes("prefers-")) {
          continue;
        }
        expect(query).not.toContain("max-width");
        const widths = [...query.matchAll(/width:\s*(\d+)px/g)].map((match) =>
          Number(match[1]),
        );
        expect(widths.length).toBeGreaterThan(0);
        for (const width of widths) {
          expect(ALLOWED.has(width)).toBe(true);
        }
      }
    });
  }

  it("documents the convention in the token file", () => {
    const tokens = readFileSync(
      new URL("./tokens.css", import.meta.url),
      "utf8",
    );
    expect(tokens).toContain("min-width: 640px");
    expect(tokens).toContain("min-width: 1024px");
  });
});
