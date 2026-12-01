// @vitest-environment jsdom

import { existsSync, readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";

import { readAppCss } from "../test/appCss";
import { IELLA_FRAMES, IELLA_TOKENS } from "./iellaFrames";
import { IellaSprite } from "./IellaSprite";

afterEach(cleanup);

const DESIGN_FILE = "../design/iella/iella-32.json";

describe("Iella sprite", () => {
  it("matches design/iella/iella-32.json", () => {
    // The Nix web check only sees web/; the repository checkout has the file.
    if (!existsSync(DESIGN_FILE)) {
      return;
    }
    const design = JSON.parse(readFileSync(DESIGN_FILE, "utf8")) as {
      tokens: Record<string, string>;
      frames: Record<string, unknown>;
    };
    expect(IELLA_TOKENS).toEqual(design.tokens);
    expect(IELLA_FRAMES).toEqual(design.frames);
  });

  it("keeps its colours across palettes and skins: only light and dark set them", () => {
    // docs/06: the approved bird in every palette.
    const tokens = readFileSync(
      resolve(dirname(fileURLToPath(import.meta.url)), "../theme/tokens.css"),
      "utf8",
    );
    const rules = [...(tokens + readAppCss()).matchAll(/([^{}]+)\{([^{}]*)\}/g)];
    const themed = rules.filter(([, selector]) => /data-(palette|skin)/.test(selector ?? ""));
    expect(themed.length).toBeGreaterThan(0);
    for (const [, selector, body] of themed) {
      expect(body, selector?.trim()).not.toMatch(/--iella-/);
    }
  });

  it("draws the 32 x 28 artboard at a whole-pixel scale", () => {
    const { container } = render(<IellaSprite size={72} />);
    const svg = container.querySelector("svg");
    expect(svg?.getAttribute("viewBox")).toBe("0 -1 32 29");
    expect(svg?.getAttribute("shape-rendering")).toBe("crispEdges");
    expect(svg?.getAttribute("overflow")).toBe("visible");
    expect(svg?.getAttribute("width")).toBe("64");
    expect(svg?.getAttribute("height")).toBe("58");

    cleanup();
    const small = render(<IellaSprite size={20} />).container.querySelector("svg");
    expect(small?.getAttribute("width")).toBe("32");
  });

  it("uses one path per colour, filled from the --iella-* tokens", () => {
    const { container } = render(<IellaSprite frame="glide" />);
    const frame = container.querySelector(".iella-frame");
    const paths = [...(frame?.querySelectorAll("path") ?? [])];
    const colors = paths.map((path) => path.getAttribute("data-color"));
    expect(new Set(colors).size).toBe(colors.length);
    for (const path of paths) {
      expect(path.getAttribute("fill")).toMatch(/^var\(--iella-[a-z-]+\)$/);
    }
  });

  it("selects the frame and blinks only while perched", () => {
    const { container, rerender } = render(<IellaSprite />);
    let svg = container.querySelector("svg");
    expect(svg?.getAttribute("data-frame")).toBe("perch");
    expect(container.querySelector(".iella-blink")).toBeTruthy();

    rerender(<IellaSprite frame="up" />);
    svg = container.querySelector("svg");
    expect(svg?.getAttribute("data-frame")).toBe("up");
    expect(container.querySelector(".iella-blink")).toBeNull();
    // The raised wing reaches the top row, which the perched frame leaves empty.
    expect(
      container.querySelector('.iella-frame path[data-color="K"]')?.getAttribute("d"),
    ).toContain("M4 0h5");
  });

  it("shows the perched frame for every mood", () => {
    for (const mood of ["idle", "perched", "curious", "proud"] as const) {
      const { container } = render(<IellaSprite mood={mood} />);
      const svg = container.querySelector("svg");
      expect(svg?.getAttribute("data-mood")).toBe(mood);
      expect(svg?.getAttribute("data-frame")).toBe("perch");
      cleanup();
    }
  });

  it("mirrors with scaleX(-1) when looking left", () => {
    const { container, rerender } = render(<IellaSprite look="left" />);
    expect(container.querySelector("svg > g")?.getAttribute("transform")).toBe(
      "translate(32 0) scale(-1 1)",
    );
    rerender(<IellaSprite look="right" />);
    expect(container.querySelector("svg > g")?.getAttribute("transform")).toBeNull();
  });

  it("keeps every pixel inside the group that breathes", () => {
    const { container } = render(<IellaSprite />);
    const idle = container.querySelector(".iella-idle");
    const paths = container.querySelectorAll("path");
    expect(paths.length).toBeGreaterThan(0);
    for (const path of paths) {
      expect(idle?.contains(path)).toBe(true);
    }
    const css = readAppCss();
    expect(css).toMatch(/\.iella-sprite \.iella-idle \{\s*animation: iella-idle-breathe/);
    expect(css).toMatch(/\.iella-sprite \.iella-blink \{\s*opacity: 0;/);
  });

  it("exposes an optional labelled button", () => {
    let opened = false;
    render(
      <IellaSprite
        size={48}
        label="Ask Iella for a tip"
        onActivate={() => {
          opened = true;
        }}
      />,
    );
    fireEvent.click(screen.getByRole("button", { name: "Ask Iella for a tip" }));
    expect(opened).toBe(true);
  });
});
