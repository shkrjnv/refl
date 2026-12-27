import { describe, expect, it } from "vitest";

import { ACTIVITY_DAYS, activitySummary } from "./activity";
import {
  graphUnlocked,
  levelReached,
  levelView,
  retrievability,
  type KcProgress,
} from "./progress";

function kc(
  level: string,
  percent: number,
  observations = 1,
  mastered = false,
): KcProgress {
  return {
    kcId: `${level}.${percent}`,
    title: level,
    mastered,
    observations,
    stabilityDays: 0,
    difficulty: 0,
    percent,
    recall: null,
    lastReview: null,
    due: false,
    level,
    domain: "grammar",
  };
}

describe("FSRS telemetry", () => {
  it("returns 0.9 retrievability when elapsed time equals stability", () => {
    const now = 1_700_000_000_000;
    expect(retrievability(10, now - 10 * 86_400_000, now)).toBeCloseTo(0.9, 5);
    expect(retrievability(10, now - 90 * 86_400_000, now)).toBeCloseTo(0.5, 5);
    expect(retrievability(10, now, now)).toBe(1);
    expect(retrievability(0, now - 86_400_000, now)).toBe(0);
  });

  it("keeps the recent activity window aligned to whole weeks", () => {
    const now = new Date(2026, 10, 27, 12).getTime();
    const summary = activitySummary([], null, now);
    expect(summary.days).toHaveLength(ACTIVITY_DAYS);
    expect(summary.days[0]?.weekday).toBe(0);
    expect(summary.days[6]?.weekday).toBe(6);
  });
});

describe("level reached and the graph unlock", () => {
  it("counts the placement band as reached", () => {
    expect(levelReached([], 2.3)).toBe("A2");
    expect(graphUnlocked([], 2.3)).toBe(true);
    expect(levelReached([], 1.9)).toBe("A1");
    expect(graphUnlocked([], 1.9)).toBe(false);
    expect(graphUnlocked([], null)).toBe(false);
  });

  it("does not count the band being studied", () => {
    // levelView says A2 here (A1 is done, A2 is in progress); reached is A1.
    const progress = [kc("A1", 100, 3, true), kc("A2", 40)];
    expect(levelView(progress, null).current).toBe("A2");
    expect(levelReached(progress, null)).toBe("A1");
    expect(graphUnlocked(progress, null)).toBe(false);
  });

  it("reaches a band when all its topics and those below are mastered", () => {
    const progress = [kc("A1", 100, 3, true), kc("A2", 100, 3, true)];
    expect(levelReached(progress, null)).toBe("A2");
    expect(graphUnlocked(progress, null)).toBe(true);
    // Mastery above a placement still counts.
    expect(levelReached(progress, 0.5)).toBe("A2");
  });
});

describe("honest level view", () => {
  it("shows Pre-A1 when there is no evidence and no placement", () => {
    const view = levelView([], null);
    expect(view).toMatchObject({
      current: "Pre-A1",
      next: "A1",
      percent: 0,
      total: 0,
      preA1: true,
    });
  });

  it("uses a continuous placement position and the current level's rules", () => {
    const progress = Array.from({ length: 5 }, () => kc("A1", 50));
    const view = levelView(progress, 1.4);
    expect(view).toMatchObject({
      current: "A1",
      next: "A2",
      percent: 50,
      mastered: 0,
      total: 5,
      preA1: false,
    });
  });

  it("gives no share of a level with only a few open topics", () => {
    expect(levelView([kc("A2", 90)], 2)).toMatchObject({ percent: null, mastered: 0, total: 1 });
  });

  it("shows a fractional pre-A1 position when placement landed below A1", () => {
    const view = levelView([], 0.8);
    expect(view).toMatchObject({
      current: "Pre-A1",
      next: "A1",
      percent: 80,
      total: 0,
      preA1: true,
    });
  });

  it("clamps a stored level above the scale", () => {
    const view = levelView([], 9);
    expect(view.current).toBe("C2");
    expect(view.next).toBe("C2");
  });

  it("keeps the curriculum view for a learner with answers but no placement", () => {
    const view = levelView(Array.from({ length: 5 }, () => kc("A1", 40)), null);
    expect(view).toMatchObject({
      current: "A1",
      next: "A2",
      percent: 40,
      total: 5,
      preA1: false,
    });
  });
});
