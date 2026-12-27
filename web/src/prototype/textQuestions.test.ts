// @vitest-environment jsdom

import { beforeEach, describe, expect, it } from "vitest";

import catalog from "../generated/books/index.json";
import type { BookChapter } from "../generated/core/BookChapter";
import { builtInBookAsset } from "./bookAssets";
import {
  GAP,
  MIN_POOL,
  nextQuestionSet,
  pickQuestions,
  questionPool,
  SET_SIZE,
} from "./textQuestions";

const chapters: BookChapter[] = catalog.books.flatMap(
  ({ id }) => builtInBookAsset(id)?.chapters ?? [],
);
const articles = chapters.filter(({ credit }) => credit);

describe("questions that the text gives", () => {
  beforeEach(() => window.localStorage.clear());

  it("finds enough places in every article", () => {
    expect(articles.length).toBeGreaterThan(30);
    for (const chapter of articles) {
      expect(questionPool(chapter, "a").length, chapter.id).toBeGreaterThanOrEqual(MIN_POOL);
    }
  });

  it("takes every answer from the text, never repeats it among the wrong ones", () => {
    for (const chapter of chapters) {
      const text = chapter.paragraphs
        .map(({ sentences }) => sentences.map((sentence) => sentence.text.trim()).join(" "))
        .join("\n");
      for (const { kind, passage, answer, wrong } of questionPool(chapter, "a")) {
        expect(new Set([answer, ...wrong]).size).toBe(3);
        if (kind === "link") {
          expect(text).toContain(passage.replace(GAP, answer));
        } else {
          expect(text).toContain(passage);
          for (const option of [answer, ...wrong]) expect(text).toContain(option);
        }
        if (kind === "next") expect(text).toContain(`${passage} ${answer}`);
      }
    }
  });

  // A review solved 94% of "what comes next" and 89% of the headings by taking
  // the option with the most words of the passage.
  it("cannot be answered by counting shared words", () => {
    const words = (text: string) =>
      new Set((text.toLowerCase().match(/\p{L}{4,}/gu) ?? []).map((word) => word.slice(0, 5)));
    for (const kind of ["link", "next", "heading"]) {
      const pool = chapters
        .flatMap((chapter) => questionPool(chapter, "a"))
        .filter((question) => question.kind === kind);
      expect(pool.length).toBeGreaterThan(100);
      const guessed = pool.reduce((sum, { passage, answer, wrong }) => {
        const known = words(passage);
        const score = (text: string) => [...words(text)].filter((word) => known.has(word)).length;
        const best = Math.max(...[answer, ...wrong].map(score));
        const top = [answer, ...wrong].filter((text) => score(text) === best);
        return sum + (top.includes(answer) ? 1 / top.length : 0);
      }, 0);
      expect(guessed / pool.length, kind).toBeLessThan(0.45);
    }
  });

  it("is the same for the same seed and another for another", () => {
    const chapter = articles[0]!;
    const ids = (seed: string) =>
      pickQuestions(questionPool(chapter, seed), new Set(), seed).map(({ id }) => id);
    expect(ids("one")).toEqual(ids("one"));
    expect(ids("one")).not.toEqual(ids("two"));
    expect(ids("one")).toHaveLength(SET_SIZE);
  });

  it("asks about new places until all of them have been used", () => {
    for (const chapter of articles.slice(0, 6)) {
      const rounds = Math.floor(questionPool(chapter, "a").length / SET_SIZE) - 1;
      const asked = new Set<string>();
      for (let round = 0; round < rounds; round += 1) {
        for (const { id } of nextQuestionSet(chapter, `seed-${round}`)) {
          expect(asked.has(id), `${chapter.id} ${id}`).toBe(false);
          asked.add(id);
        }
      }
    }
  });
});
