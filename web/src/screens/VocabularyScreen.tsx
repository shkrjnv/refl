import { useCallback, useEffect, useMemo, useRef, useState } from "react";

import { IellaTip } from "../components/IellaTip";
import { recordingOf } from "../reference/dictionary";
import { SpeakButton } from "../components/SpeakButton";
import { WordSentence } from "../components/WordSentence";
import { WordSet, type SetWord } from "../components/WordSet";
import { NotesPanel } from "../components/NotesPanel";
import { StudioIcon } from "../components/StudioIcons";
import { Button, Card, Modal, StatusMeta } from "../components/ui";
import type { Locale } from "../i18n";
import { useTranslation } from "../i18n";
import type { PrototypeContent } from "../prototype/content";
import { parseLearnerState, retrievability } from "../prototype/progress";
import { allExamples, cardExamples } from "../prototype/wordExamples";
import {
  WORD_LEVELS,
  buildSet,
  defaultWordLevel,
  dueWords,
  readWordLevel,
  saveWordLevel,
  type Exercise,
  type WordLevel,
} from "../prototype/wordSession";
import {
  candidateToInput,
  exportVocabulary,
  previewVocabularyImport,
  type ImportPreview,
  type VocabularyFormat,
  type VocabularyWord,
} from "../prototype/vocabularyIO";
import {
  parseRecords,
  type CustomLexemeView,
  type LexicalCardView,
  type PersonalRecords,
  type RecordStore,
} from "../prototype/records";

export interface VocabularyScreenProps {
  content: PrototypeContent;
  stateJson: string;
  locale: Locale;
  recordsWriter: RecordStore;
  onStateChange: (stateJson: string) => void;
  onOpenNotes?: (noteId?: string) => void;
  /** A set of words takes the whole screen, like a session. */
  onSetOpen?: (open: boolean) => void;
}

type Status = "all" | "new" | "learning" | "in_memory" | "due";

interface WordView {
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

function statusOf(card: LexicalCardView | null, now: number): Exclude<Status, "all"> {
  if (!card) {
    return "new";
  }
  if (card.due <= now) {
    return "due";
  }
  const recall = retrievability(card.stability, card.last_review, now);
  return recall >= 0.8 && card.review_count >= 2 ? "in_memory" : "learning";
}

const STATUS_KEYS: Record<Exclude<Status, "all">, string> = {
  new: "vocab-status-new",
  learning: "vocab-status-learning",
  in_memory: "vocab-status-memory",
  due: "vocab-status-due",
};

function gloss(word: WordView, locale: Locale): string {
  if (locale === "uz") {
    return word.glossUz;
  }
  if (locale === "ru") {
    return word.glossRu;
  }
  return "";
}

interface FormState {
  id?: string;
  lemma: string;
  definition: string;
  glossUz: string;
  glossRu: string;
  examples: string;
  collocations: string;
}

const EMPTY_FORM: FormState = {
  lemma: "",
  definition: "",
  glossUz: "",
  glossRu: "",
  examples: "",
  collocations: "",
};

export function VocabularyScreen({
  content,
  stateJson,
  locale,
  recordsWriter,
  onStateChange,
  onOpenNotes,
  onSetOpen,
}: VocabularyScreenProps) {
  const { t } = useTranslation();
  const records: PersonalRecords = useMemo(
    () => parseRecords(stateJson),
    [stateJson],
  );
  const now = Date.now();
  const words = useMemo<WordView[]>(() => {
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
  }, [content, records]);
  const [query, setQuery] = useState("");
  const [status, setStatus] = useState<Status>("all");
  const [form, setForm] = useState<FormState>(EMPTY_FORM);
  const [formOpen, setFormOpen] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [set, setSet] = useState<{ id: number; exercises: Exercise[] } | null>(null);
  const setOpen = set !== null;
  useEffect(() => {
    onSetOpen?.(setOpen);
    return () => onSetOpen?.(false);
  }, [setOpen, onSetOpen]);
  const [level, setLevel] = useState<WordLevel>(
    () =>
      readWordLevel() ??
      defaultWordLevel(parseLearnerState(stateJson).startLevel),
  );
  const [exportFormat, setExportFormat] = useState<VocabularyFormat>("tsv");
  const [includeCourse, setIncludeCourse] = useState(true);
  const [includePersonal, setIncludePersonal] = useState(true);
  const [importPreview, setImportPreview] = useState<ImportPreview | null>(null);
  const [importError, setImportError] = useState<string | null>(null);
  const [importDone, setImportDone] = useState<number | null>(null);
  const fileInput = useRef<HTMLInputElement | null>(null);
  const [noteTarget, setNoteTarget] = useState<WordView | null>(null);
  const [ioOpen, setIoOpen] = useState(false);
  // Stable, so the dialog does not move focus back to Close on every render.
  const closeIo = useCallback(() => setIoOpen(false), []);
  // One word card is open at a time.
  const [openWord, setOpenWord] = useState<string | null>(null);

  const filtered = words.filter((word) => {
    const needle = query.trim().toLocaleLowerCase();
    const haystack = [
      word.lemma,
      word.definition,
      word.glossUz,
      word.glossRu,
      ...word.collocations,
    ]
      .join(" ")
      .toLocaleLowerCase();
    if (needle.length > 0 && !haystack.includes(needle)) {
      return false;
    }
    return status === "all" || statusOf(word.card, now) === status;
  });
  const studyWords = useMemo<SetWord[]>(
    () =>
      words.map((word) => ({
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
      })),
    [words, locale],
  );
  const dueNow = dueWords(studyWords, now).length;
  const freshAt = (at: WordLevel) =>
    studyWords.filter((word) => word.level === at && !word.recognize).length;
  const nextSet = buildSet(studyWords, level, now);
  const startSet = () =>
    setSet((old) => ({ id: (old?.id ?? 0) + 1, exercises: nextSet }));

  const saveCustom = async () => {
    setBusy(true);
    setError(null);
    try {
      const match = content.senseForForm(form.lemma);
      const edited = form.id ? records.customLexemes[form.id] : undefined;
      const sameWord = edited?.lemma === form.lemma.trim() ? edited : undefined;
      const said =
        match || sameWord?.audio_key ? undefined : await recordingOf(form.lemma);
      const next = await recordsWriter.saveCustomWord(stateJson, {
        customId: form.id,
        lemma: form.lemma,
        definitionEn: form.definition,
        glossUz: form.glossUz,
        glossRu: form.glossRu,
        examples: form.examples.split("\n"),
        collocations: form.collocations.split(","),
        ...(match
          ? {
              bundleLexemeId: match.sense.id,
              ipa: match.sense.ipa_us || match.sense.ipa_uk,
              audioKey: match.sense.audio_key,
            }
          : {
              // The event replaces the whole record: what the form does not
              // show has to be sent again.
              pos: sameWord?.pos ?? undefined,
              ipa: sameWord?.ipa || said?.ipa,
              audioKey: sameWord?.audio_key || said?.audio,
            }),
        ...(edited ? { source: edited.source } : {}),
        ...(edited?.context
          ? {
              context: {
                text: edited.context.text,
                bookId: edited.context.book_id ?? undefined,
                sentenceId: edited.context.sentence_id ?? undefined,
              },
            }
          : {}),
      });
      onStateChange(next);
      setForm(EMPTY_FORM);
      setFormOpen(false);
    } catch {
      setError(t("vocab-error-save"));
    } finally {
      setBusy(false);
    }
  };

  const exportWords = (): VocabularyWord[] =>
    words.map((word) => ({
      lemma: word.lemma,
      pos: word.pos,
      definition: word.definition,
      glossUz: word.glossUz,
      glossRu: word.glossRu,
      examples: word.examples,
      collocations: word.collocations,
      ipa: word.ipa,
      bundleLexemeId: word.bundleId,
      source: word.custom && !word.bundleId ? "personal" : "course",
    }));

  const downloadExport = () => {
    const exported = exportVocabulary(exportWords(), {
      format: exportFormat,
      course: includeCourse,
      personal: includePersonal,
    });
    const blob = new Blob([exported.text], { type: exported.mime });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = exported.filename;
    link.rel = "noopener";
    document.body.append(link);
    link.click();
    link.remove();
    window.setTimeout(() => URL.revokeObjectURL(url), 0);
  };

  const chooseImport = async (file: File) => {
    setImportError(null);
    setImportDone(null);
    try {
      const text = await file.text();
      const existing = [
        ...content.lexemes.map((lexeme) => lexeme.lemma),
        ...Object.values(records.customLexemes)
          .filter((record) => !record.archived)
          .map((record) => record.lemma),
      ];
      setImportPreview(previewVocabularyImport(file.name, text, existing));
    } catch {
      setImportPreview(null);
      setImportError(t("vocab-import-error"));
    }
  };

  const confirmImport = async () => {
    if (!importPreview) {
      return;
    }
    setBusy(true);
    setImportError(null);
    let next = stateJson;
    let imported = 0;
    try {
      for (const row of importPreview.valid) {
        if (!row.candidate) {
          continue;
        }
        next = await recordsWriter.saveCustomWord(
          next,
          candidateToInput(row.candidate),
        );
        imported += 1;
      }
      onStateChange(next);
      setImportDone(imported);
      setImportPreview(null);
    } catch {
      onStateChange(next);
      setImportError(t("vocab-import-error"));
    } finally {
      setBusy(false);
      if (fileInput.current) {
        fileInput.current.value = "";
      }
    }
  };

  if (set) {
    return (
      <WordSet
        key={set.id}
        start={set.exercises}
        words={studyWords}
        onEvidence={async (word, facts) => {
          let next = stateJson;
          for (const fact of facts) {
            next = await recordsWriter.reviewLexeme(
              next,
              word,
              fact.correct,
              fact.direction,
            );
          }
          onStateChange(next);
        }}
        onMore={nextSet.length > 0 ? startSet : null}
        onExit={() => setSet(null)}
      />
    );
  }

  return (
    <section className="screen vocab-screen" aria-labelledby="vocab-title">
      <header className="screen-head">
        <div>
          <p className="eyebrow">{t("vocab-eyebrow")}</p>
          <h1 id="vocab-title">{t("vocab-title")}</h1>
          <p className="screen-note">{t("vocab-note", { count: words.length })}</p>
        </div>
        <div className="vocab-head-actions">
          <Button
            type="button"
            variant="secondary"
            aria-haspopup="dialog"
            onClick={() => setIoOpen(true)}
          >
            {t("vocab-io-open")}
          </Button>
          <Button
            type="button"
            variant="primary"
            disabled={nextSet.length === 0}
            onClick={startSet}
          >
            {t("words-start")}
          </Button>
        </div>
      </header>
      <div className="words-plan">
        <p>
          {nextSet.length === 0
            ? t("words-plan-empty")
            : t("words-plan", {
                due: Math.min(dueNow, nextSet.length),
                fresh: nextSet.filter((item) => item.kind === "meet").length,
              })}
        </p>
        <label className="field">
          <span>{t("words-level")}</span>
          <select
            className="answer-input"
            value={level}
            onChange={(event) => {
              const chosen = event.currentTarget.value as WordLevel;
              setLevel(chosen);
              saveWordLevel(chosen);
            }}
          >
            {WORD_LEVELS.filter(
              (item) => item === level || freshAt(item) > 0,
            ).map((item) => (
              <option key={item} value={item}>
                {t("words-level-option", { level: item, count: freshAt(item) })}
              </option>
            ))}
          </select>
        </label>
      </div>
      <Modal
        open={ioOpen}
        sheet
        title={t("vocab-io-open")}
        onClose={closeIo}
        className="vocab-io-sheet"
      >
        <div className="vocab-io" aria-label={t("vocab-io-label")}>
          <div className="vocab-io-row">
            <div className="vocab-io-field">
              <span className="vocab-io-label">{t("vocab-export-format")}</span>
              <select
                className="answer-input vocab-format"
                aria-label={t("vocab-export-format")}
                value={exportFormat}
                onChange={(event) =>
                  setExportFormat(event.currentTarget.value as VocabularyFormat)
                }
              >
                <option value="tsv">TSV</option>
                <option value="csv">CSV</option>
                <option value="json">JSON</option>
              </select>
            </div>
            <div className="vocab-io-scope">
              <label className="vocab-check">
                <input
                  type="checkbox"
                  checked={includeCourse}
                  onChange={(event) => setIncludeCourse(event.currentTarget.checked)}
                />
                {t("vocab-export-course")}
              </label>
              <label className="vocab-check">
                <input
                  type="checkbox"
                  checked={includePersonal}
                  onChange={(event) => setIncludePersonal(event.currentTarget.checked)}
                />
                {t("vocab-export-personal")}
              </label>
            </div>
            <div className="vocab-io-actions">
              <Button
                type="button"
                variant="secondary"
                disabled={!includeCourse && !includePersonal}
                onClick={downloadExport}
              >
                {t("vocab-export-action")}
              </Button>
              <input
                ref={fileInput}
                type="file"
                accept=".tsv,.csv,.json,.txt,text/tab-separated-values,text/csv,application/json"
                className="vocab-file-input"
                onChange={(event) => {
                  const file = event.currentTarget.files?.[0];
                  if (file) {
                    void chooseImport(file);
                  }
                }}
              />
              <Button
                type="button"
                variant="secondary"
                onClick={() => fileInput.current?.click()}
              >
                {t("vocab-import")}
              </Button>
            </div>
          </div>
          <p className="vocab-io-help">{t("vocab-import-hint")}</p>
        </div>
        {importDone !== null ? (
          <p className="inline-alert" role="status">
            {t("vocab-import-done", { count: importDone })}
          </p>
        ) : null}
        {importError ? (
          <p className="inline-alert danger" role="alert">
            {importError}
          </p>
        ) : null}
        {importPreview ? (
          <Card tone="plain" className="vocab-import-preview">
            <div className="vocab-form-head">
              <div className="vocab-form-heading">
                <p className="eyebrow">{t("vocab-import-preview-eyebrow")}</p>
                <h2>{t("vocab-import-preview-title")}</h2>
                <p className="bento-note">
                  {t("vocab-import-summary", {
                    valid: importPreview.valid.length,
                    duplicates: importPreview.duplicates,
                    invalid: importPreview.invalid,
                    tooLarge: importPreview.tooLarge,
                  })}
                </p>
              </div>
              <div className="vocab-import-actions">
                <Button
                  type="button"
                  variant="ghost"
                  size="sm"
                  onClick={() => setImportPreview(null)}
                >
                  {t("vocab-import-cancel")}
                </Button>
                <Button
                  type="button"
                  variant="primary"
                  disabled={busy || importPreview.valid.length === 0}
                  onClick={() => void confirmImport()}
                >
                  {t("vocab-import-confirm", { count: importPreview.valid.length })}
                </Button>
              </div>
            </div>
            {importPreview.warnings.length > 0 ? (
              <ul className="vocab-import-warnings">
                {importPreview.warnings.map((warning) => (
                  <li key={warning}>{warning}</li>
                ))}
              </ul>
            ) : null}
            <ul className="vocab-import-rows">
              {importPreview.rows.slice(0, 12).map((row) => (
                <li
                  key={`${row.line}-${row.candidate?.lemma ?? ""}`}
                  className={`vocab-import-row status-${row.status}`}
                >
                  <span>{t("vocab-import-line", { line: row.line })}</span>
                  <strong>{row.candidate?.lemma ?? "—"}</strong>
                  <span>{t(`vocab-import-status-${row.status}`)}</span>
                  {row.message ? <small>{row.message}</small> : null}
                </li>
              ))}
            </ul>
            {importPreview.rows.length > 12 ? (
              <p className="bento-note">
                {t("vocab-import-more", { count: importPreview.rows.length - 12 })}
              </p>
            ) : null}
          </Card>
        ) : null}
      </Modal>
      <div className="vocab-tools">
        <label className="field vocab-search">
          <span>{t("vocab-search-label")}</span>
          <input
            className="answer-input"
            type="search"
            value={query}
            placeholder={t("vocab-search-placeholder")}
            onChange={(event) => setQuery(event.currentTarget.value)}
          />
        </label>
        <div className="vocab-filters" role="group" aria-label={t("vocab-filter-label")}>
          {(["all", "new", "learning", "in_memory", "due"] as const).map((id) => (
            <button
              key={id}
              type="button"
              className={`vocab-filter${status === id ? " active" : ""}`}
              aria-pressed={status === id}
              onClick={() => setStatus(id)}
            >
              {id === "all" ? t("vocab-filter-all") : t(STATUS_KEYS[id])}
            </button>
          ))}
        </div>
      </div>
      {error ? <p className="inline-alert danger">{error}</p> : null}
      <div className="vocab-list">
        {filtered.length === 0 ? (
          <Card tone="plain" className="empty-card">
            <p>{t("vocab-empty")}</p>
          </Card>
        ) : (
          filtered.map((word) => {
            const wordStatus = statusOf(word.card, now);
            // The gloss in the UI language; English has none, so the English
            // definition stands in and is not repeated when the card opens.
            const wordGloss = gloss(word, locale);
            const summary = wordGloss || word.definition;
            const expanded = openWord === word.id;
            const detailsId = `vocab-details-${word.id}`;
            return (
              <article
                className="vocab-card"
                key={word.id}
                data-expanded={expanded ? "true" : "false"}
              >
                <h2 className="vocab-card-heading">
                  <button
                    type="button"
                    className="vocab-card-toggle"
                    aria-expanded={expanded}
                    aria-controls={detailsId}
                    onClick={() => setOpenWord(expanded ? null : word.id)}
                  >
                    <span className="vocab-card-word">
                      <span className="vocab-lemma">{word.lemma}</span>
                      {word.ipa ? <span className="vocab-ipa">/{word.ipa}/</span> : null}
                    </span>
                    {summary ? <span className="vocab-summary">{summary}</span> : null}
                    <StatusMeta
                      tone={
                        wordStatus === "in_memory"
                          ? "success"
                          : wordStatus === "due"
                            ? "danger"
                            : wordStatus === "learning"
                              ? "accent"
                              : "neutral"
                      }
                    >
                      {t(STATUS_KEYS[wordStatus])}
                    </StatusMeta>
                    <StudioIcon
                      name="chevron-down"
                      size={16}
                      className="vocab-card-chevron"
                    />
                  </button>
                </h2>
                <div id={detailsId} className="vocab-card-details" hidden={!expanded}>
                  {word.audioKey || word.pos || word.level ? (
                    <div className="vocab-meta-row">
                      <SpeakButton audioKey={word.audioKey} word={word.lemma} />
                      <p className="vocab-meta">
                        {[word.pos, word.level].filter(Boolean).join(" · ")}
                      </p>
                    </div>
                  ) : null}
                  {wordGloss ? <p className="vocab-definition">{word.definition}</p> : null}
                  {cardExamples(word.examples, word.card?.review_count ?? 0).map(
                    (text) => (
                      <WordSentence key={text} text={text} forms={word.forms} />
                    ),
                  )}
                  {word.collocations.length > 0 ? (
                    <p className="vocab-collocations">
                      {word.collocations.slice(0, 4).join(" · ")}
                    </p>
                  ) : null}
                  <div className="vocab-card-actions">
                    <Button
                      type="button"
                      variant="ghost"
                      size="sm"
                      onClick={() => setNoteTarget(word)}
                    >
                      {t("graph-note-action")}
                    </Button>
                  </div>
                  {word.custom ? (
                    <div className="vocab-card-actions">
                      <Button
                        type="button"
                        variant="ghost"
                        size="sm"
                        onClick={() => {
                          setForm({
                            id: word.custom?.custom_id,
                            lemma: word.custom?.lemma ?? "",
                            definition: word.custom?.definition_en ?? "",
                            glossUz: word.custom?.gloss_uz ?? "",
                            glossRu: word.custom?.gloss_ru ?? "",
                            examples: (word.custom?.examples ?? []).join("\n"),
                            collocations: (word.custom?.collocations ?? []).join(", "),
                          });
                          setFormOpen(true);
                        }}
                      >
                        {t("vocab-edit-word")}
                      </Button>
                      <Button
                        type="button"
                        variant="ghost"
                        size="sm"
                        disabled={busy}
                        onClick={() => {
                          setBusy(true);
                          void recordsWriter
                            .archiveCustomWord(stateJson, word.custom?.custom_id ?? "")
                            .then(onStateChange)
                            .catch(() => setError(t("vocab-error-save")))
                            .finally(() => setBusy(false));
                        }}
                      >
                        {t("vocab-archive-word")}
                      </Button>
                    </div>
                  ) : null}
                </div>
              </article>
            );
          })
        )}
      </div>
      <Card tone="plain" className="vocab-form-card">
        <div className="vocab-form-head">
          <div className="vocab-form-heading">
            <p className="eyebrow">{t("vocab-form-eyebrow")}</p>
            <h2>{formOpen ? t("vocab-form-edit-title") : t("vocab-form-title")}</h2>
            <p className="bento-note">{t("vocab-form-note")}</p>
          </div>
          <Button
            type="button"
            variant={formOpen ? "secondary" : "primary"}
            onClick={() => {
              setFormOpen((open) => !open);
              if (formOpen) {
                setForm(EMPTY_FORM);
              }
            }}
          >
            {formOpen ? t("vocab-form-close") : t("vocab-form-open")}
          </Button>
        </div>
        {formOpen ? (
          <form
            className="vocab-form"
            onSubmit={(event) => {
              event.preventDefault();
              void saveCustom();
            }}
          >
            <label className="field">
              <span>{t("vocab-form-lemma")}</span>
              <input
                className="answer-input"
                value={form.lemma}
                required
                onChange={(event) =>
                  setForm({ ...form, lemma: event.currentTarget.value })
                }
              />
            </label>
            <label className="field">
              <span>{t("vocab-form-definition")}</span>
              <textarea
                className="answer-input"
                rows={2}
                value={form.definition}
                required
                onChange={(event) =>
                  setForm({ ...form, definition: event.currentTarget.value })
                }
              />
            </label>
            <div className="vocab-form-row">
              <label className="field">
                <span>{t("vocab-form-gloss-uz")}</span>
                <input
                  className="answer-input"
                  value={form.glossUz}
                  onChange={(event) =>
                    setForm({ ...form, glossUz: event.currentTarget.value })
                  }
                />
              </label>
              <label className="field">
                <span>{t("vocab-form-gloss-ru")}</span>
                <input
                  className="answer-input"
                  value={form.glossRu}
                  onChange={(event) =>
                    setForm({ ...form, glossRu: event.currentTarget.value })
                  }
                />
              </label>
            </div>
            <label className="field">
              <span>{t("vocab-form-examples")}</span>
              <textarea
                className="answer-input"
                rows={2}
                value={form.examples}
                onChange={(event) =>
                  setForm({ ...form, examples: event.currentTarget.value })
                }
              />
            </label>
            <label className="field">
              <span>{t("vocab-form-collocations")}</span>
              <input
                className="answer-input"
                value={form.collocations}
                onChange={(event) =>
                  setForm({ ...form, collocations: event.currentTarget.value })
                }
              />
            </label>
            {content.senseForForm(form.lemma) ? (
              <p className="bento-note">{t("vocab-form-bank-match")}</p>
            ) : null}
            <Button type="submit" variant="primary" disabled={busy}>
              {form.id ? t("vocab-form-save-edit") : t("vocab-form-save")}
            </Button>
          </form>
        ) : null}
      </Card>
      {noteTarget ? (
        <NotesPanel
          records={records}
          anchor={{ kind: "lexeme", id: noteTarget.id }}
          recordsWriter={recordsWriter}
          stateJson={stateJson}
          onStateChange={onStateChange}
          title={t("notes-panel-title")}
          onOpenWorkspace={onOpenNotes}
          onClose={() => setNoteTarget(null)}
        />
      ) : null}
      <IellaTip section="vocabulary" />
    </section>
  );
}
