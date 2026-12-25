// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { I18nProvider } from "../i18n";
import { ReaderWordPopover, type ReferenceState } from "./ReaderWordPopover";

afterEach(cleanup);

function renderPopover(
  onClose = vi.fn(),
  reference: ReferenceState = { status: "ready", words: [] },
  onDefinition: (value: string) => void = () => undefined,
) {
  render(
    <I18nProvider initialLocale="en">
      <ReaderWordPopover
        word="his"
        anchor={{ top: 100, right: 130, bottom: 120, left: 100 }}
        sense={null}
        lemma={null}
        reference={reference}
        locale="en"
        sentenceText="A lion is in his house."
        customDefinition=""
        onCustomDefinitionChange={onDefinition}
        busy={false}
        inVocabulary={false}
        onAdd={() => undefined}
        onClose={onClose}
      />
    </I18nProvider>,
  );
  return onClose;
}

describe("reader word popover", () => {
  it("uses the reader field and a labelled 44 px close control", () => {
    const onClose = renderPopover();
    expect(screen.getByRole("dialog", { name: "Word card" })).toBeTruthy();
    expect(
      screen.getByText(
        "This word is not in the course bank. Add it with your own definition.",
      ),
    ).toBeTruthy();
    const example = screen.getByText("A lion is in his house.");
    expect(example.tagName).toBe("BLOCKQUOTE");
    expect(screen.getByText("Example")).toBeTruthy();
    const field = screen.getByRole("textbox", { name: "English definition" });
    expect(field.classList.contains("reader-word-input")).toBe(true);
    // The example sits above the definition field, not after the action.
    expect(
      example.compareDocumentPosition(field) & Node.DOCUMENT_POSITION_FOLLOWING,
    ).toBeTruthy();
    const close = screen.getByRole("button", { name: "Close word card" });
    fireEvent.click(close);
    expect(onClose).toHaveBeenCalled();
  });

  it("offers the meanings of the reference dictionary and names the source", () => {
    const onDefinition = vi.fn();
    renderPopover(
      undefined,
      {
        status: "ready",
        words: [
          {
            word: "go",
            say: [],
            senses: ["one", "two", "three", "four"].map((def) => ({
              pos: "verb" as const,
              def,
            })),
          },
        ],
      },
      onDefinition,
    );
    expect(screen.getAllByRole("radio")).toHaveLength(3);
    expect(screen.queryByRole("textbox")).toBeNull();
    fireEvent.click(screen.getByRole("radio", { name: /two/ }));
    expect(onDefinition).toHaveBeenCalledWith("two");
    fireEvent.click(screen.getByRole("button", { name: /1/ }));
    expect(screen.getAllByRole("radio")).toHaveLength(4);
    expect(screen.getByText(/Open English WordNet/)).toBeTruthy();
  });

  it("says a word in each way it sounds, and names the base form", () => {
    renderPopover(undefined, {
      status: "ready",
      words: [
        {
          word: "record",
          senses: [],
          say: [
            { ipa: "ˈrek.ɚd", audio: "words/record", pos: ["noun"], only: true },
            { ipa: "rɪˈkɔːrd", audio: "words/record-2", pos: ["verb"], only: true },
          ],
        },
        { word: "his", senses: [], say: [{ audio: "words/his", pos: ["det"] }] },
      ],
    });
    expect(screen.getAllByRole("button", { name: /record/ })).toHaveLength(2);
    expect(screen.getAllByText("record")).toHaveLength(2);
    expect(screen.getByText("/rɪˈkɔːrd/")).toBeTruthy();
    expect(screen.getByText("verb")).toBeTruthy();
    // The tapped word is in the title already.
    expect(screen.getAllByText("his")).toHaveLength(1);
    // A word with a sound and no meaning still takes the learner's own.
    expect(screen.getByRole("textbox")).toBeTruthy();
  });

  it("says that a rare word is read from its spelling", () => {
    renderPopover(undefined, {
      status: "ready",
      words: [
        {
          word: "helvella",
          senses: [{ pos: "noun", def: "a fungus" }],
          say: [{ audio: "dictionary/he/helvella", pos: [], guess: true }],
        },
      ],
    });
    expect(screen.getByRole("button", { name: /helvella/ })).toBeTruthy();
    expect(screen.getByText("Read from the spelling, not checked")).toBeTruthy();
  });

  it("tells no network from no such word", () => {
    renderPopover(undefined, { status: "failed" });
    expect(screen.getByText(/could not be loaded/)).toBeTruthy();
    expect(screen.getByRole("textbox")).toBeTruthy();
  });
});
