import {
  IELLA_HEIGHT,
  IELLA_LAYERS,
  IELLA_WIDTH,
  type IellaFrame,
} from "./iellaFrames";

export type IellaMood = "idle" | "perched" | "curious" | "proud";
export type IellaLook = "left" | "center" | "right";
export type { IellaFrame };

interface IellaBaseProps {
  size?: number;
  decorative?: boolean;
  className?: string;
  mood?: IellaMood;
  look?: IellaLook;
  frame?: IellaFrame;
  onHover?: () => void;
}

interface IellaStaticProps extends IellaBaseProps {
  onActivate?: undefined;
  label?: string;
}

interface IellaButtonProps extends IellaBaseProps {
  onActivate: () => void;
  label: string;
  decorative?: false;
}

export type IellaSpriteProps = IellaStaticProps | IellaButtonProps;

/** The viewBox keeps one spare row above the head for the breathing lift. */
export const IELLA_VIEWBOX = `0 -1 ${IELLA_WIDTH} ${IELLA_HEIGHT + 1}`;

/** One `<path>` per colour of a frame, filled from the `--iella-*` tokens. */
export function IellaFramePaths({ frame }: { frame: IellaFrame }) {
  return (
    <>
      {IELLA_LAYERS[frame].map((layer) => (
        <path
          key={layer.key}
          d={layer.d}
          fill={`var(${layer.token})`}
          data-color={layer.key}
        />
      ))}
    </>
  );
}

/** Whole sprite pixels per sprite pixel: `size` rounded to a multiple of 32. */
export function iellaScale(size: number): number {
  return Math.max(1, Math.round(size / IELLA_WIDTH));
}

export function IellaSprite({
  size = 64,
  decorative = true,
  className = "",
  label,
  onActivate,
  onHover,
  mood = "idle",
  look = "center",
  frame = "perch",
}: IellaSpriteProps) {
  const interactive = typeof onActivate === "function";
  const scale = iellaScale(size);
  // Every mood shows the perched frame for now; mood stays on the element so
  // surfaces can still style around it.
  const sprite = (
    <svg
      className={`iella-sprite ${className}`.trim()}
      width={scale * IELLA_WIDTH}
      height={scale * (IELLA_HEIGHT + 1)}
      viewBox={IELLA_VIEWBOX}
      shapeRendering="crispEdges"
      overflow="visible"
      data-mood={mood}
      data-look={look}
      data-frame={frame}
      role={!interactive && !decorative ? "img" : undefined}
      aria-hidden={interactive || decorative ? true : undefined}
      aria-label={!interactive && !decorative ? label : undefined}
    >
      <g transform={look === "left" ? `translate(${IELLA_WIDTH} 0) scale(-1 1)` : undefined}>
        <g className="iella-idle">
          <g className="iella-frame">
            <IellaFramePaths frame={frame} />
          </g>
          {frame === "perch" ? (
            <g className="iella-blink">
              <IellaFramePaths frame="blink" />
            </g>
          ) : null}
        </g>
      </g>
    </svg>
  );
  if (onActivate) {
    return (
      <button
        type="button"
        className={`iella-sprite-button ${className}`.trim()}
        aria-label={label}
        onClick={onActivate}
        onPointerEnter={onHover}
      >
        {sprite}
      </button>
    );
  }
  return sprite;
}
