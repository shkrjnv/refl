# Offline validation v5: the hetero truth fixed

**Pre-registered.** Committed before the run, like v1–v4.

## What changed since v4

Planner, model, bundle and criteria are the same as v4 (`session-prototype-6`,
`knowledge-v1.5`, `content/bench/v4/bundle.json`). What changed is one of the
**true learners**: a bug in hetero (`tools/sim/src/hetero.rs`).

`practise()` set `gain = skill(now) − base + step`, and `skill()` already
subtracts the misconception penalty (0.9 × strength). So every answer given
while a misconception was active put the penalty into `gain` once more, on
top of the penalty `skill()` subtracts anyway. An answer that teaches nothing
(step 0, no time passed) lowered skill by 0.9 × strength. The more a strategy
practised a KC with an active L1 misconception, the worse the learner got.

How it was found: the exploratory `validate archetypes` (seed 21, 60
learners) showed the product losing to the textbook for the strong archetypes
on exactly the article KCs, with about twice the answers over the same span of
days (countability: 121 vs 62 answers, R30 0.38 vs 0.90). More practice,
same spacing, worse memory: that pointed into the truth, not the planner.

The fix: practice builds and forgetting erodes the skill without the penalty;
the penalty is applied on top in one place. Two unit tests in `hetero.rs` pin
it (practice with step 0 leaves skill unchanged; removing the misconception
restores the learned skill).

**This fix favours our product**, because the product targets misconceptions
and so practised those KCs more. That is why it is pre-registered and run on
a seed nothing has touched, with the criteria unchanged. It also changes the
picture for every strategy: on the exploratory seed the strong archetypes now
reach ~0.99 recall under both the textbook and the product after 2000
answers, so at the end a ceiling hides differences, and the checkpoints after
400 and 1000 answers say more about speed.

What seed 21 already showed with the fix (exploratory, 60 learners, hetero):
S4 − S0 in R30 Zero +0.56, Fossilized +0.06, Spiky −0.005, Guesser −0.003,
Steady −0.004.

## Protocol (as v4)

True learners hetero (fixed), bkt, actr, wrong-graph; strategies S0 textbook,
S1 Leitner, S4 product; 2000 answers at 20 per day; 500 learners; B = 2000;
retention at 0/7/30 days; calibration on S4 answers. **New seed: 5.**

Run: `validate run content/bench/v4/bundle.json 500 2000 5`.

## Success criteria (same as v1–v4)

- **C1** (required): S4 − S1 in R30 has a 95% lower bound above −0.03 for
  every true learner.
- **C2**: S4 − S0 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C3**: S4 − S1 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C4**: on S4 answers, the core's Brier is below and its AUC above the
  naive predictor's for ≥ 3 of 4.

Reading fixed in advance: if hetero now passes C2, the v4 loss to the textbook
was the simulator's bug, and the claim becomes "better than a textbook course
and Leitner for all four synthetic learners". If hetero fails C2 by a ceiling
(both near 1.0, difference inside ±0.01), the claim is "level at the end,
ahead on weak learners", and the checkpoints decide whether it is also faster.
C4 is reported as it comes; per-learner forgetting remains the model task for
it.
