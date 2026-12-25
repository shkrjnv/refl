import { useCallback, useEffect, useState } from "react";

import { Button, Card, StatusMeta } from "../components/ui";
import type { Locale } from "../i18n";
import { useTranslation } from "../i18n";
import type { LoadedBook } from "../prototype/books";
import { localizedText } from "../prototype/content";
import { loadIssue, loadIssues, type MagazineIssue } from "./magazine";

export interface MagazineShelfProps {
  locale: Locale;
  onOpen: (book: LoadedBook) => void;
}

/** The list of issues; a text is loaded when its issue is opened. */
export function MagazineShelf({ locale, onOpen }: MagazineShelfProps) {
  const { t } = useTranslation();
  const [issues, setIssues] = useState<MagazineIssue[] | null>(null);
  const [failed, setFailed] = useState(false);
  const [opening, setOpening] = useState<string | null>(null);
  const [openError, setOpenError] = useState<string | null>(null);

  const refresh = useCallback(async () => {
    setFailed(false);
    try {
      setIssues(await loadIssues());
    } catch {
      setFailed(true);
    }
  }, []);

  useEffect(() => {
    void refresh();
  }, [refresh]);

  const open = async (issue: MagazineIssue) => {
    setOpening(issue.id);
    setOpenError(null);
    try {
      onOpen(await loadIssue(issue));
    } catch {
      setOpenError(issue.id);
    } finally {
      setOpening(null);
    }
  };

  if (failed || issues?.length === 0) {
    return (
      <Card tone="plain" className="empty-card">
        <p>{t(failed ? "magazine-unavailable" : "magazine-empty")}</p>
        {failed ? (
          <Button type="button" variant="secondary" onClick={() => void refresh()}>
            {t("magazine-retry")}
          </Button>
        ) : null}
      </Card>
    );
  }

  return (
    <>
      <p className="bento-note">{t("magazine-note")}</p>
      <div className="reference-list" aria-busy={issues === null}>
        {(issues ?? []).map((issue) => (
          <article className="reference-card" key={issue.id}>
            <header>
              <h2>{localizedText(issue.title, locale)}</h2>
              <StatusMeta tone="neutral">{issue.level}</StatusMeta>
            </header>
            <ul>
              {issue.articles.map((article) => (
                <li key={article.title}>
                  <span lang="en">{article.title}</span>
                  <span className="book-source">
                    {" "}
                    {t("magazine-article", {
                      section: localizedText(article.section, locale),
                      source: article.source,
                      minutes: Math.max(1, Math.round(article.words / 150)),
                    })}
                  </span>
                </li>
              ))}
            </ul>
            {openError === issue.id ? (
              <p className="inline-alert danger" role="alert">
                {t("magazine-unavailable")}
              </p>
            ) : null}
            <div className="reference-actions">
              <Button
                type="button"
                variant="primary"
                disabled={opening !== null}
                onClick={() => void open(issue)}
              >
                {t("magazine-open")}
              </Button>
            </div>
          </article>
        ))}
      </div>
    </>
  );
}
