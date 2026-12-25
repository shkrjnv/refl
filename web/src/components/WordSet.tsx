import { useMemo, useState } from "react";

import { useTranslation } from "../i18n";
import type { LexicalDirectionName } from "../prototype/records";
import { reviewExamples } from "../prototype/wordExamples";
import {
  afterAnswer,
  checkTyped,
  evidence,
  gapFor,
  meaningChoices,
  type Exercise,
  type StudyWord,
  type TypedVerdict,
} from "../prototype/wordSession";
import { SpeakButton } from "./SpeakButton";
import { WordSentence } from "./WordSentence";
import { Button, Card, StatusMeta } from "./ui";

/** A word with what its card shows after the answer. */
export interface SetWord extends StudyWord {
  ipa: string;
  audioKey: string | null;
  collocations: string[];
}

export interface WordSetProps {
  start: Exercise[];
  words: SetWord[];
  /** Writes what an answer showed; rejects when it could not be saved. */
  onEvidence: (
    word: string,
    facts: Array<{ direction: LexicalDirectionName; correct: boolean }>,
  ) => Promise<void>;
  /** Null when there is nothing for another set. */
  onMore: (() => void) | null;
  onExit: () => void;
}

interface Answered {
  correct: boolean;
  /** The chosen meaning; null for «I don't know» and for typed answers. */
  chosen: string | null;
  typed: TypedVerdict | null;
  wrote?: string;
}

/** One set of words (docs/16, «Набор слов»): question, answer, the card. */
export function WordSet({ start, words, onEvidence, onMore, onExit }: WordSetProps) {
  const { t } = useTranslation();
  const [set, setSet] = useState(start);
  const [answered, setAnswered] = useState<Answered | null>(null);
  const [text, setText] = useState("");
  // A word that fits too, but is not the one the card teaches.
  const [synonym, setSynonym] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [failed, setFailed] = useState(false);
  // First answers only: practice in the same set does not change them.
  const [first, setFirst] = useState<Array<{ exercise: Exercise; correct: boolean }>>([]);
  const byId = useMemo(() => new Map(words.map((word) => [word.id, word])), [words]);

  const exercise = set[0];
  const word = exercise ? byId.get(exercise.word.id) : undefined;
  const reviews = exercise?.word.recognize?.review_count ?? 0;
  const choices = useMemo(
    () =>
      exercise && exercise.kind !== "type"
        ? meaningChoices(exercise.word, words, reviews * 10 + exercise.attempt)
        : [],
    [exercise, words, reviews],
  );

  if (!exercise || !word) {
    const met = first.filter((item) => item.exercise.kind === "meet");
    const reviewed = first.filter((item) => item.exercise.kind !== "meet");
    const missed = first.filter((item) => !item.correct);
    return (
      <section className="screen vocab-screen" aria-labelledby="words-done-title">
        <Card tone="plain" className="vocab-review-card">
          <h1 id="words-done-title">{t("words-done-title")}</h1>
          <ul className="words-done">
            {reviewed.length > 0 ? (
              <li>
                {t("words-done-reviewed", {
                  right: reviewed.filter((item) => item.correct).length,
                  total: reviewed.length,
                })}
              </li>
            ) : null}
            {met.length > 0 ? (
              <>
                <li>
                  {t("words-done-new", {
                    count: met.filter((item) => !item.correct).length,
                  })}
                </li>
                <li>
                  {t("words-done-known", {
                    count: met.filter((item) => item.correct).length,
                  })}
                </li>
              </>
            ) : null}
          </ul>
          {missed.length > 0 ? (
            <p>
              {t("words-done-tomorrow")}{" "}
              <span lang="en">
                {missed.map((item) => item.exercise.word.lemma).join(", ")}
              </span>
            </p>
          ) : null}
          <div className="vocab-review-actions">
            {onMore ? (
              <Button type="button" variant="primary" onClick={onMore}>
                {t("words-more")}
              </Button>
            ) : null}
            <Button
              type="button"
              variant={onMore ? "secondary" : "primary"}
              onClick={onExit}
            >
              {t("words-finish")}
            </Button>
          </div>
        </Card>
      </section>
    );
  }

  const gap = exercise.kind === "type" ? gapFor(exercise.word) : null;
  const form = gap?.form ?? word.lemma;
  const shown = reviewExamples(word.examples, reviews);

  const answer = async (result: Answered) => {
    if (busy || answered) {
      return;
    }
    setBusy(true);
    setFailed(false);
    try {
      const facts = evidence(exercise, result.correct, Date.now());
      if (facts.length > 0) {
        await onEvidence(word.id, facts);
        setFirst((items) => [...items, { exercise, correct: result.correct }]);
      }
      setAnswered(result);
    } catch {
      setFailed(true);
    } finally {
      setBusy(false);
    }
  };

  const submitTyped = () => {
    if (text.trim() === "") {
      return;
    }
    const typed = checkTyped(text, exercise.word, form, words);
    if (typed === "synonym") {
      setSynonym(text.trim());
      setText("");
      return;
    }
    void answer({ correct: typed !== "wrong", chosen: null, typed, wrote: text.trim() });
  };

  const next = () => {
    if (!answered) {
      return;
    }
    setSet((items) => afterAnswer(items, answered.correct));
    setAnswered(null);
    setText("");
    setSynonym(null);
  };

  const verdict = (): string => {
    if (!answered) {
      return "";
    }
    if (!answered.correct && answered.wrote) {
      return t("words-verdict-wrote", { wrote: answered.wrote, form });
    }
    if (!answered.correct) {
      return exercise.kind === "meet" && exercise.attempt === 1
        ? t("words-verdict-new")
        : t("words-verdict-wrong");
    }
    if (answered.typed === "typo") {
      return t("words-verdict-typo", { form });
    }
    if (answered.typed === "other_form") {
      return t("words-verdict-form", { form });
    }
    return exercise.kind === "meet" && exercise.attempt === 1
      ? t("words-verdict-known")
      : t("words-verdict-right");
  };

  return (
    <section className="screen vocab-screen" aria-labelledby="words-title">
      <header className="screen-head">
        <div>
          <p className="eyebrow">
            {t(exercise.kind === "meet" ? "words-eyebrow-new" : "words-eyebrow-review")}
          </p>
          {exercise.kind === "type" && !answered ? (
            <h1 id="words-title">{t("words-question-type")}</h1>
          ) : (
            <div className="vocab-review-word">
              <h1 id="words-title" lang="en">
                {word.lemma}
              </h1>
              <SpeakButton audioKey={word.audioKey} word={word.lemma} />
            </div>
          )}
        </div>
        <StatusMeta tone="accent">{t("words-left", { count: set.length })}</StatusMeta>
      </header>
      <Card tone="plain" className="vocab-review-card">
        {exercise.kind === "type" ? (
          <>
            <p className="words-meaning" lang="en">
              {word.definition || word.gloss}
            </p>
            {word.definition && word.gloss ? (
              <p className="vocab-gloss">{word.gloss}</p>
            ) : null}
            <form
              className="words-type"
              onSubmit={(event) => {
                event.preventDefault();
                submitTyped();
              }}
            >
              <label lang="en">
                {gap?.before}
                <input
                  className="answer-input"
                  value={answered ? form : text}
                  disabled={busy || answered !== null}
                  autoCapitalize="none"
                  autoComplete="off"
                  autoCorrect="off"
                  spellCheck={false}
                  aria-label={t("words-question-type")}
                  onChange={(event) => setText(event.currentTarget.value)}
                />
                {gap?.after}
              </label>
              {synonym && !answered ? (
                <p role="status">
                  {t("words-synonym", { wrote: synonym, letter: form.slice(0, 1) })}
                </p>
              ) : null}
              {answered ? null : (
                <div className="vocab-review-actions">
                  <Button
                    type="button"
                    variant="secondary"
                    disabled={busy}
                    onClick={() =>
                      void answer({ correct: false, chosen: null, typed: null })
                    }
                  >
                    {t("words-dont-know")}
                  </Button>
                  <Button
                    type="submit"
                    variant="primary"
                    disabled={busy || text.trim() === ""}
                  >
                    {t("words-check")}
                  </Button>
                </div>
              )}
            </form>
          </>
        ) : (
          <>
            {shown.check ? (
              <WordSentence text={shown.check} forms={word.forms} />
            ) : null}
            <p>{t("words-question-meaning")}</p>
            <div className="choice-list">
              {choices.map((choice) => {
                const mark = !answered
                  ? ""
                  : choice.id === word.id
                    ? " correct"
                    : choice.id === answered.chosen
                      ? " wrong"
                      : "";
                return (
                  <button
                    key={choice.id}
                    type="button"
                    className={`choice-option${mark}`}
                    disabled={busy || answered !== null}
                    onClick={() =>
                      void answer({
                        correct: choice.id === word.id,
                        chosen: choice.id,
                        typed: null,
                      })
                    }
                  >
                    <span>{choice.text}</span>
                    {mark ? (
                      <span className="words-mark" aria-hidden="true">
                        {mark === " correct" ? "✓" : "✕"}
                      </span>
                    ) : null}
                  </button>
                );
              })}
            </div>
            {answered ? null : (
              <Button
                type="button"
                variant="secondary"
                disabled={busy}
                onClick={() =>
                  void answer({ correct: false, chosen: null, typed: null })
                }
              >
                {t("words-dont-know")}
              </Button>
            )}
          </>
        )}
        {answered ? (
          <div className="words-card" role="status">
            <p className="words-verdict">{verdict()}</p>
            {word.ipa ? <p className="vocab-ipa">/{word.ipa}/</p> : null}
            {exercise.kind === "type" ? null : (
              <>
                {word.definition &&
                !choices.some((choice) => choice.text === word.definition) ? (
                  <p lang="en">{word.definition}</p>
                ) : null}
                {word.gloss &&
                !choices.some((choice) => choice.text === word.gloss) ? (
                  <p className="vocab-gloss">{word.gloss}</p>
                ) : null}
              </>
            )}
            {(exercise.kind === "type" ? [] : shown.more).map((item) => (
              <WordSentence key={item} text={item} forms={word.forms} />
            ))}
            {word.collocations.length > 0 ? (
              <p className="vocab-collocations" lang="en">
                {word.collocations.slice(0, 3).join(" · ")}
              </p>
            ) : null}
            <Button type="button" variant="primary" autoFocus onClick={next}>
              {t("words-next")}
            </Button>
          </div>
        ) : null}
      </Card>
      {failed ? (
        <p className="inline-alert danger" role="alert">
          {t("vocab-error-save")}
        </p>
      ) : null}
      <Button type="button" variant="ghost" onClick={onExit}>
        {t("words-exit")}
      </Button>
    </section>
  );
}
