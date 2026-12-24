import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { ApiError } from "../api/client";
import { isTransient, RETRY_LIMIT, retryDelayMs, RetryTimer } from "./backoff";

const unavailable = new ApiError(502, "http_error", "HTTP 502");
const middle = () => 0.5;

describe("background retries", () => {
  beforeEach(() => {
    vi.useFakeTimers();
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  it("doubles the delay up to 30 s, within 20 %", () => {
    const delays = [0, 1, 2, 3, 4, 5, 9].map((attempt) =>
      retryDelayMs(attempt, unavailable, middle),
    );
    expect(delays).toEqual([
      1_000, 2_000, 4_000, 8_000, 16_000, 30_000, 30_000,
    ]);
    expect(retryDelayMs(0, unavailable, () => 0)).toBe(800);
    expect(retryDelayMs(0, unavailable, () => 1)).toBe(1_200);
  });

  it("never comes back earlier than Retry-After", () => {
    const limited = new ApiError(429, "http_error", "", undefined, 60_000);
    expect(retryDelayMs(0, limited, middle)).toBe(60_000);
  });

  it("retries what can pass on its own and nothing else", () => {
    for (const status of [429, 502, 503, 504]) {
      expect(isTransient(new ApiError(status, "", ""))).toBe(true);
    }
    expect(isTransient(new TypeError("Failed to fetch"))).toBe(true);
    for (const status of [400, 401, 403, 500]) {
      expect(isTransient(new ApiError(status, "", ""))).toBe(false);
    }
    expect(isTransient(new Error("fold failed"))).toBe(false);
  });

  it("stops after the limit until it is reset", () => {
    const timer = new RetryTimer();
    const run = vi.fn();
    for (let attempt = 0; attempt < RETRY_LIMIT; attempt += 1) {
      expect(timer.schedule(unavailable, run)).toBe(true);
      expect(run).toHaveBeenCalledTimes(attempt);
      vi.runAllTimers();
    }
    expect(run).toHaveBeenCalledTimes(RETRY_LIMIT);
    expect(timer.schedule(unavailable, run)).toBe(false);
    timer.reset();
    expect(timer.schedule(unavailable, run)).toBe(true);
    timer.cancel();
    vi.runAllTimers();
    expect(run).toHaveBeenCalledTimes(RETRY_LIMIT);
  });
});
