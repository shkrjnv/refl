import type { BookChapter } from "../generated/core/BookChapter";
import { hash } from "./wordSession";

/** Questions that the text itself gives (docs/16, «Вопросы из самого текста»).
 * Every answer is a piece of the text, so it is right by construction. The
 * rules below only keep out the places where a wrong option could fit too. */
export type TextQuestionKind = "link" | "next" | "heading";

export interface TextQuestion {
  /** The place in the text. A second reading starts with places not asked yet. */
  id: string;
  kind: TextQuestionKind;
  passage: string;
  answer: string;
  wrong: string[];
}

interface Sentence {
  id: string;
  text: string;
  paragraph: number;
}

interface Paragraph {
  sentences: Sentence[];
  heading: string | null;
}

export const GAP = "_____";

export const SET_SIZE = 5;

/** With fewer places every reading would ask the same. */
export const MIN_POOL = SET_SIZE + 1;

const SMALL = new Set(
  (
    "about above after again all also although always among and another any are around away because been before being " +
    "between both but came can cannot come could did different does doing done down during each even every example few first for from " +
    "get gets give given goes going good had has have her here him his how however into its just kind know known last later " +
    "least less let like little long look made make makes many may might more most much must near need never new next not now " +
    "often one only other our out over own part people perhaps put same say see she should since some something still such " +
    "take than that the their them then there these they thing things think this those three through time too two under until " +
    "use used using very want was way ways well went were what when where which while who whole why will with within without " +
    "work would year years yet you your"
  ).split(" "),
);

/** Words that carry the subject, cut to a stem: telescopes and telescope meet. */
function subjects(text: string): Set<string> {
  const found = new Set<string>();
  for (const word of text.toLowerCase().match(/\p{L}{3,}/gu) ?? []) {
    if (!SMALL.has(word)) found.add(word.slice(0, 6).replace(/(ies|es|s|e|y)$/u, ""));
  }
  return found;
}

function shared(a: Set<string>, b: Set<string>): number {
  let count = 0;
  for (const word of a) if (b.has(word)) count += 1;
  return count;
}

function paragraphsOf(chapter: BookChapter): Paragraph[] {
  const result: Paragraph[] = [];
  let heading: string | null = null;
  for (const paragraph of chapter.paragraphs) {
    if (paragraph.heading) {
      heading = paragraph.sentences.map((sentence) => sentence.text).join(" ");
      continue;
    }
    const at = result.length;
    result.push({
      heading,
      sentences: paragraph.sentences.map(({ id, text }) => ({
        id,
        text: text.trim(),
        paragraph: at,
      })),
    });
  }
  return result;
}

function shuffled<T>(items: T[], seed: string, key: (item: T) => string): T[] {
  return items
    .map((item) => ({ item, at: hash(`${seed}:${key(item)}`) }))
    .sort((a, b) => a.at - b.at)
    .map(({ item }) => item);
}

// ------------------------------------------------------------------ link words

/** Words of one row fit the same place in a sentence and say different things
 * about how its parts are connected, so the meaning decides. */
const LINKS: { find: RegExp; words: Record<string, string[]> }[] = [
  {
    // "However, ..." after another sentence
    find: /^(However|Therefore|For example|As a result|Instead|For instance|Nevertheless)(?=, )/u,
    words: {
      However: ["For example", "As a result"],
      Nevertheless: ["For example", "As a result"],
      Therefore: ["However", "For example"],
      "As a result": ["However", "For example"],
      "For example": ["However", "Instead"],
      "For instance": ["However", "Instead"],
      Instead: ["For example", "As a result"],
    },
  },
  {
    find: /(?<!\b(?:not|or|and|just|only|simply|partly|probably) )(?<=\p{L} )(because|although|unless)(?= (?!of\b))/u,
    words: {
      because: ["although", "unless"],
      although: ["because", "unless"],
      unless: ["because", "although"],
    },
  },
  {
    find: /(?<=\p{L}, )(but|so)(?= (?!that\b|much\b|many\b|far\b|on\b|also\b|not\b|do\b|does\b|did\b|is\b|are\b|can\b))/u,
    words: { but: ["so", "because"], so: ["but", "because"] },
  },
];

function linkQuestions(paragraphs: Paragraph[]): TextQuestion[] {
  const result: TextQuestion[] = [];
  for (const { sentences } of paragraphs) {
    sentences.forEach((sentence, index) => {
      if (sentence.text.length > 260) return;
      for (const [row, { find, words }] of LINKS.entries()) {
        const match = find.exec(sentence.text);
        const word = match?.[1];
        const wrong = word ? words[word] : undefined;
        const before = sentences[index - 1];
        const context = before && before.text.length < 260 ? before.text : "";
        if (!match || !word || !wrong || (row === 0 && !context)) continue;
        // The same word twice in what is shown would give the answer away.
        const shown = `${context} ${sentence.text}`.toLowerCase();
        if (shown.split(new RegExp(`\\b${word.toLowerCase()}\\b`, "u")).length !== 2) continue;
        const gap =
          sentence.text.slice(0, match.index) +
          GAP +
          sentence.text.slice(match.index + word.length);
        result.push({
          id: `link:${sentence.id}`,
          kind: "link",
          passage: `${context} ${gap}`.trim(),
          answer: word,
          wrong,
        });
        break;
      }
    });
  }
  return result;
}

// --------------------------------------------------------------- what comes next

const POINTS_BACK =
  /^(It|He|She|They|This|These|That|Those|But|And|So|Then|However|Instead|Therefore|As a result|For example|For instance|Another|Such|His|Her|Their|Its|Yet|Both|In fact|Nevertheless)\b/u;

function nextQuestions(paragraphs: Paragraph[], seed: string): TextQuestion[] {
  const all = paragraphs.flatMap(({ sentences }) => sentences);
  const fits = (text: string) =>
    text.length >= 40 && text.length <= 190 && /[^?][.!]$/u.test(text) && !/["“”()]/u.test(text);
  const result: TextQuestion[] = [];
  for (const [at, { sentences }] of paragraphs.entries()) {
    sentences.forEach((sentence, index) => {
      if (index === 0 || !fits(sentence.text)) return;
      const passage = sentences
        .slice(Math.max(0, index - 2), index)
        .map(({ text }) => text)
        .join(" ");
      if (passage.length > 420) return;
      const topic = subjects(passage);
      // The right sentence points back: "it", "this", "but". So do the wrong
      // ones, and they share as many words with the passage: the reader has to
      // see what is pointed at. Without a pointer a sentence with the same
      // words often fits too, and one without them is seen at a glance.
      const own = shared(subjects(sentence.text), topic);
      if (!POINTS_BACK.test(sentence.text) || own === 0) return;
      const wrong = shuffled(
        all.filter(
          ({ text, paragraph }) =>
            Math.abs(paragraph - at) > 1 &&
            fits(text) &&
            POINTS_BACK.test(text) &&
            shared(subjects(text), topic) >= own,
        ),
        `${seed}:${sentence.id}`,
        ({ id }) => id,
      ).slice(0, 2);
      if (wrong.length < 2) return;
      result.push({
        id: `next:${sentence.id}`,
        kind: "next",
        passage,
        answer: sentence.text,
        wrong: wrong.map(({ text }) => text),
      });
    });
  }
  return result;
}

// ------------------------------------------------------------------- the heading

const EMPTY_HEADING =
  /^(introduction|conclusions?|summary|glossary|discussion|results?|methods?|background|abstract|references|the future|what.?s next|in short|to sum up|take.?home)/iu;

function headingQuestions(paragraphs: Paragraph[], seed: string): TextQuestion[] {
  const headings = [
    ...new Set(
      paragraphs.flatMap(({ heading }) =>
        heading && !EMPTY_HEADING.test(heading) && heading.length <= 90 ? [heading] : [],
      ),
    ),
  ];
  if (headings.length < 3) return [];
  const result: TextQuestion[] = [];
  for (const { heading, sentences } of paragraphs) {
    const first = sentences[0];
    if (!heading || !first || !headings.includes(heading)) continue;
    let passage = "";
    for (const { text } of sentences) {
      if (passage.length + text.length > 480) break;
      passage = `${passage} ${text}`.trim();
    }
    if (passage.length < 120) continue;
    const topic = subjects(passage);
    const own = shared(subjects(heading), topic);
    const others = headings
      .filter((other) => other !== heading)
      .map((text) => ({ text, words: shared(subjects(text), topic) }));
    // A heading closer to the passage than its own could be right as well.
    // One that is as close must be there, or the shared words give the answer.
    const close = others.filter(({ words }) => words === own);
    if (own === 0 || close.length === 0 || others.some(({ words }) => words > own)) continue;
    const order = (list: typeof others) =>
      shuffled(list, `${seed}:${first.id}`, ({ text }) => text).map(({ text }) => text);
    const wrong = [
      ...order(close),
      ...order(others.filter(({ words }) => words < own)),
    ].slice(0, 2);
    if (wrong.length < 2) continue;
    result.push({ id: `heading:${first.id}`, kind: "heading", passage, answer: heading, wrong });
  }
  return result;
}

// ------------------------------------------------------------------------ a set

export function questionPool(chapter: BookChapter, seed: string): TextQuestion[] {
  const paragraphs = paragraphsOf(chapter);
  return [
    ...linkQuestions(paragraphs),
    ...nextQuestions(paragraphs, seed),
    ...headingQuestions(paragraphs, seed),
  ];
}

/** One set of questions, in the order of the text. Places that were not asked
 * yet come first, so a second reading gives other questions; the kinds take
 * turns, and one paragraph is asked about once while there are others. */
export function pickQuestions(
  pool: TextQuestion[],
  seen: ReadonlySet<string>,
  seed: string,
  count = SET_SIZE,
): TextQuestion[] {
  const paragraphOf = ({ id }: TextQuestion) => id.split(":")[1]?.replace(/\.\d+$/u, "") ?? id;
  const mixed = shuffled(pool, seed, ({ id }) => id);
  const picked: TextQuestion[] = [];
  while (picked.length < Math.min(count, pool.length)) {
    const cost = (question: TextQuestion) =>
      (seen.has(question.id) ? 100 : 0) +
      (picked.some((other) => paragraphOf(other) === paragraphOf(question)) ? 10 : 0) +
      picked.filter(({ kind }) => kind === question.kind).length;
    const rest = mixed.filter((question) => !picked.includes(question));
    const best = rest.reduce((a, b) => (cost(b) < cost(a) ? b : a));
    picked.push(best);
  }
  return pool.filter((question) => picked.includes(question));
}

// ------------------------------------------------------------ places asked before

const SEEN_KEY = "refl.text-questions";
const SEEN_CHAPTERS = 100;

function readSeen(): [string, string[]][] {
  try {
    const saved: unknown = JSON.parse(window.localStorage.getItem(SEEN_KEY) ?? "[]");
    return Array.isArray(saved) ? (saved as [string, string[]][]) : [];
  } catch {
    return [];
  }
}

/** The next set for this chapter. When every place has been asked, the round
 * starts again. Kept on the device: it only spares repeats. */
export function nextQuestionSet(chapter: BookChapter, seed: string): TextQuestion[] {
  const pool = questionPool(chapter, seed);
  const all = readSeen();
  const old = new Set(all.find(([id]) => id === chapter.id)?.[1] ?? []);
  const set = pickQuestions(pool, old, seed);
  const round = set.some(({ id }) => old.has(id)) ? [] : [...old];
  const entry: [string, string[]] = [chapter.id, [...round, ...set.map(({ id }) => id)]];
  const kept = [entry, ...all.filter(([id]) => id !== chapter.id)].slice(0, SEEN_CHAPTERS);
  try {
    window.localStorage.setItem(SEEN_KEY, JSON.stringify(kept));
  } catch {
    // Without storage the questions are still random, only repeats are possible.
  }
  return set;
}
