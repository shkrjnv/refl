// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";

import catalog from "../generated/books/index.json";
import { I18nProvider } from "../i18n";
import { builtInBookAsset } from "../prototype/bookAssets";
import { ChapterQuestions } from "./ChapterQuestions";

afterEach(cleanup);

const questions = [
  { prompt: "Who won?", answer: "The boy", wrong: ["The old man", "Nobody"] },
  { prompt: "When?", answer: "In May", wrong: ["In June", "Never"] },
];

describe("questions after a text", () => {
  it("shows the right answer after a wrong one and counts the result", () => {
    render(
      <I18nProvider initialLocale="en">
        <ChapterQuestions chapterId="chapter.x.1" questions={questions} />
      </I18nProvider>,
    );
    fireEvent.click(screen.getByRole("button", { name: "Nobody" }));
    expect(screen.getByRole("button", { name: /The boy/ }).className).toContain(
      "correct",
    );
    expect(screen.getByRole("button", { name: /Nobody/ }).className).toContain(
      "wrong",
    );
    expect(screen.queryByRole("status")).toBeNull();
    fireEvent.click(screen.getByRole("button", { name: "In May" }));
    expect(screen.getByRole("status").textContent).toBe("1 right of 2.");
  });

  it("comes with every text of ours; an article names its authors", () => {
    expect(catalog.books.length).toBeGreaterThan(0);
    for (const { id } of catalog.books) {
      for (const chapter of builtInBookAsset(id)?.chapters ?? []) {
        if (chapter.credit) {
          expect(chapter.credit.url, chapter.id).toMatch(/^https:\/\/doi\.org\//);
          continue;
        }
        expect(chapter.questions?.length, chapter.id).toBeGreaterThanOrEqual(3);
      }
    }
  });
});
