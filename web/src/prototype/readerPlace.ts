/** Where the reader stopped in each book. It stays on the device: reading is
 * not evidence for the model and is not synced (docs/16, «Офлайн»). */
export interface ReaderPlace {
  chapter: string;
  sentence: string | null;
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

export function writePlace(bookId: string, place: ReaderPlace): void {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify({ ...readPlaces(), [bookId]: place }));
  } catch {
    // A private window may deny storage; the book then opens at the start.
  }
}
