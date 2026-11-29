# Offline validation v6: hetero forgets

**Pre-registered.** This README, the code change and the seed are committed
and pushed before the run, like v1–v5. Results go in a separate commit.

## What changed since v5

Planner, model, bundle and criteria are the same as v5 (`session-prototype-6`,
`knowledge-v1.5`, `content/bench/v4/bundle.json`). What changed is one of the
**true learners**: memory stability in hetero (`tools/sim/src/hetero.rs`).

v5 recorded the limitation: each spaced practice (≥ 0.5 days after the last)
multiplied stability by 1.6 with no cap, so under hetero R0 = R7 = R30 and
hetero tested acquisition and misconceptions, not forgetting.

The change (one rule, chosen before any run with it):

- stability grows on spaced practice by `× (1 + 0.6 · (1 − S / 60))`:
  ×1.6 while S is small, less as it nears the ceiling;
- S never exceeds `MAX_STABILITY_DAYS = 60`.

Why 60 days: a KC practised to saturation then keeps `exp(−forget · 30 / 60)`
of its gain after 30 days without practice, 0.41 (Guesser) to 0.74 (FastSlip)
by archetype. That is real but not total forgetting, in the range bkt and
actr already show (R0 → R30: bkt 0.74 → 0.41, actr 0.93 → 0.84 under S4 in
v5). The value was not explored on any seed. Two unit tests pin the rule.

bkt, actr and wrong-graph do not use this code; their numbers should repeat
v5 within noise.

**Which way this cuts is not known in advance.** The product schedules
reviews by the model, so it may gain where forgetting is real; but its model
was fitted under the same simulator, and the textbook also revisits topics.
This run is the new baseline for the next planner changes (placement, early
review share), not a test of them.

## Protocol (as v5)

True learners hetero (changed), bkt, actr, wrong-graph; strategies S0
textbook, S1 Leitner, S4 product; 2000 answers at 20 per day; 500 learners;
B = 2000; retention at 0/7/30 days; calibration on S4 answers.
**New seed: 6** (not used in any earlier run or exploration).

Run: `validate run content/bench/v4/bundle.json 500 2000 6`.

## Success criteria (same as v1–v5)

- **C1** (required): S4 − S1 in R30 has a 95% lower bound above −0.03 for
  every true learner.
- **C2**: S4 − S0 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C3**: S4 − S1 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C4**: on S4 answers, the core's Brier is below and its AUC above the
  naive predictor's for ≥ 3 of 4.

Reading fixed in advance:

- hetero now shows R30 < R0 for every strategy (sanity check of the change);
  if not, the change did not do what it says, and the run is reported as
  such without re-tuning.
- if C1–C3 hold, the v5 claim stands with forgetting in all three
  hetero/bkt/actr truths.
- if hetero fails C2 or C3, the v5 hetero margin came partly from the
  learner that did not forget, and the claim is narrowed to what passes.
  The truth is not changed again to recover it.
- C4 is reported as it comes; the per-learner model is the task for it.
