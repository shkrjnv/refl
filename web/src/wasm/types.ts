import type { JsonValue } from "../types/json";
import type { AnswerContext } from "../generated/core/AnswerContext";
import type { ItemRef } from "../generated/core/ItemRef";

export interface CoreInfo {
  core_version: string;
  schema_version: number;
  fold_version: string;
  max_bundle_format: number;
}

export interface BundleCompatibility {
  compatible: boolean;
  reason: string | null;
  format_version: number | null;
  min_core_version: string | null;
  core_version: string;
  max_bundle_format: number;
}

export type DecodedEvent =
  | { kind: "event"; event: JsonValue }
  | {
      kind: "unknown";
      event: JsonValue;
      raw: string;
      schema_version: number;
      event_id: string;
      learner_id: string;
    };

export interface FoldResult {
  snapshot: JsonValue;
  state_hash: string;
  incomplete: boolean;
  last_event_id: string | null;
  /** Folded on top of a snapshot of another model or other content. */
  stale: boolean;
  /** What the model made of the last answer among the events. */
  answer?: { correct: boolean; rapid: boolean } | null;
}

export interface PlanSessionResult {
  plan: JsonValue;
  issued: JsonValue;
}

export type NextItemResult =
  | { kind: "lesson"; kc: string; explanation: string }
  | {
      kind: "item";
      item: JsonValue;
      slot: number;
      issued: JsonValue;
      context: AnswerContext;
    }
  | { kind: "finished"; end: JsonValue };

export interface ReplanSessionResult {
  plan: JsonValue;
  rule: JsonValue;
  issued: JsonValue;
}

export type AnswerCheckResult =
  | {
      kind: "checked";
      item: JsonValue;
      slot: number;
      verdict: "correct" | "typo" | "wrong" | "unrecognized";
      misconception: string | null;
      elapsed_ms: number;
    }
  | {
      kind: "not_checked";
      item: JsonValue;
      slot: number;
      elapsed_ms: number;
    };

export interface PlacementItem {
  item: ItemRef;
  slot: number;
}

export interface Placement {
  subject: string;
  asked: PlacementItem[];
  correct: number;
}

export interface PlacementLevel {
  point: number;
  low: number;
  high: number;
}

export type PlacementStep =
  | { kind: "item"; item: ItemRef; slot: number; placement: Placement }
  | {
      kind: "done";
      placement: Placement;
      level: PlacementLevel | null;
      start_level: number;
      answered: number;
      source: "start_from_zero" | "diagnostic";
    }
  | { kind: "unavailable"; placement: Placement };

export interface BookCoverageResult {
  book: string;
  version: string;
  coverage: {
    known_tokens: number;
    checked_tokens: number;
    total_tokens: number;
    percent: number;
  };
}

/** M and R of every answered topic, from the model (docs/03). */
export interface KcMeasuresResult {
  kcs: Record<string, { mastery: number; recall: number }>;
}

/** The covered share of a book, 0–100; null while fewer than half of its
 * words have been checked: words nobody asked about are not unknown ones. */
export function coveragePercent({
  checked_tokens,
  total_tokens,
  percent,
}: BookCoverageResult["coverage"]): number | null {
  return total_tokens === 0 || checked_tokens * 2 < total_tokens
    ? null
    : Math.round(percent * 100);
}

/**
 * Parsed content kept in WASM memory (`CoreContext` in core-wasm). The same
 * calls as the stateless functions, without re-parsing the bundle and the
 * lexicon on every call.
 */
export interface WasmContext {
  foldState(snapshotJson: string | null, eventsJson: string): string;
  planSession(
    snapshotJson: string,
    nowMs: number,
    budgetMs: number,
    lang: string,
    seed: number,
    topic?: string | null,
  ): string;
  kcMeasures(snapshotJson: string, nowMs: number): string;
  nextItem(snapshotJson: string, planJson: string, nowMs: number, seed: number): string;
  replanSession(
    snapshotJson: string,
    planJson: string,
    outcomeJson: string,
    nowMs: number,
  ): string;
  checkAnswer(itemRefJson: string, responseJson: string, elapsedMs: number): string;
  placementStart(snapshotJson: string, subject: string, nowMs: number): string;
  placementNext(snapshotJson: string, placementJson: string, nowMs: number): string;
  placementAnswer(
    snapshotJson: string,
    placementJson: string,
    itemRefJson: string,
    slot: number,
    correct: boolean,
    nowMs: number,
  ): string;
  free(): void;
}

export interface WasmCore {
  /** Throws a string error when the bundle or lexicon is invalid. */
  createContext(bundleJson: string, lexiconJson: string | null): WasmContext;
  coreInfo(): string;
  checkBundleCompatibility(bundleJson: string): string;
  decodeEvent(eventJson: string): string;
  foldState(
    bundleJson: string,
    lexiconJson: string,
    snapshotJson: string | null,
    eventsJson: string,
  ): string;
  planSession(
    bundleJson: string,
    snapshotJson: string,
    nowMs: number,
    budgetMs: number,
    lang: string,
    seed: number,
    topic?: string | null,
  ): string;
  nextItem(
    bundleJson: string,
    snapshotJson: string,
    planJson: string,
    nowMs: number,
    seed: number,
  ): string;
  replanSession(
    bundleJson: string,
    snapshotJson: string,
    planJson: string,
    outcomeJson: string,
    nowMs: number,
  ): string;
  checkAnswer(
    bundleJson: string,
    lexiconJson: string,
    itemRefJson: string,
    responseJson: string,
    elapsedMs: number,
  ): string;
  placementStart(
    bundleJson: string,
    snapshotJson: string,
    subject: string,
    nowMs: number,
  ): string;
  placementNext(
    bundleJson: string,
    snapshotJson: string,
    placementJson: string,
    nowMs: number,
  ): string;
  placementAnswer(
    bundleJson: string,
    snapshotJson: string,
    placementJson: string,
    itemRefJson: string,
    slot: number,
    correct: boolean,
    nowMs: number,
  ): string;
  kcMeasures(bundleJson: string, snapshotJson: string, nowMs: number): string;
  bookCoverage(
    bookJson: string,
    snapshotJson: string,
    nowMs: number,
  ): string;
}
