import { useEffect, useMemo, useState } from "react";

import { HeroIllustration } from "../components/HeroIllustration";
import { StudioIcon } from "../components/StudioIcons";
import { Button, Card, StatusMeta } from "../components/ui";
import { useTranslation } from "../i18n";
import { loadIssues, type MagazineIssue } from "../magazine/magazine";
import type { ActivitySummary } from "../prototype/activity";
import { BOOK_CATALOG } from "../prototype/books";
import { localizedText, type PrototypeContent } from "../prototype/content";
import type { LessonPreview } from "../prototype/lessonPreview";
import { useKcProgress } from "../prototype/measures";
import {
  levelView,
  misconceptionProgress,
  parseLearnerState,
  type KcProgress,
} from "../prototype/progress";
import { lastOpened } from "../prototype/readerPlace";
import { parseRecords } from "../prototype/records";
import type { AppStatus } from "../prototype/status";
import { studyWordsOf, wordViews } from "../prototype/wordBank";
import { buildSet, defaultWordLevel, readWordLevel } from "../prototype/wordSession";

export interface TodayScreenProps {
  content: PrototypeContent;
  stateJson: string | null;
  learnerLabel: string;
  status: AppStatus;
  activity: ActivitySummary;
  /** The next lesson of this length; null when the core is not ready. */
  preview: (minutes: number) => Promise<LessonPreview | null>;
  onStart: (minutes: number, seed?: number) => void;
  onStudyWords: () => void;
  /** Opens a book or an issue, or the library itself. */
  onRead: (bookId?: string) => void;
  onOpenStats: () => void;
}

const DURATIONS = [10, 15, 25] as const;

/** Topics named under the title of the lesson; the rest is a number. */
const NAMED = 3;

/** Topics listed under the level: those in progress, then the nearest. */
const ROWS = 6;

type TopicState = "mastered" | "due" | "learning" | "new";

const TOPIC_STATES: readonly TopicState[] = ["mastered", "due", "learning", "new"];

function topicState(kc: KcProgress): TopicState {
  if (kc.due) {
    return "due";
  }
  if (kc.mastered) {
    return "mastered";
  }
  return kc.observations > 0 ? "learning" : "new";
}

function activityLevel(count: number): number {
  return count <= 0 ? 0 : count < 5 ? 1 : count < 15 ? 2 : count < 30 ? 3 : 4;
}

function LessonHero({
  content,
  preview,
  duration,
  onDuration,
  onStart,
  onStudyWords,
}: {
  content: PrototypeContent;
  preview: LessonPreview | null;
  duration: number;
  onDuration: (minutes: number) => void;
  onStart: () => void;
  onStudyWords: () => void;
}) {
  const { t, locale } = useTranslation();
  const name = (id: string) => content.kcTitle(id, locale);
  const main = preview?.fresh[0] ?? preview?.current[0] ?? null;
  const title = !preview
    ? t("today-lesson")
    : preview.empty
      ? t("today-lesson-none")
      : main
        ? name(main)
        : preview.reviews.length > 0
          ? t("today-lesson-review")
          : t("today-lesson-check");
  const label = preview?.fresh.length
    ? t("today-lesson-new")
    : main
      ? t("today-lesson-current")
      : null;
  const also = [...new Set([...(preview?.fresh ?? []), ...(preview?.current ?? [])])]
    .filter((id) => id !== main)
    .map(name);
  const reviews = (preview?.reviews ?? []).map(name);
  const named = (list: string[]) =>
    list.length > NAMED
      ? t("today-lesson-more", {
          topics: list.slice(0, NAMED).join(", "),
          count: list.length - NAMED,
        })
      : list.join(", ");

  return (
    <section className="day-hero" aria-labelledby="day-lesson-title">
      <HeroIllustration />
      <div className="day-hero-scrim" aria-hidden="true" />
      <div className="day-hero-copy" aria-busy={preview === null}>
        {label ? <p className="day-hero-label">{label}</p> : null}
        <h2 id="day-lesson-title">{title}</h2>
        {preview?.empty ? <p>{t("today-lesson-none-note")}</p> : null}
        {also.length > 0 ? <p>{t("today-lesson-also", { topics: named(also) })}</p> : null}
        {reviews.length > 0 ? (
          <p>
            {main
              ? t("today-lesson-reviews", { topics: named(reviews) })
              : named(reviews)}
          </p>
        ) : null}
      </div>
      {preview?.empty ? (
        <div className="day-hero-actions">
          <Button type="button" variant="primary" size="lg" onClick={onStudyWords}>
            {t("words-start")}
            <StudioIcon name="arrow-right" size={17} />
          </Button>
        </div>
      ) : (
        <div className="day-hero-actions">
          <Button
            type="button"
            variant="primary"
            size="lg"
            className="route-start"
            onClick={onStart}
          >
            {t("session-start")}
            <StudioIcon name="arrow-right" size={17} />
          </Button>
          <div className="day-durations" role="group" aria-label={t("today-duration-label")}>
            {DURATIONS.map((minutes) => (
              <button
                key={minutes}
                type="button"
                aria-pressed={duration === minutes}
                onClick={() => onDuration(minutes)}
              >
                {t("today-duration", { minutes })}
              </button>
            ))}
          </div>
        </div>
      )}
    </section>
  );
}

function WordsCard({
  content,
  stateJson,
  startLevel,
  onStudyWords,
}: {
  content: PrototypeContent;
  stateJson: string | null;
  startLevel: number | null;
  onStudyWords: () => void;
}) {
  const { t, locale } = useTranslation();
  const set = useMemo(() => {
    const words = studyWordsOf(wordViews(content, parseRecords(stateJson ?? "{}")), locale);
    return buildSet(words, readWordLevel() ?? defaultWordLevel(startLevel), Date.now());
  }, [content, stateJson, startLevel, locale]);
  const fresh = set.filter((item) => item.kind === "meet");
  const due = set.length - fresh.length;
  const sample = set.slice(0, 6).map((item) => item.word.lemma);
  return (
    <Card tone="plain" className="day-card day-words" aria-labelledby="day-words-title">
      <h2 id="day-words-title">
        <StudioIcon name="vocabulary" size={18} />
        {t("vocab-title")}
      </h2>
      {set.length === 0 ? (
        <p className="day-note">{t("words-plan-empty")}</p>
      ) : (
        <>
          <dl className="day-counts">
            <div>
              <dd>{due}</dd>
              <dt>{t("today-words-due")}</dt>
            </div>
            <div>
              <dd>{fresh.length}</dd>
              <dt>{t("today-words-new")}</dt>
            </div>
          </dl>
          <p className="day-note day-words-sample" lang="en">
            {sample.join(", ")}
          </p>
        </>
      )}
      <Button
        type="button"
        variant="secondary"
        disabled={set.length === 0}
        onClick={onStudyWords}
      >
        {t("words-start")}
      </Button>
    </Card>
  );
}

function ReadingCard({
  level,
  onRead,
}: {
  level: string;
  onRead: (bookId?: string) => void;
}) {
  const { t, locale } = useTranslation();
  const [opened] = useState(lastOpened);
  const [issue, setIssue] = useState<MagazineIssue | null>(null);
  useEffect(() => {
    if (opened) {
      return;
    }
    let cancelled = false;
    void loadIssues()
      .then(([latest]) => {
        if (!cancelled) {
          setIssue(latest ?? null);
        }
      })
      .catch(() => undefined);
    return () => {
      cancelled = true;
    };
  }, [opened]);
  const book =
    BOOK_CATALOG.find((entry) => entry.level === level) ?? BOOK_CATALOG[0] ?? null;
  const shown = opened
    ? {
        id: opened.id,
        title: localizedText(opened.title, locale),
        note: t("today-reading-chapter", {
          chapter: opened.chapter,
          chapters: opened.chapters,
        }),
      }
    : issue
      ? {
          id: issue.id,
          title: localizedText(issue.title, locale),
          note: issue.articles
            .slice(0, 2)
            .map((article) => article.title)
            .join(". "),
        }
      : book
        ? {
            id: book.id,
            title: localizedText(book.title, locale),
            note: t("today-reading-level", { level: book.level }),
          }
        : null;
  return (
    <Card tone="plain" className="day-card day-reading" aria-labelledby="day-reading-title">
      <h2 id="day-reading-title">
        <StudioIcon name="library" size={18} />
        {t("today-reading")}
      </h2>
      <div className="day-reading-copy">
        <strong>{shown?.title ?? t("nav-library")}</strong>
        <p className="day-note">{shown?.note ?? t("resources-library-note")}</p>
      </div>
      {opened ? (
        <span className="day-track" aria-hidden="true">
          <span
            style={{ width: `${Math.round((opened.chapter / opened.chapters) * 100)}%` }}
          />
        </span>
      ) : null}
      <Button type="button" variant="secondary" onClick={() => onRead(shown?.id)}>
        {opened ? t("today-reading-continue") : t("today-reading-open")}
      </Button>
    </Card>
  );
}

function LevelCard({
  progress,
  startLevel,
  onOpenStats,
}: {
  progress: KcProgress[];
  startLevel: number | null;
  onOpenStats: () => void;
}) {
  const { t } = useTranslation();
  const level = levelView(progress, startLevel);
  // Before A1 the learner works on the topics of A1.
  const name = level.preA1 ? level.next : level.current;
  const topics = progress.filter((kc) => kc.level === name);
  const order = (kc: KcProgress) => TOPIC_STATES.indexOf(topicState(kc));
  const cells = [...topics].sort((a, b) => order(a) - order(b) || b.percent - a.percent);
  const working = topics
    .filter((kc) => kc.observations > 0 && !kc.mastered)
    .sort((a, b) => (b.lastReview ?? 0) - (a.lastReview ?? 0))
    .slice(0, ROWS);
  const ahead = topics
    .filter((kc) => topicState(kc) === "new")
    .slice(0, ROWS - working.length);
  return (
    <Card tone="plain" className="day-card day-level" aria-labelledby="day-level-title">
      <div className="day-card-head">
        <h2 id="day-level-title">{t("today-level-title", { level: name })}</h2>
        <button type="button" className="day-link" onClick={onOpenStats}>
          {t("today-open-stats")}
        </button>
      </div>
      {topics.length === 0 ? (
        <p className="day-note">{t("today-level-empty")}</p>
      ) : (
        <>
          <p className="day-level-figure">
            <strong>{topics.filter((kc) => kc.mastered).length}</strong>
            <span>{t("today-level-of", { total: topics.length })}</span>
          </p>
          <ul className="day-cells" aria-label={t("today-level-title", { level: name })}>
            {cells.map((kc) => (
              <li
                key={kc.kcId}
                className={`day-cell day-cell-${topicState(kc)}`}
                title={`${kc.title}: ${t(`today-topic-${topicState(kc)}`)}`}
              >
                <span className="visually-hidden">
                  {kc.title}: {t(`today-topic-${topicState(kc)}`)}
                </span>
              </li>
            ))}
          </ul>
          <ul className="day-legend" aria-hidden="true">
            {TOPIC_STATES.map((state) => (
              <li key={state}>
                <i className={`day-cell day-cell-${state}`} />
                {t(`today-topic-${state}`)}{" "}
                {topics.filter((kc) => topicState(kc) === state).length}
              </li>
            ))}
          </ul>
        </>
      )}
      {working.length + ahead.length > 0 ? (
        <ul className="day-topics" aria-label={t("today-level-topics")}>
          {working.map((kc) => (
            <li key={kc.kcId}>
              <span>{kc.title}</span>
              <span className="day-track" aria-hidden="true">
                <span style={{ width: `${kc.percent}%` }} />
              </span>
              <b>{kc.percent}%</b>
            </li>
          ))}
          {ahead.map((kc) => (
            <li key={kc.kcId} className="day-topic-ahead">
              <span>{kc.title}</span>
              <b>{t("today-topic-new")}</b>
            </li>
          ))}
        </ul>
      ) : null}
    </Card>
  );
}

function ActivityCard({ activity }: { activity: ActivitySummary }) {
  const { t, locale } = useTranslation();
  const lessons = activity.todayCount - activity.todayWords;
  return (
    <Card tone="plain" className="day-card day-activity" aria-labelledby="day-activity-title">
      <div className="day-card-head">
        <h2 id="day-activity-title">{t("today-activity-title")}</h2>
        {activity.bestStreak > 0 ? (
          <span className="day-note">
            {t("today-activity-best", { days: activity.bestStreak })}
          </span>
        ) : null}
      </div>
      <div
        className="activity-heatmap day-heatmap"
        role="img"
        aria-label={t("today-activity-summary", {
          total: activity.total,
          best: activity.bestStreak,
        })}
      >
        {activity.days.map((day) => (
          <span
            key={day.day}
            className={`activity-cell activity-level-${activityLevel(day.count)}`}
            title={t("today-activity-cell", {
              date: new Intl.DateTimeFormat(locale, {
                month: "short",
                day: "numeric",
              }).format(new Date(`${day.day}T12:00:00`)),
              count: day.count,
            })}
            aria-hidden="true"
          />
        ))}
      </div>
      <p className="day-note">
        {activity.total === 0
          ? t("today-activity-empty")
          : activity.todayCount === 0
            ? t("today-activity-none")
            : t("today-activity-today", { tasks: lessons, words: activity.todayWords })}
      </p>
    </Card>
  );
}

export function TodayScreen({
  content,
  stateJson,
  learnerLabel,
  status,
  activity,
  preview: ask,
  onStart,
  onStudyWords,
  onRead,
  onOpenStats,
}: TodayScreenProps) {
  const { t, locale } = useTranslation();
  const [duration, setDuration] = useState<number>(25);
  const [preview, setPreview] = useState<LessonPreview | null>(null);
  const state = useMemo(() => parseLearnerState(stateJson), [stateJson]);
  const progress = useKcProgress(content, state, locale);
  const level = levelView(progress, state.startLevel);
  const errors = useMemo(
    () =>
      misconceptionProgress(content, state, locale)
        .filter((entry) => entry.manifested > 0 && entry.status !== "cured")
        .sort((a, b) => b.manifested - a.manifested)
        .slice(0, 5),
    [content, state, locale],
  );

  useEffect(() => {
    let cancelled = false;
    void ask(duration)
      .then((next) => {
        if (!cancelled) {
          setPreview(next);
        }
      })
      // Without a preview the button still starts a lesson.
      .catch(() => undefined);
    return () => {
      cancelled = true;
    };
  }, [ask, duration]);

  const cues: Array<{ label: string; tone: "warning" | "danger" }> = [];
  if (!status.online) {
    cues.push({ label: t("sync-offline"), tone: "warning" });
  }
  if (status.pendingOutbox > 0) {
    cues.push({
      label: t("sync-pending", { count: status.pendingOutbox }),
      tone: "warning",
    });
  }
  if (status.rejectedOutbox > 0) {
    cues.push({
      label: t("sync-rejected", { count: status.rejectedOutbox }),
      tone: "danger",
    });
  }
  if (status.clockDrift) {
    cues.push({ label: t("sync-clock-warning"), tone: "warning" });
  }

  return (
    <div className="day">
      <header className="day-head">
        <h1>
          {learnerLabel
            ? t("today-greeting", { name: learnerLabel })
            : t("today-greeting-anonymous")}
        </h1>
        {activity.streak > 0 ? (
          <span className="streak-meta">
            <StudioIcon name="streak" size={18} />
            <span>{t("today-streak", { days: activity.streak })}</span>
          </span>
        ) : null}
        {cues.length > 0 ? (
          <div className="day-status" role="status" aria-live="polite">
            {cues.map((cue) => (
              <StatusMeta key={cue.label} tone={cue.tone} dot>
                {cue.label}
              </StatusMeta>
            ))}
          </div>
        ) : null}
      </header>

      {status.updateReady ? (
        <div className="update-banner" role="status">
          <span>{t("sync-update-ready")}</span>
          <span>{t("sync-update-deferred")}</span>
        </div>
      ) : null}

      <div className="day-grid">
        <LessonHero
          content={content}
          preview={preview}
          duration={duration}
          onDuration={setDuration}
          onStart={() => onStart(duration, preview?.seed)}
          onStudyWords={onStudyWords}
        />
        <WordsCard
          content={content}
          stateJson={stateJson}
          startLevel={state.startLevel}
          onStudyWords={onStudyWords}
        />
        <ReadingCard level={level.preA1 ? "A1" : level.current} onRead={onRead} />
        <LevelCard
          progress={progress}
          startLevel={state.startLevel}
          onOpenStats={onOpenStats}
        />
        <div className="day-side">
          <ActivityCard activity={activity} />
          <Card tone="plain" className="day-card day-errors" aria-labelledby="day-errors-title">
            <h2 id="day-errors-title">{t("today-error-notebook")}</h2>
            {errors.length === 0 ? (
              <p className="day-note">{t("today-error-empty")}</p>
            ) : (
              <ul>
                {errors.map((error) => (
                  <li key={error.id}>
                    <span>{error.title}</span>
                    <b>{t("today-error-count", { count: error.manifested })}</b>
                  </li>
                ))}
              </ul>
            )}
          </Card>
        </div>
      </div>
    </div>
  );
}
