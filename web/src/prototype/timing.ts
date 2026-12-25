import type { InputDevice } from "../generated/core/InputDevice";
import type { JsonObject } from "../types/json";

/**
 * The time of one task on the screen (docs/02, «Событие ответа»). Fluency
 * counts only answers that carry all of it, and without fluency no topic is
 * ever mastered. Only sums are kept, never the rhythm of the keys (docs/14).
 */
export interface AnswerTiming {
  latency_ms: number;
  first_input_ms: number | null;
  typing_ms: number | null;
  chars_typed: number | null;
  edits: number | null;
  input_device: InputDevice;
  hidden_ms: number;
}

/** What the timer needs from the page; tests pass their own. */
export interface TimedPage {
  now(): number;
  hidden(): boolean;
  /** A phone or a tablet: its keyboard is on the screen. */
  touch(): boolean;
  onVisibility(listener: () => void): () => void;
}

export const browserPage: TimedPage = {
  now: () => performance.now(),
  hidden: () => document.visibilityState === "hidden",
  touch: () => window.matchMedia?.("(pointer: coarse)").matches ?? false,
  onVisibility: (listener) => {
    document.addEventListener("visibilitychange", listener);
    return () => document.removeEventListener("visibilitychange", listener);
  },
};

export class AnswerTimer {
  readonly #page: TimedPage;
  readonly #unsubscribe: () => void;
  #shownAt = 0;
  #firstAt: number | null = null;
  #hiddenSince: number | null = null;
  #hiddenMs = 0;
  #text: string | null = null;
  #chars = 0;
  #edits = 0;

  constructor(page: TimedPage = browserPage) {
    this.#page = page;
    this.#unsubscribe = page.onVisibility(() => this.#visibility());
    this.show();
  }

  dispose(): void {
    this.#unsubscribe();
  }

  /** A new task or text is on the screen. */
  show(): void {
    this.#shownAt = this.#page.now();
    this.#firstAt = null;
    this.#hiddenMs = 0;
    this.#hiddenSince = this.#page.hidden() ? this.#shownAt : null;
    this.#text = null;
    this.#chars = 0;
    this.#edits = 0;
  }

  /** The learner touched an option. */
  choose(): void {
    this.#firstAt ??= this.#page.now();
  }

  /** The text of the answer field changed. */
  type(value: string): void {
    this.#firstAt ??= this.#page.now();
    const before = [...(this.#text ?? "")];
    const after = [...value];
    let start = 0;
    while (start < before.length && before[start] === after[start]) {
      start += 1;
    }
    let end = 0;
    while (
      end < before.length - start &&
      end < after.length - start &&
      before[before.length - 1 - end] === after[after.length - 1 - end]
    ) {
      end += 1;
    }
    this.#edits += before.length - start - end;
    this.#chars += after.length - start - end;
    this.#text = value;
  }

  /** The answer is sent. Every part is measured by one clock and rounded
   * once, so the parts never exceed the whole. */
  stop(): AnswerTiming {
    const now = this.#page.now();
    const latency = Math.max(0, Math.round(now - this.#shownAt));
    const first =
      this.#firstAt === null
        ? null
        : Math.min(latency, Math.max(0, Math.round(this.#firstAt - this.#shownAt)));
    const hidden =
      this.#hiddenMs + (this.#hiddenSince === null ? 0 : now - this.#hiddenSince);
    const typed = this.#text !== null;
    return {
      latency_ms: latency,
      first_input_ms: first,
      typing_ms: typed && first !== null ? latency - first : null,
      chars_typed: typed ? this.#chars : null,
      edits: typed ? this.#edits : null,
      input_device: this.#page.touch() ? "touch" : "keyboard",
      // A short switch away is still a switch: it must not round to «never».
      hidden_ms: Math.min(latency, Math.ceil(hidden)),
    };
  }

  /** Whole seconds the text was in view. */
  seconds(): number {
    const { latency_ms, hidden_ms } = this.stop();
    return Math.round((latency_ms - hidden_ms) / 1000);
  }

  #visibility(): void {
    const now = this.#page.now();
    if (this.#page.hidden()) {
      this.#hiddenSince ??= now;
    } else if (this.#hiddenSince !== null) {
      this.#hiddenMs += now - this.#hiddenSince;
      this.#hiddenSince = null;
    }
  }
}

/** The timing fields of an answer event. */
export function timingFields(timing: AnswerTiming): JsonObject {
  return { ...timing };
}
