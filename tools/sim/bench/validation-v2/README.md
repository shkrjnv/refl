# Offline validation v2: `session-prototype-5`

**Pre-registered.** Committed before the run, like `../validation/`.

## What changed since v1

v1 (`../validation/`) failed its criteria. The exploratory ablations
(`../validation/ABLATIONS.md`) located the cause: how the planner spread its
answers across KCs. The planner now has two changes (docs/04):

1. **Spare-time retrieval.** Time left in the session goes to one spaced
   retrieval per started KC, freshly mastered first, then the weakest.
2. **θ_ready = 0.5** instead of θ\* = 1.5. A KC opens when its
   prerequisite is usable, not only when it is fully mastered.

Both were chosen on exploratory runs with seeds 11 and 21. This run uses a
**new seed (2)** that no exploration has touched.

## Protocol

Unchanged from v1: the same four true learners, the same three strategies
(S0 textbook, S1 day-based Leitner, S4 product, now `session-prototype-5`
defaults), the live Articles bundle, 400 answers at 20 per day, retention at
0/7/30 days, calibration on S4 answers, 500 learners, B = 2000.

Run: `validate run content/bench/v3/bundle.json 500 400 2`.

## Success criteria (same as v1)

- **C1** (required): S4 − S1 in R30 has a 95% lower bound above −0.03 for
  every true learner.
- **C2**: S4 − S0 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C3**: S4 − S1 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C4**: on S4 answers, the core's Brier is below and its AUC above the
  naive predictor's for ≥ 3 of 4.

Reading, fixed in advance: C1 + C2 means "no worse than Leitner, better than
a textbook course". C3 is required before we claim "better than Leitner".
If v2 fails C1, the planner change does not ship as is.

Unchanged limits: synthetic learners, 5 KCs. S4 now uses nearly all 400
answers, like the baselines, so the comparison is per equal practice.

---

## Results, seed 2 (`report-seed2.txt`)

| true learner | S4 − S1, R30 [95% CI] | S4 − S0, R30 [95% CI] | C1 | C2 | C3 | C4 |
|---|--:|--:|:-:|:-:|:-:|:-:|
| hetero | +0.040 [+0.011, +0.071] | +0.049 [+0.017, +0.080] | pass | pass | pass | FAIL |
| bkt | +0.006 [+0.000, +0.011] | +0.009 [+0.004, +0.014] | pass | pass | pass | pass |
| actr | +0.015 [+0.013, +0.016] | −0.060 [−0.063, −0.058] | pass | FAIL | pass | FAIL |
| wrong-graph | +0.005 [−0.008, +0.017] | −0.023 [−0.035, −0.012] | pass | FAIL | FAIL | pass |

**Verdict: C1 PASS (4/4), C3 PASS (3/4), C2 FAIL (2/4), C4 FAIL (2/4).**

- Against every true learner, S4 is now at least as good as Leitner, and
  better than it for three of four (v1: one of four). The gains are small:
  0.6–4 points of 30-day recall.
- The textbook course still wins under ACT-R (−0.060) and with a wrong graph
  (−0.023). Its round-robin review after the course spaces every KC every
  day. With 5 KCs and 20 days that is close to ideal for a power-law
  forgetting learner; it does not scale to a large graph.
- C4 is unchanged: the model still predicts the ACT-R learner no better than
  the naive running share (AUC 0.605 vs 0.613), and against hetero its Brier
  is not lower. Making the forgetting model learn the learner's own
  forgetting is the next model task, not a planner one.
