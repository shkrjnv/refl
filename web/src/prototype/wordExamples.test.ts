import { describe, expect, it } from "vitest";

import {
  allExamples,
  cardExamples,
  reviewExamples,
  splitAtWord,
} from "./wordExamples";

const own = "own";
const rest = Array.from({ length: 9 }, (_, index) => `s${index}`);
const examples = [own, ...rest];

describe("word examples", () => {
  it("keeps one example for a new word", () => {
    for (const count of [0, 1]) {
      expect(reviewExamples(examples, count)).toEqual({
        check: null,
        more: [own],
      });
      expect(cardExamples(examples, count)).toEqual([own]);
    }
  });

  it("changes the sentences at every later review and asks about a new one", () => {
    const seen = new Set<string>([own]);
    for (const count of [2, 3, 4]) {
      for (const text of cardExamples(examples, count)) {
        seen.add(text);
      }
      const { check, more } = reviewExamples(examples, count);
      expect(more).toHaveLength(2);
      expect(seen.has(check ?? own)).toBe(false);
      for (const text of [check ?? own, ...more]) {
        seen.add(text);
      }
    }
    expect(seen.size).toBe(examples.length);
    // All used: they start over.
    expect(reviewExamples(examples, 5).check).toBe("s0");
  });

  it("does with few sentences what it can", () => {
    expect(reviewExamples([own], 5)).toEqual({ check: null, more: [own] });
    expect(reviewExamples([own, "a"], 5)).toEqual({ check: "a", more: [own] });
    expect(reviewExamples([own, "a", "b"], 2)).toEqual({
      check: "a",
      more: ["b"],
    });
    expect(reviewExamples([], 5)).toEqual({ check: null, more: [] });
    expect(allExamples(["a", " a "], ["", "b"])).toEqual(["a", "b"]);
  });

  it("finds the word in a sentence by any of its forms", () => {
    expect(splitAtWord("Two red buses stop.", ["bus", "buses"])).toEqual([
      "Two red ",
      "buses",
      " stop.",
    ]);
    expect(splitAtWord("My sister's bag.", ["sister"])?.[1]).toBe("sister");
    expect(splitAtWord("A business trip.", ["bus"])).toBeNull();
  });
});
