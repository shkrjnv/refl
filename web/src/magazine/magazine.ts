/**
 * The daily magazine (docs/16, «Журнал»): issues made by `tools/magazine` from
 * openly licensed articles. An issue is an ordinary compiled book, so the
 * reader opens it like any other. Nobody at refl has read the texts, and the
 * screen says so. The service worker keeps the list and every opened issue.
 */
import type { Book } from "../generated/core/Book";
import type { Localized } from "../generated/core/Localized";
import type { LoadedBook } from "../prototype/books";

export interface MagazineArticle {
  title: string;
  section: Localized;
  source: string;
  level: string;
  words: number;
}

export interface MagazineIssue {
  id: string;
  date: string;
  file: string;
  version: string;
  bytes: number;
  level: string;
  title: Localized;
  articles: MagazineArticle[];
}

type Load = (url: string) => Promise<Response>;

async function json(url: string, load: Load): Promise<unknown> {
  const response = await load(url);
  // Without a magazine on the server the address may answer with the app page.
  if (!response.ok || response.headers.get("content-type")?.includes("html")) {
    throw new Error(`${url}: no magazine here`);
  }
  return response.json();
}

/** Issues, the newest first. */
export async function loadIssues(load: Load = fetch): Promise<MagazineIssue[]> {
  const index = (await json("/magazine/index.json", load)) as { issues?: MagazineIssue[] };
  return index.issues ?? [];
}

export async function loadIssue(issue: MagazineIssue, load: Load = fetch): Promise<LoadedBook> {
  const book = (await json(`/magazine/${issue.file}`, load)) as Book;
  if (book.id !== issue.id || book.version !== issue.version) {
    throw new Error(`${issue.file}: not the issue of the list`);
  }
  return {
    meta: {
      id: issue.id,
      version: issue.version,
      bytes: issue.bytes,
      digest: issue.version,
      level: issue.level,
      title: issue.title,
    },
    book,
    json: JSON.stringify(book),
    coverUrl: null,
  };
}
