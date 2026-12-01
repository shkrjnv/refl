import { useEffect, useState } from "react";

/** The medium layout width (M1, docs/engineering/DECISIONS.md). */
export const MEDIUM_WIDTH_QUERY = "(min-width: 640px)";

function matches(query: string): boolean {
  return (
    typeof window !== "undefined" &&
    typeof window.matchMedia === "function" &&
    window.matchMedia(query).matches
  );
}

/** Whether a media query matches now; follows later changes. False without matchMedia. */
export function useMediaQuery(query: string): boolean {
  const [current, setCurrent] = useState(() => matches(query));
  useEffect(() => {
    if (typeof window === "undefined" || typeof window.matchMedia !== "function") {
      return;
    }
    const list = window.matchMedia(query);
    const update = () => setCurrent(list.matches);
    update();
    list.addEventListener("change", update);
    return () => list.removeEventListener("change", update);
  }, [query]);
  return current;
}
