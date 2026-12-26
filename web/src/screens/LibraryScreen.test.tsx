// @vitest-environment jsdom

import "fake-indexeddb/auto";

import { cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { LearnerStorage } from "../db/storage";
import type { Book } from "../generated/core/Book";
import { I18nProvider } from "../i18n";
import type { RecordStore } from "../prototype/records";
import type { BookCoverageResult } from "../wasm/types";
import type { LoadedBook } from "../prototype/books";
import { readPlace, writePlace } from "../prototype/readerPlace";
import { LibraryScreen } from "./LibraryScreen";
import { testContent } from "./testContent";
import giftOfTheMagi from "./fixtures/book.ohenry-gift-magi.json";

/** The app ships no built-in books; the reader is tested on a fixture. */
const fixtureBook = giftOfTheMagi as unknown as Book;
const books: LoadedBook[] = [
  {
    meta: {
      id: "book.ohenry-gift-magi",
      version: fixtureBook.version,
      bytes: 0,
      digest: "",
      level: "B1",
      title: fixtureBook.title,
    },
    book: fixtureBook,
    json: JSON.stringify(fixtureBook),
    coverUrl: null,
  },
];

afterEach(cleanup);

const state = "{}";

function fakeStore(): RecordStore {
  return {
    saveNote: vi.fn(async () => state),
    deleteNote: vi.fn(async () => state),
    saveCustomWord: vi.fn(async () => state),
    archiveCustomWord: vi.fn(async () => state),
    reviewLexeme: vi.fn(async () => state),
    createBookMark: vi.fn(async () => ({
      stateJson: state,
      markId: "01930000-0000-7000-8000-000000000002",
    })),
    deleteBookMark: vi.fn(async () => state),
    selectCompanion: vi.fn(async () => state),
  } as unknown as RecordStore;
}

function coverage(): Promise<BookCoverageResult> {
  return Promise.resolve({
    book: "book.first-day",
    version: "v",
    coverage: { known_tokens: 23, checked_tokens: 24, total_tokens: 25, percent: 0.92 },
  });
}

function renderLibrary(storage: LearnerStorage | null = null, shelf = books) {
  const store = fakeStore();
  render(
    <I18nProvider initialLocale="en">
      <LibraryScreen
        content={testContent()}
        stateJson={state}
        locale="en"
        recordsWriter={store}
        onStateChange={() => undefined}
        bookCoverage={coverage}
        onPractice={() => undefined}
        storage={storage}
        books={shelf}
      />
    </I18nProvider>,
  );
  return store;
}

describe("library and reader", () => {
  it("shows live grammar depths and L1 traps", () => {
    renderLibrary();
    fireEvent.click(screen.getByRole("tab", { name: "Grammar" }));
    expect(screen.getByRole("heading", { name: "a or an" })).toBeTruthy();
    expect(screen.getByText("Use *a* before a consonant sound.")).toBeTruthy();
    fireEvent.click(screen.getByRole("tab", { name: "L1 traps" }));
    expect(
      screen.getByRole("heading", { name: "Article omitted" }),
    ).toBeTruthy();
    expect(
      screen.getByText("Say the article even when your first language skips it."),
    ).toBeTruthy();
  });

  it("computes coverage and adds a tapped book word with its sentence", async () => {
    const store = renderLibrary();
    expect((await screen.findAllByText("92% understood")).length).toBeGreaterThan(0);
    const gift = screen
      .getByRole("heading", { name: "The Gift of the Magi" })
      .closest(".book-card");
    expect(gift).not.toBeNull();
    fireEvent.click(
      within(gift as HTMLElement).getByRole("button", { name: "Open book" }),
    );
    expect(
      screen.getByRole("heading", { level: 1, name: "The Gift of the Magi" }),
    ).toBeTruthy();
    expect(document.body.classList.contains("reader-focus")).toBe(true);
    expect(
      screen.getByText(
        "Tap a word for its meaning. Select text to highlight, bookmark or add a note.",
      ),
    ).toBeTruthy();
    expect(screen.queryByText("reader-selection-hint")).toBeNull();
    fireEvent.click(screen.getByRole("button", { name: "Reader settings" }));
    expect(screen.getByText("Reading comfort")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Midnight Ink" }));
    expect(
      document.querySelector(".reader-full")?.getAttribute("data-reader-theme"),
    ).toBe("midnight");
    expect(localStorage.getItem("refl.reader.v1")).toContain("midnight");
    fireEvent.click(screen.getByRole("button", { name: "Close settings" }));
    fireEvent.click(screen.getByRole("button", { name: "Annotations" }));
    expect(screen.getByText("Saved in this book")).toBeTruthy();
    expect(
      screen.getByText("No highlights, bookmarks or notes in this book yet."),
    ).toBeTruthy();
    fireEvent.click(
      screen.getByRole("button", { name: "Close annotations" }),
    );
    const prose = document.querySelector(".reader-paper")?.textContent ?? "";
    expect(prose).toContain("ONE dollar and eighty-seven cents.");
    expect(prose).toContain("“Mr. James Dillingham Young.”");
    expect(document.querySelector(".reader-sentence-action")).toBeNull();
    const cat = screen
      .getAllByRole("button", { name: /^cat\b/ })
      .find((button) => button.classList.contains("reader-token"));
    expect(cat).toBeTruthy();
    fireEvent.click(cat as HTMLElement);
    expect(screen.getByRole("heading", { name: "cat" })).toBeTruthy();
    expect(screen.getByText("a small animal with soft fur")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Add to vocabulary" }));
    await waitFor(() => expect(store.saveCustomWord).toHaveBeenCalled());
    const call = vi.mocked(store.saveCustomWord).mock.calls[0];
    expect(call?.[1]).toMatchObject({
      lemma: "cat",
      bundleLexemeId: "en.lex.cat.animal",
      source: "book",
      context: {
        text: expect.stringContaining("grey cat"),
        bookId: "book.ohenry-gift-magi",
        sentenceId: expect.stringContaining("sentence.ohenry-gift-magi."),
      },
    });
    fireEvent.click(screen.getByRole("button", { name: "Back to Library" }));
    expect(document.body.classList.contains("reader-focus")).toBe(false);
    expect(screen.getByRole("heading", { name: "Library" })).toBeTruthy();
  });

  it("opens a book where the reader stopped", async () => {
    localStorage.setItem("refl.reader.v1", '{"layout":"scroll"}');
    const [first] = fixtureBook.chapters;
    if (!first) throw new Error("the fixture has a chapter");
    const second = { ...first, id: `${first.id}.two` };
    const [loaded] = books;
    if (!loaded) throw new Error("the fixture has a book");
    const book = { ...fixtureBook, chapters: [first, second] };
    writePlace(loaded.meta.id, { chapter: second.id, sentence: null });
    // jsdom lays nothing out; let every sentence be on the screen.
    const rect = vi
      .spyOn(HTMLElement.prototype, "getBoundingClientRect")
      .mockReturnValue(new DOMRect(0, 0, 100, 20));
    renderLibrary(null, [{ ...loaded, book, json: JSON.stringify(book) }]);
    fireEvent.click(screen.getByRole("button", { name: "Open book" }));
    // The first sentence on the screen is written down as the new place.
    await waitFor(() => expect(readPlace(loaded.meta.id)?.sentence).toBeTruthy());
    expect(readPlace(loaded.meta.id)?.chapter).toBe(second.id);
    rect.mockRestore();
    localStorage.clear();
  });

  it("pages or scrolls the reader and jumps through the contents", () => {
    localStorage.removeItem("refl.reader.v1");
    renderLibrary();
    const gift = screen
      .getByRole("heading", { name: "The Gift of the Magi" })
      .closest(".book-card");
    fireEvent.click(
      within(gift as HTMLElement).getByRole("button", { name: "Open book" }),
    );
    const pages = screen.getByRole("button", { name: "Pages" });
    expect(pages.getAttribute("aria-pressed")).toBe("true");
    expect(document.querySelector(".reader-pages .reader-columns .reader-paper")).not.toBeNull();
    expect(screen.getByText("Page 1 of 1")).toBeTruthy();
    expect(screen.getByRole("button", { name: "Previous page" })).toHaveProperty("disabled", true);
    // A single-page, single-chapter book has nowhere to turn to.
    fireEvent.keyDown(window, { key: "ArrowRight" });
    expect(screen.getByText("Page 1 of 1")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: "Scroll" }));
    expect(localStorage.getItem("refl.reader.v1")).toContain('"layout":"scroll"');
    expect(document.querySelector(".reader-scroll .reader-paper")).not.toBeNull();
    expect(screen.queryByText("Page 1 of 1")).toBeNull();
    expect(screen.queryByRole("button", { name: "Next page" })).toBeNull();

    fireEvent.click(screen.getByRole("button", { name: "Contents" }));
    const toc = screen.getByRole("dialog", { name: "Contents" });
    expect(within(toc).getByText("Chapters and sections")).toBeTruthy();
    expect(within(toc).getByText("1 chapter")).toBeTruthy();
    const sections = within(toc)
      .getAllByRole("button")
      .filter((button) => /^1\.\d/.test(button.textContent ?? ""));
    expect(sections.length).toBeGreaterThan(1);
    expect(sections[0]?.textContent).toContain("ONE dollar and eighty-seven cents.");
    fireEvent.click(sections[1] as HTMLElement);
    expect(screen.queryByRole("dialog", { name: "Contents" })).toBeNull();

    fireEvent.click(screen.getByRole("button", { name: "Pages" }));
    expect(localStorage.getItem("refl.reader.v1")).toContain('"layout":"paged"');
    fireEvent.click(screen.getByRole("button", { name: "Back to Library" }));
  });

  it("shows a personal book with its cover and removes it from the shelf", async () => {
    const storage = await LearnerStorage.open(`library-${crypto.randomUUID()}`);
    const book = {
      id: "book.personal-test",
      version: "1".repeat(64),
      title: { en: "My Upload" },
      level: "A2",
      license: "personal",
      source: "Uploaded by you",
      chapters: [],
    };
    await storage.putPersonalBook({
      learner_id: storage.learnerId,
      book,
      imported_at: 1,
      bytes: JSON.stringify(book).length,
    });
    await storage.putBookCover({
      learner_id: storage.learnerId,
      book_id: book.id,
      data_url: "data:image/webp;base64,AAAA",
      updated_at: 1,
    });
    try {
      renderLibrary(storage);
      expect(
        await screen.findByRole("heading", { name: "My Upload" }),
      ).toBeTruthy();
      expect(document.querySelector(".book-cover img")).not.toBeNull();
      fireEvent.click(
        screen.getByRole("button", {
          name: "Remove My Upload from the shelf",
        }),
      );
      await waitFor(() =>
        expect(screen.queryByRole("heading", { name: "My Upload" })).toBeNull(),
      );
    } finally {
      await storage.wipe();
    }
  });
});
