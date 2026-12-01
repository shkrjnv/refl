import {
  useLayoutEffect,
  useRef,
  useState,
  type CSSProperties,
  type ReactNode,
} from "react";

import { IELLA_VIEWBOX, IellaFramePaths } from "./IellaSprite";
import type { IellaFrame } from "./iellaFrames";

// Shared art of the language screen and the intro, ported from
// design/intro/intro-prototype.dc.html. Colours come from the --intro-*
// variables in 35-intro.css, which mix existing theme tokens.
//
// Class roles (35-intro.css): intro-lp loops (ambient, off with reduced
// motion), intro-mv entrances (a fade with reduced motion), intro-fx motion
// that only decorates (off), intro-fl flights (off, so the element rests at
// the end of its path), intro-fr frame swaps (off, so the perched frame shows).

const EASE_OUT = "cubic-bezier(.23,1,.32,1)";

/** Entrance timing for an intro-mv element; reduced motion keeps the timing as a fade. */
export function entrance(
  name: string,
  duration: number,
  delay = 0,
  ease = EASE_OUT,
  extra: CSSProperties = {},
): CSSProperties {
  return {
    ...extra,
    "--mv": `intro-${name}`,
    "--mv-dur": `${duration}ms`,
    "--mv-delay": `${delay}ms`,
    "--mv-ease": ease,
  } as CSSProperties;
}

interface SkyLayout {
  height: number;
  far: [number, number];
  cloud: number;
  birds: number;
  wind: [string, string];
}

const SKY: Record<"short" | "tall", SkyLayout> = {
  short: {
    height: 200,
    far: [84, 60],
    cloud: 80,
    birds: 40,
    wind: [
      "M-10 110 C 60 94, 120 124, 200 104",
      "M150 72 C 210 60, 270 84, 360 66",
    ],
  },
  tall: {
    height: 340,
    far: [142, 102],
    cloud: 136,
    birds: 68,
    wind: [
      "M-10 187 C 60 159, 120 210, 200 176",
      "M150 122 C 210 102, 270 142, 360 112",
    ],
  },
};

/** Sun, far islands, clouds, birds and two gusts of wind. */
export function IntroSky({ variant }: { variant: "short" | "tall" }) {
  const sky = SKY[variant];
  const [farLeft, farRight] = sky.far;
  const birds = sky.birds;
  return (
    <svg
      className="intro-sky"
      width="100%"
      height={sky.height}
      viewBox={`0 0 348 ${sky.height}`}
      preserveAspectRatio="xMidYMid slice"
      aria-hidden="true"
    >
      <circle cx="292" cy="44" r="30" fill="var(--intro-sun-ring)" />
      <circle cx="292" cy="44" r="17" fill="var(--intro-sun-core)" />
      <g className="intro-lp" style={{ animation: "intro-bob2 7s ease-in-out infinite" }}>
        <path d={`M34 ${farLeft} q26 -7 52 0 l-8 9 q-18 10 -36 0 z`} fill="var(--intro-far-2)" />
        <path d={`M34 ${farLeft} q26 -7 52 0 q-26 5 -52 0z`} fill="var(--intro-far-1)" />
      </g>
      <g className="intro-lp" style={{ animation: "intro-bob2 9s -3s ease-in-out infinite" }}>
        <path d={`M236 ${farRight} q18 -5 36 0 l-6 7 q-12 7 -24 0 z`} fill="var(--intro-far-2)" />
        <path d={`M236 ${farRight} q18 -5 36 0 q-18 4 -36 0z`} fill="var(--intro-far-1)" />
      </g>
      <g className="intro-lp" style={{ animation: "intro-drift 14s ease-in-out infinite alternate" }}>
        <g transform="translate(40 34)">
          <rect x="0" y="10" width="78" height="14" rx="7" fill="var(--intro-cloud)" />
          <circle cx="24" cy="12" r="11" fill="var(--intro-cloud)" />
          <circle cx="46" cy="8" r="14" fill="var(--intro-cloud)" />
          <rect x="6" y="20" width="66" height="4" rx="2" fill="var(--intro-cloud-shade)" />
        </g>
      </g>
      <g
        className="intro-lp"
        style={{ animation: "intro-drift 11s -5s ease-in-out infinite alternate-reverse" }}
      >
        <g transform={`translate(206 ${sky.cloud})`}>
          <rect x="0" y="8" width="60" height="12" rx="6" fill="var(--intro-cloud)" />
          <circle cx="20" cy="9" r="9" fill="var(--intro-cloud)" />
          <circle cx="38" cy="7" r="10" fill="var(--intro-cloud)" />
          <rect x="5" y="16" width="50" height="4" rx="2" fill="var(--intro-cloud-shade)" />
        </g>
      </g>
      <g className="intro-lp" style={{ animation: "intro-cross 26s -8s linear infinite" }}>
        <g fill="none" stroke="var(--intro-birds)" strokeWidth="1.6" strokeLinecap="round">
          <path d={`M0 ${birds} l4 -3 l4 3`} />
          <path d={`M12 ${birds + 6} l3 -2 l3 2`} />
          <path d={`M-9 ${birds + 8} l3 -2 l3 2`} />
        </g>
      </g>
      <path
        className="intro-lp intro-gust"
        d={sky.wind[0]}
        fill="none"
        stroke="var(--intro-wind)"
        strokeWidth="2.5"
        strokeLinecap="round"
        style={{
          strokeDasharray: "60 420",
          animation: "intro-gust 3600ms 400ms cubic-bezier(.77,0,.175,1) infinite",
        }}
      />
      <path
        className="intro-lp intro-gust"
        d={sky.wind[1]}
        fill="none"
        stroke="var(--intro-wind)"
        strokeWidth="2"
        strokeLinecap="round"
        style={{
          strokeDasharray: "50 420",
          animation: "intro-gust 3600ms 2100ms cubic-bezier(.77,0,.175,1) infinite",
        }}
      />
    </svg>
  );
}

/** The floating island with grass, flowers, roots and the swaying mailbox. */
export function IntroIsland({ width = 250 }: { width?: number }) {
  return (
    <svg
      className="intro-island"
      width={width}
      height={Math.round((width * 92) / 250)}
      viewBox="0 0 250 92"
      overflow="visible"
      aria-hidden="true"
    >
      <path d="M8 22 Q125 4 242 22 L206 52 Q176 86 125 88 Q74 86 44 52 Z" fill="var(--intro-rock)" />
      <path d="M44 52 Q74 86 125 88 Q176 86 206 52 Q125 72 44 52 Z" fill="var(--intro-rock-dark)" />
      <g stroke="var(--intro-root)" strokeWidth="2" strokeLinecap="round" fill="none">
        <path d="M96 84 q-3 8 1 14" />
        <path d="M140 86 q4 7 0 12" />
        <path d="M170 72 q5 6 2 11" />
      </g>
      <g className="intro-lp" style={{ animation: "intro-bob2 4s -1s ease-in-out infinite" }}>
        <path d="M196 96 l10 -2 l-3 7 z" fill="var(--intro-rock-dark)" />
      </g>
      <path d="M8 22 Q125 4 242 22 Q125 40 8 22 Z" fill="var(--intro-grass)" />
      <path d="M8 22 Q125 40 242 22 Q125 34 8 22 Z" fill="var(--intro-grass-dark)" />
      <g fill="var(--intro-grass-dark)">
        <path d="M40 18 l3 -7 l3 7z" />
        <path d="M46 18 l2 -5 l2 5z" />
        <path d="M92 13 l3 -7 l3 7z" />
        <path d="M168 13 l3 -6 l3 6z" />
        <path d="M174 14 l2 -5 l2 5z" />
        <path d="M214 19 l3 -7 l3 7z" />
      </g>
      <g fill="var(--intro-flower)">
        <circle cx="60" cy="15" r="2.2" />
        <circle cx="150" cy="11" r="2.2" />
        <circle cx="200" cy="15" r="2.2" />
      </g>
      <g className="intro-lp intro-mailbox">
        <rect x="207" y="-6" width="3" height="20" fill="var(--intro-root)" />
        <rect x="199" y="-16" width="19" height="12" rx="5" fill="var(--intro-primary)" />
        <rect x="203" y="-12" width="8" height="2" rx="1" fill="var(--intro-primary-text)" />
        <rect x="216" y="-22" width="2" height="8" fill="var(--intro-root)" />
        <rect x="216" y="-22" width="7" height="5" fill="var(--intro-seal)" />
      </g>
    </svg>
  );
}

const SCENE_WIDTH = 348;
const SCENE_HEIGHT = 340;

/**
 * The prototype's 348 x 340 scene coordinates, scaled down as one piece when
 * the card is narrower (360 px phones) or shorter (under 700 px tall).
 */
export function SceneFrame({ children }: { children: ReactNode }) {
  const ref = useRef<HTMLDivElement | null>(null);
  const [scale, setScale] = useState(1);
  useLayoutEffect(() => {
    const card = ref.current?.parentElement;
    if (!card || typeof ResizeObserver === "undefined") {
      return;
    }
    const measure = () => {
      if (card.clientWidth > 0 && card.clientHeight > 0) {
        setScale(
          Math.min(1, card.clientWidth / SCENE_WIDTH, card.clientHeight / SCENE_HEIGHT),
        );
      }
    };
    measure();
    const observer = new ResizeObserver(measure);
    observer.observe(card);
    return () => observer.disconnect();
  }, []);
  return (
    <div
      ref={ref}
      className="intro-scene-frame"
      style={{ "--scene-scale": scale } as CSSProperties}
    >
      {children}
    </div>
  );
}

interface FrameLayerProps {
  frame: IellaFrame;
  className?: string;
  style?: CSSProperties;
}

/** One whole Iella frame inside a shared SVG; frames swap by opacity. */
export function IellaFrameLayer({ frame, className = "", style }: FrameLayerProps) {
  return (
    <g className={className || undefined} style={style} data-frame={frame}>
      <IellaFramePaths frame={frame} />
    </g>
  );
}

interface IellaCanvasProps {
  width: number;
  className?: string;
  style?: CSSProperties;
  children: ReactNode;
}

/** The 32 x 28 artboard at a whole-pixel scale, for hand-composed frames. */
export function IellaCanvas({ width, className, style, children }: IellaCanvasProps) {
  return (
    <svg
      className={className}
      style={style}
      width={width}
      height={(width / 32) * 29}
      viewBox={IELLA_VIEWBOX}
      shapeRendering="crispEdges"
      overflow="visible"
      aria-hidden="true"
    >
      {children}
    </svg>
  );
}
