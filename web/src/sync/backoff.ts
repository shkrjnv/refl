import { ApiError } from "../api/client";

/** Delays before a background request is tried again (docs/13). */
export const RETRY_BASE_MS = 1_000;
export const RETRY_CAP_MS = 30_000;
export const RETRY_LIMIT = 5;
const RETRY_JITTER = 0.2;

const TRANSIENT_STATUSES = new Set([429, 502, 503, 504]);

/**
 * A failure that may pass on its own: the server is restarting or limiting,
 * or the request never reached it (`fetch` rejects with a TypeError).
 */
export function isTransient(error: unknown): boolean {
  return error instanceof ApiError
    ? TRANSIENT_STATUSES.has(error.status)
    : error instanceof TypeError;
}

/**
 * 1, 2, 4, 8 … s, at most 30 s, ±20 %. A `Retry-After` from the server is a
 * lower bound: the client never comes back earlier than it was asked to.
 */
export function retryDelayMs(
  attempt: number,
  error: unknown,
  random: () => number = Math.random,
): number {
  const base = Math.min(RETRY_CAP_MS, RETRY_BASE_MS * 2 ** attempt);
  const jittered = Math.round(base * (1 + RETRY_JITTER * (2 * random() - 1)));
  const asked = error instanceof ApiError ? (error.retryAfterMs ?? 0) : 0;
  return Math.max(jittered, asked);
}

/** One pending background retry; at most `RETRY_LIMIT` in a row. */
export class RetryTimer {
  #attempt = 0;
  #timer: ReturnType<typeof setTimeout> | null = null;

  /** Plans `run` after a transient failure. False: nothing was planned. */
  schedule(error: unknown, run: () => void): boolean {
    this.cancel();
    if (!isTransient(error) || this.#attempt >= RETRY_LIMIT) {
      return false;
    }
    const delay = retryDelayMs(this.#attempt, error);
    this.#attempt += 1;
    this.#timer = setTimeout(() => {
      this.#timer = null;
      run();
    }, delay);
    return true;
  }

  cancel(): void {
    if (this.#timer !== null) {
      clearTimeout(this.#timer);
      this.#timer = null;
    }
  }

  /** After a success, or when the learner or the network asks for a new try. */
  reset(): void {
    this.cancel();
    this.#attempt = 0;
  }
}
