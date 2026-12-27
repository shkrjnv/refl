import { describe, expect, it } from "vitest";

import { previewOf, seedsFrom } from "./lessonPreview";

describe("lesson preview", () => {
  it("splits the plan into new, current and due topics", () => {
    const preview = previewOf(
      {
        learn: [
          { kc: "en.a", contrasts: [], lesson: true },
          { kc: "en.b", contrasts: [], lesson: false },
        ],
        reviews: [{ kc: "en.c", seconds: 30 }],
        steps: [{ kind: "lesson", kc: "en.a" }],
      },
      7,
    );
    expect(preview).toEqual({
      fresh: ["en.a"],
      current: ["en.b"],
      reviews: ["en.c"],
      empty: false,
      seed: 7,
    });
  });

  it("knows a plan with nothing to do", () => {
    expect(previewOf({ learn: [], reviews: [], steps: [], end: "nothing_due" }, 1).empty).toBe(true);
  });

  it("starts the lesson with the seed of the preview", () => {
    const seeds = seedsFrom(42);
    expect(seeds()).toBe(42);
    expect(seeds()).not.toBe(42);
  });
});
