import {
  useLayoutEffect,
  useRef,
  useState,
  type ButtonHTMLAttributes,
  type CSSProperties,
  type FocusEvent,
  type KeyboardEvent,
} from "react";

export type ButtonVariant = "primary" | "secondary" | "ghost" | "danger";
export type ButtonSize = "sm" | "md" | "lg";

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  size?: ButtonSize;
  block?: boolean;
  busy?: boolean;
}

function prefersReducedMotion(): boolean {
  return (
    typeof window !== "undefined" &&
    typeof window.matchMedia === "function" &&
    window.matchMedia("(prefers-reduced-motion: reduce)").matches
  );
}

export function Button({
  variant = "secondary",
  size = "md",
  block = false,
  busy = false,
  className = "",
  disabled,
  children,
  style,
  onKeyDown,
  onKeyUp,
  onBlur,
  ...props
}: ButtonProps) {
  const buttonRef = useRef<HTMLButtonElement | null>(null);
  const previousWidth = useRef<number | null>(null);
  const [pressed, setPressed] = useState(false);
  const classes = [
    "ui-button",
    `ui-button-${variant}`,
    `ui-button-${size}`,
    block ? "ui-button-block" : "",
    className,
  ]
    .filter(Boolean)
    .join(" ");

  // Labels change inside a lesson ("Check" -> "Next"). Measure both widths and
  // animate the wrapper between them; the text itself never moves. An explicit
  // width from the caller or a block button opts out.
  useLayoutEffect(() => {
    const element = buttonRef.current;
    if (!element) {
      return;
    }
    // A block button or an explicit width already owns the geometry.
    if (block || (style && style.width !== undefined)) {
      previousWidth.current = element.getBoundingClientRect().width;
      return;
    }
    const hadAnimatedWidth = element.style.width !== "";
    const animatedWidth = element.getBoundingClientRect().width;
    element.style.width = "";
    const target = element.getBoundingClientRect().width;
    const previous = hadAnimatedWidth ? animatedWidth : previousWidth.current;
    previousWidth.current = target;
    if (
      previous === null ||
      target <= 0 ||
      Math.abs(target - previous) < 0.5 ||
      prefersReducedMotion() ||
      typeof requestAnimationFrame !== "function"
    ) {
      return;
    }
    let frame = 0;
    let finished = false;
    const finish = () => {
      if (finished) {
        return;
      }
      finished = true;
      element.style.width = "";
      element.removeEventListener("transitionend", onTransitionEnd);
    };
    const onTransitionEnd = (event: TransitionEvent) => {
      if (event.propertyName === "width") {
        finish();
      }
    };
    element.addEventListener("transitionend", onTransitionEnd);
    element.style.transition = "none";
    element.style.width = `${previous}px`;
    void element.offsetWidth;
    element.style.transition = "";
    frame = requestAnimationFrame(() => {
      if (!finished) {
        element.style.width = `${target}px`;
      }
    });
    return () => {
      cancelAnimationFrame(frame);
      finish();
    };
  }, [block, children, style]);

  const keyboardPress = (
    event: KeyboardEvent<HTMLButtonElement>,
    down: boolean,
  ) => {
    if (event.key === " " || event.key === "Enter") {
      setPressed(down);
    }
  };

  return (
    <button
      {...props}
      ref={buttonRef}
      className={classes}
      data-pressed={pressed ? "true" : undefined}
      disabled={disabled || busy}
      aria-busy={busy || undefined}
      style={style as CSSProperties | undefined}
      onKeyDown={(event) => {
        onKeyDown?.(event);
        if (!event.defaultPrevented) {
          keyboardPress(event, true);
        }
      }}
      onKeyUp={(event) => {
        onKeyUp?.(event);
        if (!event.defaultPrevented) {
          keyboardPress(event, false);
        }
      }}
      onBlur={(event: FocusEvent<HTMLButtonElement>) => {
        setPressed(false);
        onBlur?.(event);
      }}
    >
      {children}
    </button>
  );
}
