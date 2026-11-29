// @vitest-environment jsdom

import { cleanup, render } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";

import { RichText, segments } from "./RichText";

afterEach(cleanup);

function html(text: string) {
  const { container } = render(
    <p>
      <RichText text={text} />
    </p>,
  );
  return container.querySelector("p")!;
}

describe("RichText", () => {
  it("marks English fragments with lang and their key part", () => {
    const p = html("Говорят ***some** advice*.");
    const en = p.querySelector(".rt-en")!;
    expect(en.getAttribute("lang")).toBe("en");
    expect(en.textContent).toBe("some advice");
    expect(en.querySelector("mark.rt-key")!.textContent).toBe("some");
    expect(p.textContent).toBe("Говорят some advice.");
  });

  it("shows the form after «а не», «not» or before «emas» as wrong", () => {
    const ru = html("***some** advice*, а не *an advice*.");
    const [right, wrong] = Array.from(ru.querySelectorAll(".rt-en"));
    expect(right!.classList.contains("rt-wrong")).toBe(false);
    expect(wrong!.classList.contains("rt-wrong")).toBe(true);
    const en = html("*He goes*, not *He go*.");
    expect(en.querySelectorAll(".rt-wrong")).toHaveLength(1);
    expect(en.querySelector(".rt-wrong")!.textContent).toBe("He go");
    const uz = html("*He go* emas, *He goes*.");
    expect(uz.querySelector(".rt-wrong")!.textContent).toBe("He go");
    const first = html("не *He a student*, а *He is a student*.");
    expect(first.querySelector(".rt-wrong")!.textContent).toBe("He a student");
  });

  it("keeps a bold ending inside a word", () => {
    const p = html("*three chair**s***");
    expect(p.querySelector(".rt-en")!.textContent).toBe("three chairs");
    expect(p.querySelector("mark")!.textContent).toBe("s");
  });

  it("shows unbalanced marks as written", () => {
    expect(segments("a *b")).toBeNull();
    expect(html("a *b").textContent).toBe("a *b");
  });

  it("leaves a word like «нет» alone", () => {
    const p = html("В русском этого нет, а в английском *a cat*.");
    expect(p.querySelector(".rt-wrong")).toBeNull();
  });
});
