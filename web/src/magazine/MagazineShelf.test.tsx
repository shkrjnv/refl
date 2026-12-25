// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { I18nProvider } from "../i18n";
import { loadIssue, loadIssues, type MagazineIssue } from "./magazine";
import { MagazineShelf } from "./MagazineShelf";

const title = { en: "Magazine, 26 December 2026", ru: "Журнал", uz: "Jurnal" };
const issue: MagazineIssue = {
  id: "book.magazine-2026-12-26",
  date: "2026-12-26",
  file: "book.magazine-2026-12-26.abc.json",
  version: "abc",
  bytes: 10,
  level: "B2",
  title,
  articles: [
    {
      title: "The bakers who open at four",
      section: { en: "Food", ru: "Еда", uz: "Taom" },
      source: "Global Voices",
      level: "B2",
      words: 610,
    },
  ],
};
const book = { id: issue.id, version: "abc", title, level: "B2", chapters: [] };

function serve(files: Record<string, unknown>) {
  return vi.fn(async (url: string) =>
    url in files
      ? new Response(JSON.stringify(files[url]))
      : new Response("<!doctype html>", { headers: { "content-type": "text/html" } }),
  );
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("magazine", () => {
  it("lists issues and opens one as a book", async () => {
    vi.stubGlobal("fetch", serve({ "/magazine/index.json": { issues: [issue] }, [`/magazine/${issue.file}`]: book }));
    const onOpen = vi.fn();
    render(
      <I18nProvider initialLocale="en">
        <MagazineShelf locale="en" onOpen={onOpen} />
      </I18nProvider>,
    );
    expect(await screen.findByText("The bakers who open at four")).toBeTruthy();
    expect(document.body.textContent).toContain("Global Voices");
    expect(document.body.textContent).toContain("nobody at refl has checked them");
    fireEvent.click(screen.getByRole("button", { name: "Read the issue" }));
    await waitFor(() => expect(onOpen).toHaveBeenCalledTimes(1));
    expect(onOpen.mock.calls[0]?.[0].meta.id).toBe(issue.id);
  });

  it("offers to try again when there is no magazine on the server", async () => {
    vi.stubGlobal("fetch", serve({}));
    render(
      <I18nProvider initialLocale="en">
        <MagazineShelf locale="en" onOpen={vi.fn()} />
      </I18nProvider>,
    );
    expect(await screen.findByRole("button", { name: "Try again" })).toBeTruthy();
    await expect(loadIssues(serve({}))).rejects.toThrow();
  });

  it("refuses a file that is not the issue of the list", async () => {
    const load = serve({ [`/magazine/${issue.file}`]: { ...book, version: "other" } });
    await expect(loadIssue(issue, load)).rejects.toThrow("not the issue");
  });
});
