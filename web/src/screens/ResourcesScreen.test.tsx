// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";

import { I18nProvider } from "../i18n";
import { guardedRoute, ResourcesBack, ResourcesScreen, type ResourceRoute } from "./ResourcesScreen";

afterEach(cleanup);

function renderResources(graphUnlocked: boolean) {
  const opened: ResourceRoute[] = [];
  const { container } = render(
    <I18nProvider initialLocale="ru">
      <ResourcesScreen graphUnlocked={graphUnlocked} onOpen={(route) => opened.push(route)} />
    </I18nProvider>,
  );
  return { opened, container };
}

describe("Resources", () => {
  it("lists the shelves, each with one line, and opens them", () => {
    const { opened, container } = renderResources(false);
    expect(screen.getByRole("heading", { name: "Ресурсы" })).toBeTruthy();
    const cards = [...container.querySelectorAll(".resources-card")];
    expect(cards.map((card) => card.getAttribute("data-resource"))).toEqual([
      "books",
      "magazine",
      "reference",
      "notes",
    ]);
    for (const card of cards) {
      expect(card.querySelector(".studio-icon")).toBeTruthy();
      expect(card.querySelector(".resources-card-copy span")?.textContent).toBeTruthy();
    }
    fireEvent.click(screen.getByRole("button", { name: /Заметки/ }));
    expect(opened).toEqual(["notes"]);
  });

  it("offers the knowledge map only from A2", () => {
    renderResources(false);
    expect(screen.queryByRole("button", { name: /Граф знаний/ })).toBeNull();
    cleanup();
    const { opened } = renderResources(true);
    fireEvent.click(screen.getByRole("button", { name: /Граф знаний/ }));
    expect(opened).toEqual(["graph"]);
  });

  it("redirects the map route to Resources while it is locked", () => {
    expect(guardedRoute("graph", false)).toBe("resources");
    expect(guardedRoute("graph", true)).toBe("graph");
    expect(guardedRoute("library", false)).toBe("library");
    expect(guardedRoute("summary", false)).toBe("summary");
  });

  it("leads back to Resources from an opened resource", () => {
    let back = 0;
    render(
      <I18nProvider initialLocale="en">
        <ResourcesBack onBack={() => (back += 1)} />
      </I18nProvider>,
    );
    fireEvent.click(screen.getByRole("button", { name: "Back to Resources" }));
    expect(back).toBe(1);
  });
});
