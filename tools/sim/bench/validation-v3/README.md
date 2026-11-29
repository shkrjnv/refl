# Offline validation v3: the full A1 graph

**Pre-registered.** Committed before the run, like `../validation/` and
`../validation-v2/`.

## What changed since v2

v2 ran on the Articles bundle: 5 KCs. Since then the A1 bank is live: 32 KCs
with reviewed tasks. v3 runs the same protocol on that graph, because a
planner that wins on 5 topics can lose on 32 (v2 said so about the textbook
baseline: its round-robin review "does not scale to a large graph"; this
checks that, both ways).

Planner unchanged: `session-prototype-5` with its defaults.

## Protocol

- Bundle: `content/bench/v4/bundle.json`, built from `main` at 8b33c2d
  (32 live KCs, every target is a grammar KC).
- True learners: hetero, bkt, actr, wrong-graph (unchanged).
- Strategies: S0 textbook, S1 day-based Leitner, S4 product (unchanged).
- **2000 answers** at 20 per day (100 study days) instead of 400: with 32 KCs,
  400 answers would be about 12 per KC.
- 500 learners per true learner, B = 2000, **seed 3** (new).
- Retention at 0/7/30 days after the study; calibration on S4 answers.

Run: `validate run content/bench/v4/bundle.json 500 2000 3`.

## Success criteria (same as v1 and v2)

- **C1** (required): S4 − S1 in R30 has a 95% lower bound above −0.03 for
  every true learner.
- **C2**: S4 − S0 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C3**: S4 − S1 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C4**: on S4 answers, the core's Brier is below and its AUC above the
  naive predictor's for ≥ 3 of 4.

Reading fixed in advance: as in v2. If v3 fails C1, the planner is not ready
for the full graph, whatever v2 said.

## Secondary measure (new, not a criterion)

R30 as if study stopped after 400 and after 1000 answers, and at the end:
how fast each strategy gets to lasting recall. Reported with the paired
differences of S4 to S1 and S0.

## Disclosed before the run

To time the simulation, a 4-learner run with seed 99 (1200 answers) was made
before this file was written. It showed S0 textbook well ahead of S4 in R30
on the full graph (about −0.14 to −0.31). Four learners are noise, not a
result; the criteria above are unchanged from v1 and were not chosen after
it. The run below uses seed 3, which nothing has touched.
