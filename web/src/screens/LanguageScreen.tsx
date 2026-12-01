import { IellaSprite } from "../components/IellaSprite";
import { entrance, IntroIsland, IntroSky } from "../components/introArt";
import { BrandLogo } from "../components/StudioIcons";
import { Button } from "../components/ui";
import { useTranslation, type Locale } from "../i18n";

export interface LanguageScreenProps {
  locales: readonly Locale[];
  onChoose: (locale: Locale) => void;
}

/** Order on the screen: the learner's likely languages first. */
const ORDER: readonly Locale[] = ["uz", "ru", "en"];

/** The first screen on a device without a stored UI language. */
export function LanguageScreen({ locales, onChoose }: LanguageScreenProps) {
  const { t } = useTranslation();
  const choices = ORDER.filter((locale) => locales.includes(locale));
  return (
    <div className="intro-root language-gate">
      <div className="language-gate-column intro-mv" style={entrance("fade", 320)}>
        <div className="language-gate-brand">
          <BrandLogo size={30} />
          <span className="brand-name">{t("app-name")}</span>
        </div>
        <div className="intro-card language-gate-scene">
          <IntroSky variant="short" />
          <div className="language-gate-island intro-lp">
            <IellaSprite size={64} className="language-gate-iella" />
            <IntroIsland width={200} />
          </div>
        </div>
        <div className="language-gate-heading">
          <h1>{t("language-gate-title")}</h1>
          <p>{t("language-gate-subtitle")}</p>
        </div>
        <div className="language-gate-options">
          {choices.map((locale) => (
            <Button
              key={locale}
              type="button"
              variant="secondary"
              size="lg"
              block
              lang={locale}
              onClick={() => onChoose(locale)}
            >
              <span>{t(`language-gate-${locale}`)}</span>
              <span className="intro-choice-code" aria-hidden="true">
                {locale.toUpperCase()}
              </span>
            </Button>
          ))}
        </div>
        <p className="language-gate-note">{t("language-gate-note")}</p>
      </div>
    </div>
  );
}
