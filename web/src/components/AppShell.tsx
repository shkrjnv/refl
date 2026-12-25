import type { ReactNode } from "react";

import type { Locale } from "../i18n";
import { useTranslation } from "../i18n";
import type { NavigationPosition } from "../prototype/layout";
import type { ThemeName } from "../theme/tokens";
import { CompanionSprite } from "./CompanionSprite";
import { companionById, type CompanionId } from "../companions/registry";
import { LanguageMenu } from "./LanguageMenu";
import { BrandLogo, StudioIcon, type StudioIconName } from "./StudioIcons";
import { ThemeMenu } from "./ThemeMenu";

export type AppRoute =
  | "today"
  | "vocabulary"
  | "resources"
  | "library"
  | "graph"
  | "lesson"
  | "stats"
  | "profile"
  | "notes";

export interface AppShellProps {
  active: AppRoute;
  onNavigate: (route: AppRoute) => void;
  children: ReactNode;
  learnerLabel: string;
  locale: Locale;
  locales: readonly Locale[];
  onLocaleChange: (locale: Locale) => void;
  theme: ThemeName;
  onThemeChange: (theme: ThemeName) => void;
  navigationPosition: NavigationPosition;
  onIellaActivate?: () => void;
  companion: CompanionId;
  /** The screen runs an exercise: no navigation around it. */
  focused?: boolean;
}

/** Screens opened from Resources; the navigation marks Resources meanwhile. */
const RESOURCE_ROUTES: ReadonlySet<AppRoute> = new Set([
  "resources",
  "library",
  "notes",
  "graph",
]);

/** The navigation section a route belongs to (docs/16, "Навигация ученика"). */
export function navigationSection(route: AppRoute): AppRoute {
  if (RESOURCE_ROUTES.has(route)) {
    return "resources";
  }
  // A session is started from Today and is not a section of its own.
  return route === "lesson" ? "today" : route;
}

interface NavItem {
  route: AppRoute;
  label: string;
  glyph: StudioIconName;
}

export function AppShell({
  active,
  onNavigate,
  children,
  learnerLabel,
  locale,
  locales,
  onLocaleChange,
  theme,
  onThemeChange,
  navigationPosition,
  onIellaActivate,
  companion,
  focused = false,
}: AppShellProps) {
  const companionEntry = companionById(companion);
  const { t } = useTranslation();
  // A learner without a display name still gets a neutral identity card.
  const learnerName = learnerLabel.trim() || t("profile-learner");
  const section = navigationSection(active);
  // The same five sections, in the same order, on the sidebar and the dock.
  const items: NavItem[] = [
    { route: "today", label: t("nav-today"), glyph: "today" },
    { route: "vocabulary", label: t("nav-vocabulary"), glyph: "vocabulary" },
    { route: "resources", label: t("nav-resources"), glyph: "library" },
    { route: "stats", label: t("nav-stats"), glyph: "progress" },
    { route: "profile", label: t("nav-profile"), glyph: "profile" },
  ];

  const navButtons = (className: string) =>
    items.map((item) => (
      <button
        key={item.route}
        type="button"
        className={`${className}${section === item.route ? " active" : ""}`}
        aria-current={section === item.route ? "page" : undefined}
        onClick={() => onNavigate(item.route)}
      >
        <StudioIcon name={item.glyph} />
        <span>{item.label}</span>
      </button>
    ));

  return (
    <div
      className="studio-shell"
      data-nav-position={navigationPosition}
      data-focus={focused || active === "lesson" ? "" : undefined}
    >
      <aside className="studio-sidebar" aria-label={t("nav-label")}>
        <div className="brand-lockup">
          <BrandLogo size={52} />
          <span className="brand-name">{t("app-name")}</span>
        </div>
        <nav className="side-nav" aria-label={t("nav-label")}>
          {navButtons("nav-item")}
        </nav>
        <div className="sidebar-spacer" />
        <div className="iella-card">
          <CompanionSprite
            companion={companion}
            size={36}
            className="iella-card-sprite"
          />
          <span className="iella-card-copy">
            <span className="iella-card-kicker">{t(companionEntry.kickerKey)}</span>
            <strong>{t(companionEntry.nameKey)}</strong>
          </span>
          {onIellaActivate ? (
            <button
              type="button"
              className="iella-card-action"
              aria-label={t("intro-replay")}
              onClick={onIellaActivate}
            >
              <StudioIcon name="spark" size={16} />
            </button>
          ) : null}
        </div>
        <div className="learner-dock">
          <button
            type="button"
            className={`learner-profile-button${section === "profile" ? " active" : ""}`}
            onClick={() => onNavigate("profile")}
          >
            <span className="learner-avatar">{learnerName.slice(0, 1)}</span>
            <span className="learner-copy">
              <strong>{learnerName}</strong>
              <span>
                {t("nav-profile")} · {t("profile-local-learner")}
              </span>
            </span>
          </button>
        </div>
      </aside>

      <div className="studio-main">
        <header className="studio-topbar">
          <div className="mobile-brand">
            <BrandLogo size={32} />
            <span className="brand-name">{t("app-name")}</span>
          </div>
          <div className="topbar-actions">
            <LanguageMenu
              locale={locale}
              locales={locales}
              onLocaleChange={onLocaleChange}
            />
            <ThemeMenu theme={theme} onThemeChange={onThemeChange} />
          </div>
        </header>
        <main className="studio-content">{children}</main>
      </div>

      <div className="mobile-dock">
        <nav className="mobile-nav" aria-label={t("nav-label")}>
          {navButtons("mobile-nav-item")}
        </nav>
      </div>
    </div>
  );
}
