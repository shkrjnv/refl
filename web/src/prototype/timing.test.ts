import { describe, expect, it } from "vitest";

import { AnswerTimer, type TimedPage } from "./timing";

function page(touch = true) {
  let at = 1000;
  let hidden = false;
  let listener = () => undefined as void;
  const fake: TimedPage = {
    now: () => at,
    hidden: () => hidden,
    touch: () => touch,
    onVisibility: (next) => {
      listener = next;
      return () => {
        listener = () => undefined;
      };
    },
  };
  return {
    fake,
    wait: (ms: number) => {
      at += ms;
    },
    setHidden: (value: boolean) => {
      hidden = value;
      listener();
    },
  };
}

describe("answer timing", () => {
  it("measures a typed answer: the first letter, the typing and the corrections", () => {
    const { fake, wait } = page();
    const timer = new AnswerTimer(fake);
    wait(2000.4);
    timer.type("t");
    wait(300);
    timer.type("th");
    timer.type("thw");
    timer.type("th");
    wait(500.4);
    timer.type("the");
    wait(200);
    expect(timer.stop()).toEqual({
      latency_ms: 3001,
      first_input_ms: 2000,
      typing_ms: 1001,
      chars_typed: 4,
      edits: 1,
      input_device: "touch",
      hidden_ms: 0,
    });
  });

  it("counts a word replaced by the phone's keyboard", () => {
    const { fake } = page();
    const timer = new AnswerTimer(fake);
    timer.type("teh");
    timer.type("the");
    expect(timer.stop()).toMatchObject({ chars_typed: 5, edits: 2 });
  });

  it("takes the first touch of an option, and a choice has no typing", () => {
    const { fake, wait } = page(false);
    const timer = new AnswerTimer(fake);
    wait(1500);
    timer.choose();
    wait(4000);
    timer.choose();
    expect(timer.stop()).toEqual({
      latency_ms: 5500,
      first_input_ms: 1500,
      typing_ms: null,
      chars_typed: null,
      edits: null,
      input_device: "keyboard",
      hidden_ms: 0,
    });
  });

  it("adds up the time the page was hidden", () => {
    const { fake, wait, setHidden } = page();
    const timer = new AnswerTimer(fake);
    wait(1000);
    setHidden(true);
    wait(0.2);
    setHidden(false);
    expect(timer.stop().hidden_ms).toBe(1);
    setHidden(true);
    wait(9000);
    expect(timer.stop().hidden_ms).toBe(9001);
    setHidden(false);
    wait(3000);
    expect(timer.seconds()).toBe(4);
    timer.show();
    expect(timer.stop()).toMatchObject({ latency_ms: 0, hidden_ms: 0, first_input_ms: null });
  });

  it("starts hidden when the page is hidden", () => {
    const { fake, wait, setHidden } = page();
    setHidden(true);
    const timer = new AnswerTimer(fake);
    wait(700);
    setHidden(false);
    wait(300);
    expect(timer.stop().hidden_ms).toBe(700);
  });
});
