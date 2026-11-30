# Offline validation v8: the personal slip (model knowledge-v1.6)

**Pre-registered.** This README, the model change and the seed are committed
and pushed before the run. Results go in a separate commit.

## What changed since v7

Planner (`session-prototype-7`), true learners and bundle are the same as v7.
The model is `knowledge-v1.6`: a **personal slip** (docs/03, «Личный срыв»)
instead of one slip of 0.05 for everyone. The model counts, over the
learner's answers it predicted at p ≥ 0.85, the errors made and the errors
it expected (Σ(1 − p)); the learner's slip is 0.05 plus the excess, shrunk
by n₀ = 20 answers, bounded to [0.01, 0.3]. An answer's prediction and update
use the slip before it.

Why (`tools/sim/bench/c4-diagnosis/`, seed 21): the model was overconfident
at the top for every learner type (predicted 0.9–1.0 came true 0.83–0.88).
On seed 21 with 60 learners the personal slip alone gave (Brier core vs
naive; AUC core vs naive):

| learner | v1.5 | v1.6 (slip) |
|---|---|---|
| hetero | 0.1799 / 0.1867; 0.716 / 0.720 | 0.1783 / 0.1866; **0.726 / 0.719** |
| bkt | 0.1888 / 0.2052; 0.775 / 0.749 | 0.1867 / 0.2034; 0.781 / 0.753 |
| actr | 0.1958 / 0.1901; 0.611 / 0.632 | 0.1957 / 0.1902; 0.614 / 0.633 |
| wrong-graph | 0.1735 / 0.1965; 0.815 / 0.772 | 0.1725 / 0.1951; 0.817 / 0.774 |

A learner-level shift of a new topic's prior was also tried and dropped (it
helped the first answer and hurt the next ones; `v16/seed21-*.txt`). The
values n₀ = 20, 0.85 and the bounds are starting values, not tuned.

## Protocol (as v7)

True learners hetero, bkt, actr, wrong-graph; S0 textbook, S1 Leitner, S4
product; 2000 answers at 20 per day; 500 learners; B = 2000.
**New seed: 8.** Run: `validate run content/bench/v4/bundle.json 500 2000 8`
→ `report-seed8.txt`.

## Success criteria (same as v1–v7)

- **C1** (required): S4 − S1 in R30, 95% lower bound above −0.03 for all 4.
- **C2**: S4 − S0 in R30, lower bound above 0 for ≥ 3 of 4.
- **C3**: S4 − S1 in R30, lower bound above 0 for ≥ 3 of 4.
- **C4**: on S4 answers, Brier below and AUC above the naive predictor's for
  ≥ 3 of 4.

Reading fixed in advance: v1.6 is kept if C1–C3 hold and C4 passes for at
least as many learner types as in v7 (2), with no learner type's S4 R30
lower than v7 by more than 0.01. The aim is C4 3/4 (hetero joining bkt and
wrong-graph); actr is expected to keep failing (its errors are mid-range
pessimism, not the slip). If C4 stays 2/4 the slip is still kept only if
Brier improves for every learner type; otherwise `personal = false`, and no
re-tuning on this seed.

---

## Results, seed 8 (`report-seed8.txt`)

| true learner | S4 − S1, R30 [95% CI] | S4 − S0, R30 [95% CI] | C1 | C2 | C3 | C4 (Brier; AUC core vs naive) |
|---|--:|--:|:-:|:-:|:-:|:-:|
| hetero | see report | +0.105 [+0.090, +0.122] | pass | pass | pass | **pass** (0.1792 / 0.1876; 0.723 / 0.718) |
| bkt | see report | +0.023 [+0.018, +0.029] | pass | pass | pass | pass |
| actr | see report | +0.006 [+0.006, +0.007] | pass | pass | pass | FAIL (0.1981 / 0.1933; 0.620 / 0.638) |
| wrong-graph | see report | +0.005 [−0.002, +0.012] | pass | **FAIL** | pass | pass |

**Verdict: C1 PASS (4/4), C2 PASS (3/4), C3 PASS (4/4), C4 PASS (3/4)** — the
first run where C4 passes.

**By the reading fixed above, v1.6 is not kept as the default.** The rule
also asked that no learner type's S4 R30 fall more than 0.01 below v7, and
under bkt it is 0.389 against v7's 0.404 (−0.015). That comparison is across
seeds (v7 used seed 7), and the rule was badly written for it: on seed 8 the
textbook under bkt also falls (0.390 → 0.366), and S4 − S0 under bkt rises
(+0.014 → +0.023). A diagnostic run after the verdict, v1.5 on the same seed 8
(`diagnostic-seed8-v15.txt`, `validate quick` with `REFL_VALIDATE_PERSONAL=0`,
not part of the pre-registration), shows the same learners under both
models:

| learner | S4 R30 v1.5 → v1.6 (seed 8) | C4 v1.5 → v1.6 |
|---|--:|---|
| hetero | 0.853 → 0.854 | fail (AUC 0.714 < 0.718) → **pass** |
| bkt | 0.387 → 0.389 | pass → pass |
| actr | 0.833 → 0.833 | fail → fail |
| wrong-graph | 0.386 → 0.379 | pass → pass |

So the bkt drop is the seed, not the model; under wrong-graph v1.6 is 0.007
lower, within noise but in the wrong direction, and that is where C2 failed.
The pre-registered rule still stands: the code is merged with `personal =
false` (the model stays `knowledge-v1.5` in behaviour), and the decision goes
to **v9**, pre-registered as a same-seed comparison of v1.5 and v1.6 on a new
seed.
