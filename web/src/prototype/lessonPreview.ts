/**
 * What the next lesson holds, asked from the planner before it starts
 * (docs/16, «Сегодня»). The lesson then starts with the same seed, so it opens
 * the topics that were promised. Nothing is logged here: only a lesson that
 * starts is a decision (docs/11).
 */
import { isJsonObject, type JsonValue } from "../types/json";
import { randomSeed } from "./lesson";

export interface LessonPreview {
  /** Topics whose explanation opens the lesson. */
  fresh: string[];
  /** Topics already explained and not mastered yet. */
  current: string[];
  reviews: string[];
  /** Nothing to review and no topic to open. */
  empty: boolean;
  seed: number;
}

function kcOf(entry: JsonValue): string[] {
  return isJsonObject(entry) && typeof entry["kc"] === "string" ? [entry["kc"]] : [];
}

function list(value: JsonValue | undefined): JsonValue[] {
  return Array.isArray(value) ? value : [];
}

export function previewOf(plan: JsonValue, seed: number): LessonPreview {
  const view = isJsonObject(plan) ? plan : {};
  const learn = list(view["learn"]);
  const isFresh = (entry: JsonValue) => isJsonObject(entry) && entry["lesson"] === true;
  return {
    fresh: learn.filter(isFresh).flatMap(kcOf),
    current: learn.filter((entry) => !isFresh(entry)).flatMap(kcOf),
    reviews: list(view["reviews"]).flatMap(kcOf),
    empty: list(view["steps"]).length === 0,
    seed,
  };
}

/** The first draw is the promised one, the rest are new. */
export function seedsFrom(first: number | undefined): () => number {
  let next = first;
  return () => {
    const seed = next ?? randomSeed();
    next = undefined;
    return seed;
  };
}
