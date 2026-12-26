/**
 * A set of words (docs/16, «Набор слов»): what is due, then new words of the
 * learner's level. A word is asked before it is shown, so words the learner
 * already knows cost one tap. Pure functions: the screen writes the events.
 */

import type { LexicalCardView, LexicalDirectionName } from "./records";
import { splitAtWord } from "./wordExamples";

export const NEW_PER_SET = 10;
export const DUE_PER_SET = 20;
/** Reviews of the meaning before the word itself is asked for. */
const MEANINGS_FIRST = 2;
/** A missed word comes back after this many others, at most this many times. */
const RETRY_AFTER = 3;
const MAX_TRIES = 3;
const CHOICES = 4;
/** Shorter words have no typos: `bed` for `bad` is another word. */
const TYPO_LENGTH = 5;

export const WORD_LEVELS = ["A1", "A2", "B1", "B2", "C1"] as const;
export type WordLevel = (typeof WORD_LEVELS)[number];

export interface StudyWord {
  id: string;
  lemma: string;
  pos: string;
  /** Empty for a personal word. */
  level: string;
  rank: number;
  /** The learner added it, for example from an article. */
  saved?: boolean;
  definition: string;
  /** In the language of the interface; empty in English. */
  gloss: string;
  examples: string[];
  forms: string[];
  recognize: LexicalCardView | null;
  produce: LexicalCardView | null;
}

/** `meet`: a new word; `meaning`: what the word means; `type`: the word for
 * a meaning. */
export type ExerciseKind = "meet" | "meaning" | "type";

export interface Exercise {
  word: StudyWord;
  kind: ExerciseKind;
  /** 1 for the answer that counts, more for practice in the same set. */
  attempt: number;
}

/** The exercise a word is due for, or null. */
export function dueExercise(word: StudyWord, now: number): ExerciseKind | null {
  const { recognize, produce } = word;
  if (!recognize) {
    return null;
  }
  const meanings = recognize.review_count;
  const meaningDue = recognize.due <= now;
  if (meanings >= MEANINGS_FIRST) {
    const started = produce !== null && produce.review_count > 0;
    if (started ? produce.due <= now : meaningDue) {
      return "type";
    }
  }
  return meaningDue ? "meaning" : null;
}

/** The first level the learner has not passed: the start level counts passed
 * levels, 1 is all of A1. */
export function defaultWordLevel(startLevel: number | null): WordLevel {
  const passed = Math.max(0, Math.floor(startLevel ?? 0));
  return WORD_LEVELS[Math.min(passed, WORD_LEVELS.length - 1)] ?? "A1";
}

const LEVEL_KEY = "refl.words.level";

/** The level the learner chose on this device, if any. */
export function readWordLevel(): WordLevel | null {
  try {
    const saved = window.localStorage.getItem(LEVEL_KEY);
    return WORD_LEVELS.find((level) => level === saved) ?? null;
  } catch {
    return null;
  }
}

export function saveWordLevel(level: WordLevel): void {
  try {
    window.localStorage.setItem(LEVEL_KEY, level);
  } catch {
    // Private mode: the choice lasts until the page is closed.
  }
}

function levelIndex(level: string): number {
  return (WORD_LEVELS as readonly string[]).indexOf(level);
}

/** Words never asked: first those the learner added, of any level, then those
 * of `level` and of the levels above it, the most frequent first. */
export function newWords(words: StudyWord[], level: WordLevel): StudyWord[] {
  const from = levelIndex(level);
  return words
    .filter(
      (word) => !word.recognize && (word.saved || levelIndex(word.level) >= from),
    )
    .sort(
      (a, b) =>
        Number(b.saved ?? false) - Number(a.saved ?? false) ||
        levelIndex(a.level) - levelIndex(b.level) ||
        a.rank - b.rank ||
        a.id.localeCompare(b.id),
    );
}

/** Due words, the longest overdue first. */
export function dueWords(words: StudyWord[], now: number): Exercise[] {
  const since = (word: StudyWord, kind: ExerciseKind) =>
    kind === "type" && word.produce && word.produce.review_count > 0
      ? word.produce.due
      : (word.recognize?.due ?? now);
  return words
    .flatMap((word) => {
      const kind = dueExercise(word, now);
      return kind ? [{ word, kind, attempt: 1 }] : [];
    })
    .sort(
      (a, b) =>
        since(a.word, a.kind) - since(b.word, b.kind) ||
        a.word.id.localeCompare(b.word.id),
    );
}

/** The exercises of one set. While more is due than fits, no new words: they
 * would only make the pile higher. */
export function buildSet(
  words: StudyWord[],
  level: WordLevel,
  now: number,
): Exercise[] {
  const due = dueWords(words, now);
  if (due.length > DUE_PER_SET) {
    return due.slice(0, DUE_PER_SET);
  }
  const fresh = newWords(words, level)
    .slice(0, NEW_PER_SET)
    .map((word): Exercise => ({ word, kind: "meet", attempt: 1 }));
  return [...due, ...fresh];
}

/** The rest of the set after an answer to its first exercise. */
export function afterAnswer(set: Exercise[], correct: boolean): Exercise[] {
  const [answered, ...rest] = set;
  if (!answered || correct || answered.attempt >= MAX_TRIES) {
    return rest;
  }
  const at = Math.min(RETRY_AFTER, rest.length);
  return [
    ...rest.slice(0, at),
    { ...answered, attempt: answered.attempt + 1 },
    ...rest.slice(at),
  ];
}

/** What one answer says about the word: only the first one in a set counts,
 * the rest is practice. Typing a word shows that its meaning is known too. */
export function evidence(
  exercise: Exercise,
  correct: boolean,
  now: number,
): Array<{ direction: LexicalDirectionName; correct: boolean }> {
  if (exercise.attempt > 1) {
    return [];
  }
  if (exercise.kind !== "type") {
    return [{ direction: "recognize", correct }];
  }
  const meaningDue = (exercise.word.recognize?.due ?? Infinity) <= now;
  return [
    { direction: "produce", correct },
    ...(correct && meaningDue
      ? [{ direction: "recognize" as const, correct: true }]
      : []),
  ];
}

/** A number from 0 to 1 that depends only on `text`. */
export function hash(text: string): number {
  let value = 2166136261;
  for (const letter of text) {
    value = Math.imul(value ^ (letter.codePointAt(0) ?? 0), 16777619);
  }
  value = Math.imul(value ^ (value >>> 15), 2246822507);
  value = Math.imul(value ^ (value >>> 13), 3266489909);
  return ((value ^ (value >>> 16)) >>> 0) / 2 ** 32;
}

/** `items` in an order that depends only on `seed`. */
export function seededOrder(items: string[], seed: string): string[] {
  return items
    .map((item) => ({ item, at: hash(`${seed}:${item}`) }))
    .sort((a, b) => a.at - b.at)
    .map(({ item }) => item);
}

const SMALL_WORDS = new Set(
  "a an the of to in on at for from with by or and that which who is are be not you your it its something someone somebody very more than as when".split(
    " ",
  ),
);

function parts(text: string): Set<string> {
  return new Set(
    text
      .toLowerCase()
      .split(/[^\p{L}ʻʼ'-]+/u)
      .filter((part) => part.length > 2 && !SMALL_WORDS.has(part)),
  );
}

/** Two meanings a learner could take for the same one. */
function alike(a: StudyWord, b: StudyWord): boolean {
  if (a.lemma.toLowerCase() === b.lemma.toLowerCase()) {
    return true;
  }
  const shared = (left: string, right: string) => {
    const other = parts(right);
    return [...parts(left)].filter((part) => other.has(part)).length;
  };
  return (
    shared(a.gloss, b.gloss) > 0 ||
    shared(a.definition, b.definition) > 1 ||
    parts(a.definition).has(b.lemma.toLowerCase()) ||
    parts(b.definition).has(a.lemma.toLowerCase())
  );
}

export interface Choice {
  id: string;
  text: string;
}

/**
 * The meaning of the word among others. Up to A2 the meanings are glosses:
 * an English definition is often harder than the word. From B1 they are
 * definitions. `round` changes the set of wrong answers between reviews.
 */
export function meaningChoices(
  word: StudyWord,
  words: StudyWord[],
  round: number,
): Choice[] {
  const index = levelIndex(word.level);
  const byGloss = word.gloss !== "" && index < levelIndex("B1");
  const text = (item: StudyWord) => (byGloss ? item.gloss : item.definition);
  const distance = (item: StudyWord) => {
    const other = levelIndex(item.level);
    return (
      (item.pos === word.pos ? 0 : 10) +
      (index < 0 || other < 0 ? 1 : Math.abs(other - index))
    );
  };
  const order = (item: StudyWord) => hash(`${word.id}:${round}:${item.id}`);
  const wrong: StudyWord[] = [];
  for (const item of words
    .filter((other) => text(other) !== "" && !alike(word, other))
    .sort((a, b) => distance(a) - distance(b) || order(a) - order(b))) {
    if (wrong.every((chosen) => text(chosen) !== text(item))) {
      wrong.push(item);
    }
    if (wrong.length === CHOICES - 1) {
      break;
    }
  }
  return [word, ...wrong]
    .sort((a, b) => order(a) - order(b))
    .map((item) => ({ id: item.id, text: text(item) || item.gloss }));
}

export interface Gap {
  before: string;
  after: string;
  /** The form that stands in the sentence. */
  form: string;
}

/** A sentence with the word taken out; another one at every review. */
export function gapFor(word: StudyWord): Gap | null {
  const count = word.produce?.review_count ?? 0;
  for (let step = 0; step < word.examples.length; step += 1) {
    const text = word.examples[(count + step) % word.examples.length];
    const cut = text ? splitAtWord(text, word.forms) : null;
    if (cut) {
      return { before: cut[0], form: cut[1], after: cut[2] };
    }
  }
  return null;
}

/** `synonym`: another word of the bank that fits the meaning as well; it is
 * not an answer yet, the learner tries again. */
export type TypedVerdict =
  | "correct"
  | "other_form"
  | "typo"
  | "synonym"
  | "wrong";

function clean(text: string): string {
  return text
    .trim()
    .toLowerCase()
    .replaceAll("\u2019", "'")
    .replace(/\s+/g, " ");
}

/** One letter missing, extra, different, or two neighbours swapped. */
function oneSlip(a: string, b: string): boolean {
  if (Math.abs(a.length - b.length) > 1) {
    return false;
  }
  let start = 0;
  while (start < Math.min(a.length, b.length) && a[start] === b[start]) {
    start += 1;
  }
  let end = 0;
  while (
    end < Math.min(a.length, b.length) - start &&
    a[a.length - 1 - end] === b[b.length - 1 - end]
  ) {
    end += 1;
  }
  const left = a.slice(start, a.length - end);
  const right = b.slice(start, b.length - end);
  return (
    (left.length <= 1 && right.length <= 1) ||
    (left.length === 2 && left === [...right].reverse().join(""))
  );
}

/** Checks a typed word against the form in the sentence. */
export function checkTyped(
  typed: string,
  word: StudyWord,
  form: string,
  words: StudyWord[],
): TypedVerdict {
  const answer = clean(typed);
  if (answer === clean(form)) {
    return "correct";
  }
  if (word.forms.some((other) => clean(other) === answer)) {
    return "other_form";
  }
  const others = words.filter((other) =>
    other.forms.some((item) => clean(item) === answer),
  );
  if (others.some((other) => other.pos === word.pos && alike(other, word))) {
    return "synonym";
  }
  return others.length === 0 &&
    clean(form).length >= TYPO_LENGTH &&
    oneSlip(answer, clean(form))
    ? "typo"
    : "wrong";
}
