import type { TimedPage } from "../prototype/timing";

/** A page that is always in view, for tests without a browser. */
export const stillPage: TimedPage = {
  now: () => 0,
  hidden: () => false,
  touch: () => true,
  onVisibility: () => () => undefined,
};
