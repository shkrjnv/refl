/**
 * Which example sentences of a word to show (docs/16, «Примеры»). A new word
 * keeps one example, so that there is something to hold on to; from the third
 * review on the sentences change every time, and each review asks about a
 * sentence that the word's card has not shown yet.
 */

/** Reviews with the word's own example only. */
const STEADY_REVIEWS = 2;
/** One sentence to check the word on, two more after the answer. */
const PER_REVIEW = 3;

export interface ReviewExamples {
  /** Shown before the answer; null while the word has only its own example. */
  check: string | null;
  /** Shown after the answer. */
  more: string[];
}

/** Every sentence of the word, its own example first, none twice. */
export function allExamples(...groups: string[][]): string[] {
  return [...new Set(groups.flat().map((text) => text.trim()))].filter(Boolean);
}

function block(rest: string[], round: number): string[] {
  const size = Math.min(PER_REVIEW, rest.length);
  return Array.from(
    { length: size },
    (_, index) => rest[(round * PER_REVIEW + index) % rest.length] ?? "",
  );
}

export function reviewExamples(
  examples: string[],
  reviewCount: number,
): ReviewExamples {
  const [own, ...rest] = examples;
  if (reviewCount < STEADY_REVIEWS || rest.length === 0) {
    return { check: null, more: own ? [own] : [] };
  }
  const [check = null, ...more] = block(rest, reviewCount - STEADY_REVIEWS);
  return { check, more: more.length > 0 || !own ? more : [own] };
}

/** The sentences on the word's card between reviews: those of the last
 * review, never the ones the next review will ask about. */
export function cardExamples(
  examples: string[],
  reviewCount: number,
): string[] {
  const { check, more } = reviewExamples(examples, reviewCount - 1);
  return check === null ? more : [check, ...more];
}

/** The sentence cut around the first form of the word, for highlighting. */
export function splitAtWord(
  sentence: string,
  forms: string[],
): [string, string, string] | null {
  const wanted = new Set(forms.map((form) => form.toLowerCase()));
  for (const match of sentence.matchAll(/[A-Za-z]+(?:['\u2019-][A-Za-z]+)*/g)) {
    const word = match[0].replace(/['\u2019]s$/, "");
    if (wanted.has(word.toLowerCase())) {
      const end = match.index + word.length;
      return [sentence.slice(0, match.index), word, sentence.slice(end)];
    }
  }
  return null;
}
