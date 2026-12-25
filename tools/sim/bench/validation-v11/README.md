# Validation v11: spare retrieval by predicted recall

**Written and committed before the run.** Candidate from
[`../pace-by-recall`](../pace-by-recall/README.md): `pace_true_recall` on,
`pace_recall` 0.7, `spare_recall` 0.95. Everything else as in the current
core (`session-prototype-8`, `knowledge-v1.8`; v1.8 only moves the spaced
retrievals from the planner's log into the state).

New seed: 12. 500 learners, `content/bench/v4/bundle.json`. Four runs:

- `validate quick … 500 2000 12`, current rules and candidate;
- `validate run … 500 400 12`, current rules and candidate (C1–C4).

The candidate is set by `REFL_VALIDATE_PACE_TRUE_RECALL=1
REFL_VALIDATE_PACE_RECALL=0.7 REFL_VALIDATE_SPARE_RECALL=0.95`.

## Decision, fixed now

The candidate becomes the default only if all hold, S4 against S4:

1. Answers to 70% are fewer under bkt **and** under wrong-graph.
2. R30 is lower by no more than 0.015 under any of the four learners.
3. The share of learners who reach 70% drops by no more than 3 points under
   any of them.
4. Under hetero S4 still reaches 70% in fewer answers than S0.
5. No criterion C1–C4 that passes with the current rules fails with the
   candidate.

A miss of any one keeps the current rules. No second try with other numbers
on this seed.

---

## Results, seed 12

S4, 2000 answers: R30 / answers to 70% (share who got there).

| learner | S0 ideal textbook | current rules | candidate |
|---|--:|--:|--:|
| hetero | 0.748 / 580 (80%) | 0.854 / 140 (100%) | 0.844 / 180 (100%) |
| bkt | 0.382 / 320 (95%) | 0.406 / 520 (94%) | 0.403 / **440** (92%) |
| actr | 0.818 / 560 (100%) | 0.825 / 480 (100%) | 0.827 / 460 (100%) |
| wrong-graph | 0.377 / 1100 (73%) | 0.386 / 1420 (71%) | 0.392 / **1220** (74%) |

1. Fewer answers to 70% under bkt and wrong-graph: **holds**.
2. R30 lower by at most 0.015: **holds** (−0.010, −0.003, +0.002, +0.006).
3. Share reaching 70% down by at most 3 points: **holds** (0, −2, 0, +3).
4. Hetero still faster than S0: **holds** (180 against 580).
5. No passing criterion fails: **holds**; the verdicts of the two runs are
   the same for every learner.

All five hold.

**A flaw of this design, found after the run.** v1–v10 read C1–C4 after 2000
answers; here they were read after 400, where fewer than one topic per
learner is mastered, so the table of false mastery says nothing. Before the
default changes, one more pair of runs on the same seed:
`validate run … 500 2000 12`. Written before it starts: it can only cancel
the change. The candidate is dropped if a criterion that passes with the
current rules fails with it, or if false mastery rises above the 10% limit
for a learner that is below it now.

## The check after 2000 answers

The candidate stays. Verdicts are the same with both rules: C1 4/4, C2 4/4,
C3 4/4, C4 3/4 (fails for actr in both). False mastery, current → candidate:
hetero 7.3 → 8.5%, bkt 4.4 → 4.4%, actr 4.5 → 5.3%, wrong-graph 7.1 → 6.6%;
all below 10%.

**Decision: the candidate is the default from `session-prototype-9`.** What
it costs: under hetero recall is a little lower along the way (R30 after 400
answers 0.579 → 0.551). What stays slow: under bkt the ideal textbook still
gets to 70% first (320 answers against 440), and under wrong-graph it is
ahead by about 10% (1100 against 1220). Synthetic learners; no claim about
people.
