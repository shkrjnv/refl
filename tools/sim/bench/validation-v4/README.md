# Offline validation v4: `session-prototype-6` on the full A1 graph

**Pre-registered.** Committed before the run, like v1–v3.

## What changed since v3

v3 (`../validation-v3/`) passed C1, C3 and C4 and failed C2: the textbook
course beat the product for every true learner. The exploratory runs there
(`ABLATIONS`, `HYBRID.md`) put the cause in coverage. The planner is now
`session-prototype-6` (docs/04, «Курс»): the textbook's course (graph order,
a KC passes after three right in a row or 40 answers) with review by the
model, longest wait first. Model `knowledge-v1.5` (adds the pass state).

Chosen on exploratory runs with **seed 21** (60 learners): S4 − S0 in R30
hetero −0.062, bkt +0.024, actr +0.006, wrong-graph +0.025. This run uses a
**new seed (4)** that nothing has touched.

## Protocol (as v3)

Bundle `content/bench/v4/bundle.json` (32 live KCs), true learners hetero,
bkt, actr, wrong-graph; strategies S0 textbook, S1 Leitner, S4 product
(`session-prototype-6` defaults); 2000 answers at 20 per day; 500 learners;
B = 2000; retention at 0/7/30 days; calibration on S4 answers.

Run: `validate run content/bench/v4/bundle.json 500 2000 4`.

## Success criteria (same as v1–v3)

- **C1** (required): S4 − S1 in R30 has a 95% lower bound above −0.03 for
  every true learner.
- **C2**: S4 − S0 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C3**: S4 − S1 in R30 has a lower bound above 0 for ≥ 3 of 4.
- **C4**: on S4 answers, the core's Brier is below and its AUC above the
  naive predictor's for ≥ 3 of 4.

Reading fixed in advance: C1 + C2 + C3 is "better than both a textbook course
and Leitner on synthetic learners", the bar for the pilot. If C2 fails again
by one true learner (hetero, as the exploration suggests), the claim is
"level with a textbook course, better than Leitner", and the pilot's
comparison mode decides on real learners.

Secondary, not a criterion: R30 as if study stopped after 400 and 1000
answers.
