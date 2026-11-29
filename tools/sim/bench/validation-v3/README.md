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

---

## Results, seed 3 (`report-seed3.txt`)

| true learner | S4 − S1, R30 [95% CI] | S4 − S0, R30 [95% CI] | C1 | C2 | C3 | C4 |
|---|--:|--:|:-:|:-:|:-:|:-:|
| hetero | +0.094 [+0.081, +0.109] | −0.054 [−0.068, −0.039] | pass | FAIL | pass | pass |
| bkt | +0.075 [+0.068, +0.083] | −0.095 [−0.102, −0.088] | pass | FAIL | pass | pass |
| actr | +0.118 [+0.110, +0.125] | −0.282 [−0.288, −0.276] | pass | FAIL | pass | FAIL |
| wrong-graph | +0.060 [+0.054, +0.067] | −0.151 [−0.160, −0.143] | pass | FAIL | pass | pass |

**Verdict: C1 PASS (4/4), C3 PASS (4/4), C4 PASS (3/4), C2 FAIL (0/4).**

- Better than Leitner for every true learner, by more than on 5 KCs:
  +6 to +12 points of 30-day recall (v2: +0.5 to +4).
- **Worse than the textbook course for every true learner**, by 5 to 28
  points. v2 expected the textbook's even review not to scale to a large
  graph; on 32 KCs and 100 days it scales well, and the product does not.
- C4 passes for the first time (3/4); ACT-R is still predicted no better than
  the naive running share.
- Secondary: the product leads the textbook only after 400 answers under
  hetero; from 1000 answers on the textbook is ahead everywhere.

## Why (exploratory, `ablate-seed21.txt`, seed 21; not part of the verdict)

- **Coverage.** In 60 days under BKT the product practised 19 of 32 KCs, some
  with 100+ answers, and never opened 13; the textbook gave every KC about 35
  answers (`validate explore`).
- **The model admits mastery late.** The trace shows KCs the true learner
  knows (true recall 1.00, correct answers) held for weeks in the learn phase
  with mastery probability 0.01–0.6, so the planner keeps drilling them and
  their dependents stay closed.
- **Ablations:** forcing each target at least half its fair share of answers
  closes most of the gap (ACT-R R30 0.47 → 0.78; textbook 0.84). Fill-idle and
  oracle review change nothing. Relaxing the mastery rule (θ 1.0 or
  confidence 0.6) helps a little (ACT-R 0.54 → 0.65); relaxing readiness
  (θ_ready 0) makes it worse.

So the loss is breadth: the planner spends answers on what it has started
instead of opening what the learner can now learn. That is the next planner
change, to be pre-registered and run on a new seed.
