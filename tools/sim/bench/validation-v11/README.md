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
