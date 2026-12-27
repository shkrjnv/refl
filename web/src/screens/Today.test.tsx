// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";

import { I18nProvider } from "../i18n";
import {
  ACTIVITY_DAYS,
  activitySummary,
  type ActivitySummary,
} from "../prototype/activity";
import { PrototypeContent } from "../prototype/content";
import type { LessonPreview } from "../prototype/lessonPreview";
import { writePlace } from "../prototype/readerPlace";
import { initialStatus } from "../prototype/status";
import { TodayScreen, type TodayScreenProps } from "./TodayScreen";

afterEach(cleanup);

const ARTICLE_IDS = [
  "en.gram.article.a-an-sound",
  "en.gram.article.the-first-mention",
  "en.gram.article.zero-article",
  "en.gram.article.generic-plural",
  "en.gram.article.unique-reference",
] as const;

function articleKc(id: string, title: string, rank: number) {
  return {
    kc: {
      id,
      subject: "en",
      domain: "grammar",
      title: { en: title, ru: title, uz: title },
      review: {
        en: { status: "reviewed" },
        ru: { status: "reviewed" },
        uz: { status: "reviewed" },
      },
      level: rank === 1 ? "A1" : "A2",
      importance: 0.9,
      rule: title,
      tags: [],
      observed_only: false,
    },
    status: "live",
    level_rank: rank,
  };
}

function bentoContent(): PrototypeContent {
  const bundle = {
    format_version: 10,
    content_version: "bento-test",
    content: {
      kcs: [
        articleKc(ARTICLE_IDS[0], "a or an", 1),
        articleKc(ARTICLE_IDS[1], "the first mention", 1),
        articleKc(ARTICLE_IDS[2], "zero article", 2),
        articleKc(ARTICLE_IDS[3], "generic plural", 2),
        articleKc(ARTICLE_IDS[4], "unique reference", 2),
      ],
      items: [],
      explanations: [],
      instructions: [],
      misconceptions: [
        {
          id: "m.active",
          title: {
            en: "Missing article",
            ru: "Пропущен артикль",
            uz: "Artikl tushib qolgan",
          },
        },
      ],
    },
  };
  return new PrototypeContent(
    JSON.stringify(bundle),
    "bento-test",
    "bento-digest",
    "",
  );
}

function learnerState(): string {
  const now = Date.now();
  return JSON.stringify({
    kcs: {
      [ARTICLE_IDS[0]]: {
        ever_mastered: true,
        observations: 6,
        card: {
          stability: 20,
          difficulty: 4,
          last_review: now - 86_400_000,
        },
      },
      [ARTICLE_IDS[1]]: {
        ever_mastered: false,
        observations: 4,
        card: {
          stability: 5,
          difficulty: 6,
          last_review: now - 10 * 86_400_000,
        },
      },
      [ARTICLE_IDS[2]]: {
        ever_mastered: false,
        observations: 2,
        card: {
          stability: 2,
          difficulty: 5,
          last_review: now - 86_400_000,
        },
      },
    },
    misconceptions: {
      "m.active": {
        alpha: 2,
        beta: 2,
        manifested: 3,
        updated_at: now,
      },
      "m.cured": {
        alpha: 0.5,
        beta: 8.5,
        manifested: 2,
        updated_at: now,
      },
    },
  });
}

function activityWithAnswers(): ActivitySummary {
  const days = Array.from({ length: ACTIVITY_DAYS }, (_, index) => ({
    day: `2026-${String(Math.floor(index / 28) + 1).padStart(2, "0")}-${String((index % 28) + 1).padStart(2, "0")}`,
    count: index === ACTIVITY_DAYS - 1 ? 2 : index === ACTIVITY_DAYS - 2 ? 1 : 0,
    weekday: index % 7,
  }));
  return { days, total: 3, bestStreak: 2, streak: 6, todayCount: 2, todayWords: 1 };
}

const PLAN: LessonPreview = {
  fresh: [ARTICLE_IDS[3]],
  current: [ARTICLE_IDS[2]],
  reviews: [ARTICLE_IDS[1]],
  empty: false,
  seed: 42,
};

function renderToday(
  over: Partial<TodayScreenProps> = {},
): { starts: Array<[number, number | undefined]>; words: number[]; reads: Array<string | undefined> } {
  const calls = {
    starts: [] as Array<[number, number | undefined]>,
    words: [] as number[],
    reads: [] as Array<string | undefined>,
  };
  render(
    <I18nProvider initialLocale="en">
      <TodayScreen
        content={bentoContent()}
        stateJson={learnerState()}
        learnerLabel="Learner"
        status={initialStatus(true)}
        activity={activityWithAnswers()}
        preview={async () => PLAN}
        onStart={(minutes, seed) => calls.starts.push([minutes, seed])}
        onStudyWords={() => calls.words.push(1)}
        onRead={(id) => calls.reads.push(id)}
        onOpenStats={() => undefined}
        {...over}
      />
    </I18nProvider>,
  );
  return calls;
}

describe("Today", () => {
  it("greets a learner without a display name without showing an account id", () => {
    renderToday({ learnerLabel: "" });
    expect(screen.getByText("Good to see you")).toBeTruthy();
    expect(screen.queryByText(/[0-9a-f]{8}-[0-9a-f]{4}/i)).toBeNull();
  });

  it("shows the streak and no sync diagnostics when all is well", () => {
    renderToday();
    expect(screen.getByText("Good to see you, Learner")).toBeTruthy();
    expect(screen.getByText("6 day streak")).toBeTruthy();
    expect(screen.queryByRole("status")).toBeNull();
  });

  it("names the topics of the lesson and starts that very lesson", async () => {
    const calls = renderToday();
    expect(await screen.findByRole("heading", { name: "generic plural" })).toBeTruthy();
    expect(screen.getByText("New topic")).toBeTruthy();
    expect(screen.getByText("Also in this lesson: zero article")).toBeTruthy();
    expect(screen.getByText("To review: the first mention")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "15 min" }));
    expect(
      screen.getByRole("button", { name: "15 min" }).getAttribute("aria-pressed"),
    ).toBe("true");
    fireEvent.click(screen.getByRole("button", { name: "Start session" }));
    expect(calls.starts).toEqual([[15, 42]]);
  });

  it("says that there is no lesson today and offers words instead", async () => {
    const calls = renderToday({
      preview: async () => ({ fresh: [], current: [], reviews: [], empty: true, seed: 1 }),
    });
    expect(await screen.findByRole("heading", { name: "No lesson today" })).toBeTruthy();
    expect(screen.queryByRole("button", { name: "Start session" })).toBeNull();
    fireEvent.click(screen.getAllByRole("button", { name: "Study words" })[0] as HTMLElement);
    expect(calls.words).toEqual([1]);
  });

  it("still starts a lesson when the plan could not be read", async () => {
    const calls = renderToday({ preview: () => Promise.reject(new Error("no core")) });
    fireEvent.click(await screen.findByRole("button", { name: "Start session" }));
    expect(calls.starts).toEqual([[25, undefined]]);
  });

  it("offers the book that was opened last", () => {
    writePlace(
      "book.two",
      { chapter: "c2", sentence: null },
      { title: { en: "Two", ru: "Два", uz: "Ikki" }, chapter: 2, chapters: 5 },
    );
    const calls = renderToday();
    expect(screen.getByText("Part 2 of 5")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Continue reading" }));
    expect(calls.reads).toEqual(["book.two"]);
    localStorage.clear();
  });

  it("draws one cell for each topic of the level", () => {
    renderToday();
    expect(screen.getByRole("heading", { name: "Level A1" })).toBeTruthy();
    expect(document.querySelectorAll(".day-cells li")).toHaveLength(2);
    expect(document.querySelectorAll(".day-cells .day-cell-due")).toHaveLength(1);
    expect(screen.getByText("3 times")).toBeTruthy();
  });

  it("counts tasks and words of today apart", () => {
    renderToday();
    expect(document.querySelectorAll(".day-heatmap .activity-cell")).toHaveLength(ACTIVITY_DAYS);
    expect(screen.getByText("Today: 1 tasks, 1 words.")).toBeTruthy();
  });

  it("shows sync cues only when offline or work is pending", () => {
    renderToday({ status: { ...initialStatus(false), pendingOutbox: 3, persistence: "denied" } });
    expect(screen.getByText("Offline. New answers stay on this device.")).toBeTruthy();
    expect(screen.getByText("3 answers waiting to sync.")).toBeTruthy();
  });

  it("shows empty states before any activity", () => {
    renderToday({ stateJson: null, activity: activitySummary([], null, Date.now()) });
    expect(
      screen.getByText("No recurring mistakes yet. Your first answers will surface them here."),
    ).toBeTruthy();
    expect(screen.getByText("No activity in recent weeks yet.")).toBeTruthy();
    expect(screen.queryByText(/day streak/)).toBeNull();
  });
});
