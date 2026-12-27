import { describe, expect, it, vi } from "vitest";

import type { LearnerStorage } from "../db/storage";
import { testContent } from "../screens/testContent";
import { stillPage } from "../test/page";
import { ClientClock } from "../sync/uuidv7";
import type { LessonCore } from "./lesson";
import type { JsonObject, JsonValue } from "../types/json";
import { LessonRunner, randomSeed } from "./lesson";

function storage(): LearnerStorage {
  return {
    getClockOffset: async () => 0,
    getSnapshot: async () => null,
    putSnapshot: async () => undefined,
    queueOutbox: async () => undefined,
  } as unknown as LearnerStorage;
}

function core(overrides: Partial<LessonCore> = {}): LessonCore {
  return {
    coreInfo: async () => ({
      core_version: "0.0.0",
      schema_version: 2,
      fold_version: "fold",
      max_bundle_format: 10,
    }),
    planSession: async () => ({ plan: {}, issued: null }),
    nextItem: async () => ({ kind: "finished", end: {} }),
    replanSession: async () => ({ plan: {}, rule: null, issued: null }),
    checkAnswer: vi.fn(),
    foldState: async () => ({
      snapshot: {},
      state_hash: "hash",
      incomplete: false,
      last_event_id: null,
      stale: false,
    }),
    ...overrides,
  } as LessonCore;
}

describe("lesson runner", () => {
  it("locks updates until the lesson screen ends", async () => {
    let active = false;
    const runner = new LessonRunner({
      storage: storage(),
      core: core(),
      content: testContent(),
      learnerId: "01930000-0000-7000-8000-0000000000aa",
      locale: "en",
      clock: new ClientClock(),
      page: stillPage,
      gate: {
        beginSession: () => {
          active = true;
        },
        endSession: () => {
          active = false;
        },
      },
    });
    const view = await runner.start();
    expect(view.phase).toBe("summary");
    expect(active).toBe(true);
    runner.finish();
    expect(active).toBe(false);
  });

  it("releases the lock when planning fails", async () => {
    let active = false;
    const runner = new LessonRunner({
      storage: storage(),
      core: core({
        planSession: async () => {
          throw new Error("no plan");
        },
      }),
      content: testContent(),
      learnerId: "01930000-0000-7000-8000-0000000000aa",
      locale: "en",
      clock: new ClientClock(),
      page: stillPage,
      gate: {
        beginSession: () => {
          active = true;
        },
        endSession: () => {
          active = false;
        },
      },
    });
    await expect(runner.start()).rejects.toThrow("no plan");
    expect(active).toBe(false);
  });

  it("logs what the planner and the model need", async () => {
    const events: JsonObject[] = [];
    const seeds: number[] = [];
    const outcomes: JsonValue[] = [];
    const decision = (scope: string, trigger: string | null = null) => ({
      type: "plan_issued",
      scope,
      trigger,
    });
    const item = { id: "test.gap", version: 1 };
    let step = 0;
    let time = 0;
    const store = storage();
    store.queueOutbox = async (record) => {
      events.push(record.event as JsonObject);
    };
    const runner = new LessonRunner({
      topic: "en.gram.article.a-an-sound",
      storage: store,
      core: core({
        planSession: async (_bundle, _state, _now, _budget, lang, seed, topic) => {
          expect(lang).toBe("ru");
          expect(topic).toBe("en.gram.article.a-an-sound");
          seeds.push(seed);
          return { plan: {}, issued: decision("session") };
        },
        nextItem: async (_bundle, _state, _plan, _now, seed) => {
          seeds.push(seed);
          step += 1;
          if (step === 1) {
            return {
              kind: "lesson",
              kc: "en.gram.article.a-an-sound",
              explanation: "test.explanation",
            };
          }
          return step === 2
            ? {
                kind: "item",
                item,
                slot: 0,
                issued: decision("next_item"),
                context: "practice",
              }
            : { kind: "finished", end: "nothing_due" };
        },
        replanSession: async (_bundle, _state, _plan, outcome) => {
          outcomes.push(outcome);
          return { plan: {}, rule: null, issued: [decision("session", "rapid_guesses")] };
        },
        checkAnswer: async () => ({
          kind: "checked",
          item,
          slot: 0,
          verdict: "wrong",
          misconception: null,
          elapsed_ms: 0,
        }),
        foldState: async (_bundle, _lexicon, _state, batch) => ({
          snapshot: {},
          state_hash: "hash",
          incomplete: false,
          last_event_id: null,
          stale: false,
          answer: batch.some((e) => JSON.stringify(e).includes('"answer"'))
            ? { correct: false, rapid: true }
            : null,
        }),
      }),
      content: testContent(),
      learnerId: "01930000-0000-7000-8000-0000000000aa",
      locale: "ru",
      clock: new ClientClock(),
      page: { ...stillPage, now: () => time },
      seed: () => 40 + seeds.length,
    });
    await runner.start();
    await runner.submitPretest({ kind: "text", value: "a" });
    time += 12_000;
    await runner.continueExplanation();
    time += 800;
    runner.noteText("a");
    runner.noteHint();
    time += 200;
    await runner.submitAnswer({ kind: "text", value: "a" });
    await runner.advanceAfterFeedback();

    const payloads = events.map((event) => event["payload"] as JsonObject);
    expect(payloads.map((p) => [p["type"], p["scope"] ?? null])).toEqual([
      ["plan_issued", "session"],
      ["answer", null],
      ["explanation_viewed", null],
      ["plan_issued", "session"],
      ["plan_issued", "next_item"],
      ["answer", null],
      ["plan_issued", "session"],
    ]);
    expect(new Set(events.map((event) => event["session_id"])).size).toBe(1);
    const ids = events.map((event) => String(event["event_id"]));
    expect([...ids].sort()).toEqual(ids);
    expect(payloads[2]).toMatchObject({ explanation: "test.explanation", seconds: 12 });
    expect(payloads[5]).toMatchObject({
      latency_ms: 1000,
      first_input_ms: 800,
      typing_ms: 200,
      chars_typed: 1,
      edits: 0,
      input_device: "touch",
      hidden_ms: 0,
      hints: 1,
    });
    // The planner hears from the model that the answer was a guess.
    expect(outcomes[1]).toMatchObject({ kind: "answer", correct: false, rapid: true });
    expect(seeds).toEqual([40, 41, 42, 43]);
  });

  it("draws safe integers", () => {
    const seeds = Array.from({ length: 200 }, randomSeed);
    expect(seeds.every((seed) => Number.isSafeInteger(seed) && seed >= 0)).toBe(true);
    expect(new Set(seeds).size).toBe(200);
    expect(Math.max(...seeds)).toBeGreaterThan(2 ** 50);
  });
});
