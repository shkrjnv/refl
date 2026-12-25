// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen, within } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";

import { I18nProvider } from "../i18n";
import type { NavigationPosition } from "../prototype/layout";
import { readAppCss } from "../test/appCss";
import type { ThemeName } from "../theme/tokens";
import { AppShell, navigationSection, type AppRoute } from "./AppShell";

afterEach(cleanup);

function renderShell(
  navigationPosition: NavigationPosition,
  onNavigate: (route: AppRoute) => void = () => undefined,
  active: AppRoute = "today",
  onThemeChange: (theme: ThemeName) => void = () => undefined,
  learnerLabel = "Learner",
) {
  return render(
    <I18nProvider initialLocale="en">
      <AppShell
        active={active}
        onNavigate={onNavigate}
        learnerLabel={learnerLabel}
        locale="en"
        locales={["en", "ru", "uz"]}
        onLocaleChange={() => undefined}
        theme="deep-umber"
        onThemeChange={onThemeChange}
        navigationPosition={navigationPosition}
        companion="iella"
      >
        <div>Route content</div>
      </AppShell>
    </I18nProvider>,
  );
}

const SECTIONS = ["Today", "Vocabulary", "Resources", "Progress", "Profile"];

function navLabels(nav: Element | null): (string | null)[] {
  return within(nav as HTMLElement)
    .getAllByRole("button")
    .map((item) => item.textContent);
}

describe("adaptive studio shell", () => {
  it("shows the same five sections on the sidebar and the dock", () => {
    const routes: AppRoute[] = [];
    const { container } = renderShell("left", (route) => routes.push(route));

    expect(navLabels(container.querySelector(".side-nav"))).toEqual(SECTIONS);
    // Five equal slots keep every label whole at 360 px.
    expect(navLabels(container.querySelector(".mobile-nav"))).toEqual(SECTIONS);
    expect(screen.queryByText("Settings")).toBeNull();
    expect(container.querySelector(".learner-settings-button")).toBeNull();

    const dock = container.querySelector(".mobile-nav") as HTMLElement;
    fireEvent.click(within(dock).getByRole("button", { name: "Resources" }));
    expect(routes).toEqual(["resources"]);
  });

  it("has no More sheet and no session entry", () => {
    const { container } = renderShell("bottom");
    expect(screen.queryByRole("button", { name: "More" })).toBeNull();
    expect(screen.queryByRole("button", { name: "Practice" })).toBeNull();
    expect(container.querySelector(".mobile-more-sheet")).toBeNull();
    expect(container.querySelector(".more-scrim")).toBeNull();
    const css = readAppCss();
    expect(css).not.toContain(".mobile-more-sheet");
    expect(css).not.toContain(".more-scrim");
  });

  it("marks Resources while a resource is open and Today during a session", () => {
    expect(navigationSection("library")).toBe("resources");
    expect(navigationSection("notes")).toBe("resources");
    expect(navigationSection("graph")).toBe("resources");
    expect(navigationSection("lesson")).toBe("today");
    expect(navigationSection("stats")).toBe("stats");

    const { container } = renderShell("left", () => undefined, "notes");
    const dock = container.querySelector(".mobile-nav") as HTMLElement;
    expect(
      within(dock).getByRole("button", { name: "Resources" }).getAttribute("aria-current"),
    ).toBe("page");
  });

  it("uses a neutral learner name when no display name is set", () => {
    const { container } = renderShell("left", undefined, "today", undefined, "");
    expect(
      container.querySelector(".learner-copy strong")?.textContent,
    ).toBe("Learner");
    expect(container.textContent).not.toMatch(
      /[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}/i,
    );
  });

  it("keeps a compact palette menu with all palettes and no slug labels", () => {
    const selected: ThemeName[] = [];
    const { container } = renderShell(
      "left",
      () => undefined,
      "today",
      (theme) => selected.push(theme),
    );
    expect(container.querySelectorAll(".palette-choice")).toHaveLength(0);
    expect(screen.queryByRole("button", { name: "Skin" })).toBeNull();
    const trigger = screen.getByRole("button", {
      name: "Theme: Deep Umber",
    });
    expect(trigger.textContent).not.toContain("burgundy");
    fireEvent.click(trigger);
    const palette = screen.getByRole("listbox", { name: "Theme" });
    expect(within(palette).getAllByRole("option")).toHaveLength(5);
    expect(
      within(palette).queryByText("burgundy", { exact: true }),
    ).toBeNull();
    fireEvent.click(
      within(palette).getByRole("option", { name: "Cream Paper" }),
    );
    expect(selected).toEqual(["cream-paper"]);
  });

  it("marks the bottom learner card active on the Profile route", () => {
    const { container } = renderShell("left", () => undefined, "profile");
    expect(
      container.querySelector(".learner-profile-button")?.classList.contains("active"),
    ).toBe(true);
  });

  it("keeps the identity card as a Profile shortcut without a settings gear", () => {
    const routes: AppRoute[] = [];
    renderShell("left", (route) => routes.push(route));

    fireEvent.click(screen.getByRole("button", { name: /Learner/ }));
    expect(routes).toEqual(["profile"]);
  });

  it("gives a session the whole screen", () => {
    const { container, unmount } = renderShell("left", undefined, "lesson");
    expect(container.querySelector(".studio-shell")?.hasAttribute("data-focus")).toBe(true);
    unmount();
    const today = renderShell("left").container.querySelector(".studio-shell");
    expect(today?.hasAttribute("data-focus")).toBe(false);
  });

  it("docks the primary navigation left, right, or bottom", () => {
    for (const position of ["left", "right", "bottom"] as const) {
      const { container, unmount } = renderShell(position);
      const shell = container.querySelector(".studio-shell");
      expect(shell?.getAttribute("data-nav-position")).toBe(position);
      unmount();
    }
  });
});
