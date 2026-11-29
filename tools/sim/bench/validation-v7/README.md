# Offline validation v7: pace by retention

**Pre-registered.** This README, the planner change and the seed are
committed and pushed before the run, like v1–v6. Results go in a separate
commit.

## What changed since v6

True learners, model and bundle are the same as v6 (v6 true learners,
`knowledge-v1.5`, `content/bench/v4/bundle.json`). What changed is the
planner: `session-prototype-7`, P2 «Темп по удержанию» (docs/04).

Before a session the planner reads from the log how the learner keeps passed
topics: spaced retrievals, answers on a topic that passed the course rule,
given at least half a day after the previous answer on it. With at least 5
of them and at least r* = 0.9 of the latest 20 correct, the pace is fast:
the next course topic opens as soon as the session's learning topics have
closed their blocks and no review is left, even while started topics could
still get a step, up to 8 learning topics a session. Otherwise rule 6 is as
in v6 (at most two, and the second only when nothing else can get a step).

Why (exploration on seed 21, `tools/sim/bench/fast-start/`): about a third
of the first 400 answers went to spare retrieval of passed topics. Under bkt
that is lost time (the product reached 70% mean recall in 680 answers against
the ideal textbook's 320); under hetero it is where lasting memory comes
from, and a fixed faster pace cost it (R30 0.86 → 0.77 with 8 topics a
session). On seed 21 the adaptive pace gave: bkt 680 → 480 answers to 70%,
wrong-graph 1480 → 1380, hetero and actr unchanged (R30 0.855 and 0.843).
The threshold is r*, the planner's recall target, not tuned; 0.85 and 0.80
were looked at on seed 21 (bkt 420 / 440) and not adopted.

## Protocol (as v6)

True learners hetero, bkt, actr, wrong-graph; strategies S0 textbook,
S1 Leitner, S4 product; 2000 answers at 20 per day; 500 learners; B = 2000;
retention at 0/7/30 days; calibration on S4 answers. **New seed: 7.**

Runs:
- `validate run content/bench/v4/bundle.json 500 2000 7` → `report-seed7.txt`
  (criteria);
- `validate extended content/bench/v4/bundle.json 500 2000 7` →
  `extended-seed7.txt` (secondary: S0b ordinary course, R90/R180, answers to
  50% / 70%).

## Success criteria (same as v1–v6)

- **C1** (required): S4 − S1 in R30 has a 95% lower bound above −0.03 for
  every true learner.
- **C2**: S4 − S0 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C3**: S4 − S1 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C4**: on S4 answers, the core's Brier is below and its AUC above the
  naive predictor's for ≥ 3 of 4.

Reading fixed in advance:

- P2 is kept if C1–C3 hold as in v6 and, on the secondary measure, the
  product needs fewer answers to 70% than in v6 under bkt or wrong-graph
  without needing more under hetero or actr, and S4 R30 under hetero and actr
  is not lower than v6 by more than 0.01. Otherwise P2 is reported as it
  comes and switched off (`open_next_first = false`), not re-tuned.
- C4 is reported as it comes; the per-learner model is the task for it.
- v6 numbers are on seed 6, these on seed 7; differences within about 0.01
  are noise between seeds.
