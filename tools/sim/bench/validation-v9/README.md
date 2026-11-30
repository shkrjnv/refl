# Offline validation v9: personal slip on the same learners

**Pre-registered.** This README and the seed are committed and pushed before
the runs. Results go in a separate commit.

## Question

Should the personal slip (model 1.6, docs/03 «Личный срыв») be on by
default? v8 passed C4 for the first time (3/4) but its rule compared
retention with v7 across seeds and tripped (`validation-v8/README.md`).
v9 compares the two models **on the same learners**: two runs on one new
seed, identical except for `personal`.

## Protocol

Planner `session-prototype-7`, the v6 true learners, bundle
`content/bench/v4/bundle.json`, S0 / S1 / S4, 500 learners, 2000 answers at
20 a day, B = 2000. **New seed: 9.**

- `REFL_VALIDATE_PERSONAL=0 validate run content/bench/v4/bundle.json 500 2000 9` → `report-seed9-v15.txt`
- `REFL_VALIDATE_PERSONAL=1 validate run content/bench/v4/bundle.json 500 2000 9` → `report-seed9-v16.txt`

C1–C4 are the same as in v1–v8.

## Decision rule (fixed in advance)

The personal slip goes on by default if all of these hold:

1. under 1.6, C1 passes, C2 and C3 pass for ≥ 3 of 4 learner types;
2. under 1.6, C4 passes for ≥ 3 of 4;
3. for every learner type, S4 R30 under 1.6 is no more than 0.01 below
   S4 R30 under 1.5 (same seed, same learners).

Otherwise it stays off, the numbers are reported, and nothing is re-tuned on
seed 9.

---

## Results, seed 9

| learner | S4 R30: 1.5 → 1.6 | C4 1.5 → 1.6 (Brier core / naive; AUC core / naive under 1.6) |
|---|--:|---|
| hetero | 0.851 → 0.851 | FAIL → **pass** (0.1803 / 0.1889; 0.728 / 0.722) |
| bkt | 0.427 → 0.424 | pass → pass (0.1877 / 0.2043; 0.774 / 0.749) |
| actr | 0.832 → 0.832 | FAIL → FAIL (0.2003 / 0.1955; 0.617 / 0.633) |
| wrong-graph | 0.386 → 0.381 | pass → pass (0.1698 / 0.1946; 0.823 / 0.779) |

Verdicts: 1.5 — C1 PASS (4/4), C2 PASS (4/4), C3 PASS (4/4), C4 FAIL (2/4);
1.6 — C1 PASS (4/4), C2 PASS (4/4), C3 PASS (4/4), **C4 PASS (3/4)**.

**By the rule fixed above the personal slip goes on by default:** C1–C3 hold
under 1.6, C4 passes 3/4, and no learner type's S4 R30 is more than 0.01
below 1.5 on the same learners (largest drop: wrong-graph −0.005).

What it does not fix: under actr the model still predicts worse than the
naive predictor (too pessimistic in the middle of the scale, see
`c4-diagnosis`).
