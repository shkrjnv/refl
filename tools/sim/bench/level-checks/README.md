# Level after the placement, and topics below it

**The rules and the decision below were written and committed before the run.**

Two things are measured on learners who come with knowledge: each of the four
true learners of [`../validation`](../validation/README.md) has 10, 50, 80 or
100% of the topics learned long ago, takes the placement, then studies with
the real planner.

1. **Placement.** The start level used to be added up from the mastery of
   each topic. Ten answers cannot prove thirty topics, so anyone with a
   single wrong answer got a level near 0, and only 10 out of 10 gave A2. Now
   the level is one number read from all ten answers (docs/04, «Этап 1»).
2. **Level checks** (`session-prototype-10`, `level_checks`). A topic at least
   half a level below the start level counts as known until an answer on it is
   wrong. It gets one production task instead of a lesson.

Exploration was on seed 1. New seed: 13. 100 learners per cell, 300 answers,
`content/bench/v4/bundle.json`, the same learners and placement with the
checks off and on:

    level content/bench/v4/bundle.json 100 300 13

## Decision, fixed now

The checks are on by default only if all hold:

1. For learners who knew 80 or 100% before the start, lessons on topics they
   already know fall by at least a quarter under every true learner.
2. In no cell do learners meet fewer unknown topics in the first 100 answers.
3. R30 over the unknown topics is lower by no more than 0.02 in any cell, and
   over all topics by no more than 0.01.
4. Of the learners who knew 10%, at most one in ten starts at 1.5 or higher.

A miss of any one keeps the checks off. The placement stays either way: the
old one is an error, not an alternative.

What this cannot show: real people. And the bank is almost all A1, so a
strong learner soon runs out of new topics here whatever the planner does.

---

## Results, seed 13: not accepted

Full table: [`results-seed13.md`](results-seed13.md).

1. **Missed by a hair.** Lessons on known topics fall by 24% (17.4 → 13.2)
   for actr learners who were given 80% of the topics. In the other seven
   cells they fall by 33–59%.
2. Holds: unknown topics met never fall, and grow by up to one topic.
3. Holds: the largest loss is 0.002 over unknown topics, 0.001 over all.
4. **Missed.** 13% of the hetero learners who were given 10% start at 1.5 or
   higher (0–4% of the others).

By the rule above this run does not switch the checks on.

What the misses say. The groups were formed by the share of topics *given* to
a learner, and learners also come with knowledge of their own or forget what
they were given: the "10%" hetero group truly knows 29%, the "80%" actr group
71%. So neither line asked what it was meant to ask. The placement itself is
right to send a "10%" learner who knows most topics to a higher start.

## Second decision, written and committed before its run

This changes the reading after seeing one result, so it needs new learners:
seed 14, 150 per share, 300 answers. The rules of the planner and the
placement are unchanged. Learners are grouped by the share of topics they
**truly** know before the placement: under 40%, 40–70%, over 70%.

The checks are on by default only if, under each of the four true learners:

1. over 70%: lessons on known topics fall by at least a quarter;
2. in no group are fewer unknown topics met in the first 100 answers;
3. R30 is lower by no more than 0.02 over unknown topics and by no more than
   0.01 over all, in every group;
4. under 40%: at most one in ten starts at 1.5 or higher.

The thresholds are those of the first decision. If this one misses too, the
checks stay off and there is no third reading.

---

## Results, seed 14: accepted

Full table: [`results-seed14.md`](results-seed14.md). Off → on.

1. **Holds.** Over 70% known, lessons on known topics: hetero 22.8 → 14.2,
   bkt 21.4 → 10.3, actr 22.0 → 13.8, wrong-graph 21.3 → 10.0 (−37 to −53%).
2. **Holds.** Unknown topics met in the first 100 answers fall in no group.
3. **Holds.** The largest loss is 0.001; actr over 70% gains 0.040 over
   unknown topics.
4. **Holds.** Under 40% known, 1–5% start at 1.5 or higher.

**Decision: the checks are on by default from `session-prototype-10`.**

What stays weak: 15–32% of the learners who know over 70% still start below
1.5, and even with the checks they see 10–14 lessons on topics they knew: a
slip in the check, a low start level, or a topic forgotten since. The share of
early answers on known topics hardly moves (0.82 → 0.81 under bkt), because
the bank has almost nothing above A1. That is a matter of content, not of the
planner. Synthetic learners; no claim about people.
