// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { I18nProvider } from "../i18n";
import type { RecordStore } from "../prototype/records";
import { testContent } from "./testContent";
import { VocabularyScreen } from "./VocabularyScreen";

afterEach(cleanup);

const now = Date.now();
const dueState = JSON.stringify({
  lexical_cards: {
    "en.lex.cat.animal": {
      recognize: {
        stability: 2,
        difficulty: 4,
        last_review: now - 3 * 86_400_000,
        due: now - 1000,
        direction: "recognize",
        source: "bundle",
        exposures: 0,
        review_count: 1,
        lapse_count: 0,
      },
    },
  },
});

function fakeStore(overrides: Partial<RecordStore> = {}): RecordStore {
  return {
    saveNote: vi.fn(async (_state: string) => dueState),
    deleteNote: vi.fn(async (_state: string) => dueState),
    saveCustomWord: vi.fn(async (_state: string) => dueState),
    archiveCustomWord: vi.fn(async (_state: string) => dueState),
    reviewLexeme: vi.fn(async (_state: string) => dueState),
    createBookMark: vi.fn(async (_state: string) => ({
      stateJson: dueState,
      markId: "01930000-0000-7000-8000-000000000001",
    })),
    deleteBookMark: vi.fn(async (_state: string) => dueState),
    selectCompanion: vi.fn(async (_state: string) => dueState),
    ...overrides,
  } as unknown as RecordStore;
}

function renderScreen(state = dueState, store = fakeStore()) {
  const onStateChange = vi.fn();
  render(
    <I18nProvider initialLocale="en">
      <VocabularyScreen
        content={testContent()}
        stateJson={state}
        locale="en"
        recordsWriter={store}
        onStateChange={onStateChange}
      />
    </I18nProvider>,
  );
  return { store, onStateChange };
}

describe("vocabulary screen", () => {
  it("lists bank senses and filters by meaning", () => {
    renderScreen();
    expect(
      screen.getByRole("button", { name: "All" }).getAttribute("aria-pressed"),
    ).toBe("true");
    expect(screen.getByRole("button", { name: /^cat/ })).toBeTruthy();
    expect(screen.getByText("a small animal with soft fur")).toBeTruthy();
    fireEvent.change(screen.getByLabelText("Find a word"), {
      target: { value: "zzz" },
    });
    expect(screen.queryByRole("button", { name: /^cat/ })).toBeNull();
    expect(screen.getByText("No word matches this filter.")).toBeTruthy();
  });

  it("runs a focused review and logs lexical evidence", async () => {
    const { store, onStateChange } = renderScreen();
    fireEvent.click(screen.getByRole("button", { name: /Review 1 due/ }));
    expect(screen.getByText("Say the meaning before you turn the card.")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Show meaning" }));
    expect(screen.getByRole("heading", { name: "a small animal with soft fur" })).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "I knew it" }));
    await waitFor(() => {
      expect(store.reviewLexeme).toHaveBeenCalledWith(
        dueState,
        "en.lex.cat.animal",
        true,
      );
    });
    expect(onStateChange).toHaveBeenCalledWith(dueState);
  });

  it("asks about a sentence the card has not shown, once the word is known", () => {
    const state = JSON.parse(dueState);
    state.lexical_cards["en.lex.cat.animal"].recognize.review_count = 2;
    renderScreen(JSON.stringify(state));
    const details = document.querySelector(".vocab-card-details");
    expect(details?.textContent).toContain("I have a cat.");
    expect(details?.textContent).not.toContain("The cat is black.");
    fireEvent.click(screen.getByRole("button", { name: /Review 1 due/ }));
    const examples = () =>
      [...document.querySelectorAll(".vocab-example")].map((p) => p.textContent);
    expect(examples()).toEqual(["The cat is black."]);
    expect(document.querySelector(".vocab-example strong")?.textContent).toBe("cat");
    fireEvent.click(screen.getByRole("button", { name: "Show meaning" }));
    expect(examples()).toEqual([
      "The cat is black.",
      "Cats are clever animals.",
      "Look at the cat.",
    ]);
  });

  it("plays the word, and says when the recording does not load", async () => {
    const play = vi
      .spyOn(HTMLMediaElement.prototype, "play")
      .mockResolvedValue(undefined);
    vi.spyOn(HTMLMediaElement.prototype, "pause").mockReturnValue(undefined);
    URL.createObjectURL = vi.fn(() => "blob:cat");
    URL.revokeObjectURL = vi.fn();
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(new Response("", { status: 404 }))
      .mockResolvedValue(new Response("mp3"));
    vi.stubGlobal("fetch", fetchMock);
    renderScreen();
    fireEvent.click(screen.getByRole("button", { name: /^cat/ }));
    const button = screen.getByRole("button", { name: /Play .*cat/ });
    fireEvent.click(button);
    expect(await screen.findByText("The recording did not load.")).toBeTruthy();
    fireEvent.click(button);
    await waitFor(() => expect(play).toHaveBeenCalledTimes(1));
    fireEvent.click(button);
    await waitFor(() => expect(play).toHaveBeenCalledTimes(2));
    expect(fetchMock.mock.calls.map(([url]) => url)).toEqual([
      "/audio/words/cat.mp3",
      "/audio/words/cat.mp3",
    ]);
    vi.unstubAllGlobals();
    vi.restoreAllMocks();
  });

  it("creates a personal word and reuses the bank pronunciation", async () => {
    const { store } = renderScreen("{}");
    fireEvent.click(screen.getByRole("button", { name: "Add word" }));
    fireEvent.change(screen.getByLabelText("Word"), {
      target: { value: "cat" },
    });
    fireEvent.change(screen.getByLabelText("English definition"), {
      target: { value: "my own cat definition" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Save word" }));
    await waitFor(() => {
      expect(store.saveCustomWord).toHaveBeenCalled();
    });
    const call = vi.mocked(store.saveCustomWord).mock.calls[0];
    expect(call?.[1]).toMatchObject({
      lemma: "cat",
      definitionEn: "my own cat definition",
      bundleLexemeId: "en.lex.cat.animal",
      ipa: "kæt",
    });
  });
});

const twoWords = JSON.stringify({
  custom_lexemes: {
    "custom-1": {
      lemma: "harbour",
      definition_en: "a sheltered place for ships",
      gloss_ru: "гавань",
      examples: ["The boat stayed in the harbour.", "A second example."],
      collocations: ["safe harbour"],
    },
  },
});

describe("vocabulary word cards", () => {
  it("shows word, IPA, gloss and status, and opens one card at a time", () => {
    render(
      <I18nProvider initialLocale="ru">
        <VocabularyScreen
          content={testContent()}
          stateJson={twoWords}
          locale="ru"
          recordsWriter={fakeStore()}
          onStateChange={() => undefined}
        />
      </I18nProvider>,
    );
    const harbour = screen.getByRole("button", { name: /^harbour/ });
    const cat = screen.getByRole("button", { name: /^cat/ });
    expect(harbour.getAttribute("aria-expanded")).toBe("false");
    expect(harbour.textContent).toContain("гавань");
    expect(cat.textContent).toContain("/kæt/");
    expect(harbour.querySelector(".status-meta")).toBeTruthy();
    // Collapsed: definition, example and collocations stay hidden.
    const details = document.getElementById(harbour.getAttribute("aria-controls") ?? "");
    expect(details?.hidden).toBe(true);
    expect(details?.textContent).toContain("a sheltered place for ships");

    fireEvent.click(harbour);
    expect(harbour.getAttribute("aria-expanded")).toBe("true");
    expect(details?.hidden).toBe(false);
    expect(screen.getByText("a sheltered place for ships")).toBeTruthy();
    expect(details?.textContent).toContain("The boat stayed in the harbour.");
    expect(screen.queryByText("A second example.")).toBeNull();
    expect(screen.getByText("safe harbour")).toBeTruthy();

    fireEvent.click(cat);
    expect(cat.getAttribute("aria-expanded")).toBe("true");
    expect(harbour.getAttribute("aria-expanded")).toBe("false");
    fireEvent.click(cat);
    expect(cat.getAttribute("aria-expanded")).toBe("false");
  });
});

describe("editing a personal word", () => {
  const saved = JSON.stringify({
    custom_lexemes: {
      "custom-1": {
        lemma: "record",
        pos: "verb",
        definition_en: "to write down",
        ipa: "rɪˈkɔːrd",
        audio_key: "words/record-2",
        source: "book",
        context: { text: "They record it.", book_id: "b", sentence_id: "s1" },
      },
    },
  });

  it("keeps the sound and the source that the form does not show", async () => {
    const store = fakeStore();
    render(
      <I18nProvider initialLocale="en">
        <VocabularyScreen
          content={testContent()}
          stateJson={saved}
          locale="en"
          recordsWriter={store}
          onStateChange={() => undefined}
        />
      </I18nProvider>,
    );
    fireEvent.click(screen.getByRole("button", { name: /^record/ }));
    expect(screen.getByRole("button", { name: /Play .*record/ })).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Edit word" }));
    fireEvent.change(screen.getByLabelText("English definition"), {
      target: { value: "to write down facts" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Save changes" }));
    await waitFor(() => {
      expect(store.saveCustomWord).toHaveBeenCalled();
    });
    expect(vi.mocked(store.saveCustomWord).mock.calls[0]?.[1]).toMatchObject({
      customId: "custom-1",
      definitionEn: "to write down facts",
      pos: "verb",
      audioKey: "words/record-2",
      source: "book",
      context: { bookId: "b", sentenceId: "s1" },
    });
  });
});

describe("vocabulary import UI", () => {
  it("keeps import and export in a sheet with the same controls", () => {
    renderScreen("{}");
    expect(document.querySelector(".vocab-io")).toBeNull();
    expect(screen.queryByLabelText("Export format")).toBeNull();

    fireEvent.click(screen.getByRole("button", { name: "Import and export" }));
    const sheet = screen.getByRole("dialog", { name: "Import and export" });
    expect(sheet.classList.contains("ui-modal-sheet")).toBe(true);
    expect(sheet.querySelector("select.vocab-format")).toBeTruthy();
    expect(sheet.querySelectorAll('input[type="checkbox"]')).toHaveLength(2);
    expect(sheet.querySelector(".vocab-file-input")).toBeTruthy();
    expect(
      Array.from(sheet.querySelectorAll(".ui-button")).map((button) => button.textContent),
    ).toEqual(["Download", "Import"]);

    fireEvent.keyDown(document, { key: "Escape" });
    expect(screen.queryByRole("dialog", { name: "Import and export" })).toBeNull();
  });

  it("previews a TSV file and imports only valid rows", async () => {
    render(
      <I18nProvider initialLocale="en">
        <VocabularyScreen
          content={testContent()}
          stateJson="{}"
          locale="en"
          recordsWriter={fakeStore()}
          onStateChange={() => undefined}
        />
      </I18nProvider>,
    );
    fireEvent.click(screen.getByRole("button", { name: "Import and export" }));
    const input = document.querySelector(".vocab-file-input") as HTMLInputElement;
    const file = new File(
      ["Lemma\tDefinition\nmira\ta name\ncat\ta duplicate\n"],
      "deck.tsv",
      { type: "text/tab-separated-values" },
    );
    fireEvent.change(input, { target: { files: [file] } });
    expect(await screen.findByText("Check before saving")).toBeTruthy();
    expect(screen.getByText(/1 valid/)).toBeTruthy();
    expect(screen.getByText(/1 duplicates/)).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Import 1 words" }));
    await waitFor(() => {
      expect(screen.getByText("Imported 1 personal word(s).")).toBeTruthy();
    });
  });
});
