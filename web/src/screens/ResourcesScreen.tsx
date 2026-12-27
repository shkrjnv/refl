import type { AppRoute } from "../components/AppShell";
import { StudioIcon, type StudioIconName } from "../components/StudioIcons";
import { useTranslation } from "../i18n";

export type ResourceRoute = "books" | "magazine" | "reference" | "notes" | "graph";

/** Below A2 the knowledge map is not offered; its route lands on Resources. */
export function guardedRoute<Route extends AppRoute | "summary">(
  route: Route,
  graphUnlocked: boolean,
): Route | "resources" {
  return route === "graph" && !graphUnlocked ? "resources" : route;
}

export interface ResourcesScreenProps {
  /** The knowledge map is listed from level A2 reached (prototype/progress.ts). */
  graphUnlocked: boolean;
  /** How much is inside, for the shelves that can be counted. */
  counts?: Partial<Record<ResourceRoute, number>>;
  onOpen: (route: ResourceRoute) => void;
}

interface ResourceCard {
  route: ResourceRoute;
  icon: StudioIconName;
  titleKey: string;
  noteKey: string;
}

const CARDS: readonly ResourceCard[] = [
  {
    route: "books",
    icon: "library",
    titleKey: "resources-books-title",
    noteKey: "resources-books-note",
  },
  {
    route: "magazine",
    icon: "globe",
    titleKey: "resources-magazine-title",
    noteKey: "resources-magazine-note",
  },
  {
    route: "reference",
    icon: "list",
    titleKey: "resources-reference-title",
    noteKey: "resources-reference-note",
  },
  {
    route: "notes",
    icon: "note",
    titleKey: "nav-notes",
    noteKey: "resources-notes-note",
  },
  {
    route: "graph",
    icon: "graph",
    titleKey: "resources-graph-title",
    noteKey: "resources-graph-note",
  },
];

/** One card per shelf; each opens its screen (docs/16, "Навигация ученика"). */
export function ResourcesScreen({ graphUnlocked, counts = {}, onOpen }: ResourcesScreenProps) {
  const { t } = useTranslation();
  const cards = CARDS.filter((card) => card.route !== "graph" || graphUnlocked);
  return (
    <section className="screen resources-screen" aria-labelledby="resources-title">
      <header className="screen-head">
        <h1 id="resources-title">{t("resources-title")}</h1>
      </header>
      <ul className="resources-list">
        {cards.map((card) => (
          <li key={card.route}>
            <button
              type="button"
              className="resources-card"
              data-resource={card.route}
              onClick={() => onOpen(card.route)}
            >
              <span className="resources-card-icon" aria-hidden="true">
                <StudioIcon name={card.icon} size={22} />
              </span>
              <span className="resources-card-copy">
                <strong>{t(card.titleKey)}</strong>
                <span>{t(card.noteKey)}</span>
              </span>
              {counts[card.route] ? (
                <span className="resources-card-count">{counts[card.route]}</span>
              ) : null}
              <StudioIcon name="arrow-right" size={18} />
            </button>
          </li>
        ))}
      </ul>
    </section>
  );
}

/** "Back to Resources" at the top of a screen opened from Resources. */
export function ResourcesBack({ onBack }: { onBack: () => void }) {
  const { t } = useTranslation();
  return (
    <button type="button" className="resources-back" onClick={onBack}>
      <StudioIcon name="arrow-left" size={16} />
      <span>{t("resources-back")}</span>
    </button>
  );
}
