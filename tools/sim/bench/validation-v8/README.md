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
