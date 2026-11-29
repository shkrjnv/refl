# Offline validation: the product planner against independent learners

**Pre-registered protocol.** This file was committed before the first run, so
the criteria below can't be bent to fit the results. Results go to
`report-seed<N>.txt` and the "Results" section added under this one. The
protocol and criteria above that line are not edited after a run; a change
of protocol is a new versioned bench (`validation-v2/`), and both stay.

## Question

Does refl's own planner (`refl-core` `build_session` / `next_item` /
`adapt`) leave a learner remembering more a week and a month later than
(a) a conventional textbook order and (b) a Leitner queue — when the
learner is **not** built like refl's model?

Every earlier bench used one simulated learner (the W24 `SimLearner`),
written by the same authors as the core model. A planner can look good
simply because the simulation shares its assumptions. Here the same
comparison runs against four "true learners" with different, published
functional forms. A result counts only if it holds across them.

## True learners (the ground truth the planner never sees)

| id | model | what differs from refl's model |
|---|---|---|
| `hetero` | the W24 `SimLearner`: logistic skill, exponential forgetting with stability growth on spaced practice, soft prerequisites, planted L1 misconceptions | the existing reference |
| `bkt` | Bayesian Knowledge Tracing with forgetting (Corbett & Anderson 1995; forgetting as in Khajah et al. 2016): a binary known/unknown state per KC, learn probability per practice, memoryless daily forgetting, guess/slip | knowledge is all-or-nothing; spacing gives **no** benefit, so review timing cannot help |
| `actr` | ACT-R declarative memory with the spacing model of Pavlik & Anderson (2005): activation `ln Σ age^-d_j`, decay `d_j = c·e^{m(t_j)} + α`, between-session time compressed by `h` | power-law forgetting, decay that depends on activation at study time: massed practice decays faster |
| `wrong-graph` | `bkt` with its true prerequisites **reassigned at random** (every graph edge points to a different, randomly chosen KC) | the content graph refl plans with is wrong |

Per-learner parameters are drawn at random around literature-typical values
(see `tools/sim/src/validate.rs`). Before the run, `validate sanity` checks
each true learner alone, with every slot round-robin and no strategy, so a
learner kind is neither saturated nor hopeless (pre-run output, 200
learners, seed 7: retention after 30 days 0.44 hetero, 0.50 bkt, 0.70 actr,
0.50 wrong-graph). A KC whose true recall at the start is
already ≥ 0.85 isn't a target for that learner.

## Strategies

- **S0 textbook**: KCs in graph order (fewest prerequisites first, then
  level, then id); the current KC is practised until three correct answers in
  a row (at most 40 attempts), then the next; after the last KC, round-robin
  review. The "ordinary course" baseline.
- **S1 Leitner**: classic Leitner by days, per item slot: boxes 1–5 with
  intervals 1, 2, 4, 8, 16 days; a correct answer moves the card up a box, a
  wrong one back to box 1; the most overdue card first, a new card in
  curriculum order when nothing is due, otherwise the card due soonest.
  *(Amended before the first run: the W24 queue counts intervals in answers,
  not days, which is not the Leitner a learner would actually use.)*
- **S4 product**: refl's planner, 25-minute sessions, lessons folded as
  `explanation_viewed`, every answer fed back through `adapt` (as in
  `v2-fair`).

No strategy receives the micro-explanation remediation step, so all of them
have the same feedback. Every strategy sees the same learner (same index,
same seed): the comparison is paired.

## Schedule and measurement

- Bundle: the live Articles bundle (`content/bench/v3/bundle.json`), the
  content refl actually serves.
- Study: 400 answers per learner, 20 per day (60–90 s apart), so 20 days.
- Then no practice. **Retention** = the learner's true probability of
  answering a typical item of a target KC correctly (no guessing, no slip),
  averaged over that learner's targets, at the end of study (`R0`), after 7
  days (`R7`) and after 30 days (`R30`).
- **Calibration** of refl's model on the S4 run: Brier score and AUC of the
  `predicted` probability the core logs with every answer, against a naive
  predictor (the learner's running share correct on that KC, prior 0.5).
- 500 learners per true learner, seed 1. 95% intervals: learner-cluster
  bootstrap, B = 2000 (`docs/11-quality.md`).

## Success criteria (fixed before the run)

- **C1, non-inferiority to Leitner (required).** For every true learner, the
  paired difference S4 − S1 in `R30` has a 95% lower bound above −0.03.
- **C2, better than the textbook course.** S4 − S0 in `R30` has a 95% lower
  bound above 0 for at least 3 of the 4 true learners.
- **C3, better than Leitner (the claim we would like to make).** S4 − S1 in
  `R30` has a 95% lower bound above 0 for at least 3 of the 4 true learners.
  Without C3 the honest statement is "at least as good as Leitner", not
  "better".
- **C4, the model is informative.** On S4 answers, the core's Brier score is
  below the naive predictor's, and its AUC is above, for at least 3 of the 4
  true learners.

`wrong-graph` is expected to be the hardest case for S4. If S4 fails C1 only
there, the finding is "refl depends on a correct graph", and it is reported
as such, not explained away.

## Limits

These are still synthetic learners: the forms are published models, but the
parameter ranges are our choice and nothing is fitted to real learners.
Passing means "no model-specific artefact found", not "proven on people".
The pilot (within-learner topic split, delayed checks on days 7/30/90)
remains the test that counts.

---

## Results, seed 1 (`report-seed1.txt`)

Reproduce: `cargo run --release -p refl-sim --bin validate -- run content/bench/v3/bundle.json 500 400 1`.

| true learner | S4 − S1, R30 [95% CI] | S4 − S0, R30 [95% CI] | C1 | C2 | C3 | C4 |
|---|--:|--:|:-:|:-:|:-:|:-:|
| hetero | +0.066 [+0.035, +0.097] | +0.041 [+0.010, +0.071] | pass | pass | pass | FAIL |
| bkt | −0.012 [−0.017, −0.006] | −0.007 [−0.013, −0.001] | pass | FAIL | FAIL | pass |
| actr | −0.056 [−0.060, −0.052] | −0.131 [−0.136, −0.127] | **FAIL** | FAIL | FAIL | FAIL |
| wrong-graph | −0.008 [−0.021, +0.004] | −0.041 [−0.053, −0.029] | pass | FAIL | FAIL | pass |

**Verdict: C1 FAIL (3/4), C2 FAIL (1/4), C3 FAIL (1/4), C4 FAIL (2/4).**

What this means:

- refl's planner beats both baselines only against `hetero`, the learner
  written together with refl's model. Against the three independent forms it
  is at best level with Leitner, never better, and it loses clearly against
  the ACT-R learner (−0.056 at 30 days) and to the textbook course everywhere
  except `hetero`.
- The core model predicts BKT-like and wrong-graph learners better than the
  naive running share (Brier and AUC), but not the ACT-R learner (AUC 0.60 vs
  0.61); against `hetero` its AUC is higher but its Brier is not lower.
- So the earlier v2 lead was, at least partly, the shared-assumptions
  artefact this bench was built to catch.

## Exploratory, after the run (not criteria)

`explore-seed1.txt` (`validate explore …`) shows where each strategy spends
its answers. Two patterns explain most of the gap:

1. **`a-an-sound` is starved.** S4 gives it 14–47 answers on 2–7 days.
   S1 gives it ~113 answers and S0 ~80. The KC waits behind `first-mention`
   (the `requires` edge plus the unlock rule), and once open, the planner
   rarely returns to it.
2. **Mastered KCs drop out of review too early.** `countability` is last
   practised on day ~12–13 of 20 under the independent learners: refl's
   model believes the memory holds much longer than these learners keep it.
   Against `hetero` the opposite happens (274 answers on countability): the
   planner over-drills the start of the graph.
3. S4 also stops for the day when nothing is due (367–390 of 400 answers).
   That saves the learner's time, but this protocol counts only retention
   for a fixed calendar, not time saved.

A sweep of `target_recall` (0.9, 0.95) and `ready_min` (0.5, 0.2) on a
different seed (11, 150 learners) moves the numbers by about 0.01–0.02 and
fixes neither the ACT-R failure nor C3. The causes are structural (what the
planner chooses and how the model extrapolates forgetting), not one
threshold.

Limits that matter here: the live bundle has only 5 target KCs over 400
answers, so the comparison is mostly about review timing on a small,
heavily practised set. It can't show the planner's intended strength,
choosing among many topics. A fair next protocol (`validation-v2`) needs the
larger graph once its KCs are live, and a time-to-retention measure next to
the fixed-calendar one. It gets new seeds and criteria fixed in advance,
like this one.
