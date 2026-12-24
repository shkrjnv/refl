# Offline validation v10: hard topics, and false mastery measured

**Pre-registered.** This README, the code and the seed are committed before
the runs. Results go in a separate commit.

## Questions

1. Should a topic that passed only by its 40 answers stop counting as known
   for the topics that require it, and come first in reviews (docs/04,
   «Трудная тема»)?
2. How often does the core call a topic mastered when it is not (docs/03:
   the limit is 10%)?

## What changed since v9

- Planner `session-prototype-8`: the hard-topic rule, parameter `hard_topics`.
  Model `knowledge-v1.7`: the same estimates as 1.6 plus the `hard` mark.
- **The simulated answers' times are fixed.** In v1–v9 a typed answer's time
  to the first character plus its typing time exceeded the whole answer. The
  core treats such times as inconsistent and does not count the answer for
  fluency, so almost no topic could be mastered (0.3–0.8 of 32 per learner
  after 2000 answers, 12 learners, seed 101). Now the parts add up. The
  learners' knowledge and answers are as before. Mastery and FSRS grades
  differ, so numbers are compared inside v10, not with v9.
- The report has a new table, false mastery per answer: when the core first
  calls a topic mastered, the true share right on all its tasks 7 days later
  with no practice, secondary topics, guessing and slips included. Below 0.7
  is false mastery. The same is shown for the course rule ("passed").

## Protocol

True learners hetero, bkt, actr, wrong-graph; S0, S1, S4; 500 learners, 2000
answers at 20 a day, B = 2000. **New seed: 10.** Two runs on the same
learners:

- `REFL_VALIDATE_HARD=0 validate run content/bench/v4/bundle.json 500 2000 10` → `report-seed10-hard0.txt`
- `REFL_VALIDATE_HARD=1 validate run content/bench/v4/bundle.json 500 2000 10` → `report-seed10-hard1.txt`

C1–C4 are the same as in v1–v9.

## Decision rules (fixed in advance)

**Hard topics** stay on by default if both hold:

1. none of C1–C4 passes for fewer learner types with the rule on than off;
2. for every learner type, S4 R30 with the rule on is no more than 0.01 below
   S4 R30 with it off.

Otherwise `hard_topics` is off by default and the numbers are reported.

**False mastery** is within the limit if, in the run that becomes the
default, the share is at most 10% for every learner type; an interval that
crosses 10% is reported as not settled. Whatever the result, thresholds are
not changed here: the comparison of mastery detectors is v11.

Nothing is re-tuned on seed 10.

## What exploration showed (seed 101, 40 learners)

R30 on − off: hetero −0.005, bkt +0.005, actr 0.000, wrong-graph −0.009. The
last is close to the bound of rule 2; its graph is wrong by construction, so
waiting for a prerequisite cannot help there. False mastery 2.5–7.5%, with
intervals up to 13.8%.

---

## Results, seed 10

| learner | S4 R30: off → on | C1 | C2 | C3 | C4 (off = on) | hard topics per learner, ever / at the end (off) | never practised: off → on |
|---|--:|:-:|:-:|:-:|:-:|--:|--:|
| hetero | 0.853 → 0.850 | pass | pass | pass | pass | 2.23 / 0.31 | 0.00 → 0.14 |
| bkt | 0.401 → 0.399 | pass | pass | pass | pass | 2.01 / 0.40 | 0.00 → 0.10 |
| actr | 0.832 → 0.832 | pass | pass | pass | FAIL | 0.01 / 0.00 | 0.00 → 0.00 |
| wrong-graph | 0.377 → **0.357** | pass | pass → **FAIL** | pass | pass | 7.84 / 2.13 | 0.06 → 1.60 |

**Hard topics: off by default.** Both conditions fail: C2 drops from 4/4 to
3/4, and under wrong-graph S4 R30 is 0.020 lower (bound 0.010). No learner
type gains. Most hard topics recover on their own (three right in a row come
later in reviews), so waiting buys little; when the graph is wrong, it holds
back topics that did not need the prerequisite. The mark itself stays in the
state. The run does not separate waiting from reviewing hard topics first.

**False mastery is within the 10% limit** for every learner type (rule off):

| learner | mastered of 32 | answers to mastery, median | false mastery [95% CI] | false pass, course rule |
|---|--:|--:|--:|--:|
| hetero | 14.2 | 39 | 8.2% [6.5, 9.9] | 66.8% |
| bkt | 9.8 | 35 | 4.8% [4.1, 5.7] | 10.8% |
| actr | 11.3 | 46 | 4.0% [3.2, 4.8] | 99.6% |
| wrong-graph | 6.2 | 35 | 6.9% [5.9, 7.9] | 28.8% |

The last column is not a criterion but matters for the interface: "passed"
only means that the course moves on. Three right in a row say little about a
week later, so a passed topic must not be shown as learned.

These are synthetic learners. The limit holds for them; whether it holds for
people is for the pilot.
