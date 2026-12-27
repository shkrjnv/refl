import type { Localized } from "../generated/core/Localized";

/** Where the reader stopped in each book. It stays on the device: reading is
 * not evidence for the model and is not synced (docs/16, «Офлайн»). */
export interface ReaderPlace {
  chapter: string;
  sentence: string | null;
}

/** What "Continue reading" needs to know without loading the book. */
export interface OpenedBook {
  id: string;
  title: Localized;
  /** From 1. */
  chapter: number;
  chapters: number;
}

const STORAGE_KEY = "refl.reader.places.v1";

function readPlaces(): Record<string, unknown> {
  try {
    const parsed: unknown = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "{}");
    return typeof parsed === "object" && parsed !== null && !Array.isArray(parsed)
      ? (parsed as Record<string, unknown>)
      : {};
  } catch {
    return {};
  }
}

export function readPlace(bookId: string): ReaderPlace | null {
  const place = readPlaces()[bookId];
  if (typeof place !== "object" || place === null) {
    return null;
  }
  const { chapter, sentence } = place as Record<string, unknown>;
  return typeof chapter === "string"
    ? { chapter, sentence: typeof sentence === "string" ? sentence : null }
    : null;
}

export function writePlace(
  bookId: string,
  place: ReaderPlace,
  opened?: Omit<OpenedBook, "id">,
  now = Date.now(),
): void {
  try {
    localStorage.setItem(
      STORAGE_KEY,
      JSON.stringify({
        ...readPlaces(),
        [bookId]: { ...place, ...(opened ? { opened: { ...opened, at: now } } : {}) },
      }),
    );
  } catch {
    // A private window may deny storage; the book then opens at the start.
  }
}

/** The book opened last on this device. */
export function lastOpened(): OpenedBook | null {
  let last: (OpenedBook & { at: number }) | null = null;
  for (const [id, place] of Object.entries(readPlaces())) {
    const opened = (place as { opened?: Partial<OpenedBook & { at: number }> } | null)?.opened;
    if (
      opened &&
      typeof opened.at === "number" &&
      typeof opened.chapter === "number" &&
      typeof opened.chapters === "number" &&
      typeof opened.title?.en === "string" &&
      (last === null || opened.at > last.at)
    ) {
      last = {
        id,
        title: opened.title,
        chapter: opened.chapter,
        chapters: opened.chapters,
        at: opened.at,
      };
    }
  }
  return last && { id: last.id, title: last.title, chapter: last.chapter, chapters: last.chapters };
}
