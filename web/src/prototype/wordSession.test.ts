import { describe, expect, it } from "vitest";

import type { LexicalCardView } from "./records";
import {
  DUE_PER_SET,
  NEW_PER_SET,
  afterAnswer,
  buildSet,
  checkTyped,
  defaultWordLevel,
  dueExercise,
  evidence,
  gapFor,
  meaningChoices,
  type Exercise,
  type StudyWord,
} from "./wordSession";

const NOW = 1_700_000_000_000;
const DAY = 86_400_000;

function card(due: number, reviews: number): LexicalCardView {
  return {
    stability: 3,
    difficulty: 5,
    last_review: due - 3 * DAY,
    due,
    direction: "recognize",
    source: "bundle",
    exposures: 0,
    review_count: reviews,
    lapse_count: 0,
  };
}

function word(lemma: string, over: Partial<StudyWord> = {}): StudyWord {
  return {
    id: `en.lex.${lemma}.x`,
    lemma,
    pos: "noun",
    level: "B1",
    rank: 100,
    definition: `meaning-${lemma}`,
    gloss: `слово-${lemma}`,
    examples: [`We saw the ${lemma} there.`],
    forms: [lemma, `${lemma}s`],
    recognize: null,
    produce: null,
    ...over,
  };
}

const many = (count: number, over: Partial<StudyWord> = {}) =>
  Array.from({ length: count }, (_, index) => {
    const lemma = `w${String.fromCharCode(97 + (index % 26))}${String.fromCharCode(
      97 + Math.floor(index / 26),
    )}q`;
    return word(lemma, { rank: index, ...over });
  });

describe("what a word is due for", () => {
  it("asks the meaning twice, then the word itself", () => {
    const at = (reviews: number, produce: LexicalCardView | null = null) =>
      dueExercise(word("harbour", { recognize: card(NOW, reviews), produce }), NOW);
    expect(dueExercise(word("harbour"), NOW)).toBeNull();
    expect(at(1)).toBe("meaning");
    expect(at(2)).toBe("type");
    // A personal word has both cards from the start.
    expect(at(0, card(NOW, 0))).toBe("meaning");
    // Typing failed today: the meaning can still be asked.
    expect(at(2, card(NOW + DAY, 1))).toBe("meaning");
    expect(
      dueExercise(word("harbour", { recognize: card(NOW + 1, 5) }), NOW),
    ).toBeNull();
  });
});

describe("a set", () => {
  it("starts at the first level that is not passed", () => {
    expect(defaultWordLevel(null)).toBe("A1");
    expect(defaultWordLevel(0.6)).toBe("A1");
    expect(defaultWordLevel(1.9)).toBe("A2");
    expect(defaultWordLevel(2)).toBe("B1");
  });

  it("takes frequent words of the level, then of the next one, never below", () => {
    const words = [
      word("rare", { rank: 900 }),
      word("common", { rank: 10 }),
      word("higher", { level: "B2", rank: 1 }),
      word("easy", { level: "A1", rank: 1 }),
      word("seen", { rank: 1, recognize: card(NOW + DAY, 1) }),
    ];
    expect(buildSet(words, "B1", NOW).map((item) => item.word.lemma)).toEqual([
      "common",
      "rare",
      "higher",
    ]);
  });

  it("teaches the words the learner added first, whatever their level", () => {
    const words = [
      word("common", { rank: 10 }),
      word("later", { level: "C1", rank: 900, saved: true }),
      word("easy", { level: "A1", rank: 700, saved: true }),
    ];
    expect(buildSet(words, "B1", NOW).map((item) => item.word.lemma)).toEqual([
      "easy",
      "later",
      "common",
    ]);
  });

  it("gives no new words while the reviews do not fit", () => {
    const due = many(DUE_PER_SET + 1, { recognize: card(NOW - DAY, 1) });
    const fresh = many(30).map((item) => ({ ...item, id: `${item.id}.new` }));
    const full = buildSet([...due, ...fresh], "B1", NOW);
    expect(full).toHaveLength(DUE_PER_SET);
    expect(full.every((item) => item.kind === "meaning")).toBe(true);
    const some = buildSet([...due.slice(1), ...fresh], "B1", NOW);
    expect(some).toHaveLength(DUE_PER_SET + NEW_PER_SET);
  });

  it("brings a missed word back after three others, three tries at most", () => {
    let set = buildSet(many(5), "B1", NOW);
    const missed = set[0]?.word.id;
    set = afterAnswer(set, false);
    expect(set.map((item) => item.word.id).indexOf(missed ?? "")).toBe(3);
    expect(set[3]?.attempt).toBe(2);
    const alone: Exercise[] = [
      { word: word("harbour"), kind: "meet", attempt: 3 },
    ];
    expect(afterAnswer(alone, false)).toEqual([]);
  });

  it("counts the first answer only", () => {
    const due = word("harbour", { recognize: card(NOW, 2) });
    const type: Exercise = { word: due, kind: "type", attempt: 1 };
    expect(evidence(type, true, NOW)).toEqual([
      { direction: "produce", correct: true },
      { direction: "recognize", correct: true },
    ]);
    // Not being able to write a word does not mean not knowing it.
    expect(evidence(type, false, NOW)).toEqual([
      { direction: "produce", correct: false },
    ]);
    expect(evidence({ ...type, attempt: 2 }, true, NOW)).toEqual([]);
  });
});

describe("meanings to choose from", () => {
  it("offers four, the same for the same review", () => {
    const words = many(20);
    const [first] = words;
    if (!first) {
      throw new Error("no words");
    }
    const choices = meaningChoices(first, words, 1);
    expect(choices).toHaveLength(4);
    expect(new Set(choices.map((choice) => choice.text)).size).toBe(4);
    expect(choices.map((choice) => choice.id)).toContain(first.id);
    expect(meaningChoices(first, words, 1)).toEqual(choices);
    expect(meaningChoices(first, words, 2)).not.toEqual(choices);
  });

  it("shows glosses up to A2 and definitions from B1", () => {
    const at = (level: string) => {
      const words = many(8, { level });
      return meaningChoices(words[0] as StudyWord, words, 0)[0]?.text ?? "";
    };
    expect(at("A2")).toMatch(/^слово/);
    expect(at("B1")).toMatch(/^meaning/);
  });

  it("leaves out words with nearly the same meaning", () => {
    const target = word("ship", { gloss: "корабль", definition: "a large boat" });
    const same = word("vessel", { gloss: "судно, корабль" });
    const inside = word("boat", { definition: "it goes on water" });
    const others = many(3);
    const ids = meaningChoices(target, [target, same, inside, ...others], 0).map(
      (choice) => choice.id,
    );
    expect(ids).not.toContain(same.id);
    expect(ids).not.toContain(inside.id);
  });
});

describe("a typed word", () => {
  const go = word("travel", {
    pos: "verb",
    examples: ["They travelled by train.", "We travel a lot."],
    forms: ["travel", "travelled", "travels"],
  });

  it("takes the word out of another sentence each time", () => {
    expect(gapFor(go)).toEqual({
      before: "They ",
      form: "travelled",
      after: " by train.",
    });
    expect(gapFor({ ...go, produce: card(NOW, 1) })?.form).toBe("travel");
    expect(gapFor({ ...go, examples: ["No such word."] })).toBeNull();
  });

  it("forgives another form and one slip, not another word", () => {
    const words = [go, word("house"), word("horse")];
    expect(checkTyped(" Travelled ", go, "travelled", words)).toBe("correct");
    expect(checkTyped("travel", go, "travelled", words)).toBe("other_form");
    expect(checkTyped("travelld", go, "travelled", words)).toBe("typo");
    expect(checkTyped("tarvelled", go, "travelled", words)).toBe("typo");
    expect(checkTyped("trabeled", go, "travelled", words)).toBe("wrong");
    const horse = words[2] as StudyWord;
    expect(checkTyped("house", horse, "horse", words)).toBe("wrong");
    const full = word("completely", { pos: "adv", gloss: "полностью" });
    const same = word("totally", { pos: "adv", gloss: "полностью, целиком" });
    expect(checkTyped("totally", full, "completely", [full, same])).toBe("synonym");
    expect(checkTyped("bed", word("bad"), "bad", words)).toBe("wrong");
  });
});
