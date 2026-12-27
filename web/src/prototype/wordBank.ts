/** Every word the learner can study: the bank and the personal words, each
 * with its cards (docs/16, «Лексический слой»). */
import type { SetWord } from "../components/WordSet";
import type { Locale } from "../i18n";
import type { PrototypeContent } from "./content";
import type { CustomLexemeView, LexicalCardView, PersonalRecords } from "./records";
import { allExamples } from "./wordExamples";

export interface WordView {
  id: string;
  lemma: string;
  pos: string;
  level: string;
  rank: number;
  definition: string;
  glossUz: string;
  glossRu: string;
  examples: string[];
  /** The lemma and its forms, to find the word in a sentence. */
  forms: string[];
  collocations: string[];
  ipa: string;
  audioKey: string | null;
  card: LexicalCardView | null;
  produce: LexicalCardView | null;
  custom: CustomLexemeView | null;
  bundleId: string | null;
}

export function gloss(word: WordView, locale: Locale): string {
  if (locale === "uz") {
    return word.glossUz;
  }
  if (locale === "ru") {
    return word.glossRu;
  }
  return "";
}

export function wordViews(
  content: PrototypeContent,
  records: PersonalRecords,
): WordView[] {
  const bank: WordView[] = content.lexemes.flatMap((lexeme) =>
    lexeme.senses.map((sense) => {
      const custom =
        Object.values(records.customLexemes).find(
          (record) => !record.archived && record.bundle_lexeme_id === sense.id,
        ) ?? null;
      const card = records.lexicalCards[sense.id]?.recognize ?? null;
      return {
        id: sense.id,
        lemma: lexeme.lemma,
        pos: lexeme.pos,
        level: lexeme.level,
        rank: lexeme.frequency_rank,
        definition: custom?.definition_en || sense.definition_en,
        glossUz: custom?.gloss_uz || sense.gloss_uz,
        glossRu: custom?.gloss_ru || sense.gloss_ru,
        examples: allExamples(
          custom?.context?.text ? [custom.context.text] : [],
          custom?.examples ?? [],
          sense.examples.map((example) => example.text),
          sense.sentences ?? [],
        ),
        forms: [lexeme.lemma, ...lexeme.forms],
        collocations:
          custom && custom.collocations.length > 0
            ? custom.collocations
            : sense.collocations,
        ipa: custom?.ipa || sense.ipa_us || sense.ipa_uk,
        audioKey: sense.audio_key ?? null,
        card,
        produce: records.lexicalCards[sense.id]?.produce ?? null,
        custom,
        bundleId: sense.id,
      };
    }),
  );
  const personal: WordView[] = Object.values(records.customLexemes)
    .filter((record) => !record.archived && !record.bundle_lexeme_id)
    .map((record) => ({
      id: record.custom_id,
      lemma: record.lemma,
      pos: record.pos ?? "",
      level: "",
      rank: 0,
      definition: record.definition_en,
      glossUz: record.gloss_uz,
      glossRu: record.gloss_ru,
      examples: allExamples(
        record.context?.text ? [record.context.text] : [],
        record.examples,
      ),
      forms: [record.lemma],
      collocations: record.collocations,
      ipa: record.ipa ?? "",
      audioKey: record.audio_key ?? null,
      card: records.lexicalCards[record.custom_id]?.recognize ?? null,
      produce: records.lexicalCards[record.custom_id]?.produce ?? null,
      custom: record,
      bundleId: null,
    }));
  return [...bank, ...personal].sort((left, right) =>
    left.lemma.localeCompare(right.lemma),
  );
}

export function studyWordsOf(words: readonly WordView[], locale: Locale): SetWord[] {
  return words.map((word) => ({
    id: word.id,
    lemma: word.lemma,
    pos: word.pos,
    level: word.level,
    rank: word.rank,
    saved: word.custom !== null,
    definition: word.definition,
    gloss: gloss(word, locale),
    examples: word.examples,
    forms: word.forms,
    recognize: word.card,
    produce: word.produce,
    ipa: word.ipa,
    audioKey: word.audioKey,
    collocations: word.collocations,
  }));
}
