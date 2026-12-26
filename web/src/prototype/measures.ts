import { createContext, useContext, useMemo } from "react";

import type { Locale } from "../i18n";
import type { KcMeasuresResult } from "../wasm/types";
import type { PrototypeContent } from "./content";
import { kcProgress, type KcProgress, type LearnerState } from "./progress";

/** M and R of the answered topics, computed by the core (docs/03). */
export type Measures = KcMeasuresResult["kcs"];

export const MeasuresContext = createContext<Measures>({});

export function useKcProgress(
  content: PrototypeContent,
  state: LearnerState,
  locale: Locale,
): KcProgress[] {
  const measures = useContext(MeasuresContext);
  return useMemo(
    () => kcProgress(content, state, locale, measures),
    [content, state, locale, measures],
  );
}
