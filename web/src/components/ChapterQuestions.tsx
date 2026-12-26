import { useMemo, useState } from "react";

import type { ChapterQuestion } from "../generated/core/ChapterQuestion";
import { useTranslation } from "../i18n";
import { seededOrder } from "../prototype/wordSession";

/** A written question, or one that the text itself gives, with its passage. */
export interface ShownQuestion extends ChapterQuestion {
  passage?: string;
}

export interface ChapterQuestionsProps {
  chapterId: string;
  questions: ShownQuestion[];
  /** Another set about the same text, offered when this one is done. */
  onMore?: () => void;
}

/** Questions after a text (docs/16, «Вопросы к тексту»). The answers stay on
 * the screen: they are neither logged nor read by the learner model. */
export function ChapterQuestions({ chapterId, questions, onMore }: ChapterQuestionsProps) {
  const { t } = useTranslation();
  const [chosen, setChosen] = useState<Record<number, string>>({});
  const options = useMemo(
    () =>
      questions.map((question) =>
        seededOrder([question.answer, ...question.wrong], `${chapterId}:${question.passage ?? ""}:${question.prompt}`),
      ),
    [chapterId, questions],
  );
  const answered = Object.keys(chosen).length;
  const right = questions.filter(
    (question, index) => chosen[index] === question.answer,
  ).length;

  return (
    <div className="chapter-questions">
      <ol>
        {questions.map((question, index) => {
          const pick = chosen[index];
          return (
            <li key={`${index}:${question.passage ?? question.prompt}`}>
              <p id={`question-${index}`} lang={question.passage ? undefined : "en"}>
                {question.prompt}
              </p>
              {question.passage ? (
                <blockquote id={`passage-${index}`} lang="en">
                  {question.passage}
                </blockquote>
              ) : null}
              <div
                className="choice-list"
                role="group"
                aria-labelledby={
                  question.passage
                    ? `question-${index} passage-${index}`
                    : `question-${index}`
                }
              >
                {(options[index] ?? []).map((option) => {
                  const mark =
                    pick === undefined
                      ? ""
                      : option === question.answer
                        ? " correct"
                        : option === pick
                          ? " wrong"
                          : "";
                  return (
                    <button
                      key={option}
                      type="button"
                      lang="en"
                      className={`choice-option${mark}`}
                      disabled={pick !== undefined}
                      onClick={() =>
                        setChosen((old) => ({ ...old, [index]: option }))
                      }
                    >
                      <span>{option}</span>
                      {mark ? (
                        <span className="words-mark" aria-hidden="true">
                          {mark === " correct" ? "✓" : "✕"}
                        </span>
                      ) : null}
                    </button>
                  );
                })}
              </div>
            </li>
          );
        })}
      </ol>
      {answered === questions.length ? (
        <>
          <p role="status">
            {t("reader-questions-result", { right, total: questions.length })}
          </p>
          {onMore ? (
            <button type="button" className="ui-button" onClick={onMore}>
              {t("reader-questions-more")}
            </button>
          ) : null}
        </>
      ) : null}
    </div>
  );
}
