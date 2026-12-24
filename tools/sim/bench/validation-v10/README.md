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
