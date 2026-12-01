// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { I18nProvider, type Locale } from "../i18n";
import { isTourComplete, tourEvents } from "../prototype/onboarding";
import { readAppCss } from "../test/appCss";
import { EXIT_MS, IntroPages } from "./IntroPages";

afterEach(() => {
  cleanup();
  window.localStorage.removeItem("refl.tour");
});

function renderIntro(reducedMotion?: boolean, locale: Locale = "en") {
  const onDone = vi.fn();
  render(
    <I18nProvider initialLocale={locale}>
      <IntroPages onDone={onDone} reducedMotion={reducedMotion} />
    </I18nProvider>,
  );
  return { onDone };
}

const title = () => screen.getByRole("heading", { level: 1 }).textContent;
const steps = () => tourEvents().map((event) => event.step);
const next = () => screen.getByRole("button", { name: /^(Continue|Start)$/ });
const back = () => screen.getByRole("button", { name: "Back" });

const TITLES = [
  "This is Iella",
  "A session takes 10 to 25 minutes",
  "A topic comes back as you start to forget it",
  "A mistake shows what to work on",
];

/** Waits for the page, then for the tap lock of the page change to end: a
 *  tap sooner is ignored on purpose (`EXIT_MS`). */
async function onPage(index: number) {
  await waitFor(() => expect(title()).toBe(TITLES[index]));
  await new Promise((resolve) => setTimeout(resolve, EXIT_MS + 20));
}

describe("first-run intro", () => {
  it("goes forward and back, then finishes on Start", async () => {
    const { onDone } = renderIntro(true);
    await onPage(0);
    expect((back() as HTMLButtonElement).disabled).toBe(true);
    expect(screen.getByRole("img", { name: "Step 1 of 4" })).toBeTruthy();

    fireEvent.click(next());
    await onPage(1);
    fireEvent.click(back());
    await onPage(0);
    for (const index of [1, 2, 3]) {
      fireEvent.click(next());
      await onPage(index);
    }
    expect(next().textContent).toBe("Start");
    expect(screen.getByRole("img", { name: "Step 4 of 4" })).toBeTruthy();

    fireEvent.click(next());
    expect(onDone).toHaveBeenCalledTimes(1);
    expect(isTourComplete()).toBe(true);
    expect(steps()).toEqual([
      "page-1",
      "page-2",
      "page-1",
      "page-2",
      "page-3",
      "page-4",
      "finish",
      "complete",
    ]);
  });

  it("skips from any page in one tap and records where", async () => {
    const { onDone } = renderIntro(true);
    fireEvent.click(next());
    await onPage(1);
    fireEvent.click(screen.getByRole("button", { name: "Skip" }));
    expect(onDone).toHaveBeenCalledTimes(1);
    expect(isTourComplete()).toBe(true);
    expect(steps()).toEqual(["page-1", "page-2", "skip-2", "complete"]);
  });

  it("ignores a second tap while the page is leaving", async () => {
    renderIntro(false);
    fireEvent.click(next());
    fireEvent.click(next());
    await onPage(1);
    // Give a wrongly accepted second tap time to show up.
    await new Promise((resolve) => setTimeout(resolve, 500));
    expect(title()).toBe(TITLES[1]);
    expect(steps()).toEqual(["page-1", "page-2"]);
  });

  it("follows a horizontal swipe and ignores a vertical one", async () => {
    const { container } = render(
      <I18nProvider initialLocale="en">
        <IntroPages onDone={() => undefined} reducedMotion />
      </I18nProvider>,
    );
    const stage = container.querySelector(".intro-stage") as HTMLElement;
    const swipe = (fromX: number, toX: number, fromY = 300, toY = 300) => {
      fireEvent(stage, new MouseEvent("pointerdown", { bubbles: true, clientX: fromX, clientY: fromY }));
      fireEvent(stage, new MouseEvent("pointerup", { bubbles: true, clientX: toX, clientY: toY }));
    };
    swipe(300, 120);
    await onPage(1);
    swipe(200, 210, 100, 400);
    await new Promise((resolve) => setTimeout(resolve, 450));
    expect(title()).toBe(TITLES[1]);
    swipe(100, 300);
    await onPage(0);
  });

  it("shows the final frames under reduced motion", () => {
    const { container } = render(
      <I18nProvider initialLocale="en">
        <IntroPages onDone={() => undefined} reducedMotion />
      </I18nProvider>,
    );
    expect(container.querySelector(".intro-root")?.getAttribute("data-reduced")).toBe("true");
    // Page 1: Iella is perched; the wing frames stay hidden.
    const perch = container.querySelector('.intro-p1-flight [data-frame="perch"]');
    expect(perch?.classList.contains("intro-frame-off")).toBe(false);
    for (const frame of ["up", "down", "glide"]) {
      expect(
        container
          .querySelector(`.intro-p1-flight [data-frame="${frame}"]`)
          ?.classList.contains("intro-frame-off"),
      ).toBe(true);
    }

    const css = readAppCss();
    // Without animation the flight rests at the end of its path.
    expect(css).toMatch(/\.intro-p1-flight,\s*\.intro-p2-flight \{[^}]*offset-distance: 100%/);
    expect(css).toMatch(
      /\.intro-root\[data-reduced="true"\] \.intro-mv \{\s*animation: intro-fade /,
    );
    expect(css).toMatch(
      /\.intro-root\[data-reduced="true"\] \.intro-lp,[^{]*\.intro-fl,[^{]*\.intro-fr,[^{]*\.intro-fx \{\s*animation: none !important;/,
    );
    expect(css).toMatch(
      /@media \(prefers-reduced-motion: reduce\) \{\s*\.intro-root \.intro-mv \{\s*animation: intro-fade/,
    );
  });

  it("writes page 4 for the learner's own language", async () => {
    renderIntro(true, "ru");
    for (let index = 0; index < 3; index += 1) {
      fireEvent.click(screen.getByRole("button", { name: "Продолжить" }));
      await waitFor(() =>
        expect(document.querySelector(".intro-page")?.getAttribute("data-page")).toBe(
          String(index + 2),
        ),
      );
    }
    expect(
      screen.getByText(
        "В русском нет артиклей, поэтому их легко пропустить. Перед одним предметом нужен a.",
      ),
    ).toBeTruthy();
    expect(screen.getByRole("button", { name: "Начать" })).toBeTruthy();
  });
});
