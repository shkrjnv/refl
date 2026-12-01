import {
  AnimatePresence,
  domAnimation,
  LazyMotion,
  m,
  useReducedMotion,
  type Variants,
} from "motion/react";
import {
  useEffect,
  useRef,
  useState,
  type CSSProperties,
  type PointerEvent as ReactPointerEvent,
} from "react";

import { useTranslation } from "../i18n";
import { completeTour, recordTourStep } from "../prototype/onboarding";
import {
  entrance,
  IellaCanvas,
  IellaFrameLayer,
  IntroIsland,
  IntroSky,
  SceneFrame,
} from "./introArt";
import { Button } from "./ui";

// The four first-run pages; design/intro/SPEC.md has every timing used here.

export interface IntroPagesProps {
  onDone: () => void;
  /** Overrides prefers-reduced-motion, for tests and a future in-app setting. */
  reducedMotion?: boolean;
}

const PAGE_COUNT = 4;
const SWIPE_DISTANCE = 48;
/** The old page leaves in 150 ms; a second tap meanwhile is ignored. */
export const EXIT_MS = 150;
const EASE_OUT = [0.23, 1, 0.32, 1] as const;
const EASE_EXIT = [0.4, 0, 1, 1] as const;
const EASE_IN_OUT = "cubic-bezier(.77,0,.175,1)";
const OVERSHOOT = "cubic-bezier(.34,1.4,.64,1)";

const pageMotion: Variants = {
  enter: (direction: number) => ({ x: direction > 0 ? 32 : -32, opacity: 0 }),
  center: { x: 0, opacity: 1, transition: { duration: 0.32, ease: EASE_OUT } },
  exit: (direction: number) => ({
    x: direction > 0 ? -20 : 20,
    opacity: 0,
    transition: { duration: 0.15, ease: EASE_EXIT },
  }),
};

const pageFade: Variants = {
  enter: { opacity: 0 },
  center: { opacity: 1, transition: { duration: 0.15, ease: "linear" } },
  exit: { opacity: 0, transition: { duration: 0.15, ease: "linear" } },
};

export function IntroPages({ onDone, reducedMotion }: IntroPagesProps) {
  const { t } = useTranslation();
  const systemReduced = useReducedMotion();
  const reduced = reducedMotion ?? systemReduced ?? false;
  const [page, setPage] = useState(0);
  const [direction, setDirection] = useState(1);
  const [paused, setPaused] = useState(false);
  const leavingRef = useRef(false);
  const lockRef = useRef<number | null>(null);
  const swipeRef = useRef<{ x: number; y: number } | null>(null);
  const recordedRef = useRef(-1);
  const doneRef = useRef(false);

  useEffect(() => {
    if (recordedRef.current !== page) {
      recordedRef.current = page;
      recordTourStep(`page-${page + 1}`);
    }
  }, [page]);

  useEffect(() => {
    const update = () => setPaused(document.visibilityState === "hidden");
    update();
    document.addEventListener("visibilitychange", update);
    return () => document.removeEventListener("visibilitychange", update);
  }, []);

  useEffect(
    () => () => {
      if (lockRef.current !== null) {
        window.clearTimeout(lockRef.current);
      }
    },
    [],
  );

  const finish = (step: string) => {
    if (doneRef.current) {
      return;
    }
    doneRef.current = true;
    recordTourStep(step);
    completeTour();
    onDone();
  };

  const go = (next: number) => {
    if (leavingRef.current || doneRef.current || next < 0 || next === page) {
      return;
    }
    if (next >= PAGE_COUNT) {
      finish("finish");
      return;
    }
    leavingRef.current = true;
    lockRef.current = window.setTimeout(() => {
      leavingRef.current = false;
      lockRef.current = null;
    }, EXIT_MS);
    setDirection(next > page ? 1 : -1);
    setPage(next);
  };

  const onPointerDown = (event: ReactPointerEvent<HTMLDivElement>) => {
    swipeRef.current = { x: event.clientX, y: event.clientY };
  };

  const onPointerUp = (event: ReactPointerEvent<HTMLDivElement>) => {
    const start = swipeRef.current;
    swipeRef.current = null;
    if (!start) {
      return;
    }
    const dx = event.clientX - start.x;
    const dy = event.clientY - start.y;
    if (Math.abs(dx) < SWIPE_DISTANCE || Math.abs(dx) < Math.abs(dy) * 1.5) {
      return;
    }
    go(dx < 0 ? page + 1 : page - 1);
  };

  const titleId = `intro-title-${page + 1}`;

  return (
    <div
      className="intro-root intro-pages"
      data-reduced={reduced ? "true" : undefined}
      data-paused={paused ? "true" : undefined}
    >
      <div className="intro-column">
        <div className="intro-top">
          <div
            className="intro-steps"
            role="img"
            aria-label={t("intro-step", { n: page + 1 })}
          >
            {Array.from({ length: PAGE_COUNT }, (_, index) => (
              <span key={index} className="intro-step-dot" style={{ left: index * 18 }} />
            ))}
            <span
              className="intro-step-pill"
              style={{ transform: `translateX(${page * 18 - 6}px)` }}
            />
          </div>
          <button
            type="button"
            className="intro-skip"
            onClick={() => finish(`skip-${page + 1}`)}
          >
            {t("intro-skip")}
          </button>
        </div>

        <div
          className="intro-stage"
          onPointerDown={onPointerDown}
          onPointerUp={onPointerUp}
          onPointerCancel={() => {
            swipeRef.current = null;
          }}
        >
          <LazyMotion features={domAnimation} strict>
            <AnimatePresence mode="wait" custom={direction} initial={false}>
              <m.section
                key={page}
                className="intro-page"
                data-page={page + 1}
                aria-labelledby={titleId}
                custom={direction}
                variants={reduced ? pageFade : pageMotion}
                initial="enter"
                animate="center"
                exit="exit"
              >
                <div className="intro-card intro-illustration">
                  {page === 0 ? <PageIella /> : null}
                  {page === 1 ? <PageSession /> : null}
                  {page === 2 ? <PageMemory /> : null}
                  {page === 3 ? <PageMistake /> : null}
                </div>
                <div className="intro-copy">
                  <h1 id={titleId}>{t(`intro-p${page + 1}-title`)}</h1>
                  <p>{t(`intro-p${page + 1}-body`)}</p>
                </div>
              </m.section>
            </AnimatePresence>
          </LazyMotion>
        </div>

        <div className="intro-actions">
          <Button
            type="button"
            variant="secondary"
            size="lg"
            disabled={page === 0}
            onClick={() => go(page - 1)}
          >
            {t("intro-back")}
          </Button>
          <Button
            type="button"
            variant="primary"
            size="lg"
            className="intro-next"
            onClick={() => go(page + 1)}
          >
            {page === PAGE_COUNT - 1 ? t("intro-start") : t("intro-next")}
          </Button>
        </div>
      </div>
    </div>
  );
}

/** Page 1: Iella flies in along a curve and lands on the island. */
function PageIella() {
  return (
    <>
      <IntroSky variant="tall" />
      <SceneFrame>
        <IellaLanding />
      </SceneFrame>
    </>
  );
}

function IellaLanding() {
  const { t } = useTranslation();
  return (
    <>
      <div className="intro-p1-island">
        <div
          className="intro-lp"
          style={{
            animation:
              "intro-dip 420ms 1250ms cubic-bezier(.23,1,.32,1) both, intro-bob 5s 1700ms ease-in-out infinite",
          }}
        >
          <div
            className="intro-mv intro-p1-shadow"
            style={entrance("shadow", 1300, 0, EASE_IN_OUT)}
          />
          <IntroIsland />
        </div>
      </div>
      <div
        className="intro-fl intro-p1-flight"
        style={{ animation: "intro-fly 1300ms cubic-bezier(.33,0,.2,1) both" }}
      >
        <div
          className="intro-fx intro-p1-land"
          style={{ animation: "intro-land 260ms 1300ms cubic-bezier(.23,1,.32,1) both" }}
        >
          <IellaCanvas width={96}>
            <IellaFrameLayer
              frame="up"
              className="intro-fr intro-frame-off"
              style={{ animation: "intro-fa 200ms linear 4" }}
            />
            <IellaFrameLayer
              frame="down"
              className="intro-fr intro-frame-off"
              style={{ animation: "intro-fb 200ms linear 4" }}
            />
            <IellaFrameLayer
              frame="glide"
              className="intro-fr intro-frame-off"
              style={{ animation: "intro-show 500ms 800ms linear" }}
            />
            <g
              className="intro-lp"
              style={{ animation: "intro-breathe 2600ms 1700ms ease-in-out infinite" }}
            >
              <IellaFrameLayer
                frame="perch"
                className="intro-fr"
                style={{ animation: "intro-hide 1300ms linear" }}
              />
              <IellaFrameLayer
                frame="blink"
                className="intro-lp intro-frame-off"
                style={{ animation: "intro-blink 4200ms 2600ms infinite" }}
              />
            </g>
          </IellaCanvas>
        </div>
      </div>
      <div
        className="intro-mv intro-bubble"
        style={entrance("pop", 240, 1550)}
      >
        {t("intro-bubble")}
      </div>
    </>
  );
}

const ROUTE = "M44 270 C100 270 96 196 150 188 S226 160 232 118 S274 64 300 62";

/** Page 2: Iella follows the route of one session; stops pop as she passes. */
function PageSession() {
  return (
    <>
      <IntroSky variant="tall" />
      <SceneFrame>
        <SessionRoute />
      </SceneFrame>
    </>
  );
}

function SessionRoute() {
  const { t } = useTranslation();
  const stops = [
    { x: 44, y: 270, label: "1", fill: "var(--intro-stop-1)", delay: 200 },
    { x: 150, y: 188, label: "2", fill: "var(--intro-stop-2)", delay: 1000 },
    { x: 232, y: 118, label: "3", fill: "var(--intro-stop-3)", delay: 1400 },
  ];
  const labels = [
    { x: 70, y: 276, key: "intro-stage-rule", delay: 300 },
    { x: 176, y: 194, key: "intro-stage-practice", delay: 1100 },
    { x: 152, y: 110, key: "intro-stage-review", delay: 1500 },
  ];
  return (
    <>
      <svg className="intro-scene" width="348" height="338" viewBox="0 0 348 338" aria-hidden="true">
        <path
          d={ROUTE}
          fill="none"
          stroke="var(--border-strong)"
          strokeWidth="3"
          strokeDasharray="2 9"
          strokeLinecap="round"
        />
        <path
          className="intro-mv"
          d={ROUTE}
          fill="none"
          stroke="var(--intro-primary)"
          strokeWidth="3.5"
          strokeLinecap="round"
          style={entrance("draw", 1800, 200, EASE_IN_OUT, {
            "--len": 420,
            strokeDasharray: 420,
          } as CSSProperties)}
        />
        {stops.map((stop) => (
          <g
            key={stop.label}
            className="intro-mv intro-px"
            style={entrance("pop", 220, stop.delay, OVERSHOOT, { transformOrigin: "center" })}
          >
            <circle cx={stop.x} cy={stop.y} r="19" fill={stop.fill} />
            <text
              x={stop.x}
              y={stop.y + 6}
              textAnchor="middle"
              fontSize="16"
              fontWeight="700"
              fill="var(--intro-stop-text)"
            >
              {stop.label}
            </text>
          </g>
        ))}
        <g
          className="intro-mv intro-px"
          style={entrance("pop", 240, 1950, OVERSHOOT, { transformOrigin: "50% 100%" })}
        >
          <path d="M300 62 L300 24" stroke="var(--text)" strokeWidth="2.5" />
          <path d="M300 24 L324 31 L300 38 Z" fill="var(--intro-seal)" />
        </g>
        {labels.map((label) => (
          <text
            key={label.key}
            className="intro-mv"
            x={label.x}
            y={label.y}
            fontSize="15"
            fontWeight="600"
            fill="var(--text)"
            style={entrance("fade", 240, label.delay)}
          >
            {t(label.key)}
          </text>
        ))}
      </svg>
      <div
        className="intro-fl intro-p2-flight"
        style={{
          animation: `intro-fly 1800ms 200ms ${EASE_IN_OUT} both`,
        }}
      >
        <IellaCanvas width={64}>
          <IellaFrameLayer
            frame="up"
            className="intro-fr intro-frame-off"
            style={{ animation: "intro-fa 200ms 200ms linear 8" }}
          />
          <IellaFrameLayer
            frame="down"
            className="intro-fr intro-frame-off"
            style={{ animation: "intro-fb 200ms 200ms linear 8" }}
          />
          <IellaFrameLayer
            frame="perch"
            className="intro-fr"
            style={{ animation: "intro-hide 1800ms linear" }}
          />
        </IellaCanvas>
      </div>
      <div className="intro-mv intro-lengths" style={entrance("up", 280, 2100)}>
        {[10, 15, 25].map((minutes) => (
          <span key={minutes} className={minutes === 15 ? "is-picked" : undefined}>
            {t("intro-minutes", { minutes })}
          </span>
        ))}
      </div>
    </>
  );
}

const CURVES = [
  { d: "M36 64 C58 84 74 106 92 120", len: 100, dur: 650, delay: 250 },
  { d: "M92 64 C126 82 150 104 180 120", len: 120, dur: 700, delay: 1250 },
  { d: "M180 64 C232 78 276 94 318 106", len: 160, dur: 800, delay: 2300 },
];

/** Page 3: three forgetting curves, each flatter than the last. */
function PageMemory() {
  const { t } = useTranslation();
  return (
    <SceneFrame>
      <svg className="intro-scene" width="348" height="338" viewBox="0 0 348 338" aria-hidden="true">
        <path d="M34 54 L34 214 L320 214" fill="none" stroke="var(--border-strong)" strokeWidth="2" />
        <text x="42" y="50" fontSize="13" fontWeight="600" fill="var(--text-muted)">
          {t("intro-axis-memory")}
        </text>
        <text x="318" y="234" textAnchor="end" fontSize="13" fontWeight="600" fill="var(--text-muted)">
          {t("intro-axis-days")}
        </text>
        <path d="M34 120 L320 120" stroke="var(--intro-seal)" strokeWidth="1.5" strokeDasharray="4 6" />
        <text x="40" y="140" fontSize="12" fontWeight="600" fill="var(--intro-seal-text)">
          {t("intro-threshold")}
        </text>
        {CURVES.map((curve) => (
          <path
            key={curve.d}
            className="intro-mv"
            d={curve.d}
            fill="none"
            stroke="var(--intro-primary)"
            strokeWidth="3.5"
            strokeLinecap="round"
            style={entrance("draw", curve.dur, curve.delay, EASE_IN_OUT, {
              "--len": curve.len,
              strokeDasharray: curve.len,
            } as CSSProperties)}
          />
        ))}
        {[
          { x: 92, delay: 900 },
          { x: 180, delay: 1950 },
        ].map((mark) => (
          <g
            key={mark.x}
            className="intro-mv intro-px"
            style={entrance("pop", 220, mark.delay, OVERSHOOT, { transformOrigin: "50% 100%" })}
          >
            <path
              d={`M${mark.x} 120 L${mark.x} 64`}
              stroke="var(--intro-primary)"
              strokeWidth="1.5"
              strokeDasharray="3 4"
            />
            <circle cx={mark.x} cy="64" r="8" fill="var(--intro-stop-1)" />
            <path
              d={`M${mark.x - 4} 64 L${mark.x - 1} 67 L${mark.x + 4} 61`}
              fill="none"
              stroke="var(--intro-stop-text)"
              strokeWidth="2"
            />
          </g>
        ))}
      </svg>
      <div className="intro-mv intro-conclusion" style={entrance("up", 280, 3150)}>
        <strong>{t("intro-gap-1")}</strong>
        <span>{t("intro-gap-2")}</span>
      </div>
    </SceneFrame>
  );
}

/** Page 4: a typical L1 mistake, its fix and the topic it trains. */
function PageMistake() {
  const { t } = useTranslation();
  return (
    <div className="intro-p4">
      <div className="intro-p4-task">
        <div className="intro-p4-label">{t("intro-task-label")}</div>
        <div className="intro-p4-sentence" lang="en">
          <span>I have</span>
          <span className="intro-p4-wrong">
            cat
            <span className="intro-mv intro-p4-strike" style={entrance("grow", 220, 500)} />
          </span>
          <span className="intro-mv intro-p4-right" style={entrance("in-right", 280, 760)}>
            <b>a</b> cat
          </span>
        </div>
      </div>
      <div className="intro-mv intro-p4-note" style={entrance("up", 280, 1150)}>
        {t("intro-note")}
      </div>
      <div className="intro-mv intro-p4-topic" style={entrance("up", 280, 1550)}>
        <div className="intro-p4-topic-head">
          <span>{t("intro-kc-name")}</span>
          <span>{t("intro-kc-state")}</span>
        </div>
        <div className="intro-p4-track">
          <div className="intro-mv intro-p4-bar" style={entrance("grow", 700, 1700)} />
        </div>
      </div>
    </div>
  );
}
