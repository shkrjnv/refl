import type {
  AnswerCheckResult,
  CoreInfo,
  FoldResult,
  NextItemResult,
  PlanSessionResult,
  ReplanSessionResult,
} from "../wasm/types";
import type { AnswerContext } from "../generated/core/AnswerContext";
import type { Explanation } from "../generated/core/Explanation";
import type { ItemRef } from "../generated/core/ItemRef";
import type { LearnerStorage } from "../db/storage";
import type { Locale } from "../i18n";
import { isJsonObject, type JsonObject, type JsonValue } from "../types/json";
import { ClientClock } from "../sync/uuidv7";
import { buildItemView, type ItemView } from "./item";
import type { PrototypeContent } from "./content";
import { buildEvent, type SessionGate } from "./session";
import { AnswerTimer, timingFields, type AnswerTiming, type TimedPage } from "./timing";

export interface LessonCore {
  coreInfo(): Promise<CoreInfo>;
  planSession(
    bundleJson: string,
    snapshotJson: string,
    nowMs: number,
    budgetMs: number,
    lang: Locale,
    seed: number,
    topic?: string,
  ): Promise<PlanSessionResult>;
  nextItem(
    bundleJson: string,
    snapshotJson: string,
    planJson: string,
    nowMs: number,
    seed: number,
  ): Promise<NextItemResult>;
  replanSession(
    bundleJson: string,
    snapshotJson: string,
    planJson: string,
    outcome: JsonValue,
    nowMs: number,
  ): Promise<ReplanSessionResult>;
  checkAnswer(
    bundleJson: string,
    lexiconJson: string,
    itemRef: JsonValue,
    response: JsonValue,
    elapsedMs: number,
  ): Promise<AnswerCheckResult>;
  foldState(
    bundleJson: string,
    lexiconJson: string,
    snapshotJson: string | null,
    events: JsonValue[],
  ): Promise<FoldResult>;
}

export type LessonPhase =
  | "pretest"
  | "explanation"
  | "practice"
  | "feedback"
  | "summary";

export interface LessonFeedback {
  correct: boolean;
  verdict: string;
  why: string;
  misconception: string | null;
  correctAnswer: string;
}

export interface LessonExplanation {
  id: string;
  kcId: string;
  title: string;
  body: string;
  l1Contrast: string | null;
  examples: string[];
}

export interface LessonSummary {
  answered: number;
  correct: number;
  accuracy: number;
  durationMs: number;
  kcTitles: string[];
  masteredKcs: string[];
  openedKcs: string[];
}

export interface LessonView {
  phase: LessonPhase;
  item: ItemView | null;
  explanation: LessonExplanation | null;
  feedback: LessonFeedback | null;
  summary: LessonSummary | null;
  answered: number;
  planned: number;
}

export interface LessonRunnerOptions {
  storage: LearnerStorage;
  core: LessonCore;
  content: PrototypeContent;
  learnerId: string;
  locale: Locale;
  clock?: ClientClock;
  budgetMs?: number;
  sessionId?: string;
  gate?: SessionGate;
  page?: TimedPage;
  /** The topic the learner chose; without it the planner chooses. */
  topic?: string;
  /** Seeds of the planner's draws. */
  seed?: () => number;
}

interface AnswerLog {
  view: ItemView;
  response: JsonValue;
  result: AnswerCheckResult;
  /** The model took it for a guess: too fast to have read the task. */
  rapid: boolean;
}

const DEFAULT_BUDGET_MS = 25 * 60 * 1000;

/** 53 random bits: every safe integer from 0. */
export function randomSeed(): number {
  const [high = 0, low = 0] = crypto.getRandomValues(new Uint32Array(2));
  return (high >>> 11) * 2 ** 32 + low;
}

/** The planner's decisions, ready to be logged (docs/11, «Лог решений»). */
function decisionsOf(issued: JsonValue): JsonObject[] {
  return (Array.isArray(issued) ? issued : [issued])
    .filter(isJsonObject)
    .filter((decision) => decision["type"] === "plan_issued");
}

export function verdictOf(result: AnswerCheckResult): string {
  return result.kind === "checked" ? result.verdict : "unrecognized";
}

export function isCorrect(result: AnswerCheckResult): boolean {
  return (
    result.kind === "checked" &&
    (result.verdict === "correct" || result.verdict === "typo")
  );
}

function emptyView(phase: LessonPhase): LessonView {
  return {
    phase,
    item: null,
    explanation: null,
    feedback: null,
    summary: null,
    answered: 0,
    planned: 0,
  };
}

export class LessonRunner {
  readonly #storage: LearnerStorage;
  readonly #core: LessonCore;
  readonly #content: PrototypeContent;
  readonly #learnerId: string;
  readonly #locale: Locale;
  readonly #clock: ClientClock;
  readonly #budgetMs: number;
  readonly #sessionId: string;
  readonly #gate: SessionGate | undefined;
  readonly #timer: AnswerTimer;
  readonly #seed: () => number;
  readonly #topic: string | undefined;
  /** Decisions made and not yet written: they go with the next event. */
  #decisions: JsonObject[] = [];
  #hints = 0;
  #coreInfo: CoreInfo | null = null;
  #plan: JsonValue | null = null;
  #planJson = "";
  #stateJson = "";
  #startedAt = 0;
  #phase: LessonPhase = "practice";
  #answerContext: AnswerContext = "practice";
  #item: ItemView | null = null;
  #explanation: LessonExplanation | null = null;
  #feedback: LessonFeedback | null = null;
  #summary: LessonSummary | null = null;
  #answers: AnswerLog[] = [];
  #initialKcs = new Set<string>();

  constructor(options: LessonRunnerOptions) {
    this.#storage = options.storage;
    this.#core = options.core;
    this.#content = options.content;
    this.#learnerId = options.learnerId;
    this.#locale = options.locale;
    this.#clock = options.clock ?? new ClientClock();
    this.#budgetMs = options.budgetMs ?? DEFAULT_BUDGET_MS;
    this.#sessionId = options.sessionId ?? this.#clock.nextEventId();
    this.#gate = options.gate;
    this.#timer = new AnswerTimer(options.page);
    this.#seed = options.seed ?? randomSeed;
    this.#topic = options.topic;
  }

  view(): LessonView {
    return {
      phase: this.#phase,
      item: this.#item,
      explanation: this.#explanation,
      feedback: this.#feedback,
      summary: this.#summary,
      answered: this.#answers.length,
      planned: this.#plannedSteps(),
    };
  }

  async start(): Promise<LessonView> {
    this.#gate?.beginSession();
    try {
      this.#clock.setOffset(await this.#storage.getClockOffset());
      this.#coreInfo = await this.#core.coreInfo();
      let snapshot = await this.#storage.getSnapshot();
      if (!snapshot) {
        const folded = await this.#core.foldState(
          this.#content.bundleJson,
          this.#content.lexiconJson,
          null,
          [],
        );
        this.#stateJson = JSON.stringify(folded.snapshot);
        await this.#saveSnapshot(folded, null);
      } else {
        this.#stateJson = snapshot.state_json;
        this.#initialKcs = new Set(Object.keys(this.#kcsObject(this.#stateJson)));
      }
      this.#startedAt = this.#clock.now();
      const plan = await this.#core.planSession(
        this.#content.bundleJson,
        this.#stateJson,
        this.#startedAt,
        this.#budgetMs,
        this.#locale,
        this.#seed(),
        this.#topic,
      );
      this.#decisions = decisionsOf(plan.issued);
      this.#plan = plan.plan;
      this.#planJson = JSON.stringify(plan.plan);
      await this.#advance();
      return this.view();
    } catch (error) {
      this.#gate?.endSession();
      throw error;
    }
  }

  /** Ends the update lock when the runner leaves the screen. */
  finish(): void {
    this.#timer.dispose();
    this.#gate?.endSession();
  }

  /** The learner touched an option of the task on the screen. */
  noteChoice(): void {
    this.#timer.choose();
  }

  /** The answer field of the task on the screen changed. */
  noteText(value: string): void {
    this.#timer.type(value);
  }

  /** The learner opened the hint: the answer is not independent any more. */
  noteHint(): void {
    this.#hints = 1;
  }

  async submitPretest(response: JsonValue): Promise<LessonView> {
    if (this.#phase !== "pretest" || !this.#item) {
      throw new Error("there is no pretest to answer");
    }
    const view = this.#item;
    const timing = this.#timer.stop();
    const result = await this.#check(view, response, timing);
    await this.#logAnswer(view, response, result, "lesson", timing);
    this.#feedback = this.#feedbackFor(view, result);
    this.#phase = "explanation";
    this.#timer.show();
    return this.view();
  }

  async continueExplanation(): Promise<LessonView> {
    if (this.#phase !== "explanation") {
      throw new Error("the explanation is not open");
    }
    const read = this.#content.explanation(this.#explanation?.id ?? "");
    if (read) {
      await this.#append([
        {
          type: "explanation_viewed",
          explanation: read.id,
          depth: read.depth,
          seconds: this.#timer.seconds(),
        },
      ]);
    }
    const adapted = await this.#core.replanSession(
      this.#content.bundleJson,
      this.#stateJson,
      this.#planJson,
      { kind: "lesson" },
      this.#clock.now(),
    );
    this.#setPlan(adapted.plan);
    this.#decisions.push(...decisionsOf(adapted.issued));
    this.#feedback = null;
    await this.#advance();
    return this.view();
  }

  async submitAnswer(response: JsonValue): Promise<LessonView> {
    if (this.#phase !== "practice" || !this.#item) {
      throw new Error("there is no item to answer");
    }
    const view = this.#item;
    const timing = this.#timer.stop();
    const result = await this.#check(view, response, timing);
    await this.#logAnswer(view, response, result, this.#answerContext, timing);
    this.#feedback = this.#feedbackFor(view, result);
    this.#phase = "feedback";
    return this.view();
  }

  async advanceAfterFeedback(): Promise<LessonView> {
    if (this.#phase !== "feedback" || !this.#item || !this.#feedback) {
      throw new Error("there is no feedback to close");
    }
    const view = this.#item;
    const answer = this.#answers.at(-1);
    if (!answer) {
      throw new Error("feedback has no answer");
    }
    const adapted = await this.#core.replanSession(
      this.#content.bundleJson,
      this.#stateJson,
      this.#planJson,
      {
        kind: "answer",
        item: view.ref,
        slot: view.slot,
        correct: isCorrect(answer.result),
        rapid: answer.rapid,
        // The client does not ask how sure the learner is yet.
        sure: false,
      },
      this.#clock.now(),
    );
    this.#setPlan(adapted.plan);
    this.#decisions.push(...decisionsOf(adapted.issued));
    this.#feedback = null;
    await this.#advance();
    return this.view();
  }

  async #advance(): Promise<void> {
    if (!this.#plan || !this.#planJson) {
      throw new Error("the lesson has no plan");
    }
    const next = await this.#core.nextItem(
      this.#content.bundleJson,
      this.#stateJson,
      this.#planJson,
      this.#clock.now(),
      this.#seed(),
    );
    if (next.kind === "item") {
      this.#decisions.push(...decisionsOf(next.issued));
    }
    // The choice is in the log before the answer to it.
    await this.#append(this.#decisions.splice(0));
    this.#hints = 0;
    if (next.kind === "lesson") {
      const kc = typeof next.kc === "string" ? next.kc : "";
      const explanation = this.#content.explanation(
        typeof next.explanation === "string" ? next.explanation : "",
      );
      this.#explanation = this.#explanationFrom(explanation, kc);
      const pretest = this.#content.itemForKc(kc, this.#locale);
      if (pretest) {
        const view = buildItemView(
          this.#content,
          pretest.item,
          0,
          this.#locale,
          `${this.#sessionId}:pretest`,
        );
        this.#item = view;
        this.#answerContext = "lesson";
        this.#phase = "pretest";
      } else {
        this.#item = null;
        this.#phase = "explanation";
      }
      this.#timer.show();
      return;
    }
    if (next.kind === "item") {
      const ref = next.item as unknown as ItemRef;
      const entry = this.#content.item(ref);
      if (!entry) {
        throw new Error(`item ${ref.id} is not in the bundle`);
      }
      this.#item = buildItemView(
        this.#content,
        entry.item,
        next.slot,
        this.#locale,
        `${this.#sessionId}:${next.issued ? "item" : "session"}`,
      );
      this.#answerContext = next.context;
      this.#phase = "practice";
      this.#timer.show();
      return;
    }
    this.#item = null;
    this.#phase = "summary";
    this.#summary = this.#buildSummary();
  }

  async #check(
    view: ItemView,
    response: JsonValue,
    timing: AnswerTiming,
  ): Promise<AnswerCheckResult> {
    return this.#core.checkAnswer(
      this.#content.bundleJson,
      this.#content.lexiconJson,
      view.ref as unknown as JsonValue,
      response,
      timing.latency_ms,
    );
  }

  async #logAnswer(
    view: ItemView,
    response: JsonValue,
    result: AnswerCheckResult,
    context: AnswerContext,
    timing: AnswerTiming,
  ): Promise<void> {
    const misconception =
      result.kind === "checked" ? result.misconception : null;
    const payload: JsonObject = {
      type: "answer",
      item: view.ref as unknown as JsonValue,
      slot: view.slot,
      scaffold: 0,
      revealed_deps: false,
      context,
      response,
      verdict: verdictOf(result),
      misconception: misconception ?? null,
      ...timingFields(timing),
      confidence: null,
      hints: this.#hints,
      attempt: 1,
    };
    const folded = await this.#append([payload]);
    this.#answers.push({
      view,
      response,
      result,
      rapid: folded?.answer?.rapid ?? false,
    });
  }

  /** Queues events, folds them into the state and saves it. */
  async #append(payloads: JsonObject[]): Promise<FoldResult | null> {
    if (payloads.length === 0) {
      return null;
    }
    const events = payloads.map((payload) =>
      buildEvent(this.#learnerId, this.#clock, payload, this.#sessionId),
    );
    for (const event of events) {
      await this.#storage.queueOutbox({
        learner_id: this.#learnerId,
        event_id: String(event["event_id"]),
        event,
        confirmed: false,
      });
    }
    const folded = await this.#core.foldState(
      this.#content.bundleJson,
      this.#content.lexiconJson,
      this.#stateJson,
      events,
    );
    this.#stateJson = JSON.stringify(folded.snapshot);
    await this.#saveSnapshot(folded, String(events.at(-1)?.["event_id"] ?? ""));
    return folded;
  }

  async #saveSnapshot(
    folded: FoldResult,
    fallbackEventId: string | null,
  ): Promise<void> {
    if (!this.#coreInfo) {
      throw new Error("core info is missing");
    }
    await this.#storage.putSnapshot({
      learner_id: this.#learnerId,
      core_version: this.#coreInfo.core_version,
      fold_version: this.#coreInfo.fold_version,
      content_version: this.#content.contentVersion,
      last_event_id: folded.last_event_id ?? fallbackEventId ?? "",
      incomplete: folded.incomplete,
      state_hash: folded.state_hash,
      state_json: JSON.stringify(folded.snapshot),
    });
  }

  #explanationFrom(
    explanation: Explanation | null,
    kcId: string,
  ): LessonExplanation {
    return {
      id: explanation?.id ?? kcId,
      kcId,
      title: this.#content.kcTitle(kcId, this.#locale),
      body: explanation?.body ?? "",
      l1Contrast: explanation?.l1_contrast ?? null,
      examples: explanation?.examples.map((example) => example.text) ?? [],
    };
  }

  #feedbackFor(view: ItemView, result: AnswerCheckResult): LessonFeedback {
    const misconception =
      result.kind === "checked" ? result.misconception : null;
    return {
      correct: isCorrect(result),
      verdict: verdictOf(result),
      why: view.why,
      misconception: misconception
        ? (this.#content.misconceptionExplanation(
            misconception,
            this.#locale,
          )?.body ?? null)
        : null,
      correctAnswer: view.correctAnswer,
    };
  }

  #setPlan(plan: JsonValue): void {
    this.#plan = plan;
    this.#planJson = JSON.stringify(plan);
  }

  #plannedSteps(): number {
    const plan = this.#plan;
    if (!isJsonObject(plan)) {
      return 0;
    }
    const steps = plan["steps"];
    const done = plan["done"];
    return (
      (Array.isArray(steps) ? steps.length : 0) +
      (Array.isArray(done) ? done.length : 0)
    );
  }

  #kcsObject(stateJson: string): JsonObject {
    const parsed: unknown = JSON.parse(stateJson);
    if (!isJsonObject(parsed) || !isJsonObject(parsed["kcs"])) {
      return {};
    }
    return parsed["kcs"];
  }

  #buildSummary(): LessonSummary {
    const correct = this.#answers.filter((answer) =>
      isCorrect(answer.result),
    ).length;
    const kcTitles = new Set<string>();
    for (const answer of this.#answers) {
      for (const title of answer.view.kcTitles) {
        kcTitles.add(title);
      }
    }
    const kcs = this.#kcsObject(this.#stateJson);
    const masteredKcs = Object.entries(kcs)
      .filter(([, value]) => isJsonObject(value) && value["ever_mastered"] === true)
      .map(([id]) => this.#content.kcTitle(id, this.#locale));
    const opened = new Set(
      Object.keys(kcs).filter((id) => !this.#initialKcs.has(id)),
    );
    if (isJsonObject(this.#plan) && Array.isArray(this.#plan["learn"])) {
      for (const entry of this.#plan["learn"]) {
        if (isJsonObject(entry) && typeof entry["kc"] === "string") {
          opened.add(entry["kc"]);
        }
      }
    }
    const openedKcs = [...opened].map((id) =>
      this.#content.kcTitle(id, this.#locale),
    );
    return {
      answered: this.#answers.length,
      correct,
      accuracy:
        this.#answers.length === 0
          ? 0
          : Math.round((correct / this.#answers.length) * 100),
      durationMs: Math.max(0, this.#clock.now() - this.#startedAt),
      kcTitles: [...kcTitles],
      masteredKcs,
      openedKcs,
    };
  }
}

export function initialLessonView(): LessonView {
  return emptyView("practice");
}
