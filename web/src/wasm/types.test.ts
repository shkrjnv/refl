import { describe, expect, it } from "vitest";
import { coveragePercent } from "./types";

describe("coveragePercent", () => {
  const book = (known: number, checked: number) =>
    coveragePercent({
      known_tokens: known,
      checked_tokens: checked,
      total_tokens: 100,
      percent: known / 100,
    });

  it("is silent until half of the words were asked about", () => {
    expect(book(0, 0)).toBeNull();
    expect(book(49, 49)).toBeNull();
    expect(book(40, 50)).toBe(40);
  });

  it("is silent for a book without words", () => {
    expect(
      coveragePercent({ known_tokens: 0, checked_tokens: 0, total_tokens: 0, percent: 0 }),
    ).toBeNull();
  });
});
