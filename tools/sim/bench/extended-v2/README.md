# Extended measurement v2: how far the current core is ahead of an ordinary course

**Descriptive, not a validation run.** The design, strategies and reading are
those of [`extended-v1`](../extended-v1/README.md); this repeats it on the
current core (`session-prototype-8` with hard topics off, `knowledge-v1.7`),
with the answer times fixed in v10. New seed: 11. 500 learners, 2000 answers
at 20 a day. Written before the run; nothing is tuned on it.

Run: `validate extended content/bench/v4/bundle.json 500 2000 11`. Report:
`report-seed11.txt`.

---

## Results, seed 11

R30, the share a learner still recalls 30 days after the study:

| learner | S0b ordinary course | S0 ideal textbook | S4 product | S4 − S0b [95% CI] | S4 / S0b |
|---|--:|--:|--:|--:|--:|
| hetero | 0.487 | 0.743 | 0.855 | +0.368 [+0.354, +0.382] | 1.8 |
| bkt | 0.241 | 0.410 | 0.427 | +0.185 [+0.179, +0.192] | 1.8 |
| actr | 0.295 | 0.827 | 0.834 | +0.539 [+0.531, +0.547] | 2.8 |
| wrong-graph | 0.206 | 0.367 | 0.381 | +0.175 [+0.167, +0.182] | 1.8 |

Answers to a mean recall of 70% (median; share of learners who got there):

| learner | S0b ordinary course | S0 ideal textbook | S4 product |
|---|--:|--:|--:|
| hetero | 520 (61%) | 580 (80%) | **140 (100%)** |
| bkt | > 2000 (11%) | **320 (96%)** | 520 (94%) |
| actr | > 2000 (10%) | 540 (100%) | **460 (100%)** |
| wrong-graph | > 2000 (3%) | **1060 (74%)** | 1400 (69%) |

The picture of v1 holds: far ahead of a course that moves on by the calendar,
level with a course that waits for every learner, except under hetero.
Slower than the ideal textbook under bkt and wrong-graph, though the bkt gap
is smaller than in v1 (720 against 320; another seed, so not a paired
comparison). Synthetic learners who know every word in the tasks: no claim
about people follows.
